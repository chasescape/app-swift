//
//  Params.swift
//  PAIAPurchaseSDK
//
//  Created by xuuuuuu on 2025/3/1.
//

import Foundation
import UIKit
import AdSupport
import AdServices

@objcMembers
public class PAClientOptions:NSObject {
    
    public var prdId:String?
    
    public var deviceId:String?
    
    public var activityChannel:String?
    
    public var currentChannel:String?
    
    public var requestDomin:String?
    
    public var saServerURL:String?
    
    public var launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    
    public var qaid:String? {
        return Self.idfa ?? PARuntimeContext.default().pa_duAdvertisingID
    }
    
    public var unimportantId:String? {
        PARuntimeContext.default().pa_duSessionID
    }
    
    public var userID:String?
    
    private static var idfa: String? {
        let string = ASIdentifierManager.shared().advertisingIdentifier.uuidString
        if string.starts(with: "000000") {
            return nil
        } else {
            return string
        }
    }
}

