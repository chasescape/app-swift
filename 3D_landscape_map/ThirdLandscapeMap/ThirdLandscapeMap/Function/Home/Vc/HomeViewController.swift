//
//  HomeViewController.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/29/25.
//

import UIKit
import SnapKit
import AMapNaviKit
import StoreKit

private struct HomePromoBannerConfig {
    let startConfig: PageConfigModel?
    let stayConfig: PageConfigModel?
}

class HomeViewController: UIViewController {
    
    private enum HomeLayout {
        static let bottomHorizontalInset: CGFloat = 16
    }
    
    private var aMapView: MAMapView?
    private var gdMemberPaywallWorkItem: DispatchWorkItem?
    private var promoBannerHeightConstraint: Constraint?
    private var lookCardTrailingConstraint: Constraint?
    private var hasTrackedPromoBannerShow = false
    /// 用户点击关闭后，仅当前进程隐藏；冷启动后重置
    private var promoBannerDismissedForSession = false
    private lazy var promoBannerConfig: HomePromoBannerConfig = makePromoBannerConfig()
    
    private lazy var mapSourceView: MapSourceView = {
        let view = MapSourceView()
        
        view.mapLoadComplete = { [weak self] isSuccess in
            guard let self = self else {return}
            self.viewModel.zkLoadSuccess = self.mapSourceView.getZkLoadStatus()
            self.viewModel.gdLoadSuccess = self.mapSourceView.getGdLoadStatus()
            self.viewModel.mapLoadComplete = true
            self.initLocation(forceLocation: true)
            self.handleRefreshShowOrHidden()
        }
        
        view.mapHaveChangeCallback = { [weak self] type in
            guard let self = self else {return}
            if type == .zhongke{
                if !MemberManager.shared.isMember {
                    ComMapHelper.shared.nonMenberZkCount += 1
                    _ = self.presentZkInteractionPaywallIfNeeded()
                    return
                }
                AnalyticsManager.shared.track { builder in
                    builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
                    builder.withActivityStatus("星图地图变化")
                }
            } else if type.isGd {
                self.scheduleGdMemberPaywallIfNeeded()
            }
        }
        
        return view
    }()
    
    private lazy var lookCard: FunctionHCardView = {
        let card = FunctionHCardView()
        card.configure(
            title: "看高清3D地形图",
            icon: .homeSearch,
            badgeImage: nil
        )
        card.onTapped = { [weak self] in
            self?.toSearchTourist()
            
            AnalyticsManager.shared.track { builder in
                builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
                builder.withActivityStatus(/*点击看地图*/"G5cPP1yeOOc+QEDL9kIEow==".dm_decrypt())
            }
            
            AnalyticsManager.shared.trackBehavior { builder in
                builder.withContent(/*点击看地图*/"G5cPP1yeOOc+QEDL9kIEow==".dm_decrypt())
            }
        }
        return card
    }()
    
   /*private lazy var promoBannerView: HomePromoBannerView = {
       let view = HomePromoBannerView()
        view.clipsToBounds = false
        if let content = bannerContent() {
            view.configure(content: content)
        }
        view.onClaimTapped = { [weak self] in
            self?.startHomeBannerPurchase()
        }
        view.onCloseTapped = { [weak self] in
            MemberAnalytics.trackHomeBannerClose()
            self?.closePromoBannerForCurrentSession()
        }
        return view
    }()*/
    
