//
//  AltitudeViewController.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2025/12/31.
//


import UIKit
import SnapKit
import AMapNaviKit
import CoreLocation

class AltitudeViewController: UIViewController {
    
    private var isVip: Bool {
        return MemberManager.shared.isMember
    }
    
    private let viewModel: AltitudeViewModel
    
    private var hasFetchedWeather = false
    
    private let dataName = [/*温度*/"6g7DETJyrGw05kqXOB8Fbw==".dm_decrypt(), /*湿度*/"0CUOU59S8gxKfK65ZpjWcw==".dm_decrypt(), /*风向风力*/"xtyiPHfChBEaZJ4CVqb3dQ==".dm_decrypt(), /*大气压缩*/"W35tzBl8XPC883oL4rkiRQ==".dm_decrypt(), /*日出时间*/"Y3c9417AsEe4BRyJmcZmuw==".dm_decrypt(), /*日落时间*/"3bUtAsHrM3CnYIOFCs9bag==".dm_decrypt()]
    
    private var weatherData = WeatherModel.empty()
    
    private lazy var altitudeMapView = AltitudeMapView()
    private lazy var altitudeHeadView = AltitudeHeadView()
    
    private lazy var altitudeNoVIPDataView = AltitudeNoVIPDataView()
    
    private lazy var positionNotAuthorisedView = PositionNotAuthorisedView()
    
    private lazy var backButton: UIButton = {
        let bb = UIButton()
        bb.setImage(.altitudeBackBtn, for: .normal)
        bb.addTarget(self, action: #selector(headleOnTap), for: .touchUpInside)
        return bb
    }()
    
    private lazy var dataBG: UIView = {
        let v = UIView()
        v.backgroundColor = .white
        v.layer.cornerRadius = 25
        v.clipsToBounds = true
        v.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner] //仅仅顶部圆角
        return v
    }()
    
