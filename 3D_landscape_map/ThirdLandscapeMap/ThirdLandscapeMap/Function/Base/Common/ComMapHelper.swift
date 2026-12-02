//
//  ComMapHelper.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/31/25.
//

import Foundation
import CoreLocation
import AMapSearchKit
import AMapFoundationKit

extension Notification.Name{
    static let locationAuthorizationChanged = Notification.Name("mapAuthorizationChanged")
    
    static let userLocationInfoChange = Notification.Name("userLocationInfoChange")
}

/// 地图授权权限管理类
/// 负责管理定位权限和获取位置信息
class ComMapHelper: NSObject {
    
    // MARK: - Singleton
    
    static let shared = ComMapHelper()
    
    var zkCanRequest: Bool{
        if let isOpen = DebugSettingsManager.shared.zkLimitHadOpen{
            return !isOpen
        }
        let allow = ZKLimitHelper.shared.model?.allowed
        return allow ?? false
    }
    
    var nonMemberZkLimitCount: Int{
        return ZKLimitHelper.shared.limitCountModel?.limitCount ?? 3
    }
    var nonMenberZkCount: Int{
        get{
            let dict = (UserDefaults.standard.value(forKey: "zkcount_limit_dict") as? [String: Int]) ?? [:]
            let dayKey = Date().toString(format: "yyyy-MM-dd")
            let count = dict[dayKey] ?? 0
            return count
        }
        set{
            let dict = (UserDefaults.standard.value(forKey: "zkcount_limit_dict") as? [String: Int]) ?? [:]
            let dayKey = Date().toString(format: "yyyy-MM-dd")
            var newDict = dict
            if dict.count > 7{
                newDict = [:]
            }
            newDict[dayKey] = newValue
            UserDefaults.standard.setValue(newDict, forKey: "zkcount_limit_dict")
        }
    }
    
    var zkHasLimit: Bool{
        return self.nonMenberZkCount >= self.nonMemberZkLimitCount
    }
    
    // MARK: - Properties
    
    /// 定位管理器
    private lazy var locationManager: CLLocationManager = {
        let manager = CLLocationManager()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        return manager
    }()
    
    /// 高德搜索API
    private lazy var searchAPI: AMapSearchAPI? = {
        let api = AMapSearchAPI()
        api?.delegate = self
        return api
    }()
    
