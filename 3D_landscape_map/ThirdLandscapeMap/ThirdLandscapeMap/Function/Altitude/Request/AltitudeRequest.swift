//
//  AltitudeRequest.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/9.
//

import Foundation
import Alamofire

class AltitudeRequest {
    static func getAreaData(effectCode: String) async -> [String: Any] {
        let params: [String: Any] = [
            /*effect*/"q6VerEs0VYWCGfI1obehbA==".dm_decrypt(): effectCode
        ]
        let path = String.requestPath(.getAreaData)
        
        let data = await SDKCoreOriService.request(method: .post, path: path, parameters: params)
            
        return data as! [String : Any]
    }
    
    static func getAltitude(latitude: Double, longitude: Double) async -> AltitudeServerModel? {
        let params: [String: Any] = [
            /*latitude*/"6ngmyeUc/tsV6XOVD27tMQ==".zf_decrypt(): latitude,
            /*longitude*/"ms4FzCITJwV3IUkjJzjJ3w==".zf_decrypt(): longitude
        ]
        let path = String.requestPath(.fetchAltitude)
        let model = await SDKCoreService<AltitudeServerModel>.request(method: .post, path: path, parameters: params)
        return model
    }
}
