//
//  Altitude.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2025/12/31.
//

import Foundation

struct WeatherModel: Codable {
    let landscapeTemperature: String?
    let landscapeHumidit: String?
    let landscapeWindDirection: String?
    let landscapeWindLevel: String?
    let landscapePressure: String?
    let landscapeSunriseTime: String?
    let landscapeSunsettime: String?
    
    enum CodingKeys: String, CodingKey {
        case landscapeTemperature
        case landscapeHumidit
        case landscapeWindDirection
        case landscapeWindLevel
        case landscapePressure
        case landscapeSunriseTime
        case landscapeSunsettime
        
        var stringValue: String {
            switch self {
            case .landscapeTemperature:
                return /*temperature*/"ophHZ9Il8qsQUmviZ9Vxcg==".dm_decrypt()
            case .landscapeHumidit:
                return /*humidity*/"cjBvVS5l2JyDKOPZa7v+cQ==".dm_decrypt()
            case .landscapeWindDirection:
                return /*windDirection*/"rMFZ+MJxI57Lro4GB4pSww==".dm_decrypt()
            case .landscapeWindLevel:
                return /*windLevel*/"r0nwaD+OoxyvB2pLFlL6TA==".dm_decrypt()
            case .landscapePressure:
                return /*pressure*/"E8l5mSobGYQqtmMfjob02Q==".dm_decrypt()
            case .landscapeSunsettime:
                return /*sunriseTime*/"m0E9kmqGfdL931e/cwhEDA==".dm_decrypt()
            case .landscapeSunriseTime:
                return /*sunsetTime*/"Z8Hzq8pSrDQ5DOdKOtB4Bw==".dm_decrypt()
            }
        }
    }
    
    static func mock() -> WeatherModel {
        return WeatherModel(
            landscapeTemperature: "21.72",
            landscapeHumidit: "64%",
            landscapeWindDirection: "东风",
            landscapeWindLevel: "1级",
            landscapePressure: "1008hpa", 
            landscapeSunriseTime: "07:07",
            landscapeSunsettime: "17.51"
        )
    }
    
    static func empty() -> WeatherModel {
        return WeatherModel(
            landscapeTemperature: nil,
            landscapeHumidit: nil,
            landscapeWindDirection: nil,
            landscapeWindLevel: nil,
            landscapePressure: nil,
            landscapeSunriseTime: nil,
            landscapeSunsettime: nil
        )
    }

    
}
