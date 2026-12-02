//
//  CompassViewController.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/6/26.
//

import UIKit
import AMapNaviKit
import SnapKit
import CoreLocation

class CompassViewController: UIViewController {
    
    private lazy var mapView: MAMapView = {
        let mapView = MAMapView()
        mapView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        mapView.mapType = .satellite
        mapView.userTrackingMode = .follow
        mapView.zoomLevel = 16
        return mapView
    }()
    
    private lazy var functionBarView: CompassFunctionBarView = {
        let view = CompassFunctionBarView()
        
        view.onItemTapped = { [weak self] isSel, item in
            self?.handleTabAction(isSel: isSel, item: item)
        }
        
        view.onValueChanged = { [weak self] value in
            self?.compassView.setBgAlpha(value)
        }
        
        return view
    }()
    
    private lazy var compassView: CompassView = {
        let view = CompassView()
        return view
    }()
    
    private lazy var compassInfoView: CompassInfoView = {
        let view = CompassInfoView()
        return view
    }()
    
    private lazy var vipMaskView: CompassInfoView = {
        let view = CompassInfoView()
        view.isUserInteractionEnabled = true
        let tapGes = UITapGestureRecognizer(target: self, action: #selector(showVipAction))
        view.addGestureRecognizer(tapGes)
        
        view.vipButton.onTapped = { [weak self] in
            self?.showVipAction()
        }
        
        return view
    }()
    
    private lazy var exitFullView: CompassFunctionItemView = {
        let view = CompassFunctionItemView()
        view.addGradientLayer = true
        view.alpha = 0.0
        
        view.onTapped = { [weak self] _ in
            guard let self = self else { return }
            UIView.animate(withDuration: 0.2) {
                self.functionBarView.alpha = 1.0
                self.exitFullView.alpha = 0.0
            }
            
            UIView.animate(withDuration: 0.2, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0) {
                self.compassInfoView.transform = .identity
            }
        }
        
        return view
    }()
    
    private lazy var hRedLineView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hexString: "#FF0000")
        return view
    }()
    
    private lazy var vRedLineView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hexString: "#FF0000")
        return view
    }()
    
    private let viewModel = CompassViewModel()
    private var lastCoordinate: CLLocationCoordinate2D?
    
    /// 定位管理器（用于获取设备朝向）
    private lazy var locationManager: CLLocationManager = {
        let manager = CLLocationManager()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        return manager
    }()
    
    /// 当前朝向角度（度，0-360）
    private var currentHeading: Double = 0.0

    override func viewDidLoad() {
        super.viewDidLoad()
        initUI()
        initData()
        setupCompass()
        
        AnalyticsManager.track { builder in
            builder.withActivityTitle(/*罗盘*/"Sz+nsVcWqmUz6wS67KvOvA==".dm_decrypt())
            builder.withActivityStatus(/*罗盘页展示*/"z3KowTesku/WpdUin8XtdQ==".dm_decrypt())
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        startUpdatingHeading()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopUpdatingHeading()
    }

    private func initUI() {
        view.backgroundColor = .white
        view.addSubview(mapView)
        view.addSubview(hRedLineView)
        view.addSubview(vRedLineView)
        view.addSubview(compassView)
        view.addSubview(functionBarView)
        view.addSubview(compassInfoView)
        view.addSubview(exitFullView)
        compassInfoView.addSubview(vipMaskView)
        
        mapView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        hRedLineView.snp.makeConstraints { make in
            make.centerY.equalTo(compassView)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(1)
        }
        
        vRedLineView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.centerX.equalToSuperview()
            make.width.equalTo(1)
        }
        
        functionBarView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(16)
            make.top.equalTo(self.view.safeAreaLayoutGuide.snp.top).offset(6)
        }
        
        compassInfoView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        vipMaskView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        compassView.snp.makeConstraints { make in
            make.centerY.equalToSuperview().offset(-10)
            make.leading.trailing.equalToSuperview().inset(28)
            make.height.equalTo(compassView.snp.width)
        }
        
        exitFullView.snp.makeConstraints { make in
            make.trailing.equalTo(functionBarView)
            make.top.equalTo(functionBarView)
            make.width.equalTo(68)
            make.height.equalTo(72)
        }
    }
    
    private func initData(){
        functionBarView.configure(items: [
            .init(type: .exit, title: "退出", icon: .compassExit),
            .init(type: .zoomOut, title: "放大", icon: .compassZoomout),
            .init(type: .zoomIn, title: "缩小", icon: .compassZoomin),
            .init(type: .alpha, title: "透明度", icon: .compassAlpaUnsel, selIcon: .compassAlphaSel),
            .init(type: .location, title: "定位", icon: .compassLocation),
            .init(type: .full, title: "全屏", icon: .compassToFull)
        ])
        
        exitFullView.configure(with: .init(type: .exitFull, title: "退出全屏", icon: .compassToExitfull))
        
        let infoModel = CompassInfoModel()
        compassInfoView.configure(with: infoModel)
        vipMaskView.configure(with: infoModel)
        vipMaskView.addVipMask()
        
        
        self.refreshSome()
        
        NotificationCenter.default.addObserver(forName: .memberStatusChange, object: nil, queue: .main) {[weak self] _ in
            self?.refreshSome()
            if MemberManager.shared.isMember{
                if !ComMapHelper.shared.isLocationAuth(){
                    self?.compassInfoView.addAuthoView()
                }
            }
        }
        
        NotificationCenter.default.addObserver(forName: .locationAuthorizationChanged, object: nil, queue: .main) { _ in
            if ComMapHelper.shared.isLocationAuth(){
                self.compassInfoView.hiddeAuthoView()
            }
        }
        
        if !ComMapHelper.shared.isLocationAuth() && MemberManager.shared.isMember {
            self.compassInfoView.addAuthoView()
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.lastCoordinate = ComMapHelper.shared.isLocationAuth() ? self.mapView.centerCoordinate : ComMapHelper.shared.userCoordinate
        }
    }
    
    private func refreshSome(){
        let isVip = MemberManager.shared.isMember
        compassInfoView.isVip = isVip
        vipMaskView.isVip = isVip
        vipMaskView.isHidden = isVip
        
        if !isVip {
            compassInfoView.hideSomeNoMenber()
        }
    }
    
    private func handleTabAction(isSel: Bool, item: CompassFunctionItem){
        if !MemberManager.shared.isMember && item.type != .exit{
            self.functionBarView.removeSlider()
            MemberManager.shared.internalPresentMemberPage(from: self, showFromType: .compass)
            return
        }
        
        if item.type == .exit{
            self.navigationController?.popViewController(animated: true)
        }else if item.type == .zoomOut {
            self.functionBarView.removeSlider()
            var scale = viewModel.compassScale + 0.05
            scale = min(scale, viewModel.compassMaxScale)
            viewModel.compassScale = scale
            UIView.animate(withDuration: 0.2, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0) {
                self.compassView.transform = CGAffineTransform(scaleX: scale, y: scale)
            }
            
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*罗盘*/"Sz+nsVcWqmUz6wS67KvOvA==".dm_decrypt())
                builder.withActivityStatus(/*点击放大*/"I/T2M75R7xpUNVEtEV4miw==".dm_decrypt())
            }
        }else if item.type == .zoomIn{
            self.functionBarView.removeSlider()
            var scale = viewModel.compassScale - 0.05
            scale = max(scale, viewModel.compassMinScale)
            viewModel.compassScale = scale
            UIView.animate(withDuration: 0.2, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0) {
                self.compassView.transform = CGAffineTransform(scaleX: scale, y: scale)
            }
            
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*罗盘*/"Sz+nsVcWqmUz6wS67KvOvA==".dm_decrypt())
                builder.withActivityStatus(/*点击缩小*/"lgCRcC42BYb+XRvdrgLc9Q==".dm_decrypt())
            }
        }else if item.type == .alpha{
            if isSel{
                self.functionBarView.addSlider()
            }else{
                self.functionBarView.removeSlider()
            }
            
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*罗盘*/"Sz+nsVcWqmUz6wS67KvOvA==".dm_decrypt())
                builder.withActivityStatus(/*点击透明度*/"s4nottKXJ8R+yFcp28Mpag==".dm_decrypt())
            }
        }else if item.type == .location{
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*罗盘*/"Sz+nsVcWqmUz6wS67KvOvA==".dm_decrypt())
                builder.withActivityStatus(/*点击定位*/"Ak7slVUeGH7yL3iMWoXyWA==".dm_decrypt())
            }
            
            if !ComMapHelper.shared.isLocationAuth(){
                ComMapHelper.shared.showAuthAlert(superView: self.view)
                return
            }
            
            let coordinate = self.mapView.centerCoordinate
            if let lastCoordinate = self.lastCoordinate, lastCoordinate.latitude == coordinate.latitude && lastCoordinate.longitude == coordinate.longitude{
                ToastView.show("已是当前定位")
                return
            }
            self.lastCoordinate = coordinate
            
            self.functionBarView.removeSlider()
            if let userlocation = self.mapView.userLocation{
                let userCoordinate = ComMapHelper.shared.isLocationAuth() ? userlocation.coordinate : ComMapHelper.shared.userCoordinate
                self.mapView.setCenter(userCoordinate, animated: true)
            }
            
            
        }else if item.type == .full{
            UIView.animate(withDuration: 0.2) {
                self.functionBarView.alpha = 0.0
                self.exitFullView.alpha = 1.0
            }
            
            UIView.animate(withDuration: 0.2, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0) {
                self.compassInfoView.transform = CGAffineTransform(translationX: 0, y: 500)
            }
            
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*罗盘*/"Sz+nsVcWqmUz6wS67KvOvA==".dm_decrypt())
                builder.withActivityStatus(/*点击全屏*/"D096lGwxrHbPCFq7hwidIQ==".dm_decrypt())
            }
        }
    }
    
    // MARK: - Compass Methods
    
    /// 设置指南针
    private func setupCompass() {
        // 检查设备是否支持朝向更新
        guard CLLocationManager.headingAvailable() else {
            print("⚠️ 设备不支持指南针功能")
            return
        }
    }
    
    /// 开始更新朝向
    private func startUpdatingHeading() {
        guard CLLocationManager.headingAvailable() else { return }
        
        // 设置朝向更新精度
        locationManager.headingFilter = 1.0 // 1度变化时更新
        
        // 开始更新朝向
        locationManager.startUpdatingHeading()
    }
    
    /// 停止更新朝向
    private func stopUpdatingHeading() {
        locationManager.stopUpdatingHeading()
    }
    
    /// 更新指南针显示
    /// - Parameter heading: 朝向角度（度，0-360）
    private func updateCompass(heading: Double) {
        // 更新指南针旋转
        compassView.setCompassRotation(angle: CGFloat(heading))
        
        // 更新信息视图
        let directionName = getDirectionName(from: heading)
        let angle = Int(heading.rounded())
        compassInfoView.updateDirection(name: directionName, angle: angle)
        
        // 更新当前位置的经纬度（如果可用）
        let userLocation = ComMapHelper.shared.isLocationAuth() ? mapView.userLocation.coordinate : ComMapHelper.shared.userCoordinate
        updateCoordinates(from: userLocation)
    }
    
    /// 根据角度获取方向名称
    /// - Parameter heading: 朝向角度（度，0-360）
    /// - Returns: 方向名称（如：北、东北、东等）
    private func getDirectionName(from heading: Double) -> String {
        // 规范化角度到 0-360 范围
        let normalizedHeading = heading.truncatingRemainder(dividingBy: 360.0)
        let positiveHeading = normalizedHeading < 0 ? normalizedHeading + 360.0 : normalizedHeading
        
        // 8个方向，每个方向占45度
        // 北：337.5° - 22.5° (即 337.5° - 360° 和 0° - 22.5°)
        // 东北：22.5° - 67.5°
        // 东：67.5° - 112.5°
        // 东南：112.5° - 157.5°
        // 南：157.5° - 202.5°
        // 西南：202.5° - 247.5°
        // 西：247.5° - 292.5°
        // 西北：292.5° - 337.5°
        let directions = ["北", "东北", "东", "东南",
                         "南", "西南", "西", "西北"]
        
        // 使用 (heading + 22.5) / 45 来计算索引
        // 这样每个方向的范围是 ±22.5度
        let index = Int((positiveHeading + 22.5) / 45.0) % 8
        return directions[index]
    }
    
    /// 更新经纬度信息
    /// - Parameter coordinate: 坐标
    private func updateCoordinates(from coordinate: CLLocationCoordinate2D) {
        let longitudeLabel = coordinate.longitude >= 0 ? "东经" : "西经"
        let latitudeLabel = coordinate.latitude >= 0 ? "北纬" : "南纬"
        
        let longitudeValue = formatCoordinate(coordinate.longitude, isLongitude: true)
        let latitudeValue = formatCoordinate(coordinate.latitude, isLongitude: false)
        
        compassInfoView.updateCoordinates(
            longitudeLabel: longitudeLabel,
            longitudeValue: longitudeValue,
            latitudeLabel: latitudeLabel,
            latitudeValue: latitudeValue
        )
    }
    
    /// 格式化坐标值
    /// - Parameters:
    ///   - value: 坐标值
    ///   - isLongitude: 是否为经度
    /// - Returns: 格式化后的字符串（如：116°24'55）
    private func formatCoordinate(_ value: Double, isLongitude: Bool) -> String {
        let absValue = abs(value)
        let degrees = Int(absValue)
        let minutes = Int((absValue - Double(degrees)) * 60)
        let seconds = Int(((absValue - Double(degrees)) * 60 - Double(minutes)) * 60)
        
        return String(format: "%d°%02d'%02d", degrees, minutes, seconds)
    }
    
    @objc private func showVipAction(){
        AnalyticsManager.track { builder in
            builder.withActivityTitle(/*罗盘*/"Sz+nsVcWqmUz6wS67KvOvA==".dm_decrypt())
            builder.withActivityStatus(/*非会员点击遮罩*/"/CDdSXRDAbHCPgWLMai1dIPCF4azLKo3mm6hnJ8Y8U4=".dm_decrypt())
        }
        MemberManager.shared.internalPresentMemberPage(from: self, showFromType: .compass)
    }
}

// MARK: - CLLocationManagerDelegate

extension CompassViewController: CLLocationManagerDelegate {
    
    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        // 获取磁力计朝向（相对于磁北）
        let magneticHeading = newHeading.magneticHeading
        
        // 更新当前朝向
        currentHeading = magneticHeading
        
        // 更新指南针显示
        updateCompass(heading: magneticHeading)
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        if let clError = error as? CLError {
            switch clError.code {
            case .denied:
                print("⚠️ 用户拒绝了定位权限")
            case .headingFailure:
                print("⚠️ 指南针更新失败")
            default:
                print("⚠️ 定位错误: \(clError.localizedDescription)")
            }
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            if CLLocationManager.headingAvailable() {
                startUpdatingHeading()
            }
        case .denied, .restricted:
            print("⚠️ 定位权限被拒绝或受限")
            stopUpdatingHeading()
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        @unknown default:
            break
        }
    }
}
