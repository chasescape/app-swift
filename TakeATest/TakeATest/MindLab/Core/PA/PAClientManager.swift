//
//  Manager.swift
//  PAIAPurchaseSDK
//
//  Created by xuuuuuu on 2025/3/3.
//

import Foundation
import WebKit

class PAClientManager {
    private static var single = PAClientManager()
    
    public class func `default`() -> PAClientManager {
        PAClientManager.single
    }
    
    
    public var params:PAClientOptions?
    
    public func pa_register(params:PAClientOptions?){
        guard let params = params else { return }
        
        self.params = params
        
        DispatchQueue.main.async {
            PARuntimeContext.default().pa_clientAgent = WKWebView().value(forKey: "userAgent") as? String ?? ""
        }
        
       
    }
    
    public func pa_setActivityChannel(_ activityChannel:String?) {
        PAClientManager.default().params?.activityChannel = activityChannel
    }
    public func pa_setUserID(_ userID:String?) {
        PAClientManager.default().params?.userID = userID
    }
    
//    public func start(complete: @escaping ()-> Void){
//        atttribute {[weak self] in
//            guard let `self` = self else {
//                return
//            }
//            
//            Task { @MainActor in
//                self.saBury()
//                
//                complete()
//            }
//            
//        }
//    }
    
 
    private func pa_loadAttribution() async{
        await PAAttributionHelper.pa_fetchDeviceData()
        try? await PAAttributionHelper.pa_loadAttribution()
    }
    
    func pa_reportLaunch(){
        PABuryReporter.pa_register()
    }
    
    public func pa_loadAttribution(complete:@escaping () -> Void){
        Task {
            await pa_loadAttribution()
            complete()
        }
    }
  
    
    
}
