//
//  DataExtension.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation

extension Data {
    
    /// 转换为字符串
    /// - Returns: UTF-8编码的字符串
    func sdk_toString() -> String? {
        return String(data: self, encoding: .utf8)
    }
    
    /// 转换为JSON对象
    /// - Parameter options: JSON序列化选项
    /// - Returns: JSON对象
    func sdk_toJSON(options: JSONSerialization.ReadingOptions? = nil) -> Any? {
        if let options = options {
            return try? JSONSerialization.jsonObject(with: self, options: options)
        }
        return try? JSONSerialization.jsonObject(with: self)
    }
}

