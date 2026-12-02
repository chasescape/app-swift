//
//  NavRouteViewController.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/4/26.
//

import UIKit
import SnapKit
import AMapNaviKit

class NavRouteViewController: UIViewController{
    private lazy var mapView: MAMapView = {
        let mapView = MAMapView()
        mapView.showsScale = false
        mapView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        mapView.delegate = self
        return mapView
    }()
    
    private lazy var topContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 24
        view.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        return view
    }()
    
    private lazy var navigationView: NavigationHeaderView = {
        let view = NavigationHeaderView()
        view.titleLabel.text = /*导航*/"X15oe3hgylwVl6g//6BShw==".dm_decrypt()
        view.onBackButtonTapped = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
        return view
    }()
    
    private lazy var navInputView: NavInputView = {
        let view = NavInputView()
        view.originTextField.isEnabled = false
        view.destinationTextField.isEnabled = false
        view.onSwapTapped = { [weak self] in
            guard let self = self else { return }
            let origin = self.viewModel.origin
            self.viewModel.origin = self.viewModel.destination
            self.viewModel.destination = origin
            self.navInputView.setOriginText(self.viewModel.origin.name)
            self.navInputView.setDestinationText(self.viewModel.destination.name)
            self.viewModel.justUpdateOriginLocation(self.viewModel.origin)
            self.viewModel.justUpdateDestinationLocation(self.viewModel.destination)
            self.routePlans(method: self.viewModel.currMethod)
        }
        return view
    }()
    
    private lazy var bottomView: NavRoutePlanBottomView = {
        let view = NavRoutePlanBottomView()
        view.onPlanSelected = { [weak self] item in
            self?.updateSelectLine(lineId: item.routePlanId)
        }
        view.onStartNavigation = { [weak self] in
            self?.startNaving()
            
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*导航*/"X15oe3hgylwVl6g//6BShw==".dm_decrypt())
                builder.withActivityTitle(/*点击开始导航*/"mWVuMWO7tU/wM8eDumRMZifXzdSQFeBWTnXxm/qthWI=".dm_decrypt())
            }
        }
        return view
    }()
    
    private lazy var wheelContainer: UIView = {
        let view = UIView()
        return view
    }()
    
    private lazy var wheelCenterView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hexString: "#E5FAFF")
        view.layer.cornerRadius = 28
        return view
    }()
    
    private lazy var modeWheelView: NavModeSelectionView = {
        let view = NavModeSelectionView()
        view.onModeSelected = { [weak self] mode in
            self?.routePlans(method: mode)
        }
        return view
    }()
    
    var viewModel: NavRouteViewModel!
    
    init(origin: LocationInformationModel, destination: LocationInformationModel){
        super.init(nibName: nil, bundle: nil)
        self.viewModel = NavRouteViewModel(origin: origin, destination: destination, mapView: self.mapView)
    }
    
    deinit{
        TLLog("NavRouteViewController deinit")
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initUI()
        initData()
    }
    
    private func initUI(){
        view.backgroundColor = .white
        view.addSubview(mapView)
        view.addSubview(topContainer)
        topContainer.addSubview(navigationView)
        topContainer.addSubview(navInputView)
        
        view.addSubview(wheelContainer)
        wheelContainer.addSubview(modeWheelView)
        wheelContainer.addSubview(wheelCenterView)
        view.addSubview(bottomView)
        
        mapView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        topContainer.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalToSuperview()
        }
        
        navigationView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
        }
        
        navInputView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(16)
            make.top.equalTo(navigationView.snp.bottom).offset(12)
            make.bottom.equalTo(-12)
        }
        
        bottomView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        wheelContainer.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalTo(bottomView.snp.top)
            make.width.equalTo(207)
            make.height.equalTo(207)
        }
        
        modeWheelView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        wheelCenterView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(58)
        }
    }
    
    private func initData(){
        // 配置起点终点
        navInputView.setOriginText(viewModel.origin.name)
        navInputView.setDestinationText(viewModel.destination.name)
        routePlans(method: viewModel.currMethod)
        
        modeWheelView.configure(modes: [
            .init(title: "骑行", imageName: "nav_bike", type: .bike),
            .init(title: "驾驶", imageName: "nav_car", type: .car),
            .init(title: "步行", imageName: "nav_walk", type: .walk)
        ])
    }
    
    private func routePlans(method: NavRouteMethod){
        self.bottomView.isHidden = false
        self.bottomView.errorLabel.text = "路线规划中，稍等一下..."
        self.bottomView.buttonContainerView.alpha = 0.5
        self.bottomView.buttonContainerView.isUserInteractionEnabled = false
        viewModel.startRoute(method: method) { [weak self] result in
           guard let self = self else { return }
           switch result {
            case .success(let models):
                self.bottomView.configure(plans: models)
                self.bottomView.errorLabel.isHidden = true
                self.bottomView.buttonContainerView.alpha = 1.0
                self.bottomView.buttonContainerView.isUserInteractionEnabled = true
            case .failure(let error as NavRoutePlanError):
                self.bottomView.errorLabel.isHidden = false
                let des = error.localizedDescription
                self.bottomView.errorLabel.text = des
                bottomView.configure(plans: [])
            case .failure(_):
               break
            }
        }
    }
    
    private func updateSelectLine(lineId: Int){
        viewModel.updateSelectedLine(lineId: lineId)
    }
    
    private func startNaving(){
        switch viewModel.currMethod {
        case .car:
            let vc = NavingCarViewController()
            self.navigationController?.pushViewController(vc, animated: true)
        case .bike:
            let vc = NavingBikeViewController()
            self.navigationController?.pushViewController(vc, animated: true)
        case .walk:
            let vc = NavingWalkViewController()
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

extension NavRouteViewController: MAMapViewDelegate{
    func mapView(_ mapView: MAMapView!, viewFor annotation: (any MAAnnotation)!) -> MAAnnotationView! {
        guard let an = annotation as? NavRouteAnnotation else { return nil }
        let view = (mapView.dequeueReusableAnnotationView(withIdentifier: "nav_route_lo_id") as? MAPinAnnotationView) ?? MAPinAnnotationView(annotation: an, reuseIdentifier: "nav_route_lo_id")
        view?.canShowCallout = true
        view?.animatesDrop = false
        view?.isDraggable = false
        view?.pinColor = an.isOrigin ? .green : .red
        return view
    }
        
    func mapView(_ mapView: MAMapView!, rendererFor overlay: (any MAOverlay)!) -> MAOverlayRenderer! {
        guard let overlay = overlay as? NavRouteLineLayer, !overlay.selectedPlanTextures.isEmpty else{ return nil}
        let render = MAMultiTexturePolylineRenderer(overlay: overlay)
        
        render?.lineWidth = overlay.lineWidth
        render?.strokeTextureImages = overlay.isSelectedPlan ? overlay.selectedPlanTextures : overlay.unselectedPlanTextures
        render?.lineJoinType = kMALineJoinRound
        
        return render
    }
}
