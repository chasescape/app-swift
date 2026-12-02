//
//  HomeViewModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/7/26.
//

import Foundation

class HomeViewModel{
    
    var currSource: LayerOption.LayerType = .gaode_satellite
    
    var dimesionlaty: MapSourceView.Dimensionlaty = .d_3d
    
    var mapLoadComplete = false
    
    var hasLocationToCurr = false
    
    var zkLoadSuccess: Bool?
    
    var gdLoadSuccess: Bool?
    
    var tempJsonStr: String?
    var tempLongitude: Double?
    var tempLatitude: Double?
    var tempHeight: Double?
    
    var tempLocationLongitude: Double?
    var tempLocationLatitude: Double?
    var tempLocationHeight: Double?
    
    var viewMode: MapSourceView.Dimensionlaty?
    
    var isOpenRoadingNet = false
    
    // 用于记录上一次选中的图层，这里是判断图层的
    var lastMapType: LayerOption.LayerType = .gaode_satellite
    
    // 用于记录上一次选中的图层，这里是切换图层判断位置辩护的
    var lastMapTypeForChange: LayerOption.LayerType = .gaode_satellite
}
