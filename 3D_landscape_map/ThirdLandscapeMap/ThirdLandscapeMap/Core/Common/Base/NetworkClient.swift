//
//  NetworkClient.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation
import Alamofire
import CryptoSwift

/// 网络请求客户端
class NetworkClient<T: Decodable> {
    
    // MARK: - 属性
    
    /// 基础URL
    var baseURL: String {
        return SDKCore.shared.domainURL()
    }
    
    // MARK: - 公开方法
    
    /// 发起网络请求
    /// - Parameters:
    ///   - method: HTTP方法
    ///   - endpoint: 请求端点
    ///   - parameters: 请求参数
    ///   - completion: 完成回调
    /// - Returns: 解码后的数据模型
    func execute(method: HTTPMethod = .post, 
                 endpointPath: String,
                 parameters: [String: Any]? = nil,
                 completion: (([String: Any]?) -> ())? = nil) async -> T? {
        
        let url = URL(string: baseURL)!
        let timestamp = "\(TimeHelper.currentMilliseconds())"
        let requestId = UUID().uuidString.replacingOccurrences(of: "-", with: "")
        
        let headerDict = buildHeaderDict(requestId: requestId,
                                        endpointPath: endpointPath,
                                        timestamp: timestamp,
                                        parameters: parameters,
                                        method: method)
        
        #if DEBUG
        print("📤 请求头参数[\(endpointPath)]: \(headerDict.sdk_jsonString())")
        #endif
        
        var headers = HTTPHeaders()
        headers.add(name: /*content-type*/"KWsCfnjc7O6oIPJDOQnEdQ==".dm_decrypt(), value: "application/json")
        headers.add(name: /*type*/"pDImgzkK3KaE0ZdwCYYITA==".dm_decrypt(), value: "ios")
        headers.add(name: /*Tool-Auth-wp*/"MZNsJ8D3gAIR9sC6MFIEOw==".dm_decrypt(),value: headerDict.sdk_jsonString()
                .sdk_aesEncrypt(key: SDKEnvironment.encryptionKey,
                                iv: SDKEnvironment.encryptionIV))
        
        #if DEBUG
        print("📤 请求头[\(endpointPath)]: \(headers.dictionary.sdk_jsonString())")
        print("📤 请求参数[\(endpointPath)]: \(parameters?.sdk_jsonString() ?? "")")
        #endif
        
        var bodyParams: [String: Any]?
        if let parameters = parameters, method != .get {
            bodyParams = buildBodyParams(parameters: parameters, timestamp: timestamp, requestId: requestId)
            
            #if DEBUG
            print("📤 请求体[\(endpointPath)]: \(bodyParams?.sdk_jsonString() ?? "")")
            #endif
        }
        
        let data = try? await AF.request(url,
                                         method: method,
                                         parameters: bodyParams,
                                         encoding: method == .get ? URLEncoding.default : JSONEncoding.default,
                                         headers: headers)
                                .serializingData()
                                .value
        
        guard let responseString = data?.sdk_toString() else {
            #if DEBUG
            print("📥 响应失败[\(endpointPath)]: 数据转换失败")
            #endif
            completion?(nil)
            return nil
        }
        
        guard let data = responseString.sdk_toData(),
              let jsonDict = data.sdk_toJSON() as? [String: Any] else {
            #if DEBUG
            print("📥 响应失败[\(endpointPath)]: JSON解析失败 - \(responseString)")
            #endif
            completion?(nil)
            return nil
        }
        
        let isSuccess = jsonDict[/*success*/"ZFEeSsRFprKzlT8QpcIvdQ==".dm_decrypt()] as? Bool ?? false
        guard let serverDataString = jsonDict[/*data*/"Bg+7bV2bplLRi0lYzxRDYg==".dm_decrypt()] as? String else {
            let customDict: [String: Any] = [/*code*/"mwP/4qvHdBFDNX8iN6w8ow==".dm_decrypt(): isSuccess, /*message*/"/1X3aXGW1vXnnvFUifsx1A==".dm_decrypt(): responseString]
            if isSuccess, let data = customDict.sdk_toData() {
                completion?(customDict)
                return try? JSONDecoder().decode(T.self, from: data)
            }
            #if DEBUG
            print("📥 响应失败[\(endpointPath)]: 服务器数据为空 - \(responseString)")
            #endif
            completion?(nil)
            return nil
        }
        
        let decryptedString = serverDataString.sdk_aesDecrypt(key: SDKEnvironment.signatureKey, 
                                                               iv: SDKEnvironment.signatureIV)
        var serverDataDict = decryptedString.sdk_toDictionary(options: .mutableContainers)
        let customKey = /*customDataKey*/"/A6qM0K/jPOCywOdkum9HA==".dm_decrypt()
        
        #if DEBUG
        print("📥 响应成功[\(endpointPath)]:\(isSuccess) : \(decryptedString)")
        #endif
        
        if serverDataDict == nil {
            if let array = decryptedString.sdk_toData()?.sdk_toJSON() as? NSArray {
                serverDataDict = [customKey: array]
            } else {
                serverDataDict = [:]
            }
        }
        
        if serverDataDict?.isEmpty ?? true {
            if decryptedString == /*false*/"9z8YqpDpNBtp/z/aXhQEUw==".dm_decrypt() {
                serverDataDict?[customKey] = false
            } else if decryptedString == /*true*/"O3WX4pnXE+1DUDQTQmgM5Q==".dm_decrypt() {
                serverDataDict?[customKey] = true
            }
        }
        
        if serverDataDict?.isEmpty ?? true {
            serverDataDict? = [/*code*/"mwP/4qvHdBFDNX8iN6w8ow==".dm_decrypt(): isSuccess, /*message*/"/1X3aXGW1vXnnvFUifsx1A==".dm_decrypt(): responseString]
        } else {
            serverDataDict?[/*code*/"mwP/4qvHdBFDNX8iN6w8ow==".dm_decrypt()] = isSuccess
        }
        
        guard let resultData = serverDataDict?.sdk_toData() else {
            let resultDict: [String: Any] = [/*code*/"mwP/4qvHdBFDNX8iN6w8ow==".dm_decrypt(): isSuccess, /*message*/"/1X3aXGW1vXnnvFUifsx1A==".dm_decrypt(): responseString]
            if isSuccess, let data = resultDict.sdk_toData() {
                completion?(resultDict)
                return try? JSONDecoder().decode(T.self, from: data)
            }
            #if DEBUG
            print("📥 响应失败[\(endpointPath)]: 数据转换失败 - \(responseString)")
            #endif
            completion?(nil)
            return nil
        }
        
        completion?(serverDataDict)
        return try? JSONDecoder().decode(T.self, from: resultData)
    }
    