    /// 当前定位权限状态
    private var authorizationStatus: CLAuthorizationStatus {
        if #available(iOS 14.0, *) {
            return locationManager.authorizationStatus
        } else {
            return CLLocationManager.authorizationStatus()
        }
    }
    
    /// 获取当前位置的回调
    private var locationCompletion: ((Result<LocationInformationModel, Error>) -> Void)?
    
    /// 逆地理编码回调
    private var regeocodeCompletion: ((Result<LocationInformationModel, Error>) -> Void)?
    
    /// 当前地理位置（未授权时为 initLocation，授权后同步 userLocation）
    var currentLocation: LocationInformationModel = .initLocation
    
    /// 当前地理位置
    var currentCoordinate: CLLocationCoordinate2D{
        return currentLocation.coordinate ?? .initCoordinate
    }
    
    /// 用户所在位置（授权定位成功后更新）
    var userLocation: LocationInformationModel = .initLocation{
        didSet{
            NotificationCenter.default.post(name: .userLocationInfoChange, object: nil)
        }
    }
    
    /// 用户所在位置
    var userCoordinate: CLLocationCoordinate2D{
        return userLocation.coordinate ?? .initCoordinate
    }
    
    private var tempAuthStatus: CLAuthorizationStatus?
    
    // MARK: - Initialization
    
    private override init() {
        super.init()
        self.tempAuthStatus = authorizationStatus
    }
    
    // MARK: - Public Methods
    func initLocation() async {
        let isAu = await self.requestLocationAuthorization()
        guard isAu else { return }
        let result = await getCurrentLocation()
        if case .success = result {
            toUserLocation()
        }
    }
    
    // MARK: - Public Methods
    
    /// 检查定位权限状态
    /// - Returns: 权限状态
    func checkLocationAuthorization() -> CLAuthorizationStatus {
        return authorizationStatus
    }
    
    func isLocationAuth() -> Bool{
        return authorizationStatus == .authorizedAlways || authorizationStatus == .authorizedWhenInUse
    }
    
    /// 请求定位权限
    func requestLocationAuthorization() async -> Bool {
        return await withCheckedContinuation { continuation in
            requestLocationAuthorization { success in
                continuation.resume(returning: success)
            }
        }
    }
    
    /// 请求定位权限
    /// - Parameter completion: 权限请求结果回调
    func requestLocationAuthorization(completion: @escaping (Bool) -> Void) {
        let status = authorizationStatus
        
        switch status {
        case .notDetermined:
            // 首次请求权限
            locationManager.requestWhenInUseAuthorization()
            // 注意：这里无法立即获取结果，需要在delegate中处理
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                let newStatus = self.authorizationStatus
                completion(newStatus == .authorizedWhenInUse || newStatus == .authorizedAlways)
            }
        case .restricted, .denied:
            // 权限被拒绝，引导用户去设置
            completion(false)
        case .authorizedWhenInUse, .authorizedAlways:
            // 已有权限
            completion(true)
        @unknown default:
            completion(false)
        }
    }
    
    /// 获取当前位置信息
    /// - Returns: LocationInformationModel或错误
    func getCurrentLocation() async -> Result<LocationInformationModel, Error> {
        return await withCheckedContinuation { continuation in
            getCurrentLocation { [weak self] result in
                if case .success(let model) = result{
                    self?.userLocation = model
                }
                continuation.resume(returning: result)
            }
        }
    }
    
    /// 获取当前位置信息
    /// - Parameter completion: 完成回调，返回LocationInformationModel或错误
    func getCurrentLocation(completion: @escaping (Result<LocationInformationModel, Error>) -> Void) {
        // 检查权限
        let status = authorizationStatus
        guard status == .authorizedWhenInUse || status == .authorizedAlways else {
            completion(.failure(LocationError.authorizationDenied))
            return
        }
        
        if let coordinate = locationManager.location?.coordinate{
            TLLog("开始定位：\(coordinate)")
            getLocationInformation(at: coordinate) { result in
                completion(result)
            }
            return
        }
        
        // 保存回调
        locationCompletion = completion
        
        // 开始定位
        locationManager.startUpdatingLocation()
    }
    
    /// 根据坐标获取位置信息（逆地理编码）
    /// - Parameters:
    ///   - coordinate: 坐标
    ///   - completion: 完成回调
    func getLocationInformation(
        at coordinate: CLLocationCoordinate2D,
        completion: @escaping (Result<LocationInformationModel, Error>) -> Void
    ) {
        // 检查坐标有效性
        guard CLLocationCoordinate2DIsValid(coordinate) else {
            completion(.failure(LocationError.invalidCoordinate))
            return
        }
        
        // 保存回调
        regeocodeCompletion = completion
        
        // 创建逆地理编码请求
        let request = AMapReGeocodeSearchRequest()
        request.location = AMapGeoPoint.location(withLatitude: CGFloat(coordinate.latitude),
                                                  longitude: CGFloat(coordinate.longitude))
        request.requireExtension = true // 返回扩展信息
        request.radius = 1000 // 查询半径1000米
        
        // 发起请求
        guard let api = searchAPI else {
            completion(.failure(LocationError.regeocodeFailed))
            return
        }
        api.aMapReGoecodeSearch(request)
    }
    
    /// 停止定位
    func stopUpdatingLocation() {
        locationManager.stopUpdatingLocation()
    }
    
    func toUserLocation(){
        self.currentLocation = userLocation
    }
    
    func showAuthAlert(superView: UIView){
        let view = AlertView.show(in: superView,
                                  title: "请允许访问位置",
                                  message: "为了显示您的位置并提供导航、罗盘、海拔等更多服务，请在“设置-隐私-位置”中开启权限。",
                                  cancelTitle: "取消",
                                  confirmTitle: "去打开")
        view.onConfirmTapped = {
            //跳转到设置位置开启页
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }
    }
}

