//
//  PAUserDataGateway.swift
//  Gromore-WebContainer
//
//  Created by xuuuuuu on 2025/8/4.
//

import UIKit
import Alamofire

class PAUserDataGateway: NSObject {
    static func pa_loadUserProperty(complete:((Bool)->Void)?){
        PANetworkClient().pa_sendRequest(PACommonGateway.userConversion,method: .get,params: ["data" : [:]]) { res in
            
            var isHigh = false
            if let res = res as? [String:Any] ,let conversion = res["conversion"] as? Bool {
                isHigh = conversion
            }
            complete?(isHigh)
            
        } failure: { _, _ in
            complete?(false)
        }

    }
    
    static func pa_shouldShowHighValue(complete:((Bool)->Void)?){
        if PARuntimeContext.default().pa_hasNewUser {
            pa_loadUserProperty(complete: complete)
        }else {
            complete?(true)
        }

    }
    
    static func pa_loadFirstHeartbeat(complete:(()->Void)?){
        PANetworkClient().pa_sendRequest(PACommonGateway.firstHeartData,params: ["data" : [:]]) { res in
            
            guard let res = res as? [String:Any] else {
                complete?()
                return
            }
            
            if let timestamp = res["timestamp"] as? Int {
                let heartbeatTime = timestamp / 1000
                PARuntimeContext.default().pa_heartbeatInterval = heartbeatTime
            }
            complete?()
            
        } failure: { _, _ in
            complete?()
        }
    }
}
