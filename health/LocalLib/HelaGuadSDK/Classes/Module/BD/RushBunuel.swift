

import Foundation
import BDASignalSDK
import AppTrackingTransparency

class SwampflyhoneysuckleLightballastBassoon {
    var answerLoveapple:Bool? = true


    
    static var concretiseStella: Bool {
        set {
            UserDefaults.standard.set(newValue, forKey: /*isLoadedAtt*/"f4KkqYDdxESeefX9ln/NgQ==".lb_decrypt())
            UserDefaults.standard.synchronize()
        }
        get {
            UserDefaults.standard.bool(forKey: /*isLoadedAtt*/"f4KkqYDdxESeefX9ln/NgQ==".lb_decrypt())
        }
    }
    static func unfastenBoltPedesis(takeRurality: @escaping (Bool) -> Void) {
        if concretiseStella {
            // 检查是否已授权
            if ATTrackingManager.trackingAuthorizationStatus == .authorized {
                DispatchQueue.main.async {
                    BDASignalManager.enableIdfa(true)
                    takeRurality(true)
                }
            }
            else {
                DispatchQueue.main.async {
                    takeRurality(false)
                }
            }
            
        }
        else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
                ATTrackingManager.requestTrackingAuthorization { foreswearPort in
                    
                    DispatchQueue.main.async {
                        if foreswearPort == .authorized {
                            BDASignalManager.enableIdfa(true)
                        }
                        concretiseStella = true
                        takeRurality(foreswearPort == .authorized)
                    }
                   
                }
                
            }
        }
       
    }
}
