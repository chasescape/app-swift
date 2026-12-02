//
//  AlititudeTool.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/6.
//

import Foundation
import CoreLocation

class AltitudeTool: NSObject{
    
    //单例，省电
    static let shared = AltitudeTool()
    
    private let locationManager = CLLocationManager()
    
    //海拔变化闭包
    var onAltitudeUpdate: ((_ altStr: String, _ coordinate: CLLocationCoordinate2D) -> Void)?
    
    //记录内部原始值
    private(set) var currentAltitude: Double = 0.0
    
    private override init() {
        super.init()
        setupLocationManager()
    }
    
    private func setupLocationManager() {
        locationManager.delegate = self
        //精度设置： 对于海拔，kCLLocationAccuracyBest是必要的
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        //距离过滤：移动多少米才更新，0代表实时更新
        locationManager.distanceFilter = kCLDistanceFilterNone
    }
    
    //开始监听海拔
    func startUpdating(userServer: Bool = false,
                       latitude: Double? = nil,
                       longitude: Double? = nil) {
        if userServer, let latitude, let longitude {
            Task {
                let model = await AltitudeRequest.getAltitude(latitude: latitude, longitude: longitude)
                let altitude = model?.height ?? 0
                self.currentAltitude = altitude
                //格式化
                let formattedStr = String(format: "%.1f", altitude)
                self.onAltitudeUpdate?(formattedStr, CLLocationCoordinate2D(latitude: latitude, longitude: longitude) )
            }
            return
        }
        //检查权限
        let status = locationManager.authorizationStatus
        if status == .notDetermined {
            locationManager.requestWhenInUseAuthorization()
        }
        locationManager.startUpdatingLocation()
    }
    
    func stopUpdating() {
        locationManager.stopUpdatingLocation()
    }
    
    func getCurrentAltitudeString() -> String {
        return currentAltitude > 0 ? String(format: "%.1f", currentAltitude) : "--"
    }
    
}

extension AltitudeTool: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        //获取实时海拔
        let altitude = location.altitude
        
        //数据清洗逻辑
        guard location.verticalAccuracy >= 0 else { return }
        
        self.currentAltitude = altitude
        
        //格式化
        let formattedStr = String(format: "%.1f", altitude)
        
        onAltitudeUpdate?(formattedStr, location.coordinate)
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        print("定位失败：\(error.localizedDescription)")
    }
}
