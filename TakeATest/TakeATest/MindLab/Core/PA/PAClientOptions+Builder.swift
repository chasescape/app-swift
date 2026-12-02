//
//  Params+outter.swift
//  PAIAPurchaseSDK
//
//  Created by xuuuuuu on 2025/3/1.
//

import Foundation
import UIKit

public extension PAClientOptions {
    
    @discardableResult
    func prdId(_ prdId: String) -> PAClientOptions {
        self.prdId = prdId
        return self
    }
    
    @discardableResult
    func deviceId(_ deviceId: String) -> PAClientOptions {
        self.deviceId = deviceId
        return self
    }
 
    
    @discardableResult
    func activityChannel(_ activityChannel: String) -> PAClientOptions {
        self.activityChannel = activityChannel
        return self
    }
    
    @discardableResult
    func currentChannel(_ currentChannel: String) -> PAClientOptions {
        self.currentChannel = currentChannel
        return self
    }
    
    @discardableResult
    func saServerURL(_ saServerURL: String) -> PAClientOptions {
        self.saServerURL = saServerURL
        return self
    }
    
    @discardableResult
    func launchOptions(_ launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> PAClientOptions {
        self.launchOptions = launchOptions
        return self
    }
    
    
    
    @discardableResult
    func requestDomin(_ requestDomin: String) -> PAClientOptions {
        self.requestDomin = requestDomin
        return self
    }
    
    
}
