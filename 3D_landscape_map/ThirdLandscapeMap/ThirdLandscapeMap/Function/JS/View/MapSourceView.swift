//
//  MapSourceView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/6/26.
//

import UIKit
import SnapKit
import CoreLocation

class MapSourceView: UIView {
    
    enum OrientationDirection: String{
        case up = "UP"
        case down = "DOWN"
        case left = "LEFT"
        case right = "RIGHT"
    }
    
    enum Dimensionlaty: String{
        case d_2d = "2D"
        case d_25d = "2.5D"
        case d_3d = "3D"
    }
    
    private let zkNameSpace = "GeovisEarth"
    private let gdNameSpace = "AMap"
    
    private var currSource: LayerOption.LayerType = .gaode_satellite
    private var zkLoadStatus: Bool?
    private var gdLoadStatus: Bool?
    
    private var zkIsOpeningRoading = false
    private var gdIsOpeningRoading = false
    private var zkHadAdd = false
    private var gdHadAdd = false
    
    private var zkHadMask = false
    private var tempMaskCallback: (() -> Void)?
    
    //缓存延迟初始化数据
    private var initDimensionlaty: Dimensionlaty?
    
    private var initLongitude: Double?
    private var initLatitude: Double?
    private var initHeight: Double?
    
    private var iniDirection: OrientationDirection?
    private var initGdRoadNetOpen: Bool?
    private var initZkRoadNetOpen: Bool?
    
    private var initZkJsonStr: String?
    
    
    var mapLoadComplete: ((Bool) -> Void)?
    
    var mapHaveChangeCallback: ((LayerOption.LayerType) -> Void)?
    
    var notifyQuotaLimitExceededCallback: ((LayerOption.LayerType, String) -> Void)?

    /// H5 地图页 URL，默认中心点与 `initCoordinate` 同步，避免与前端人工对齐。
    private static func mapPageURL(path: String) -> String {
        let coordinate = CLLocationCoordinate2D.initCoordinate
        let base = "\(BaseConfig.serviceDomainURLString)\(path)"
        var components = URLComponents(string: base)
        components?.queryItems = [
            URLQueryItem(name: "lng", value: String(coordinate.longitude)),
            URLQueryItem(name: "lat", value: String(coordinate.latitude))
        ]
        return components?.url?.absoluteString ?? "\(base)?lng=\(coordinate.longitude)&lat=\(coordinate.latitude)"
    }
    
    private lazy var zkMapView: MapSourceWebView = {
        let view = MapSourceWebView(namespace: zkNameSpace)
        view.delayHiddenLoadingSeconds = 2
        let urlStr = Self.mapPageURL(path: "/isolating_frontend_service/map/geovisMerge")
        // 本地调试: "http://192.168.152.90:3007/map/geovisMerge?lng=...&lat=..."
        view.loadURL(urlStr)
        view.onMapLoadStatusChangedCallback = {[weak self] isSuccess in
            TLLog("地图加载：中科地图:加载状态： \(isSuccess)")
            self?.zkLoadStatus = isSuccess
            if self?.currSource == .zhongke{
                self?.mapLoadComplete?(isSuccess)
            }
            self?.initMapWhenSuccess()
        }
        
        view.mapHaveChangeCallback = { [weak self] in
            guard let self = self else { return }
            TLLog("地图加载：中科地图:地图发生了变化")
            self.mapHaveChangeCallback?(self.currSource)
        }
        
        view.notifyQuotaLimitExceededCallback = { [weak self] message in
            guard let self = self else { return }
            TLLog("地图加载：中科地图:加载信息：\(message)")
            self.notifyQuotaLimitExceededCallback?(self.currSource, message)
        }
        
        return view
    }()

