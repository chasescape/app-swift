//
//  SDKCoreService.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/31/25.
//

import Foundation
import Alamofire

class SDKCoreService<T: Decodable>  {
    /// 网络请求
    /// - Parameters:
    ///   - method: HTTP方法
    ///   - path: 路径
    ///   - parameters: 参数
    static func request(method: HTTPMethod = .post,
                        path: String,
                        parameters: [String: Any]? = nil) async -> T? {
        return await NetworkClient<T>().execute(method: method, endpointPath: path, parameters: parameters)
    }
}

class SDKCoreOriService {
    /// 网络请求
    /// - Parameters:
    ///   - method: HTTP方法
    ///   - path: 路径
    ///   - parameters: 参数
    static func request(method: HTTPMethod = .post,
                        path: String,
                        parameters: [String: Any]? = nil) async -> Any? {
        return await RawNetworkService.execute(method: method, endpointPath: path, parameters: parameters)
    }
}
