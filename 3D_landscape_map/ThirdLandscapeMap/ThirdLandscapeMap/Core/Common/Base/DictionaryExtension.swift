//
//  DictionaryExtension.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation

extension Dictionary {
    
    /// 转换为JSON字符串
    /// - Parameter pretty: 是否格式化输出
    /// - Returns: JSON字符串
    func sdk_jsonString(pretty: Bool = false) -> String {
        let options = pretty ? JSONSerialization.WritingOptions.prettyPrinted : JSONSerialization.WritingOptions()
        guard let data = try? JSONSerialization.data(withJSONObject: self, options: options) else { return "" }
        return String(data: data, encoding: .utf8) ?? ""
    }
    
    /// 转换为Data
    /// - Returns: JSON数据
    func sdk_toData() -> Data? {
        return try? JSONSerialization.data(withJSONObject: self, options: [])
    }
    
    /// 字典合并操作符
    /// - Parameters:
    ///   - lhs: 左操作数
    ///   - rhs: 右操作数
    /// - Returns: 合并后的字典
    static func + (lhs: Dictionary, rhs: Dictionary) -> Dictionary {
        return lhs.merging(rhs) { _, new in new }
    }
}