    private lazy var vipCard: UIButton = {
        let card = UIButton()
        card.setImage(.homeVip, for: .normal)
        
        card.addTarget(self, action: #selector(vipAction), for: .touchUpInside)
        
        return card
    }()
    
    private lazy var settingCard: FunctionImageCardView = {
        let card = FunctionImageCardView()
        card.configure(icon: .homeSetting)
        card.onTapped = { [weak self] in
            guard let self = self else { return }
            let vc = SettingViewController()
            self.navigationController?.pushViewController(vc, animated: true)
            
            AnalyticsManager.shared.track { builder in
                builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
                builder.withActivityStatus(/*点击设置*/"jcCocsvChPhj0tjUe7J/MA==".dm_decrypt())
            }
            
            AnalyticsManager.shared.trackBehavior { builder in
                builder.withContent(/*点击设置*/"jcCocsvChPhj0tjUe7J/MA==".dm_decrypt())
            }
        }
        
        return card
    }()
    
    private lazy var diemCard: FunctionTitleCardView = {
        let card = FunctionTitleCardView()
        card.configure(title: "3D", is3D: true)
        
        card.onTapped = { [weak self] in
            self?.dimensionlatyChange()
        }
        
        return card
    }()
    
    private lazy var locationCard: FunctionImageCardView = {
        let card = FunctionImageCardView()
        card.configure(icon: .homeDingwei)
        
        card.onTapped = { [weak self] in
            
            AnalyticsManager.shared.track { builder in
                builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
                builder.withActivityStatus("点击当前定位")
            }
            
            guard let self = self else { return }
            if !ComMapHelper.shared.isLocationAuth(){
                ComMapHelper.shared.showAuthAlert(superView: self.view)
                return
            }
            
            if self.presentZkInteractionPaywallIfNeeded() {
                return
            }
            
            ComMapHelper.shared.toUserLocation()
            self.locationToCurrent()
        }
        
        return card
    }()
    
    private lazy var roadCard: FunctionVCardView = {
        let card = FunctionVCardView()
        card.configure(title: "路网", icon: .homeLuwang)
        
        card.onTapped = { [weak self] itemView in
            AnalyticsManager.shared.track { builder in
                builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
                builder.withActivityStatus(itemView.isSelected ? /*点击开启路网*/"FlQFwBeKNOExRoAQBF16NdWHXP/6ylhLCuHXELFVQ38=".dm_decrypt() : /*点击关闭路网*/"UcemlkY5Ew/TV6YkN14+VYcbwI2/9Y/e3Vri68wyXBs=".dm_decrypt())
            }
            
            AnalyticsManager.shared.trackBehavior { builder in
                builder.withContent("点击路网")
            }
            
            guard let self = self else { return }
            if self.presentZkInteractionPaywallIfNeeded() {
                return
            }
            
            itemView.isSelected = !itemView.isSelected
            itemView.updateIcon(image: itemView.isSelected ? .homeLuwangSel : .homeLuwang)
            itemView.updateTitleColor(UIColor(hexString: itemView.isSelected ? "#00D0FF" : "#090D17"))
            self.viewModel.isOpenRoadingNet = itemView.isSelected
            self.roadNet(isOpen: itemView.isSelected)
            if self.viewModel.currSource.isGd {
                self.scheduleGdMemberPaywallIfNeeded()
            }
        }
        
        return card
    }()
    
    private lazy var layerCard: FunctionVCardView = {
        let card = FunctionVCardView()
        card.configure(title: "图层", icon: .homeLayer)
        card.onTapped = { [weak self] _ in
            self?.showLayer()
            AnalyticsManager.shared.trackBehavior { builder in
                builder.withContent("图层")
            }
        }
        
        return card
    }()
    
    private lazy var scaleCard: FunctionVTwoImageCardView = {
        let card = FunctionVTwoImageCardView()
        card.configure(firIcon: .homeAdd, secIcon: .homeSub)
        
        card.onFirstTapped = { [weak self] in
            AnalyticsManager.shared.track { builder in
                builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
                builder.withActivityStatus("地图点击放大缩小")
            }
            
            guard let self = self else { return }
            if self.presentZkInteractionPaywallIfNeeded() {
                return
            }
            
            self.zoomIn()
        }
        
        card.onSecondTapped = { [weak self] in
            AnalyticsManager.shared.track { builder in
                builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
                builder.withActivityStatus("地图点击放大缩小")
            }
            guard let self = self else { return }
            
            if self.presentZkInteractionPaywallIfNeeded() {
                return
            }
            
            self.zoomOut()
        }
        
        return card
    }()
    
    private lazy var tabView: FunctionTabView = {
        let view = FunctionTabView()
        return view
    }()
    
    private lazy var diemsionView: DirectionIndicatorView = {
        let view = DirectionIndicatorView()
        view.onUpAction = { [weak self] in
            self?.orientationChange(direction: .up)
            
            AnalyticsManager.shared.track { builder in
                builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
                builder.withActivityStatus("3D地图点击角度")
            }
        }
        view.onDownAction = { [weak self] in
            self?.orientationChange(direction: .down)
            
            AnalyticsManager.shared.track { builder in
                builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
                builder.withActivityStatus("3D地图点击角度")
            }
        }
        view.onLeftAction = { [weak self] in
            self?.orientationChange(direction: .left)
            
            AnalyticsManager.shared.track { builder in
                builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
                builder.withActivityStatus("3D地图点击角度")
            }
        }
        view.onRightAction = { [weak self] in
            self?.orientationChange(direction: .right)
            
            AnalyticsManager.shared.track { builder in
                builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
                builder.withActivityStatus("3D地图点击角度")
            }
        }
        return view
    }()
    
    private lazy var numberLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white.withAlphaComponent(0.5)
        label.font = .systemFont(ofSize: 8, weight: .regular)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.text = /*数据来自中科星图：GS(2025)3131号-甲测资字34100640*/"cVC3NpGH7jglRzbIFVPXO4Jow9ST5gMDfBc7J50rxaEn3aCDTOji35dAnivvJaVQHxC/f/3J2+OWYOnoNp0Gcw==".dm_decrypt()
        return label
    }()
    
    private lazy var refreshButton: UIButton = {
        var configuration = UIButton.Configuration.plain()
        configuration.titlePadding = 10
        let button = UIButton(configuration: configuration)
        button.setTitle("重新加载", for: .normal)
        button.setTitleColor(UIColor.black, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .regular)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.6)
        button.layer.cornerRadius = 5
        button.isHidden = true
        button.addTarget(self, action: #selector(refreshMapAction), for: .touchUpInside)
        return button
    }()
    
    private let viewModel = HomeViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addBaseMapView()
        initUI()
        initData()
        handleRateShow()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
       // applyPromoBannerVisibility()
        
