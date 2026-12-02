//
//  PAGMAppInfo.swift
//  TicketEase
//
//  Created by xuuuuuu on 2025/7/24.
//

import UIKit

class PAGMAppInfo: NSObject {
    static var versionName:String {
        let infoDictionary = Bundle.main.infoDictionary!
        let majorVersion = infoDictionary["CFBundleShortVersionString"]
        return majorVersion as! String
    }

    
    static var versionCode: String {
        get {
            var version = versionName
            version = version.replacingOccurrences(of: ".", with: "")
            return version
        }
    }
}