// MARK: - CLLocationManagerDelegate

extension ComMapHelper: CLLocationManagerDelegate {
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        TLLog("开始定位----")
        guard let location = locations.last else { return }
        
        // 停止定位
        stopUpdatingLocation()
        
        TLLog("开始获取定位信息----")
        // 获取位置信息
        getLocationInformation(at: location.coordinate) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let locationModel):
                // 标记为当前位置
                locationModel.isCurrentLocation = true
                locationModel.coordinate = location.coordinate
                
                // 调用回调
                self.locationCompletion?(.success(locationModel))
                self.userLocation = locationModel
                self.locationCompletion = nil
                
            case .failure(_):
                // 如果逆地理编码失败，至少返回坐标信息
                let locationModel = LocationInformationModel(
                    coordinate: location.coordinate,
                    name: "当前位置",
                    address: nil
                )
                locationModel.isCurrentLocation = true
                
                self.locationCompletion?(.success(locationModel))
                self.locationCompletion = nil
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        stopUpdatingLocation()
        locationCompletion?(.failure(error))
        locationCompletion = nil
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        // 权限状态变化时的处理
        switch status {
        case .denied, .restricted:
            // 权限被拒绝
            if let completion = locationCompletion {
                completion(.failure(LocationError.authorizationDenied))
                locationCompletion = nil
            }
        default:
            break
        }
        if self.tempAuthStatus != status {
            self.tempAuthStatus = status
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: .locationAuthorizationChanged, object: nil)
            }
        }
    }
}

// MARK: - AMapSearchDelegate

extension ComMapHelper: AMapSearchDelegate {
    
    func onReGeocodeSearchDone(_ request: AMapReGeocodeSearchRequest!, response: AMapReGeocodeSearchResponse!) {
        guard let regeocode = response.regeocode else {
            regeocodeCompletion?(.failure(LocationError.regeocodeFailed))
            regeocodeCompletion = nil
            return
        }
        
        // 获取坐标
        let coordinate = CLLocationCoordinate2D(
            latitude: Double(request.location.latitude),
            longitude: Double(request.location.longitude)
        )
        
        // 构建LocationInformationModel
        let locationModel = LocationInformationModel(
            name: regeocode.aois.first?.name ?? "",
            address: regeocode.formattedAddress,
            coordinate: coordinate,
            cityCode: regeocode.addressComponent?.citycode,
            cityName: regeocode.addressComponent?.city,
            adCode: regeocode.addressComponent?.adcode,
            isCurrentLocation: false
        )
        
        // 调用回调
        regeocodeCompletion?(.success(locationModel))
        regeocodeCompletion = nil
    }
    
    func aMapSearchRequest(_ request: Any!, didFailWithError error: Error!) {
        regeocodeCompletion?(.failure(error ?? LocationError.regeocodeFailed))
        regeocodeCompletion = nil
    }
}

// MARK: - LocationError

/// 定位相关错误
enum LocationError: LocalizedError {
    case authorizationDenied
    case invalidCoordinate
    case regeocodeFailed
    case locationServiceDisabled
    
    var errorDescription: String? {
        switch self {
        case .authorizationDenied:
            return /*定位权限被拒绝，请在设置中开启定位权限*/"1YMd21z5mPePoFP1j4m5C2+UKL6MkJVi1XcUmuQJ4Eo4Co/DlZp60rfPypXOFUiLdyFrf9Viz0Xyc/5fJ4keWQ==".dm_decrypt()
        case .invalidCoordinate:
            return /*无效的坐标*/"OlwsvmfVp9CzpMQRkdFnPQ==".dm_decrypt()
        case .regeocodeFailed:
            return /*逆地理编码失败*/"eRZ78P+afedMCTw+j2e4yXJTaFtntcmthEWRVeimJxM=".dm_decrypt()
        case .locationServiceDisabled:
            return /*定位服务未开启*/"MYpc9q4N45SPlhVHpPJNulQSdP4grGrdmDzWICiW4EE=".dm_decrypt()
        }
    }
}

