//
//  PAAnalyticsManager.swift
//  PACommonModule
//
//  Created by xuuuuuu on 2025/5/9.
//

import UIKit
//import SensorsAnalyticsSDK

protocol PAAnalyticsParameterProviding {
    func pa_baseParameters() -> [String: Any]
    func pa_runtimeParameters() -> [String: Any]
}

final class PAAnalyticsParameterProvider: PAAnalyticsParameterProviding {
    func pa_baseParameters() -> [String: Any] {
        let parameters = [
            "prd_id": PAClientManager.default().params?.prdId ?? "",
            "cur_channel": "61",
            "device_id": PAClientManager.default().params?.deviceId ?? "",
            "$device_id": PAClientManager.default().params?.deviceId ?? "",
            "sdk_version_name": "3.0.6.5",
            "sdk_version": 3065,
            "xm_lib_version": "3.0.6.5",
            "xm_os_version": UIDevice.current.systemVersion,
            "$os_version": UIDevice.current.systemVersion,
            "s_channel": "61",
            "b_channel": "61",
            "xm_manufacturer": "Apple",
            "$manufacturer": "Apple",
            "xm_os": "iOS",
            "$os": "iOS",
            "xm_lib": "iOS",
            "xm_model": UIDevice().pa_deviceModel(),
            "$model": UIDevice().pa_deviceModel(),
            "app_version_name": (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "",
            "$app_version": (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "",
            "app_version": (Bundle.main.infoDictionary?["CFBundleVersion"] as? String) ?? "",
            "$is_first_day": true,
            "xm_screen_width": UIScreen.main.bounds.width,
            "$screen_width": UIScreen.main.bounds.width,
            "xm_screen_height": UIScreen.main.bounds.height,
            "$screen_height": UIScreen.main.bounds.height
        ] as [String: Any]

        let dynamicParameters = pa_runtimeParameters()
        return parameters.merging(dynamicParameters) { current, _ in current }
    }

    func pa_runtimeParameters() -> [String: Any] {
        [
            "idfa_u": !(PAAdvertisingIDHelper.idfa?.isEmpty ?? true),
            "idfa_s": !(PARuntimeContext.default().pa_duAdvertisingID?.isEmpty ?? true),
            "idfv": UIDevice.current.identifierForVendor?.uuidString ?? "",
            "idfa": PAAdvertisingIDHelper.idfa ?? (PARuntimeContext.default().pa_duAdvertisingID ?? ""),
            "user_location": PARuntimeContext.default().pa_city ?? ""
        ] as [String: Any]
    }
}

class PAAnalyticsManager: NSObject {
    private static let pa_parameterSource: any PAAnalyticsParameterProviding = PAAnalyticsParameterProvider()
    
//    static func pa_startAnalytics(){
//        guard let serverURL = PAClientManager.default().params?.saServerURL else { return }
//
//        let options = SAConfigOptions(serverURL: serverURL, launchOptions: PAClientManager.default().params?.launchOptions)
//        
//        options.autoTrackEventType = [.eventTypeAppEnd, .eventTypeAppClick, .eventTypeAppViewScreen]
//        
//        options.enableTrackPageLeave = true
//        
//#if DEBUG
//        // 开启log
//        options.enableLog = false
////        options.enableLog = true
//#endif
//        
//        SensorsAnalyticsSDK.start(configOptions: options)
//        
//        if let prdId = PAClientManager.default().params?.prdId, let deviceId = PAClientManager.default().params?.deviceId {
//            
//            let identify = prdId + "-" + deviceId.replacingOccurrences(of: "-", with: "").lowercased()
//            let instance = SensorsAnalyticsSDK.sharedInstance()
//            instance?.identify(identify)
//            
//            registerSuperProperties()
//        }
//        
//    }
    
    static func pa_registerAnalyticsProperties() {
        let dict = pa_analyticsParameters()
        debugPrint("<preset> current：\(dict)")
//        SensorsAnalyticsSDK.sharedInstance()?.registerSuperProperties(dict)
    }
    
    static func pa_analyticsParameters() -> [String:Any] {
        pa_parameterSource.pa_baseParameters()
    }
    
    static func pa_runtimeParams() -> [String:Any] {
        pa_parameterSource.pa_runtimeParameters()
    }
    
    static func pa_report(eventName:String, params:[String:Any] = [:]) -> Void {
        PABuryEventManager.shared.pa_recordPoint(name: eventName, params: params)
    }

}
