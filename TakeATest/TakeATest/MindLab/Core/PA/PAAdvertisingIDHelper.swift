//
//  PAAdvertisingIDHelper.swift
//  PACommonModule
//
//  Created by xuuuuuu on 2025/4/28.
//

import UIKit
import AppTrackingTransparency
import AdSupport
import BDASignalSDK
import AdServices

class PAAdvertisingIDHelper: NSObject {
    
    static func requestTrackingAuthorization() async -> String? {
        return await withCheckedContinuation { continuation in
            ATTrackingManager.requestTrackingAuthorization { status in
                switch status {
                case .authorized:
                    let idfa = ASIdentifierManager.shared().advertisingIdentifier.uuidString
                    // 在主线程更新 BDASignalManager
                    Task { @MainActor in
                        BDASignalManager.enableIdfa(true)
                    }
                    continuation.resume(returning: idfa)
                    
                case .denied, .restricted, .notDetermined:
                    debugPrint("Tracking not authorized")
                    // 在主线程更新 BDASignalManager
                    Task { @MainActor in
                        BDASignalManager.enableIdfa(false)
                    }
                    continuation.resume(returning: nil)
                    
                @unknown default:
                    debugPrint("Unknown status")
                    // 在主线程更新 BDASignalManager
                    Task { @MainActor in
                        BDASignalManager.enableIdfa(false)
                    }
                    continuation.resume(returning: nil)
                }
            }
        }
    }
    
    public static var idfa: String? {
        let string = ASIdentifierManager.shared().advertisingIdentifier.uuidString
        if string.starts(with: "000000") {
            return nil
        } else {
            return string
        }
    }
}