        AnalyticsManager.shared.track { builder in
            builder.withActivityTitle(/*启动流程*/"hAI7UpMnqRP9dPiOmizoZw==".dm_decrypt())
            builder.withActivityStatus("首页展示")
        }
    }
    
    private func initUI(){
        view.backgroundColor = .white
        view.addSubview(lookCard)
        view.addSubview(vipCard)
        view.addSubview(settingCard)
        view.addSubview(diemCard)
        view.addSubview(locationCard)
        view.addSubview(roadCard)
        view.addSubview(layerCard)
        view.addSubview(scaleCard)
        //view.addSubview(promoBannerView)
        view.addSubview(tabView)
        view.addSubview(diemsionView)
        view.addSubview(numberLabel)
        view.addSubview(refreshButton)
        
        lookCard.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(6)
            make.height.equalTo(44)
            lookCardTrailingConstraint = make.trailing.equalTo(vipCard.snp.leading).offset(-12).constraint
        }
        
        settingCard.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(16)
            make.centerY.equalTo(lookCard)
        }
        
        vipCard.snp.makeConstraints { make in
            make.trailing.equalTo(settingCard.snp.leading).offset(-12)
            make.centerY.equalTo(lookCard)
            make.size.equalTo(44)
        }
        
        diemCard.snp.makeConstraints { make in
            make.centerX.equalTo(scaleCard)
            make.bottom.equalTo(locationCard.snp.top).offset(-10)
        }
        
        locationCard.snp.makeConstraints { make in
            make.centerX.equalTo(scaleCard)
            make.bottom.equalTo(roadCard.snp.top).offset(-10)
        }
        
        roadCard.snp.makeConstraints { make in
            make.centerX.equalTo(scaleCard)
            make.bottom.equalTo(layerCard.snp.top).offset(-10)
        }
        
        layerCard.snp.makeConstraints { make in
            make.centerX.equalTo(scaleCard)
            make.bottom.equalTo(scaleCard.snp.top).offset(-10)
        }
        
        scaleCard.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(16)
            make.bottom.equalTo(tabView.snp.top).offset(-80)
        }
        
        //promoBannerView.snp.makeConstraints { make in
        //    make.leading.trailing.equalToSuperview().inset(HomeLayout.bottomHorizontalInset)
        //    make.bottom.equalTo(tabView.snp.top).offset(-11)
        //    promoBannerHeightConstraint = make.height.equalTo(0).constraint
       // }
        
        tabView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(HomeLayout.bottomHorizontalInset)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
            make.height.equalTo(FunctionTabView.itemHeight)
        }
        
        diemsionView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        numberLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(60)
            make.bottom.equalTo(tabView.snp.top).offset(-10)
        }
        
        refreshButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(lookCard.snp.bottom).offset(10)
        }

        refreshMemberRelatedUI()
    }
    
    private func handleRefreshShowOrHidden(){
        TLLog("显示重载：\(self.viewModel.currSource) - \(viewModel.zkLoadSuccess) - \(viewModel.gdLoadSuccess)")
        if viewModel.currSource == .zhongke && viewModel.zkLoadSuccess == false{
            self.refreshButton.isHidden = false
        }else if (viewModel.currSource == .gaode_normal || viewModel.currSource == .gaode_satellite) && viewModel.gdLoadSuccess == false{
            self.refreshButton.isHidden = false
        }else{
            self.refreshButton.isHidden = true
        }
    }
    
    /// 星图日调用次数达上限（服务端配置）
    private func checkZkDailyLimit() -> Bool {
        if self.viewModel.currSource == .zhongke {
            if !MemberManager.shared.isMember {
                if ComMapHelper.shared.zkHasLimit {
                    MemberManager.shared.internalPresentMemberPage(from: self, showFromType: .zkLimit)
                    return true
                }
            }
        }
        return false
    }
    
    /// 非会员在中科星图图层操作时立刻弹付费页
    @discardableResult
    private func presentZkInteractionPaywallIfNeeded() -> Bool {
        guard self.viewModel.currSource == .zhongke, !MemberManager.shared.isMember else {
            return false
        }
        self.mapSourceView.zkAddMaskView { [weak self] in
            guard let self = self else { return }
            MemberManager.shared.internalPresentMemberPage(from: self, showFromType: .zkLimit)
        }
        MemberManager.shared.internalPresentMemberPage(from: self, showFromType: .zkLimit)
        return true
    }
    
    /// 非会员在高德图层操作后延迟 1 秒弹付费页
    private func scheduleGdMemberPaywallIfNeeded() {
        guard !MemberManager.shared.isMember else { return }
        guard self.viewModel.currSource.isGd else { return }
        
        gdMemberPaywallWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            guard !MemberManager.shared.isMember else { return }
            guard self.viewModel.currSource.isGd else { return }
            MemberManager.shared.internalPresentMemberPage(from: self, showFromType: .zkLimit)
        }
        gdMemberPaywallWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: workItem)
    }
    
    /// 关闭付费页后将地图居中到搜索地址
    private func centerMapOnPendingSearchLocationIfNeeded() {
        if self.viewModel.currSource == .zhongke,
           let jsonStr = self.viewModel.tempJsonStr,
           !jsonStr.isEmpty {
            self.initMapSource(jsonStr: jsonStr, skipDailyLimitCheck: true)
            return
        }
        
        if let longitude = self.viewModel.tempLongitude,
           let latitude = self.viewModel.tempLatitude,
           let height = self.viewModel.tempHeight {
            self.locationTo(longitude: longitude, latitude: latitude, height: height)
        }
    }
    
    private func initData(){
        Task {
            await ComMapHelper.shared.initLocation()
            await MainActor.run {
                guard ComMapHelper.shared.isLocationAuth() else { return }
                self.initLocation(forceLocation: true)
            }
        }
        
        tabView.configure(items: [
            .init(type: .compass, title: /*罗盘*/"Sz+nsVcWqmUz6wS67KvOvA==".dm_decrypt(), icon: .homeLuopan),
            .init(type: .area, title: "测距", icon: .homeCeju),
            .init(type: .altitude, title: /*海拔*/"pggpX+u6zvJAvVtBwafAwA==".dm_decrypt(), icon: .homeHaiba),
            .init(type: .navigation, title: "去导航", icon: .homeDaohang)
        ])
        
        tabView.onSelectionChanged = { [weak self] item in
            guard let self = self else { return }
            if item.type == .area {
                AnalyticsManager.shared.track { builder in
                    builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
                    builder.withActivityStatus(/*点击测亩*/"Ow92vaV5rVZ7tACvttAIUg==".dm_decrypt())
                }
                
                AnalyticsManager.shared.trackBehavior { builder in
                    builder.withContent(/*点击测亩*/"Ow92vaV5rVZ7tACvttAIUg==".dm_decrypt())
                }
                
                guard MemberManager.shared.isMember else {
                    MemberManager.shared.internalPresentMemberPage(from: self, showFromType: .area)
                    return
                }
                let measureVC = MeasureViewController()
                self.navigationController?.pushViewController(measureVC, animated: true)
            }else if item.type == .altitude {
                
                
                self.mapSourceView.getCenterLocation { latitude, longitude in
                    let rla = latitude ?? ComMapHelper.shared.userCoordinate.latitude
                    let rlo = longitude ?? ComMapHelper.shared.userCoordinate.longitude
                    
                    let altitudeVC = AltitudeViewController(latitude: rla, longitude: rlo)
                    self.navigationController?.pushViewController(altitudeVC, animated: true)
                }
                
                AnalyticsManager.shared.track { builder in
                    builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
                    builder.withActivityStatus(/*点击海拔*/"rQz/zbFXUAB7qJHwEM8Exg==".dm_decrypt())
                }
                
                AnalyticsManager.shared.trackBehavior { builder in
                    builder.withContent(/*点击海拔*/"rQz/zbFXUAB7qJHwEM8Exg==".dm_decrypt())
                }
            }else if item.type == .compass{
                let compassVc = CompassViewController()
                self.navigationController?.pushViewController(compassVc, animated: true)
                
                AnalyticsManager.shared.track { builder in
                    builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
                    builder.withActivityStatus(/*点击罗盘*/"eQNdL8smwYkmYIw4qe/0TQ==".dm_decrypt())
                }
                
                AnalyticsManager.shared.trackBehavior { builder in
                    builder.withContent(/*点击罗盘*/"eQNdL8smwYkmYIw4qe/0TQ==".dm_decrypt())
                }
            } else if item.type == .navigation {
                let vc = NavSearchViewController(location: ComMapHelper.shared.userLocation)
                self.navigationController?.pushViewController(vc, animated: true)
                
                AnalyticsManager.shared.track { builder in
                    builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
                    builder.withActivityStatus(/*点击去导航*/"W/m+pZ81z9JKNJ+hLXfoYw==".dm_decrypt())
                }
                
                AnalyticsManager.shared.trackBehavior { builder in
                    builder.withContent(/*点击去导航*/"W/m+pZ81z9JKNJ+hLXfoYw==".dm_decrypt())
                }
            }
        }
        
        NotificationCenter.default.addObserver(forName: .locationAuthorizationChanged, object: nil, queue: .main) {[weak self] _ in
            if ComMapHelper.shared.isLocationAuth(){
                Task{
                    await ComMapHelper.shared.initLocation()
                    await self?.initLocation(forceLocation: true)
                }
            }
        }
        
        NotificationCenter.default.addObserver(forName: .memberStatusChange, object: nil, queue: .main) { [weak self] _ in
            self?.refreshMemberRelatedUI()
        }
        
        NotificationCenter.default.addObserver(forName: .memberClose, object: nil, queue: .main) { [weak self] _ in
            guard let self = self else { return }
            guard !MemberManager.shared.isMember else { return }
            self.centerMapOnPendingSearchLocationIfNeeded()
        }
        
        self.updateSourceTip(layerType: self.viewModel.currSource)
    }
    
    private func addBaseMapView(){
        DispatchQueue.main.async {
            let mapView = MAMapView()
            mapView.frame = self.view.bounds
            mapView.autoresizingMask = [.flexibleHeight, .flexibleWidth]
            mapView.mapType = .satellite
            mapView.userTrackingMode = .follow
            mapView.zoomLevel = 16
            self.view.insertSubview(mapView, at: 0)
            self.aMapView = mapView
            
            // 2秒后移除
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                self.removeBaseMapView()
            }
        }
        
        view.addSubview(mapSourceView)
        mapSourceView.frame = view.bounds
        mapSourceView.showMapView()
    }
    
    private func removeBaseMapView(){
        self.aMapView?.removeFromSuperview()
        self.aMapView = nil
    }
    
    private func showLayer(){
        AnalyticsManager.shared.track { builder in
            builder.withActivityTitle(/*切换地图类型*/"sJNn2p9FTr2hIlrpJAPklQmw30G+JWg9CXbTjymsuEM=".dm_decrypt())
            builder.withActivityStatus(/*切换弹窗展示*/"3JdBXsOv+vqOZlbejninY2fnKv28VKtRZvDtemu2GBs=".dm_decrypt())
        }
        
        let sheetView = LayerSheetView()
        // 配置选项
        sheetView.options = [
            LayerOption(type: .zhongke,
                        name: "高清卫星",
                        iconName: "home_zk_satitle",
                        isSelected: true),
            LayerOption(type: .gaode_satellite,
                        name: "高德卫星",
                        iconName: "home_gd_satitle",
                        isSelected: false),
            LayerOption(type: .gaode_normal,
                        name: "高德常规",
                        iconName: "home_gd_default",
                        isSelected: false)
        ]
        
        sheetView.selectedOptionType = self.viewModel.currSource
        
        // 设置回调
        sheetView.onOptionSelected = { [weak self] tView, option in
            TLLog("选中了: \(option.name)")
            guard let self = self else { return }
            
            if option.type == .zhongke {
                if !MemberManager.shared.isMember {
                    if ComMapHelper.shared.zkHasLimit {
                        
                        let type: LayerOption.LayerType = self.viewModel.lastMapType == .zhongke ? .gaode_satellite : self.viewModel.lastMapType
                        tView.selectedOptionType = type
                        
                        MemberManager.shared.internalPresentMemberPage(from: self, showFromType: .zkLimit)
                        return
                    }
                }
            }
            
            if option.type == .zhongke && !ComMapHelper.shared.zkCanRequest {
                ToastView.shared.show(message: "今日服务已满，已为您切换图层")
                
                AnalyticsManager.track { builder in
                    builder.withActivityTitle("首页点击")
                    builder.withActivityStatus("星图总调用达限提醒")
                }
                
                let type: LayerOption.LayerType = self.viewModel.lastMapType == .zhongke ? .gaode_satellite : self.viewModel.lastMapType
                tView.selectedOptionType = type
                tView.dismiss()
                self.changeLayerSource(layerType: type)
                return
            }
            self.viewModel.lastMapType = option.type
        }
        
        sheetView.onClose = { [weak self] type in
            print("弹窗已关闭")
            if let type = type{
                self?.changeLayerSource(layerType: type)
                
                var typeStr = /*设置为中科星图*/"76H4u/xh8PkUfaHZITxIJTb9qPX+D8uEoQG+bImRnw4=".dm_decrypt()
                if type == .gaode_satellite{
                    typeStr = /*设置为高德卫星*/"PxG5O1Mm7i8ymEqDpqqMP3v3XrRKhfrPToaXi68snSQ=".dm_decrypt()
                }else if type == .gaode_normal{
                    typeStr = /*设置为高德标准*/"M9s1m68K22qec0aTNdpFW60Ac51ap/NvKeGvO+As0Ic=".dm_decrypt()
                }
                
                AnalyticsManager.shared.track { builder in
                    builder.withActivityTitle(/*切换地图类型*/"sJNn2p9FTr2hIlrpJAPklQmw30G+JWg9CXbTjymsuEM=".dm_decrypt())
                    builder.withActivityStatus(typeStr)
                }
                
                self?.handleRefreshShowOrHidden()
            }
        }
        
        // 显示弹窗
        sheetView.show(in: self.view, animated: true)
    }
    
    private func handleRateShow(){
        if RateHelper.shared.config?.isShouldShow == false {
            TLLog("不显示评价，配置不显示")
            return
        }
        if SDKCore.shared.reviewStatus() {
            TLLog("不显示评价，reviewing")
            return
        }
        if BaseConfig.getRateGoodHaveShow(){
            TLLog("不显示评价，已显示过")
            return
        }
        BaseConfig.cacheRateGoodHaveShow()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            let alert = AlertView.show(in: self.view,
                                       title: "您的鼓励，我的动力",
                                       message: "花30秒鼓励我做得更好～",
                                       cancelTitle: "不好用",
                                       confirmTitle: "五星好评",
                                       topImageName: "com_good",
                                       closeImageName: "com_white_close")
            
            alert.setTitleFont(.systemFont(ofSize: 18, weight: .semibold))
            alert.setTitleColor(UIColor(hexString: "#090D17"))
            
            alert.setMessageFont(.systemFont(ofSize: 16, weight: .regular))
            alert.setMessageColor(UIColor(hexString: "#090D17", alpha: 0.6))
            
            alert.setCancelButtonTitleFont(.systemFont(ofSize: 18, weight: .medium))
            alert.setCancelButtonTitleColor(UIColor(hexString: "#090D17"))
            
            alert.setConfirmButtonTitleFont(.systemFont(ofSize: 18, weight: .medium))
            alert.setConfirmButtonTitleColor(UIColor(hexString: "#090D17"))
            
            alert.onCancelTapped = { [weak self] in
                guard let self = self else { return }
                let vc = BaseWebViewController()
                vc.urlString = BaseConfig.serverURLString
                self.navigationController?.pushViewController(vc, animated: true)
            }
            
            alert.onConfirmTapped = {
                //显示系统评分弹窗
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                    // 请求显示评分弹窗
                    SKStoreReviewController.requestReview(in: windowScene)
                }
            }
        }
    }
    
    private func initLocation(forceLocation: Bool = false){
        if !viewModel.mapLoadComplete { return }
        if viewModel.hasLocationToCurr && !forceLocation { return }
        viewModel.hasLocationToCurr = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.locationToCurrent()
        }
    }
    
    private func toSearchTourist(){
        let vc = LookViewController()
        vc.headerItemSelectedCallback = { [weak self] item in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                self?.handleToMapLocation(jsonStr: item.jsonStr, longitude: item.longitude, latitude: item.latitude, height: item.height)
            }
        }
        
        vc.listItemSelectedCallback = { [weak self] item in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                self?.handleToMapLocation(jsonStr: item.locationInitModel?.toDictionaryString() ?? "", longitude: item.longitude, latitude: item.latitude, height:item.locationInitModel?.height ?? 5000)
            }
        }
        
        vc.searchItemSelectedCallback = { [weak self] item in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                let fallback = CLLocationCoordinate2D.initCoordinate
                let ori = CLLocationCoordinate2D(
                    latitude: (item.coordinate ?? fallback).latitude,
                    longitude: (item.coordinate ?? fallback).longitude
                )
                let convertLocation = AMapCoordinateConvert(ori, .GPS)
                self?.handleToMapLocation(
                    jsonStr: "",
                    longitude: convertLocation.longitude,
                    latitude: convertLocation.latitude,
                    height: 10000
                )
            }
        }
        
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    private func dimensionlatyChange(){
        if self.presentZkInteractionPaywallIfNeeded() {
            return
        }
        if self.viewModel.currSource.isGd {
            self.scheduleGdMemberPaywallIfNeeded()
        }
        
        var is2D = viewModel.dimesionlaty == .d_2d
        is2D = !is2D
        viewModel.dimesionlaty = is2D ? .d_2d : .d_3d
        TLLog("切换维度：\(viewModel.dimesionlaty.rawValue)")
        self.diemCard.configure(title: is2D ? "2D" : "3D", is3D: !is2D)
        self.diemsionView.isHidden = is2D
        self.mapSourceView.dimensionlaty(d: viewModel.dimesionlaty)
        self.viewModel.viewMode = viewModel.dimesionlaty
        
        AnalyticsManager.shared.track { builder in
            builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
            builder.withActivityStatus(is2D ? /*点击切换2D*/"KT1qhG2RkOXAdIUWGWKh6A==".dm_decrypt() : /*点击切换3D*/"fq9XTnwGxiCrTvLTtfYCIg==".dm_decrypt())
        }
    }
    
    private func locationToCurrent(isSwitchDem: Bool = false){
        var location = AMapCoordinateConvert(ComMapHelper.shared.currentCoordinate, .GPS)
        var height: CGFloat = ComMapHelper.shared.currentLocation.initHeight ?? 10000
        
        if isSwitchDem {
            if self.viewModel.currSource == .zhongke{
                if let jsonStr = self.viewModel.tempJsonStr {
                    TLLog("点击定位缓存 init：")
                    self.initMapSource(jsonStr: jsonStr)
                    return
                }else if let longitude = self.viewModel.tempLocationLongitude,
                         let latitude = self.viewModel.tempLocationLatitude,
                         let theight = self.viewModel.tempLocationHeight{
                    TLLog("点击定位缓存：")
                    location = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
                    height = theight
                }
            }
        }
        
        TLLog("点击定位： \(location)  - \(isSwitchDem) - \(height)")
        self.viewModel.tempLocationLongitude = location.longitude
        self.viewModel.tempLocationLatitude = location.latitude
        self.viewModel.tempLocationHeight = height
        self.locationTo(longitude: location.longitude, latitude: location.latitude, height: height)
    }
    
    private func locationTo(longitude: Double, latitude: Double, height: Double){
        TLLog("定位到： \(longitude),\(latitude)")
        if self.viewModel.currSource == .zhongke{
            var reLocation = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
            reLocation = CoordinateConverter.gcj02ToWgs84(reLocation)
            self.mapSourceView.zkLocatePosition(longitude: reLocation.longitude, latitude: reLocation.latitude, height: height)
        }else{
            self.mapSourceView.gdLocatePosition(longitude: longitude, latitude: latitude, height: height)
        }
    }
    
    private func zoomOut(){
        TLLog(/*点击缩小*/"lgCRcC42BYb+XRvdrgLc9Q==".dm_decrypt())
        if self.presentZkInteractionPaywallIfNeeded() {
            return
        }
        if self.viewModel.currSource.isGd {
            self.scheduleGdMemberPaywallIfNeeded()
        }
        
        self.mapSourceView.zoomOut()
    }
    
    private func zoomIn(){
        TLLog(/*点击放大*/"I/T2M75R7xpUNVEtEV4miw==".dm_decrypt())
        
        if self.presentZkInteractionPaywallIfNeeded() {
            return
        }
        if self.viewModel.currSource.isGd {
            self.scheduleGdMemberPaywallIfNeeded()
        }
        
        self.mapSourceView.zoomIn()
    }
    
    private func roadNet(isOpen: Bool){
        TLLog("点击路网：是否开启：\(isOpen)")
        if self.viewModel.currSource == .zhongke{
            self.mapSourceView.zkToggleRoadNet(isOpen: isOpen)
        }else{
            if self.viewModel.currSource == .gaode_normal{
                self.mapSourceView.gdDefaultModeForceOpenRoadNet()
            }else {
                self.mapSourceView.gdToggleRoadNet(isOpen: isOpen)
            }
        }
    }
    
    private func changeLayerSource(layerType: LayerOption.LayerType){
        if self.viewModel.currSource == layerType{ return }
        self.viewModel.currSource = layerType
        self.mapSourceView.switchMapSource(source: layerType)
        
        var isDifferentLayer = self.viewModel.currSource.isGd && self.viewModel.lastMapTypeForChange == .zhongke
        isDifferentLayer = isDifferentLayer || (self.viewModel.currSource == .zhongke && self.viewModel.lastMapTypeForChange.isGd)
        TLLog("切换地图源，是否切换:\(isDifferentLayer)，当前切换图源类型：\(self.viewModel.currSource),上一个切换图源类型：\(self.viewModel.lastMapTypeForChange)")
        if isDifferentLayer{
            if let viewMode = viewModel.viewMode{
                self.mapSourceView.dimensionlaty(d: viewMode)
            }
            
            if self.viewModel.currSource == .zhongke, let jsonStr = self.viewModel.tempJsonStr{
                self.initMapSource(jsonStr: jsonStr)
                
                self.viewModel.tempLocationLongitude = nil
                self.viewModel.tempLocationLatitude = nil
                self.viewModel.tempLocationHeight = nil
            }
            
            if self.viewModel.currSource.isGd,
               let longitude = self.viewModel.tempLongitude,
               let latitude = self.viewModel.tempLatitude,
               let height = self.viewModel.tempHeight{
                self.locationTo(longitude: longitude, latitude: latitude, height: height)
                
                self.viewModel.tempLocationLongitude = nil
                self.viewModel.tempLocationLatitude = nil
                self.viewModel.tempLocationHeight = nil
            }
            
            if let longitude = self.viewModel.tempLocationLongitude,
               let latitude = self.viewModel.tempLocationLatitude,
               let height = self.viewModel.tempLocationHeight{
                self.locationTo(longitude: longitude, latitude: latitude, height: height)
            }
            
            self.viewModel.tempJsonStr = nil
            self.viewModel.tempLongitude = nil
            self.viewModel.tempLatitude = nil
            self.viewModel.tempHeight = nil
            
            self.viewModel.tempLocationLongitude = nil
            self.viewModel.tempLocationLatitude = nil
            self.viewModel.tempLocationHeight = nil
            self.viewModel.viewMode = nil
        }
        
        self.roadNet(isOpen: self.viewModel.isOpenRoadingNet)
        self.updateSourceTip(layerType: layerType)
        self.viewModel.lastMapTypeForChange = layerType
    }
    
    private func updateSourceTip(layerType: LayerOption.LayerType){
        if layerType == .zhongke{
            self.numberLabel.text = /*数据来自中科星图：GS(2025)3131号-甲测资字34100640*/"cVC3NpGH7jglRzbIFVPXO4Jow9ST5gMDfBc7J50rxaEn3aCDTOji35dAnivvJaVQHxC/f/3J2+OWYOnoNp0Gcw==".dm_decrypt()
            self.numberLabel.textColor = .white.withAlphaComponent(0.6)
        }else{
            self.numberLabel.text = /*数据来自高德地图：GS(2025)0293号 | GS(2025)0817号-甲测资字11112528*/"hfS4/ndc59ynSxnNL1pivp0hWrd/VX4SmHcYydPJAqAsIhH9FvWXcQ6dXjobnIBbYYL1lhYQlyws02b8r/uOOSOhjZXXD/QkCF/D88zs5bNHBRCTm3aQj0iF9AVZpZPG".dm_decrypt()
            self.numberLabel.textColor = layerType == .gaode_satellite ? .white.withAlphaComponent(0.6) : .black.withAlphaComponent(0.6)
        }
    }
    
    private func handleToMapLocation(jsonStr: String, longitude: Double, latitude: Double, height: Double){
        self.viewModel.tempJsonStr = jsonStr
        self.viewModel.tempLongitude = longitude
        self.viewModel.tempLatitude = latitude
        self.viewModel.tempHeight = height
        
        if self.viewModel.currSource == .zhongke{
            self.initMapSource(jsonStr: jsonStr, skipDailyLimitCheck: true)
        }else{
            self.locationTo(longitude: longitude, latitude: latitude, height: height)
        }
        
        if !MemberManager.shared.isMember {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                guard let self = self else { return }
                MemberManager.shared.internalPresentMemberPage(from: self, showFromType: .look)
            }
        }
    }
    
    private func orientationChange(direction: MapSourceView.OrientationDirection){
        TLLog("调整视角方向：\(direction)")
        if self.presentZkInteractionPaywallIfNeeded() {
            return
        }
        if self.viewModel.currSource.isGd {
            self.scheduleGdMemberPaywallIfNeeded()
        }
        self.mapSourceView.adjustOrientation(direction: direction)
    }
    
    private func initMapSource(jsonStr: String, skipDailyLimitCheck: Bool = false){
        if !skipDailyLimitCheck && self.checkZkDailyLimit() {
            return
        }
        let is2D = viewModel.dimesionlaty == .d_2d
        let rJsonStr = LookMapViewStateModel.updateViewMode(jsonStr: jsonStr, viewMode: is2D ? "2D" : "3D")
        self.mapSourceView.initializeMapWithState(jsonString: rJsonStr)
    }
    
    @objc private func vipAction(){
        AnalyticsManager.shared.track { builder in
            builder.withActivityTitle(/*首页点击*/"S5629TuvextunzFY+IiNAg==".dm_decrypt())
            builder.withActivityStatus(/*点击会员*/"OkXW3k2Kv7cKY9f/filQaw==".dm_decrypt())
        }
        MemberManager.shared.internalPresentMemberPage(from: self, showFromType: .homeTop)
    }
    
    /// 会员状态变化后的首页刷新。Debug 模拟会员支持双向刷新；正式环境仅处理会员升级后的收敛。
    private func refreshMemberRelatedUI() {
        let isMember = MemberManager.shared.isMember
        if isMember {
            gdMemberPaywallWorkItem?.cancel()
            gdMemberPaywallWorkItem = nil
            mapSourceView.zkRemoveMaskView()
        }

        vipCard.isHidden = isMember
        lookCardTrailingConstraint?.deactivate()
        lookCard.snp.makeConstraints { make in
            lookCardTrailingConstraint = make.trailing.equalTo(isMember ? settingCard.snp.leading : vipCard.snp.leading).offset(-12).constraint
        }

        if !isMember {
            hasTrackedPromoBannerShow = false
        }

      //  applyPromoBannerVisibility()
        view.setNeedsLayout()
        view.layoutIfNeeded()
    }

    private func makePromoBannerConfig() -> HomePromoBannerConfig {
        let pageConfigs = SDKCore.shared.productConfigModel()?.pageConfigs
        let startConfig = pageConfigs?.first(where: { $0.pageType == MemberShowFromType.FilterValue.launch.rawValue })
        let stayConfig = pageConfigs?.first(where: { $0.pageType == MemberShowFromType.FilterValue.newUser.rawValue })
        return HomePromoBannerConfig(startConfig: startConfig, stayConfig: stayConfig)
    }

    /// 非会员 + 启动组开关开启 + newUserGroup 配置完整 + 本会话未手动关闭
   // private func shouldShowPromoBanner() -> Bool {
   //     guard !MemberManager.shared.isMember else { return false }
  //      guard promoBannerConfig.startConfig?.showRetention != false else { return false }
  //      guard !promoBannerDismissedForSession else { return false }
  //      return bannerContent() != nil
  //  }

  //  private func applyPromoBannerVisibility() {
    //    let shouldShow = shouldShowPromoBanner()
    //    if shouldShow, let content = bannerContent() {
     //       promoBannerView.configure(content: content)
    //    }
