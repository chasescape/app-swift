//
//  Debug.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/30/25.
//

import Foundation

struct Debug{
    static var isRelease: Bool{
        let bundleId = Bundle.main.bundleIdentifier ?? ""
        let releaseId = "com.assimil.denou"
        return bundleId == releaseId
    }
    
    static var isDebug: Bool{
        return !isRelease
    }
}

func TLLog(_ items: Any..., separator: String = " ", terminator: String = "\n"){
    #if DEBUG
    print(items, separator: separator, terminator: terminator)
    #endif
}
