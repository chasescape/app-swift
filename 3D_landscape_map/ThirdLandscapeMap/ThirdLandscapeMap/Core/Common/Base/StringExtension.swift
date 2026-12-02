//
//  StringExtension.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation
import CryptoSwift

extension String {
    
    /// AES加密
    /// - Parameters:
    ///   - key: 加密密钥
    ///   - iv: 初始化向量
    ///   - isSignature: 是否为签名加密
    /// - Returns: 加密后的字符串
    func sdk_aesEncrypt(key: String, iv: String, isSignature: Bool = false) -> Self {
        let aes = try? AES(key: key, iv: iv, padding: .pkcs5)
        let encrypted = try? aes?.encrypt(Array(self.utf8))
        if isSignature {
            let text = encrypted?.md5().toHexString() ?? ""
            return text
        } else {
            let text = encrypted?.toBase64()
            return text ?? ""
        }
    }
    
    /// AES解密
    /// - Parameters:
    ///   - key: 解密密钥
    ///   - iv: 初始化向量
    /// - Returns: 解密后的字符串
    func sdk_aesDecrypt(key: String, iv: String) -> Self {
        let aes = try? AES(key: key, iv: iv, padding: .pkcs5)
        guard let decrypted = try? aes?.decrypt(Array(base64: self)) else { return "" }
        let text = String(decoding: decrypted, as: UTF8.self)
        return text
    }
    
    /// 转换为Data
    /// - Returns: UTF-8编码的数据
    func sdk_toData() -> Data? {
        return self.data(using: .utf8)
    }
    
    /// 转换为字典
    /// - Parameter options: JSON序列化选项
    /// - Returns: 字典对象
    func sdk_toDictionary(options: JSONSerialization.ReadingOptions? = nil) -> [String: Any]? {
        return self.sdk_toData()?.sdk_toJSON(options: options) as? [String: Any]
    }
    
    /// URL安全编码
    /// - Returns: 编码后的字符串
    func sdk_urlEncode() -> String {
        var allowed = NSCharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "!*'\"();:@&=+$,/?%#[]% ")
        return self.addingPercentEncoding(withAllowedCharacters: allowed) ?? self
    }
    
    /// 转换为安全URL
    /// - Returns: URL对象
    func sdk_toSafeURL() -> URL? {
        let url = URL(string: self) ?? URL(string: self.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")
        return url
    }
}

