//
//  Debug+Extensions.swift
//  ThirdLandscapeMap
//
//  Created by Debug Team on 1/13/26.
//

import Foundation
import UIKit

// MARK: - Debug快捷访问

/// 快捷访问Debug设置管理器
var DebugSettings: DebugSettingsManager {
    return DebugSettingsManager.shared
}

// MARK: - Debug日志扩展

/// Debug日志级别
enum DebugLogLevel: String {
    case verbose = "🔍"
    case info = "ℹ️"
    case warning = "⚠️"
    case error = "❌"
    case success = "✅"
}

/// Debug日志工具
struct DebugLogger {
    
    /// 打印Debug日志
    /// - Parameters:
    ///   - message: 日志消息
    ///   - level: 日志级别
    ///   - file: 文件名
    ///   - function: 函数名
    ///   - line: 行号
    static func log(_ message: Any,
                   level: DebugLogLevel = .info,
                   file: String = #file,
                   function: String = #function,
                   line: Int = #line) {
        #if DEBUG
        let fileName = (file as NSString).lastPathComponent
        let timestamp = DateFormatter.localizedString(from: Date(),
                                                     dateStyle: .none,
                                                     timeStyle: .medium)
        print("\(level.rawValue) [\(timestamp)] [\(fileName):\(line)] \(function) - \(message)")
        #endif
    }
    
    /// 打印详细信息
    static func verbose(_ message: Any,
                       file: String = #file,
                       function: String = #function,
                       line: Int = #line) {
        log(message, level: .verbose, file: file, function: function, line: line)
    }
    
    /// 打印信息
    static func info(_ message: Any,
                    file: String = #file,
                    function: String = #function,
                    line: Int = #line) {
        log(message, level: .info, file: file, function: function, line: line)
    }
    
    /// 打印警告
    static func warning(_ message: Any,
                       file: String = #file,
                       function: String = #function,
                       line: Int = #line) {
        log(message, level: .warning, file: file, function: function, line: line)
    }
    
    /// 打印错误
    static func error(_ message: Any,
                     file: String = #file,
                     function: String = #function,
                     line: Int = #line) {
        log(message, level: .error, file: file, function: function, line: line)
    }
    
    /// 打印成功
    static func success(_ message: Any,
                       file: String = #file,
                       function: String = #function,
                       line: Int = #line) {
        log(message, level: .success, file: file, function: function, line: line)
    }
}

// MARK: - UIViewController扩展（快速进入Debug页面）

extension UIViewController {
    
    /// 显示Debug设置页面
    /// - Parameter animated: 是否动画
    func showDebugSettings(animated: Bool = true) {
        #if DEBUG
        let debugVC = DebugSettingsViewController()
        navigationController?.pushViewController(debugVC, animated: animated)
        #endif
    }
    
    /// 添加Debug手势（三指三次点击）
    func addDebugGesture() {
        #if DEBUG
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleDebugGesture))
        tapGesture.numberOfTapsRequired = 3
        tapGesture.numberOfTouchesRequired = 3
        view.addGestureRecognizer(tapGesture)
        #endif
    }
    
    @objc private func handleDebugGesture() {
        showDebugSettings()
    }
}

// MARK: - Debug条件判断扩展

extension DebugSettingsManager {
    
    /// 是否应该显示某个功能（考虑会员状态）
    /// - Parameter requiresMembership: 是否需要会员
    /// - Returns: 是否显示
    func shouldShowFeature(requiresMembership: Bool) -> Bool {
        if isMember ?? MemberManager.shared.isMember {
            return true
        }
        return !requiresMembership
    }
}

// MARK: - 网络请求Debug扩展

extension Dictionary where Key == String, Value == Any {
    
    /// 添加Debug参数
    /// - Returns: 添加了Debug参数的字典
    func withDebugParameters() -> [String: Any] {
        #if DEBUG
        var params = self
        let manager = DebugSettingsManager.shared
        
        // 添加Debug标识
        params["debug_mode"] = true
        params["debug_member"] = manager.isMember
        
        return params
        #else
        return self
        #endif
    }
}

// MARK: - Debug性能监控

class DebugPerformanceMonitor {
    
    private static var startTimes: [String: Date] = [:]
    
    /// 开始监控
    /// - Parameter identifier: 标识符
    static func start(_ identifier: String) {
        #if DEBUG
        startTimes[identifier] = Date()
        DebugLogger.verbose("⏱ 开始监控: \(identifier)")
        #endif
    }
    
    /// 结束监控并打印耗时
    /// - Parameter identifier: 标识符
    static func end(_ identifier: String) {
        #if DEBUG
        guard let startTime = startTimes[identifier] else {
            DebugLogger.warning("未找到监控起点: \(identifier)")
            return
        }
        
        let duration = Date().timeIntervalSince(startTime)
        let durationMs = String(format: "%.2f", duration * 1000)
        DebugLogger.success("⏱ \(identifier) 耗时: \(durationMs)ms")
        
        startTimes.removeValue(forKey: identifier)
        #endif
    }
    
    /// 测量代码块执行时间
    /// - Parameters:
    ///   - identifier: 标识符
    ///   - block: 要执行的代码块
    static func measure(_ identifier: String, block: () -> Void) {
        #if DEBUG
        let startTime = Date()
        block()
        let duration = Date().timeIntervalSince(startTime)
        let durationMs = String(format: "%.2f", duration * 1000)
        DebugLogger.success("⏱ \(identifier) 耗时: \(durationMs)ms")
        #else
        block()
        #endif
    }
    
    /// 测量异步代码块执行时间
    /// - Parameters:
    ///   - identifier: 标识符
    ///   - block: 要执行的异步代码块
    static func measureAsync(_ identifier: String, block: @escaping () async -> Void) async {
        #if DEBUG
        let startTime = Date()
        await block()
        let duration = Date().timeIntervalSince(startTime)
        let durationMs = String(format: "%.2f", duration * 1000)
        DebugLogger.success("⏱ \(identifier) 耗时: \(durationMs)ms")
        #else
        await block()
        #endif
    }
}

// MARK: - Debug内存监控

class DebugMemoryMonitor {
    
    /// 获取当前内存使用情况（MB）
    static var currentMemoryUsage: Double {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size) / 4
        
        let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_,
                         task_flavor_t(MACH_TASK_BASIC_INFO),
                         $0,
                         &count)
            }
        }
        
        if kerr == KERN_SUCCESS {
            let usedMemory = Double(info.resident_size) / 1024.0 / 1024.0
            return usedMemory
        }
        
        return 0
    }
    
    /// 打印当前内存使用情况
    static func printMemoryUsage(tag: String = "") {
        #if DEBUG
        let memory = String(format: "%.2f", currentMemoryUsage)
        DebugLogger.info("💾 内存使用 \(tag.isEmpty ? "" : "[\(tag)]"): \(memory) MB")
        #endif
    }
}

// MARK: - Debug快捷宏

/// Debug打印（仅在Debug模式下打印）
func DLog(_ items: Any..., separator: String = " ", terminator: String = "\n") {
    #if DEBUG
    print(items, separator: separator, terminator: terminator)
    #endif
}

/// Debug警告打印
func DWarn(_ items: Any...) {
    #if DEBUG
    DebugLogger.warning(items)
    #endif
}

/// Debug错误打印
func DError(_ items: Any...) {
    #if DEBUG
    DebugLogger.error(items)
    #endif
}

/// Debug成功打印
func DSuccess(_ items: Any...) {
    #if DEBUG
    DebugLogger.success(items)
    #endif
}