    private lazy var gdMapView: MapSourceWebView = {
        let view = MapSourceWebView(namespace: gdNameSpace)
        let urlStr = Self.mapPageURL(path: "/isolating_frontend_service/map/amap")
        view.loadURL(urlStr)
        view.onMapLoadStatusChangedCallback = {[weak self] isSuccess in
            TLLog("地图加载：高德地图：加载状态：\(isSuccess)")
            self?.gdLoadStatus = isSuccess
            if self?.currSource == .gaode_satellite || self?.currSource == .gaode_normal{
                self?.mapLoadComplete?(isSuccess)
            }
            self?.initMapWhenSuccess()
        }
        
        view.mapHaveChangeCallback = { [weak self] in
            guard let self = self else { return }
            TLLog("地图加载：高德地图:地图发生了变化")
            self.mapHaveChangeCallback?(self.currSource)
        }
        
        return view
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func initMapWhenSuccess() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            if let dimensionlaty = self.initDimensionlaty{
                self.dimensionlaty(d: dimensionlaty)
            }
            if let longitude = self.initLongitude,
                let latitude = self.initLatitude,
                let height = self.initHeight{
                self.locatePosition(longitude: longitude, latitude: latitude, height: height)
            }
            
            if let direction = self.iniDirection{
                self.adjustOrientation(direction: direction)
            }
            
            if let gdRoadNetOpen = self.initGdRoadNetOpen{
                self.gdToggleRoadNet(isOpen: gdRoadNetOpen)
            }
            
            if let zkRoadNetOpen = self.initZkRoadNetOpen{
                self.zkToggleRoadNet(isOpen: zkRoadNetOpen)
            }
            
            if let jsonStr = self.initZkJsonStr{
                self.initializeMapWithState(jsonString: jsonStr)
            }
        }
    }
    
    func getZkLoadStatus() -> Bool?{
        return self.zkLoadStatus
    }
    
    func getGdLoadStatus() -> Bool?{
        return self.gdLoadStatus
    }
    
    func getZKRoadNetOpenStatus() -> Bool{
        return self.zkIsOpeningRoading
    }
    
    func getGdRoadNetOpenStatus() -> Bool{
        return self.gdIsOpeningRoading
    }
    
    func reload() {
        TLLog("地图加载：地图重新加载")
        self.mapView().reload()
    }

    /// 显示地图
    func showMapView() {
        if self.currSource == .zhongke && zkMapView.superview == nil {
            self.zkHadAdd = true
            addSubview(zkMapView)
            zkMapView.snp.remakeConstraints { make in
                make.edges.equalToSuperview()
            }
        }
        
        if self.currSource.isGd && self.gdMapView.superview == nil {
            self.gdHadAdd = true
            addSubview(gdMapView)
            
            gdMapView.snp.remakeConstraints { make in
                make.edges.equalToSuperview()
            }
        }
        
        if currSource == .zhongke{
            if zkHadAdd{
                zkMapView.isHidden = false
            }
            if gdHadAdd{
                gdMapView.isHidden = true
            }
        }else if currSource == .gaode_satellite || currSource == .gaode_normal{
            if zkHadAdd{
                zkMapView.isHidden = true
            }
            if gdHadAdd{
                gdMapView.isHidden = false
            }
            self.switchGdSatelliteLayer(isSwitch: currSource == .gaode_satellite)
        }
    }
    
    /// 切换地图源
    /// - Parameter :
    /// -  source: 地图源
    func switchMapSource(source: LayerOption.LayerType) {
        self.currSource = source
        self.showMapView()
    }
    
    /// 设置地图维度（2D/3D）
    /// - Parameter
    ///   - is3D: 是否为 3D 模式
    func dimensionlaty(d: Dimensionlaty) {
        guard self.isSuccessStatus() else{
            self.initDimensionlaty = d
            TLLog("地图加载：\(self.getNameSpace())：地图未加载完成")
            return
        }
        
        self.mapView().callJSHandler("\(self.getNameSpace()).dimensionality", arguments: [d.rawValue]) { result in
            TLLog("地图加载：\(self.getNameSpace())：✅ 地图维度设置完成: \(String(describing: result))")
        }
    }
    
    /// 调用 handleLocate 方法（定位）
    /// - Parameters:
    ///   - longitude: 经度
    ///   - latitude: 纬度
    ///   - height: 高度
    func locatePosition(longitude: Double, latitude: Double, height: Double) {
        guard self.isSuccessStatus() else{
            self.initLatitude = latitude
            self.initLongitude = longitude
            self.initHeight = height
            TLLog("地图加载：\(self.getNameSpace())：地图未加载完成")
            return
        }
        self.mapView().callJSHandler("\(self.getNameSpace()).handleLocate",
                                arguments: [longitude, latitude, height]) { result in
            TLLog("地图加载：\(self.getNameSpace())：定位到: 纬度\(latitude), 经度\(longitude), 高度\(height)")
        }
    }
    
    /// 调用 handleLocate 方法（定位）
    /// - Parameters:
    ///   - longitude: 经度
    ///   - latitude: 纬度
    ///   - height: 高度
    func gdLocatePosition(longitude: Double, latitude: Double, height: Double) {
        guard self.gdLoadStatus == true else{
            self.initLatitude = latitude
            self.initLongitude = longitude
            self.initHeight = height
            TLLog("地图加载：\(self.gdNameSpace)：地图未加载完成")
            return
        }
        self.gdMapView.callJSHandler("\(self.gdNameSpace).handleLocate",
                                arguments: [longitude, latitude, height]) { result in
            TLLog("地图加载：\(self.gdNameSpace)：定位到: 纬度\(latitude), 经度\(longitude), 高度\(height)")
        }
    }
    
    /// 调用 handleLocate 方法（定位）
    /// - Parameters:
    ///   - longitude: 经度
    ///   - latitude: 纬度
    ///   - height: 高度
    func zkLocatePosition(longitude: Double, latitude: Double, height: Double) {
        guard self.zkLoadStatus == true else{
            self.initLatitude = latitude
            self.initLongitude = longitude
            self.initHeight = height
            TLLog("地图加载：\(self.zkNameSpace)：地图未加载完成")
            return
        }
        self.zkMapView.callJSHandler("\(self.zkNameSpace).handleLocate",
                                arguments: [longitude, latitude, height]) { result in
            TLLog("地图加载：\(self.zkNameSpace)：定位到: 纬度\(latitude), 经度\(longitude), 高度\(height)")
        }
    }
    
    /// 调用 handleZoomIn 方法（放大）
    func zoomIn() {
        guard self.isSuccessStatus() else{
            TLLog("地图加载：\(self.getNameSpace())：地图未加载完成")
            return
        }
        self.mapView().callJSHandler("\(getNameSpace()).handleZoomIn", arguments: []) { result in
            TLLog("地图加载：\(self.getNameSpace())：地图放大")
        }
    }

    /// 调用 handleZoomOut 方法（缩小）
    func zoomOut() {
        guard self.isSuccessStatus() else{
            TLLog("地图加载：\(self.getNameSpace())：地图未加载完成")
            return
        }
        let functionName = "\(getNameSpace()).handleZoomOut"
        TLLog("\(functionName)")
        self.mapView().callJSHandler(functionName, arguments: []) { result in
            TLLog("地图加载：\(self.getNameSpace())：地图缩小")
        }
    }
    
    /// 调用 orientation 方法（调整视角）
    /// - Parameter :
    ///  -  direction: 方向
    func adjustOrientation(direction: OrientationDirection) {
        guard self.isSuccessStatus() else{
            self.iniDirection = direction
            TLLog("地图加载：\(self.getNameSpace())：地图未加载完成")
            return
        }
        self.mapView().callJSHandler("\(getNameSpace()).orientation", arguments: [direction.rawValue]) { result in
            print("地图加载：\(self.getNameSpace())：调整视角方向: \(direction)")
        }
    }

    /// 调用 roadNet 方法（显示/隐藏路网）
    func gdToggleRoadNet(isOpen: Bool) {
        guard self.isSuccessStatus() else{
            self.initGdRoadNetOpen = isOpen
            TLLog("地图加载：\(self.gdNameSpace)：地图未加载完成")
            return
        }
        if self.gdIsOpeningRoading == isOpen{
            TLLog("地图加载：\(self.gdNameSpace)：路网已经开启或者关闭了")
            return
        }
        self.gdIsOpeningRoading = isOpen
        self.gdMapView.callJSHandler("\(gdNameSpace).roadNet", arguments: []) { result in
            TLLog("地图加载：\(self.gdNameSpace)：切换路网显示")
        }
    }
    
    /// （显示/隐藏路网）
    func gdDefaultModeForceOpenRoadNet(){
        guard self.isSuccessStatus() else{
            TLLog("地图加载：\(self.gdNameSpace) 标准地图：地图未加载完成")
            return
        }
        guard self.gdIsOpeningRoading == false, self.currSource == .gaode_normal else {
            TLLog("地图加载：\(self.gdNameSpace) 标准地图：路网已经开启了")
            return
        }
        self.gdIsOpeningRoading = true
        self.gdMapView.callJSHandler("\(gdNameSpace).roadNet", arguments: []) { result in
            TLLog("地图加载：\(self.gdNameSpace)：切换路网显示")
        }
    }
    
    /// 调用 roadNet 方法（显示/隐藏路网）
    func zkToggleRoadNet(isOpen: Bool) {
        guard self.isSuccessStatus() else{
            self.initZkRoadNetOpen = isOpen
            TLLog("地图加载：\(self.zkNameSpace)：地图未加载完成")
            return
        }
        if self.zkIsOpeningRoading == isOpen{
            TLLog("地图加载：\(self.zkNameSpace)：路网已经开启或者关闭了")
            return
        }
        self.zkIsOpeningRoading = isOpen
        self.zkMapView.callJSHandler("\(zkNameSpace).roadNet", arguments: []) { result in
            TLLog("地图加载：\(self.zkNameSpace)：切换路网显示")
        }
    }

    /// 调用 terrain 方法（显示/隐藏地形）
    func toggleTerrain() {
        guard self.isSuccessStatus() else{
            TLLog("地图加载：\(self.zkNameSpace)：地图未加载完成")
            return
        }
        self.zkMapView.callJSHandler("\(zkNameSpace).terrain", arguments: []) { result in
            TLLog("地图加载：\(self.zkNameSpace)：切换地形显示")
        }
    }
    
    /// 切换高德地图图层
    func switchGdSatelliteLayer(isSwitch: Bool){
        guard self.currSource == .gaode_normal || self.currSource == .gaode_satellite else{
            TLLog("地图加载：\(self.zkNameSpace)：该地图源不可切换")
            return
        }
        guard self.isSuccessStatus() else{
            TLLog("地图加载：\(self.gdNameSpace)：地图未加载完成")
            return
        }
        let isSwitchStr = isSwitch ? /*true*/"O3WX4pnXE+1DUDQTQmgM5Q==".dm_decrypt() : /*false*/"9z8YqpDpNBtp/z/aXhQEUw==".dm_decrypt()
        let functionName = "\(getNameSpace()).satelliteLayer"
        TLLog("地图加载：\(self.gdNameSpace)：切换高德地图图层: \(functionName), 是否开启：\(isSwitchStr)")
        self.gdMapView.callJSHandler(functionName, arguments: [isSwitchStr]) { result in
            print("地图加载：\(self.gdNameSpace)：切换高德地图图层")
        }
    }
    
    /// 初始化地图
    /// - Parameter :
    /// -  jsonString: 参数
    func initializeMapWithState(jsonString: String){
        guard self.isSuccessStatus() else{
            self.initZkJsonStr = jsonString
            TLLog("地图加载：地图未加载完成")
            return
        }
        guard !jsonString.isEmpty else {
            TLLog("地图加载：参数为空")
            return
        }
        let functionName = "\(zkNameSpace).initializeMapWithState"
        TLLog("地图加载：初始化地图状态: \(functionName), 参数：\(jsonString)")
        self.zkMapView.callJSHandler(functionName, arguments: [jsonString]) { result in
            print("地图加载：初始化地图状态")
        }
    }
    
    /// 获取中心经纬度
    func getCenterLocation(complete: @escaping (_ latitude: Double?, _ longitude: Double?) -> ()) {
        guard self.isSuccessStatus() else{
            TLLog("地图加载：\(self.getNameSpace()) 获取中心经纬度，地图未加载完成")
            return
        }
        self.mapView().callJSHandler("\(self.getNameSpace()).getLocationInfo") { reponse in
            TLLog("地图加载：\(self.getNameSpace()) 获取中心经纬度： \(String(describing: reponse))")
            guard let reponse = reponse as? [String: Any] else {
                complete(nil, nil)
                return
            }
            guard let latitude = reponse["latitude"] as? Double,
                  let longitude = reponse["longitude"] as? Double else {
                complete(nil, nil)
                return
            }
            complete(latitude, longitude)
        }
    }
    
    func zkAddMaskView(limitCallback: (() -> ())? = nil) {
        self.tempMaskCallback = limitCallback
        guard self.currSource == .zhongke else {
            return
        }
        self.zkMapView.limitCallback = limitCallback
        self.zkMapView.addLimitMask()
    }
    
    func zkRemoveMaskView() {
        self.tempMaskCallback = nil
        self.zkMapView.limitCallback = nil
        self.zkMapView.removeLimitMask()
    }
}

extension MapSourceView{
    private func getNameSpace() -> String{
        if self.currSource == .zhongke{
            return zkNameSpace
        }
        return gdNameSpace
    }
    
    private func mapView() -> MapSourceWebView{
        if self.currSource == .zhongke{
            return zkMapView
        }
        return gdMapView
    }
    
    private func isSuccessStatus() -> Bool{
        if self.currSource == .zhongke{
            return self.zkLoadStatus ?? false
        }
        return self.gdLoadStatus ?? false
    }
}