    /// 构建请求头
    func buildHeader(endpointPath: String, parameters: [String: Any]? = nil, method: HTTPMethod) -> [String: Any] {
        let timestamp = "\(TimeHelper.currentMilliseconds())"
        let requestId = UUID().uuidString.replacingOccurrences(of: "-", with: "")
        let dict = buildHeaderDict(requestId: requestId, endpointPath: endpointPath, timestamp: timestamp, parameters: parameters, method: method)
        return dict
    }
    
    // MARK: - 私有方法
    
    /// 构建查询字符串
    private func buildQueryString(method: HTTPMethod, endpointPath: String, parameters: [String: Any]? = nil) -> String {
        guard method == .get else { return "" }
        guard let parameters = parameters else { return "" }
        guard !parameters.isEmpty else { return "" }
        return "?" + parameters.map { "\($0.key)=\($0.value)" }.joined(separator: "&")
    }
    
    /// 构建请求头字典
    private func buildHeaderDict(requestId: String, 
                                 endpointPath: String,
                                 timestamp: String,
                                 parameters: [String: Any]? = nil, 
                                 method: HTTPMethod) -> [String: Any] {
        let productId = SDKCore.shared.productId()
        let deviceId = SDKCore.shared.uniqueDeviceId()
        
        let signatureString = "prdId=\(productId)&" +
                             "deviceId=\(deviceId)&" +
                             "timestamp=\(timestamp)&" +
                             "key=\(SDKEnvironment.encryptionKey)"
        
        let dict: [String: Any] = [
            /*prdId*/"xthiY0sJ16Y6aqnIIpefmw==".dm_decrypt(): productId,
            /*deviceId*/"bos97cB1IDgnlxYp5ns8Dg==".dm_decrypt(): deviceId,
            /*version*/"drT64xnV5pwiTT6ZJsdqKg==".dm_decrypt(): "1.0.0",
            /*versionCode*/"JbTVvVoFhJ2VcmUGnuZyYg==".dm_decrypt(): "100",
            /*sysVersion*/"Posog7jJcmCt2Gtb7eZ8gA==".dm_decrypt(): UIDevice.current.systemVersion,
            /*phoneType*/"zYN/wsOG7eCKVwhoZk8NtA==".dm_decrypt(): SDKEnvironment.deviceIdentifier,
            /*brand*/"cY1SejLsY2sE/NaTY2iaBw==".dm_decrypt(): "iphone",
            /*qaid*/"hTENm0l1qAIvYBujPAE24w==".dm_decrypt(): SDKEnvironment.advertisingIdentifier,
            /*activityChannel*/"RliRGH/9mdv/pFAm9tvRjw==".dm_decrypt(): "61",
            /*currentChannel*/"8yuhkZj/0PgsOpCYFMz+Cg==".dm_decrypt(): "61",
            /*startFrom*/"bAb985arCwVucZTAZT9i1w==".dm_decrypt(): "index",
            /*appVersionCode*/"XCvwK4NQ9T1hONe/gSFUcA==".dm_decrypt(): SDKEnvironment.appVersionCode,
            /*platform*/"kYBilDCiJztyGS3+mgEoiQ==".dm_decrypt(): "ios",
            /*service*/"5/9CQUnQ/eNsIjHyq1533Q==".dm_decrypt(): requestId,
            /*timestamp*/"iIIXwfVQgQapagBz83glgQ==".dm_decrypt(): timestamp,
            /*appVersion*/"/VAFkC3CMghisQxKqSSRNg==".dm_decrypt(): SDKEnvironment.appVersion,
            /*packageName*/"yoyQb5Q+JtHXH8eTfA76+w==".dm_decrypt(): SDKEnvironment.bundleIdentifier,
            /*signature*/"92VHtnfVxpD08VvmQEDg0g==".dm_decrypt(): signatureString.sdk_urlEncode().md5(),
            /*requestPath*/"qxMZZF8oUAYDoMAeOccWug==".dm_decrypt(): endpointPath + buildQueryString(method: method, endpointPath: endpointPath, parameters: parameters),
            /*unimportantId*/"zvFQjD8lVeZhWlQSEnOiPQ==".dm_decrypt(): SDKEnvironment.digitalUnionId
        ]
        return dict
    }
    
