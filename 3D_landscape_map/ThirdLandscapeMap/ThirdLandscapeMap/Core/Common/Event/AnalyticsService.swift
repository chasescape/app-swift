//
//  AnalyticsService.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation

/// 分析事件服务
class AnalyticsService {
    
    /// 批量上传统计事件
    /// - Parameter parameters: 事件参数
    /// - Returns: 服务器响应模型
    static func uploadBatch(parameters: [String: Any]) async -> ServerResponseModel? {
        let result = await NetworkService<ServerResponseModel>.execute(endpoint: .uploadAnalyticsBatch, parameters: parameters)
        return result
    }
    
    /// 上传行为事件
    /// - Parameter parameters: 事件参数
    /// - Returns: 服务器响应模型
    static func uploadBehavior(parameters: [String: Any]) async -> ServerResponseModel? {
        let result = await NetworkService<ServerResponseModel>.execute(endpoint: .uploadBehavior, parameters: parameters)
        return result
    }
}

