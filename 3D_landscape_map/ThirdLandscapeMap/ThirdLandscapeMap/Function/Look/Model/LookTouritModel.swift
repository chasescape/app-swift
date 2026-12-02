//
//  LookTouritModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/7/26.
//

import Foundation
import CoreLocation

/// 角标类型
enum LookBadgeType: Int {
    case hot = 1    // 热门（红色渐变）
    case recommend = 2 // 推荐（蓝色渐变）
    case none = 0     // 无角标
}


struct LookTouristReponseModel: Codable{
    var haveMore: Bool = false
    var listModels: [LookTouritModel] = []
    
    enum CodingKeys: CodingKey {
        case haveMore
        case listModels
        
        var stringValue: String{
            switch self {
            case .haveMore:
                return /*haveNext*/"9uOZykMen1vgxSbbW+umig==".dm_decrypt()
            case .listModels:
                return /*touristAttractioninfoVoList*/"HkT1pPGuar1VNzuOq9qUEvA4RYx0nmelickRLPleIO0=".dm_decrypt()
            }
        }
    }
}

struct LookTouritModel: Codable{
    var imgUrlStr: String = ""
    var longitudeStr: String = ""
    var latitudeStr: String = ""
    var title: String = ""
    var markTag: Int = 0 //1: 热门，2:推荐
    var locationInitModel: LookMapViewStateModel?
    
    var longitude: Double{
        return coordinate.longitude
    }
    
    var latitude: Double{
        return coordinate.latitude
    }
    
    var coordinate: CLLocationCoordinate2D{
        let longitude = Double(longitudeStr) ?? CLLocationCoordinate2D.initCoordinate.longitude
        let latitude = Double(latitudeStr) ?? CLLocationCoordinate2D.initCoordinate.latitude
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    var badgeType: LookBadgeType{
        return LookBadgeType(rawValue: markTag) ?? .none
    }
    
    enum CodingKeys: CodingKey {
        case imgUrlStr
        case longitudeStr
        case latitudeStr
        case title
        case markTag
        case locationInitModel
        
        var stringValue: String{
            switch self {
            case .imgUrlStr:
                return /*img*/"pGiWA4ciDwPm/Q/Owj6Kdg==".dm_decrypt()
            case .longitudeStr:
                return /*lng*/"FJOCqQ6HcG0uy94dsWflNw==".dm_decrypt()
            case .latitudeStr:
                return /*lat*/"9Fv8Z9OtHHwgWpl/7PD7Mw==".dm_decrypt()
            case .title:
                return /*title*/"q76ilaA8kbFeyjYLT1jSdg==".dm_decrypt()
            case .markTag:
                return /*mark*/"TpxrN3UXl0gu5hr66744gw==".dm_decrypt()
            case .locationInitModel:
                return /*locationDataVo*/"ltK3ztpYa+06/Sv/OoY+LA==".dm_decrypt()
            }
        }
    }
}
