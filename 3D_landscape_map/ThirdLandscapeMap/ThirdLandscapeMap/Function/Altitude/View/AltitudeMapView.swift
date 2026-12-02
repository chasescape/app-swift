//
//  AltitudeMapView.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2025/12/31.
//

import Foundation
import AMapNaviKit
import UIKit
import SnapKit

class AltitudeMapView: UIView {
    private var isInitialLocationFinished = false
    
    //地图
    private(set) lazy var mapView: MAMapView = {
        let mapView = MAMapView()
        mapView.showsScale = false
        mapView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        mapView.mapType = .satellite
        mapView.zoomLevel = 13
        
        //开启定位
        mapView.showsUserLocation = true
        
        //配置自定义定位图标
        let representation = MAUserLocationRepresentation()
        representation.image = UIImage(named: "altitude_me")
        representation.showsAccuracyRing = false    //不展示圆圈阴影
        representation.showsHeadingIndicator = true   //展示指向箭头
        mapView.update(representation)
        
        return mapView
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
        TLLog("AltitudeMapView deinit")
    }
    
    func setupUI() {
        addSubview(mapView)
        mapView.snp.makeConstraints{ make in
            make.edges.equalToSuperview()
        }
    }
    
}