//promoBannerView.isHidden = !shouldShow
    //    promoBannerHeightConstraint?.update(offset: shouldShow ? 77 : 0)
   //     if shouldShow {
    //        trackHomeBannerShowIfNeeded()
    //    }
   // }

    private func bannerContent() -> HomePromoBannerView.BannerContent? {
        guard let product = promoBannerConfig.stayConfig?.productList?.first,
              let commodityId = product.serverProductId,
              let productId = product.detailInfo?.productId,
              !commodityId.isEmpty,
              !productId.isEmpty else {
            return nil
        }

        let title = product.remarkName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let subtitle = product.extraDescription?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !title.isEmpty || !subtitle.isEmpty else { return nil }
        return .init(title: title, subtitle: subtitle)
    }

    private func startHomeBannerPurchase() {
        guard bannerContent() != nil,
              let product = promoBannerConfig.stayConfig?.productList?.first,
              let commodityId = product.serverProductId,
              let productId = product.detailInfo?.productId else {
            ToastView.show("订阅失败，请重新启动应用试试")
            return
        }

        MemberAnalytics.trackHomeBannerClaim()
        MemberManager.shared.trackHomeBannerPayment = true
        let bannerVM = MemberViewModel(showFromType: .homeTop, forceFilterValue: MemberShowFromType.FilterValue.newUser.rawValue)
        bannerVM.memberStart(comdtyId: commodityId, productId: productId)
    }

    /// 关闭 Banner，仅当前进程有效；冷启动后会重新展示
   // private func closePromoBannerForCurrentSession() {
   //     promoBannerDismissedForSession = true
  //      promoBannerView.isHidden = true
   //     promoBannerHeightConstraint?.update(offset: 0)
  //  }
//
  //  private func trackHomeBannerShowIfNeeded() {
  //      guard !MemberManager.shared.isMember,
    //          !promoBannerView.isHidden,
    //          !hasTrackedPromoBannerShow else { return }
    //    hasTrackedPromoBannerShow = true
   //     MemberAnalytics.trackHomeBannerShow()
  //  }
    
    @objc private func refreshMapAction() {
        self.refreshButton.isHidden = true
        self.mapSourceView.reload()
    }
}
