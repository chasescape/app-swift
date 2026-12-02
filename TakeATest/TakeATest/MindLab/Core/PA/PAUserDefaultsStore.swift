//
//  PAUserDefaultsStore.swift
//  Gromore-WebContainer
//
//  Created by kkkkkramel on 2026/5/8.
//

import UIKit
import FCUUID

private enum PAStorageKeys {
    static let pa_deviceIdentifier = "deviceID"
    static let pa_firstVisitDate = "userFirstEnterDate"
    static let pa_launchCount = "userLaunchCount"
    static let pa_reportInterval = "xyUploadTimingSecond"
}

class PAUserDefaultsStore: NSObject {
    
    
    private static var pa_userDefaults: UserDefaults {
        UserDefaults.standard
    }
    
    static var pa_deviceIdentifier: String {
        get {
            let result = pa_userDefaults.value(forKey: PAStorageKeys.pa_deviceIdentifier)
            return (result as? String) ?? UIDevice().uuid()
        }
        set {
            pa_userDefaults.set(newValue, forKey: PAStorageKeys.pa_deviceIdentifier)
            pa_userDefaults.synchronize()
        }
    }
    
    static var pa_firstVisitDate: String? {
        get {
            let result = pa_userDefaults.value(forKey: PAStorageKeys.pa_firstVisitDate)
            return result as? String
        }
        set {
            pa_userDefaults.set(newValue, forKey: PAStorageKeys.pa_firstVisitDate)
            pa_userDefaults.synchronize()
        }
    }
    
    static var pa_launchCount: Int {
        get {
            let result = pa_userDefaults.value(forKey: PAStorageKeys.pa_launchCount)
            return (result as? Int) ?? 0
        }
        set {
            pa_userDefaults.set(newValue, forKey: PAStorageKeys.pa_launchCount)
            pa_userDefaults.synchronize()
        }
    }
    
    static var pa_reportInterval: Int {
        get {
            let result = pa_userDefaults.value(forKey: PAStorageKeys.pa_reportInterval)
            return (result as? Int) ?? 0
        }
        set {
            pa_userDefaults.set(newValue, forKey: PAStorageKeys.pa_reportInterval)
            pa_userDefaults.synchronize()
        }
    }
}
