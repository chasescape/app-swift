//
//  BaseConfig.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/30/25.
//

import Foundation

class BaseConfig{
    
    static var serviceDomainURLString: String{
        guard Debug.isDebug else{
            return /*https://app.sakuramile.com*/"qiFIkUH/O4Tvoe5j+6YB+C19AvO6JB3Vxfuwr7GW6EQ=".dm_decrypt()
        }
        return /*https://iostesthuyitool.jidiandian.cn*/"Xdi/406+Yhq+UTwM6d6nN292om8ZYyt9Ynd8TfM+8AfIgFlwUEkjDhXoNu8rrqz3".dm_decrypt()
    }
    
    static var servicePrdId: String{
        return Debug.isDebug ? "129011" : "129010"
    }
    
    static var serviceRequestTag: String{
        return "landscape_request_id"
    }
    
    static var userProtocolURLStr: String{
        return /*https://docs.qq.com/doc/DWFpQZFpJQUJvSnVm*/"4jXhJl8T3xDj8pKVyMwjgZpvK9jlxjeB+xqJEd/v+flv/HrR3sUpwS6YeZXrQ5/+".dm_decrypt()
    }
    
    static var userPrivacyURLStr: String{
        return /*https://docs.qq.com/doc/DWHRMaHNCVXhHaUdO*/"4jXhJl8T3xDj8pKVyMwjgbAYQ2QuRkaJJd/77dN7NsPDpnlDk0PPL5TDxKq4T14G".dm_decrypt()
    }
    
    static var memberServiceURLStr: String{
        return /*https://docs.qq.com/doc/DWHRCSHBQY3J6R0dq*/"4jXhJl8T3xDj8pKVyMwjgbUIvaUIcFUOo1XZhWugzVcZZKTnWASYUc3ubx/JFPjk".dm_decrypt()
    }
    
    static var memberAutoURLStr: String{
        return /*https://docs.qq.com/doc/DWHBIWGhMYkJjdGZT*/"4jXhJl8T3xDj8pKVyMwjgal5zko3X5vkVuWJZJLO8pWd/vs4rH1awWyFkrGMjfGa".dm_decrypt()
    }
    
    static var serverURLString: String{
        return SDKCore.shared.feedbackURLString()
    }
    
    static var appVersion: String {
        let infoDict = Bundle.main.infoDictionary!
        let version = infoDict["CFBundleShortVersionString"] as! String
        return version
    }
}
