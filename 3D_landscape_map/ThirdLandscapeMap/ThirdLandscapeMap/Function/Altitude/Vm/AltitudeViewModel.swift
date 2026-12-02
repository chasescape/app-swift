//
//  VM1.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/14.
//

import Foundation
import CoreLocation

class AltitudeViewModel {
    var onWeatherUpdate: ((WeatherModel) -> Void)?
    var onFinalAltitudUpdate: ((String) -> Void)?
    
    private var cityAverageAlt: Double = 0.0
    private(set) var displayAltitude: String = "--"
    
    var longitude: Double
    var latitude: Double
    init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }
    
     func handleUpdate(cityName: String, adCode: String) {
        //获取有效adCode和cityName，判断是否获得权限
        guard isLocationValid() else {
            DispatchQueue.main.async {
                self.cityAverageAlt = 0
                self.displayAltitude = "--"
                self.onFinalAltitudUpdate?(self.displayAltitude)
                self.onWeatherUpdate?(WeatherModel.empty())
            }
            return
        }

        
        Task {
            async let cityAltTask = CityManager.shared.getElevationByCity(cityName: cityName)
            async let weatherTask = WeatherTool.fetchWeatherDataWith(adCode: adCode)
            
            let (cityAlt, weather) = await (cityAltTask, weatherTask)
            
            await MainActor.run {
                self.cityAverageAlt = cityAlt
                self.onWeatherUpdate?(weather)
                
                let gpsAlt = Double(AltitudeTool.shared.getCurrentAltitudeString()) ?? 0.0
                self.refreshFinalValue(gpsAlt: gpsAlt)
            }
        }
    }
    
    private func isLocationValid() -> Bool {
        guard ComMapHelper.shared.isLocationAuth() else { return false }
        
        let coordinate = ComMapHelper.shared.userCoordinate
        return coordinate.latitude != 0 && coordinate.longitude != 0
    }

    
    func refreshFinalValue(gpsAlt: Double) {
        let finalValue = max(gpsAlt, cityAverageAlt)
        self.displayAltitude = String(format: "%.1f", finalValue)
        onFinalAltitudUpdate?(self.displayAltitude)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
