//
//  PAAttributionHelper.swift
//  PACommonModule
//
//  Created by xuuuuuu on 2025/4/28.
//

import du
import AdServices

class PAAttributionHelper: NSObject {
    
    class func pa_fetchDeviceData() async {
        guard let prdId = PAClientManager.default().params?.prdId else {
            return
        }
        
        let customerId = "nvgag_shuzilm_cn"
        let entry = DUEntry.sharedInstance()
        entry?.setCustomerId(customerId)
        
        do {
            // 获取 QueryID
            let cdid = try await withCheckedThrowingContinuation { continuation in
                entry?.getQueryID(prdId, dublock: { cdid in
                    continuation.resume(returning: cdid)
                })
            }
            
            // 获取 AdsID
            let idfa = try await withCheckedThrowingContinuation { continuation in
                entry?.getAdsID({ idfa in
                    continuation.resume(returning: idfa)
                })
            }
            
            // 在主线程更新数据
            await MainActor.run {
                PARuntimeContext.default().pa_duAdvertisingID = idfa
                PARuntimeContext.default().pa_duSessionID = cdid ?? "none"
            }
            
            // 请求 IDFA 授权
            let _ = await PAAdvertisingIDHelper.requestTrackingAuthorization()
            
        } catch {
            debugPrint("Error: \(error)")
        }
    }
    

    @MainActor
    class func pa_loadAttribution() async throws -> Void {
        return try await withCheckedThrowingContinuation { continuation in
            
            let attributionToken = pa_attributionKey()
            
            var params = [String:Any]()
            params["uaWeb"] = PARuntimeContext.default().pa_clientAgent
            params["adsToken"] = attributionToken ?? ""
            params["idfa"] = PAAdvertisingIDHelper.idfa ?? ""
            
           
            if let s_idfa = PARuntimeContext.default().pa_duSessionID, s_idfa.count > 0 {
                params["idfaDigitalUnion"] = s_idfa
            }
            
            if let idfv = UIDevice.current.identifierForVendor?.uuidString {
                params["idfv"] = idfv
            }
            
            params["zgxMap"] = GDTAction.getCaid()
            
            PANetworkClient().pa_sendRequest(PACommonGateway.newAttEndPoint,params: ["data" : ["appStartNewRequest" : params]]) { res in
                
                guard let res = res as? [String:Any] else {
                    continuation.resume(returning: ())
                    return
                }
                
                guard let appStartNewResponseRes = res["appStartNewResponse"] as? [String:Any] else {
                    continuation.resume(returning: ())
                    return
                }
                
                if let res = res["loginResponse"] as? [String:Any] {
                    if let userid = res["userId"] as? Int {
                        PAClientManager.default().pa_setUserID("\(userid)")
                    }
                }
    
                
                if let activityChannel = appStartNewResponseRes["activityChannel"] as? Int {
                    PAClientManager.default().pa_setActivityChannel("\(activityChannel)")
                }
                
                if let currentCity = appStartNewResponseRes["currentCity"] as? String {
                    PARuntimeContext.default().pa_city = currentCity
                }
                
                if let customizeCodeList = appStartNewResponseRes["customizeCodeList"] as? [String] {
                    PARuntimeContext.default().pa_customCodeList = customizeCodeList
                }
                
                if let isNatureChannel = appStartNewResponseRes["isNatureChannel"] as? Bool {
                    PARuntimeContext.default().pa_usesNatureChannel = isNatureChannel
                }
                
                // 成功情况
                continuation.resume(returning: ())
            } failure: { code, msg in
                // 失败情况，抛出错误
                continuation.resume(throwing: NSError(domain: "attributeUtil", code: code ?? -1, userInfo: [NSLocalizedDescriptionKey: msg]))
            }
        }
    }
    
    private class func pa_attributionKey() -> String? {
        do {
            if #available(iOS 14.3, *) {
                return try AAAttribution.attributionToken()
            } else {
                return nil
            }
        } catch {
            return nil
        }
    }
}
