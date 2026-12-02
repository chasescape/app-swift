//
//  CLLocationAndDMS.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2025/12/31.
//

import Foundation
import CoreLocation

extension CLLocationCoordinate2D {
    func toDMS() -> (lat: String, lon: String) {
        func format(_ value: Double, isLat: Bool) -> String {
            let absVal = abs(value)
            let d = Int(absVal)
            let m = Int((absVal - Double(d)) * 60)
            let s = Int((absVal - Double(d) - Double(m)/60.0) * 3600)
            let direction = isLat ? (value >= 0 ? "N" : "S") : (value >= 0 ? "E" : "W")
            return String(format: "%d°%02d'%02d°%@", d,m,s,direction)
            //76°24'55°N
        }
        return (format(self.latitude, isLat: true), format(self.longitude, isLat: false))
    }
}
