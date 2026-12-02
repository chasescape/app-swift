//
//  PAReachabilityMonitor.swift
//  Gromore-WebContainer
//
//  Created by xuuuuuu on 2025/7/29.
//

import UIKit
import Alamofire

class PAReachabilityMonitor: NSObject {
    
    private lazy var reachability = NetworkReachabilityManager()
    
    private var isHasListened = false
    
    private static var single = PAReachabilityMonitor()
    
    public class func pa_sharedInstance() -> PAReachabilityMonitor {
        PAReachabilityMonitor.single
    }
    
    func pa_startReachabilityMonitoring(complete:(()->Void)?){
        
        reachability?.startListening(onQueue: .main, onUpdatePerforming: {[weak self] status in
            guard let `self` = self else { return }
            DispatchQueue.main.async {
                if self.isHasListened {
                    return
                }
                switch status {
                case .notReachable:
                    debugPrint("没有网络连接")
                case .unknown :
                    debugPrint("未知网络连接状态")
                case .reachable(.ethernetOrWiFi):
                    debugPrint("连接到WiFi网络")
                    self.isHasListened = true
                    complete?()
                    
                case .reachable(.cellular):
                    
                    debugPrint("连接到移动网络")
                    self.isHasListened = true
                    complete?()
                    
                }
            }
        })
    }
}