    /// 构建请求体参数
    private func buildBodyParams(parameters: [String: Any], timestamp: String, requestId: String) -> [String: Any] {
        let dataString = parameters.sdk_jsonString()
        let encryptedData = dataString.sdk_aesEncrypt(key: SDKEnvironment.signatureKey,
                                                      iv: SDKEnvironment.signatureIV)
        
        let deviceId = SDKCore.shared.uniqueDeviceId()
        let productId = SDKCore.shared.productId()
        
        let signatureString = "deviceId=\(deviceId)&" +
                             "prdId=\(productId)&" +
                             "timestamp=\(timestamp)&" +
                             "uuid=\(requestId)&ver=1&" +
                             "data=\(encryptedData)"
        
        var bodyParams: [String: Any] = [:]
        bodyParams[/*ver*/"xESrrYS6uX8nRG3HzP/G2A==".dm_decrypt()] = "1"
        bodyParams[/*uuid*/"bnxXQd6KVtshvOYvmg9tWA==".dm_decrypt()] = requestId
        bodyParams[/*timestamp*/"iIIXwfVQgQapagBz83glgQ==".dm_decrypt()] = timestamp
        bodyParams[/*data*/"Bg+7bV2bplLRi0lYzxRDYg==".dm_decrypt()] = encryptedData
        bodyParams[/*signature*/"92VHtnfVxpD08VvmQEDg0g==".dm_decrypt()] = signatureString.sdk_aesEncrypt(key: SDKEnvironment.signatureKey,
                                                                  iv: SDKEnvironment.signatureIV,
                                                                  isSignature: true)
        
        return bodyParams
    }
}