    private lazy var weatherVerticalStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.distribution = .fill
        stack.alignment = .fill
        stack.spacing = 24
        stack.layoutMargins = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        return stack
    }()
    
    private lazy var unlockButtonView: UIView = {
        let v = UIView()
        v.backgroundColor = .clear
        return v
    }()
    
    private lazy var locateButton: UIButton = {
        let lb = UIButton()
        lb.setImage(.altitudeLocate, for: .normal)
        lb.addTarget(self, action: #selector(locatteTap), for: .touchUpInside)
        return lb
    }()
    
    private var lastCoordinate: CLLocationCoordinate2D?
    
    init(latitude: Double, longitude: Double) {
        self.viewModel = AltitudeViewModel(latitude: latitude, longitude: longitude)
        self.lastCoordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
        TLLog("deinit: AltitudeViewController")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTap()
        bindViewModel()
        setupWeatherData()
        bindAltitudeTool()
        
        AnalyticsManager.track { builder in
            builder.withActivityTitle(/*海拔*/"pggpX+u6zvJAvVtBwafAwA==".dm_decrypt())
            builder.withActivityStatus(/*海拔页展示*/"+QK54BsIB0M5sjbxMPTHRw==".dm_decrypt())
        }
        
        self.altitudeMapView.mapView.setCenter(CLLocationCoordinate2D(latitude: self.viewModel.latitude, longitude: self.viewModel.longitude), animated: false)
        //页面出现，开始测海拔
        CityManager.shared.preloadData()
        if MemberManager.shared.isMember {
            AltitudeTool.shared.startUpdating(userServer: true, latitude: self.viewModel.latitude, longitude: self.viewModel.longitude)
        }
        
        NotificationCenter.default.addObserver(forName: .memberStatusChange, object: nil, queue: .main) { [weak self] _ in
            guard let self = self else { return }
            if MemberManager.shared.isMember {
                AltitudeTool.shared.startUpdating(userServer: true, latitude: self.viewModel.latitude, longitude: self.viewModel.longitude)
                
                ComMapHelper.shared.getLocationInformation(at: CLLocationCoordinate2D(latitude: self.viewModel.latitude, longitude: self.viewModel.longitude)) { [weak self] result in
                    if case .success(let model) = result{
                        if let cityName = model.cityName, let adCode = model.adCode {
                            self?.viewModel.handleUpdate(cityName: cityName, adCode: adCode)
                        }
                    }
                }
            }
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        //页面消失
        AltitudeTool.shared.stopUpdating()
    }
    
    func setupUI() {
        view.backgroundColor = .white
        view.addSubview(altitudeMapView)
        view.addSubview(backButton)
        view.addSubview(positionNotAuthorisedView)
        view.addSubview(dataBG)
        dataBG.addSubview(weatherVerticalStack)
        dataBG.addSubview(altitudeHeadView)
        view.addSubview(altitudeNoVIPDataView)
        view.addSubview(locateButton)
        
        altitudeMapView.snp.makeConstraints{ make in
            make.edges.equalToSuperview()
        }
        
        backButton.snp.makeConstraints{ make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(11)
            make.leading.equalToSuperview().offset(16)
            make.size.equalTo(24)
        }
        
        positionNotAuthorisedView.snp.makeConstraints{ make in
            make.top.equalTo(backButton.snp.bottom).offset(26)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(94)
        }
        
        dataBG.snp.makeConstraints{ make in
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        altitudeHeadView.snp.makeConstraints{ make in
            make.leading.trailing.equalToSuperview()
            make.top.equalToSuperview().offset(-5)
            //make.height.equalTo(100)
        }
        
        weatherVerticalStack.snp.makeConstraints{ make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(altitudeHeadView.snp.bottom).offset(3)
            make.bottom.equalToSuperview().offset(-46)
        }
        
        altitudeNoVIPDataView.snp.makeConstraints{ make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalTo(dataBG.snp.top)
        }
        
        locateButton.snp.makeConstraints{ make in
            make.bottom.equalTo(dataBG.snp.top).offset(-24)
            make.trailing.equalToSuperview().offset(-16)
        }
        
        // 初始化显示状态
        updateVipUI()
        
    }
    
    private func setupTap() {
        altitudeNoVIPDataView.didAltitudeSubTap = { [weak self] in
            guard let self = self else { return }
            print("海拔页面点击去订阅")
            MemberManager.shared.internalPresentMemberPage(from: self, showFromType: .altitude)
        }
        
        positionNotAuthorisedView.didTapSettingsHandle = { [weak self] in
            self?.jumpToAppSettings()
        }
    }
    
    private func bindViewModel() {
        viewModel.onWeatherUpdate = { [weak self] model in
            DispatchQueue.main.async {
                self?.weatherData = model
                self?.setupWeatherData() //渲染
            }
            
        }
        
        viewModel.onFinalAltitudUpdate = { [weak self] altidute in
            DispatchQueue.main.async {
                guard let self = self else { return }
                let currentAlt = altidute + "m"
                self.altitudeHeadView.configure(dataLabel: currentAlt, nameLabel: "海拔高度", isVip: self.isVip)
            }
        }
    }
    
    private func setupWeatherData() {
        
        weatherVerticalStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        //配置Head
        
        let currentAlt = viewModel.displayAltitude + "m"
        altitudeHeadView.configure(dataLabel: currentAlt, nameLabel: "海拔高度", isVip: isVip)
        
        for row in 0..<2 {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.distribution = .fill
            rowStack.alignment = .center
            
            var firstItem: WeatherItemView?
            
            for col in 0..<3 {
                let index = row * 3 + col
                let item = WeatherItemView()
                
                let name = dataName[index]
                let value = getValByIndex(index)
                item.configure(dataLabel: value, nameLabel: name, isVip: isVip)
                rowStack.addArrangedSubview(item)
                
                if let first = firstItem {
                    item.snp.makeConstraints{ make in
                        make.width.equalTo(first)
                    }
                }else {
                    firstItem = item
                }
                
                if col < 2 {
                    let vLine = UIView()
                    vLine.backgroundColor = UIColor(red: 0.035, green: 0.051, blue: 0.09, alpha: 0.1)
                    rowStack.addArrangedSubview(vLine)
                    vLine.snp.makeConstraints{ make in
                        make.width.equalTo(1.0 / UIScreen.main.scale)
                        make.height.equalTo(40)
                    }
                }
            }
            
            weatherVerticalStack.addArrangedSubview(rowStack)
        }
        
        weatherVerticalStack.addArrangedSubview(unlockButtonView)
        
        unlockButtonView.snp.makeConstraints{ make in
            make.height.equalTo(56)
        }
        
        
        updateVipUI()
    }
    
    func getValByIndex(_ index: Int) -> String {
        // 辅助闭包：只有在有值时才加单位
        func format(_ value: String?, unit: String = "") -> String {
            guard let val = value, !val.isEmpty else { return "--" }
            return val + unit
        }
        
        switch index {
        case 0: return format(weatherData.landscapeTemperature, unit: "℃")
        case 1: return format(weatherData.landscapeHumidit)
        case 2:
            let dir = weatherData.landscapeWindDirection ?? ""
            let level = weatherData.landscapeWindLevel ?? ""
            return (dir.isEmpty && level.isEmpty) ? "--" : dir + level
        case 3: return format(weatherData.landscapePressure)
        case 4: return format(weatherData.landscapeSunriseTime)
        case 5: return format(weatherData.landscapeSunsettime)
        default: return "--"
        }
    }
    
    private func updateVipUI() {
        // ✅ 根据 isVip 控制显示隐藏
        unlockButtonView.isHidden = isVip
        
        altitudeNoVIPDataView.isHidden = isVip
        
        // 如果是非会员，建议禁止列表交互，强迫用户点击“解锁”
        weatherVerticalStack.isUserInteractionEnabled = isVip
        
        //有授权位置就隐藏
        
        let isLocationAuthorized = ComMapHelper.shared.isLocationAuth()
        positionNotAuthorisedView.isHidden = isLocationAuthorized
    }
    
    private func bindAltitudeTool() {
        // 监听海拔变化的回调
        AltitudeTool.shared.onAltitudeUpdate = { [weak self] altStr, _ in
            let gpsAlt = Double(altStr) ?? 0.0
            self?.viewModel.refreshFinalValue(gpsAlt: gpsAlt)
        }
        
        ComMapHelper.shared.getLocationInformation(at: CLLocationCoordinate2D(latitude: self.viewModel.latitude, longitude: self.viewModel.longitude)) { [weak self] result in
            if case .success(let model) = result{
                if let cityName = model.cityName, let adCode = model.adCode {
                    self?.viewModel.handleUpdate(cityName: cityName, adCode: adCode)
                }
            }
        }
    }
    
    private func jumpToAppSettings() {
        guard let settingUrl = URL(string: UIApplication.openSettingsURLString) else { return}
        
        if UIApplication.shared.canOpenURL(settingUrl) {
            UIApplication.shared.open(settingUrl, options: [:], completionHandler: { success in
                print("跳转到系统设置")
            })
        }
    }
    
    @objc func headleOnTap() {
        self.navigationController?.popViewController(animated: true)
    }
    
    @objc private func unlockAction() {
        print("跳转到订阅/支付页面")
        // 支付成功后设置 isVip = true, 并调用 updateVipUI()
    }
    
    @objc private func locatteTap() {
        AnalyticsManager.track { builder in
            builder.withActivityTitle("海拔")
            builder.withActivityStatus("点击定位")
        }
        
        guard let userLocation = altitudeMapView.mapView.userLocation else { return }
        if userLocation.location != nil {
            if self.lastCoordinate?.latitude == userLocation.location.coordinate.latitude && self.lastCoordinate?.longitude == userLocation.location.coordinate.longitude {
                return
            }
            
            altitudeMapView.mapView.setCenter(userLocation.coordinate, animated: true)
            self.viewModel.latitude = userLocation.location.coordinate.latitude
            self.viewModel.longitude = userLocation.location.coordinate.longitude
            
            if MemberManager.shared.isMember{
                self.lastCoordinate = userLocation.location.coordinate
                AltitudeTool.shared.startUpdating(userServer: true, latitude: userLocation.location.coordinate.latitude, longitude: userLocation.location.coordinate.longitude)
                if let cityName = ComMapHelper.shared.userLocation.cityName, let adCode = ComMapHelper.shared.userLocation.adCode {
                    self.viewModel.handleUpdate(cityName: cityName, adCode: adCode)
                }
            }
        }else {
            print("未获取到定位")
            ComMapHelper.shared.showAuthAlert(superView: self.view)
            return
        }
    }
}
