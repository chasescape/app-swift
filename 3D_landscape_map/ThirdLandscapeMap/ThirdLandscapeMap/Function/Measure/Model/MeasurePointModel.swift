//
//  MeasurePointModel.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2025/12/29.
//

import Foundation
import AMapNaviKit

struct MeasurePointModel {
    var id: String = UUID().uuidString
    var coordinate: CLLocationCoordinate2D
    
    init(coordinate: CLLocationCoordinate2D) {
        self.coordinate = coordinate
    }
}
