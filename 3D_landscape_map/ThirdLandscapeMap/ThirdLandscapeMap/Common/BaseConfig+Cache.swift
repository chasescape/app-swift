//
//  BaseConfig+Cache.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/4/26.
//

import Foundation
import KeychainSwift

private let _keychain: KeychainSwift = {
    let kc = KeychainSwift()
    kc.synchronizable = false
    return kc
}()

extension BaseConfig{
    static func cacheServerMapKey(_ key: String){
        UserDefaults.standard.set(key, forKey: "ServerMapKey")
        UserDefaults.standard.synchronize()
    }
    
    static func getServerMapKey() -> String?{
        return UserDefaults.standard.string(forKey: "ServerMapKey")
    }
    
    static func addLaunchCount(){
        let count = UserDefaults.standard.integer(forKey: "LaunchCount")
        UserDefaults.standard.set(count + 1, forKey: "LaunchCount")
        UserDefaults.standard.synchronize()
    }
    
    static func getLaunchCount() -> Int{
        return UserDefaults.standard.integer(forKey: "LaunchCount")
    }
    
    static func cacheSubGuideHaveShow(){
        UserDefaults.standard.set(true, forKey: "SubGuideHaveShow")
        UserDefaults.standard.synchronize()
    }
    
    static func getSubGuideHaveShow() -> Bool{
        return UserDefaults.standard.bool(forKey: "SubGuideHaveShow")
    }
    
    static func cacheRateGoodHaveShow(){
        UserDefaults.standard.set(true, forKey: "RateGoodHaveShow")
        UserDefaults.standard.synchronize()
    }
    
    static func getRateGoodHaveShow() -> Bool{
        return UserDefaults.standard.bool(forKey: "RateGoodHaveShow")
    }
    
    static func zkFirstZoomLimit(){
        UserDefaults.standard.set(true, forKey: "ZKFirstZoomLimit")
        UserDefaults.standard.synchronize()
    }
    
    static func getZKFirstZoomLimit() -> Bool{
        return UserDefaults.standard.bool(forKey: "ZKFirstZoomLimit")
    }
    
    static func zkFirstMoveLimit(){
        UserDefaults.standard.set(true, forKey: "ZKFirstMoveLimit")
        UserDefaults.standard.synchronize()
    }
    
    static func getZKFirstMoveLimit() -> Bool{
        return UserDefaults.standard.bool(forKey: "ZKFirstMoveLimit")
    }
    
}
