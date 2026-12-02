//
//  AnalyticsEventType.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation

/// 分析事件类型
enum AnalyticsEventType: String, CaseIterable {
    
    /// 应用启动
    case launch
    
    /// 应用活动
    case activity
    
    /// 应用购买
    case purchase
    
    /// SDK心跳
    case heartbeat
    
    /// 事件描述
    var description: String {
        switch self {
        case .launch:
            return /*应用启动*/"kJW82tJibEKl6EBLw2M/dg==".dm_decrypt()
        case .activity:
            return /*应用活动*/"CyGYintqtSQyxxcML7TeLg==".dm_decrypt()
        case .purchase:
            return /*应用购买*/"dNC4eUeSCqbRuOAf60xu4g==".dm_decrypt()
        case .heartbeat:
            return /*SDK心跳*/"EWJAwxSm7BnRZxp7gq798w==".dm_decrypt()
        }
    }
    
    var rawValue: String {
        switch self {
        case .launch:
            return /*$AppStart*/"XWxaNXDHe/BvAnfeNMIfOA==".dm_decrypt()
        case .activity:
            return /*app_activity*/"VX+5X6PemyIdEwNQSP+oPw==".dm_decrypt()
        case .purchase:
            return /*app_purchase*/"13hm42wZvZlYJNlu/voqAQ==".dm_decrypt()
        case .heartbeat:
            return /*sdk_heartbeat*/"oI9O7e8d4Fk2sUQh1bYKAg==".dm_decrypt()
        }
    }
    
    /// 是否为系统事件
    var isSystemEvent: Bool {
        return self == .launch || self == .heartbeat
    }
}

