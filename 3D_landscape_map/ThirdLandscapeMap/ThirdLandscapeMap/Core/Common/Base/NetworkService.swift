//
//  NetworkService.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation
import Alamofire

/// 网络服务管理器
class NetworkService<T: Decodable> {
    
    /// 执行网络请求
    /// - Parameters:
    ///   - method: HTTP方法
    ///   - endpoint: API端点
    ///   - parameters: 请求参数
    /// - Returns: 解码后的数据模型
    static func execute(method: HTTPMethod = .post,
                       endpoint: APIEndpoint,
                       parameters: [String: Any]? = nil) async -> T? {
        return await NetworkClient<T>().execute(method: method, endpointPath: endpoint.rawValue, parameters: parameters)
    }
}

/// 原始响应网络服务
class RawNetworkService {
    
    /// 执行网络请求并返回原始字典
    /// - Parameters:
    ///   - method: HTTP方法
    ///   - endpoint: API端点
    ///   - parameters: 请求参数
    /// - Returns: 原始响应字典
    static func execute(method: HTTPMethod = .post,
                       endpointPath: String,
                       parameters: [String: Any]? = nil) async -> [String: Any]? {
        struct EmptyModel: Codable {}
        return await withCheckedContinuation { continuation in
            Task {
                let _ = await NetworkClient<EmptyModel>().execute(method: method, endpointPath: endpointPath, parameters: parameters) { response in
                    continuation.resume(returning: response)
                }
            }
        }
    }
}

