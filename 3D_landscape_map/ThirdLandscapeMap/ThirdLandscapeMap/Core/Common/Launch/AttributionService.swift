//
//  AttributionService.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation

/// 归因服务
class AttributionService {
    
    /// 获取用户登录和归因数据
    /// - Parameter parameters: 请求参数
    /// - Returns: 用户登录归因模型
    static func fetchLoginAttribution(parameters: [String: Any]) async -> UserLoginAttributionModel? {
        let result = await NetworkService<UserLoginAttributionModel>.execute(endpoint: .attribution, parameters: parameters)
        return result
    }
}

