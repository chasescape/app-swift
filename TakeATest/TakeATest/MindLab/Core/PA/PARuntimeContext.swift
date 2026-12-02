//
//  PARuntimeContext.swift
//  PACommonModule
//
//  Created by xuuuuuu on 2025/4/28.
//

import UIKit

class PARuntimeContext: NSObject {
    
    public var pa_duAdvertisingID:String?
    public var pa_duSessionID:String?
    public var pa_clientAgent:String?
    public var pa_city:String?
    public var pa_customCodeList:[String] = []
    public var pa_heartbeatInterval:Int?
    public var pa_quickContactEnabled:Bool?
    public var pa_pushPageURL:String?
    
    public var pa_hasMainScreen = false
    
    public var pa_hasNewUser:Bool {
        if PAUserDefaultsStore.pa_firstVisitDate == nil {
            return true
        }
        return PAUserDefaultsStore.pa_firstVisitDate == Date.pa_formattedDate()
    }
    
    public var pa_isUnder = true
    public var pa_usesNatureChannel = true
    
    static var pa_appLaunchOptions:[UIApplication.LaunchOptionsKey: Any]?
    
    static var pa_appWindow:UIWindow?
    
    
    private static var single = PARuntimeContext()
    
    public class func `default`() -> PARuntimeContext {
        PARuntimeContext.single
    }
    
    // MARK: - Legacy compatibility
    public var isHasMain: Bool {
        get { pa_hasMainScreen }
        set { pa_hasMainScreen = newValue }
    }
    
    public var isNewUser: Bool {
        pa_hasNewUser
    }
    
    public var isReviewing: Bool {
        get { pa_isUnder }
        set { pa_isUnder = newValue }
    }
    
    static var launchOptions: [UIApplication.LaunchOptionsKey: Any]? {
        get { pa_appLaunchOptions }
        set { pa_appLaunchOptions = newValue }
    }
    
    static var window: UIWindow? {
        get { pa_appWindow }
        set { pa_appWindow = newValue }
    }
}
