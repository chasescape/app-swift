//
//  TimeHelper.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation

/// 时间辅助工具
class TimeHelper {
    
    /// 获取当前毫秒级时间戳
    /// - Returns: 13位毫秒时间戳
    static func currentMilliseconds() -> Int64 {
        return Int64(Date().timeIntervalSince1970 * 1000)
    }
    
    /// 获取当前秒级时间戳
    /// - Returns: 10位秒级时间戳
    static func currentSeconds() -> Int64 {
        return Int64(Date().timeIntervalSince1970)
    }
}

