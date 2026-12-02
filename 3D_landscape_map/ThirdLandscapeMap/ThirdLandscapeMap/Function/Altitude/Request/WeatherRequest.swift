//
//  AltitudeRequest.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/6.
//

import Alamofire

class WeatherRequest: NSObject {

    static func getWeatherData(adCode: String) async -> [String: Any]? {
        let params: [String: Any] = [
            /*cityCode*/"KeAHnnw0ZJ8tu1IzjMRODg==".dm_decrypt(): adCode,
            /*configType*/"5nsg1uu7pscKn3iO85kBwA==".dm_decrypt(): /*REAL_TIME*/"G2tKsZr27O6h3HpbQud9xA==".dm_decrypt(),
            /*groupId*/"T7Zukl8HdTV57WAKY9x7ig==".dm_decrypt(): "1"
        ]
        
        let path = String.requestPath(.getWeatherData)
        
        let result = await SDKCoreOriService.request(
            method: .post, path: path, parameters: params
            )
        
        return result as? [String: Any]
    }
}
