//
//  NetworkMonitor.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation
import Alamofire

// MARK: - 网络状态

/// 网络连接状态枚举
enum NetworkConnectionStatus {
    /// 未知
    case unknown
    /// 不可达
    case notReachable
    /// 通过WiFi可达
    case reachableViaWiFi
    /// 通过蜂窝网络可达
    case reachableViaCellular
    
    /// 是否可达
    var isReachable: Bool {
        switch self {
        case .reachableViaWiFi, .reachableViaCellular:
            return true
        case .unknown, .notReachable:
            return false
        }
    }
    
    /// 状态描述
    var description: String {
        switch self {
        case .unknown: return /*未知*/"CDWMtd40ByvKhI6RGEEa3Q==".dm_decrypt()
        case .notReachable: return /*不可达*/"ZRCb7H8fduIFK3fBUWwyig==".dm_decrypt()
        case .reachableViaWiFi: return /*WiFi*/"DaXr4KXT7Zw9bkF7zMZmTQ==".dm_decrypt()
        case .reachableViaCellular: return /*蜂窝网络*/"eGzg94QYrqGeD4tRmKapyA==".dm_decrypt()
        }
    }
}

// MARK: - 网络监控配置

/// 网络监控配置
struct NetworkMonitorConfiguration {
    /// 检测主机地址
    let checkHost: String
    /// 超时时间
    let timeout: TimeInterval
    /// 是否启用调试日志
    let enableDebugLog: Bool
    
    /// 默认配置
    static let `default` = NetworkMonitorConfiguration(
        checkHost: /*https://www.baidu.com*/"GueBIh6Q4VjuGPRSxCK2byZapZMzm9UjBQn4MJh7OEY=".dm_decrypt(),
        timeout: 30.0,
        enableDebugLog: false
    )
}

// MARK: - 网络状态监听器协议

/// 网络状态监听器协议
protocol NetworkStatusListener: AnyObject {
    /// 网络状态变化回调
    /// - Parameter status: 新的网络状态
    func networkStatusDidChange(_ status: NetworkConnectionStatus)
}

// MARK: - 网络监控器

/// 网络监控器
/// 负责监控网络连接状态
///
/// 功能特性：
/// - 实时网络状态监控
/// - 等待网络可用
/// - 支持多监听器
/// - 线程安全（使用 DispatchQueue）
///
/// 使用示例：
/// ```swift
/// // 等待网络可用
/// let isConnected = await NetworkMonitor.shared.waitForConnection()
///
/// // 获取当前状态
/// let status = NetworkMonitor.shared.currentStatus
/// ```
class NetworkMonitor {
    
    // MARK: - 单例
    
    static let shared = NetworkMonitor()
    
    // MARK: - 配置
    
    /// 配置信息
    private let configuration: NetworkMonitorConfiguration
    
    // MARK: - 线程安全队列
    
    /// 串行队列，用于保证数据访问的线程安全
    private let syncQueue = DispatchQueue(label: "com.sdk.network.monitor", qos: .utility)
    
    // MARK: - 私有属性
    
    /// 网络可达性管理器
    private var reachabilityManager: NetworkReachabilityManager?
    
    /// 当前网络状态
    private var _currentStatus: NetworkConnectionStatus = .unknown
    
    /// 是否正在监听
    private var isListening = false
    
    /// 等待连接的 continuation 列表
    private var waitingContinuations: [CheckedContinuation<Bool, Never>] = []
    
    /// 监听器列表（弱引用）
    private var listeners: [WeakListener] = []
    
    // MARK: - 公开属性
    
    /// 当前网络状态
    var currentStatus: NetworkConnectionStatus {
        return syncQueue.sync { _currentStatus }
    }
    
    /// 是否可达
    var isReachable: Bool {
        return currentStatus.isReachable
    }
    
    // MARK: - 初始化
    
    /// 使用默认配置初始化
    private convenience init() {
        self.init(configuration: .default)
    }
    
    /// 使用自定义配置初始化
    /// - Parameter configuration: 网络监控配置
    init(configuration: NetworkMonitorConfiguration) {
        self.configuration = configuration
        setupReachabilityManager()
    }
    
    deinit {
        stopMonitoring()
    }
    
    // MARK: - 公开方法 - 监控管理
    
    /// 开始监控网络状态
    func startMonitoring() {
        syncQueue.sync {
            guard !isListening else {
                logDebug("⚠️ 网络监控已在运行中")
                return
            }
            
            reachabilityManager?.startListening(onUpdatePerforming: { [weak self] status in
                self?.handleNetworkStatusChange(status)
            })
            
            isListening = true
            logDebug("✅ 网络监控已启动")
        }
    }
    
    /// 停止监控网络状态
    func stopMonitoring() {
        syncQueue.sync {
            guard isListening else { return }
            
            reachabilityManager?.stopListening()
            isListening = false
            logDebug("🛑 网络监控已停止")
        }
    }
    
    /// 等待网络可用
    /// - Parameter timeout: 超时时间（默认使用配置中的超时时间）
    /// - Returns: 网络是否可用
    func waitForConnection(timeout: TimeInterval? = nil) async -> Bool {
        // 如果当前已经可达，直接返回
        if isReachable {
            logDebug("✅ 网络已可用，无需等待")
            return true
        }
        
        // 确保监控已启动
        startMonitoring()
        
        let timeoutValue = timeout ?? configuration.timeout
        
        return await withTaskGroup(of: Bool.self) { group in
            // 任务1: 等待网络连接
            group.addTask {
                await withCheckedContinuation { continuation in
                    self.syncQueue.sync {
                        // 再次检查状态（可能在等待期间已连接）
                        if self._currentStatus.isReachable {
                            continuation.resume(returning: true)
                        } else {
                            self.waitingContinuations.append(continuation)
                            self.logDebug("⏳ 等待网络连接...")
                        }
                    }
                }
            }
            
            // 任务2: 超时控制
            group.addTask {
                try? await Task.sleep(nanoseconds: UInt64(timeoutValue * 1_000_000_000))
                self.logDebug("⏰ 等待网络超时")
                return false
            }
            
            // 返回第一个完成的结果
            if let result = await group.next() {
                group.cancelAll()
                return result
            }
            
            return false
        }
    }
    
    /// 监控网络连接（回调方式）
    /// - Parameter completion: 完成回调
    func monitorConnection(completion: @escaping (Bool) -> Void) {
        startMonitoring()
        
        // 如果当前已可达，立即回调
        if isReachable {
            completion(true)
            return
        }
        
        // 添加一次性监听器
        let listener = OneShotListener(completion: completion)
        addListener(listener)
    }
    
    // MARK: - 公开方法 - 监听器管理
    
    /// 添加监听器
    /// - Parameter listener: 监听器
    func addListener(_ listener: NetworkStatusListener) {
        syncQueue.sync {
            // 清理已释放的监听器
            listeners.removeAll { $0.listener == nil }
            
            // 添加新监听器
            listeners.append(WeakListener(listener: listener))
            logDebug("➕ 添加监听器，当前监听器数量: \(listeners.count)")
        }
    }
    
    /// 移除监听器
    /// - Parameter listener: 监听器
    func removeListener(_ listener: NetworkStatusListener) {
        syncQueue.sync {
            listeners.removeAll { $0.listener === listener }
            logDebug("➖ 移除监听器，当前监听器数量: \(listeners.count)")
        }
    }
    
    /// 移除所有监听器
    func removeAllListeners() {
        syncQueue.sync {
            listeners.removeAll()
            logDebug("🗑️ 已移除所有监听器")
        }
    }
    
    // MARK: - 私有方法 - 初始化
    
    /// 设置可达性管理器
    private func setupReachabilityManager() {
        reachabilityManager = NetworkReachabilityManager(host: configuration.checkHost)
        
        if reachabilityManager == nil {
            logDebug("❌ 无法创建网络可达性管理器")
        } else {
            logDebug("✅ 网络可达性管理器已创建")
        }
    }
    
    // MARK: - 私有方法 - 状态处理
    
    /// 处理网络状态变化
    /// - Parameter status: Alamofire 网络状态
    private func handleNetworkStatusChange(_ status: NetworkReachabilityManager.NetworkReachabilityStatus) {
        let newStatus = convertStatus(status)
        
        syncQueue.sync {
            let oldStatus = _currentStatus
            _currentStatus = newStatus
            
            logDebug("📡 网络状态变化: \(oldStatus.description) -> \(newStatus.description)")
            
            // 如果网络变为可达，恢复所有等待的 continuation
            if newStatus.isReachable {
                resumeWaitingContinuations()
            }
            
            // 通知所有监听器
            notifyListeners(newStatus)
        }
    }
    
    /// 转换网络状态
    /// - Parameter status: Alamofire 网络状态
    /// - Returns: 自定义网络状态
    private func convertStatus(_ status: NetworkReachabilityManager.NetworkReachabilityStatus) -> NetworkConnectionStatus {
        switch status {
        case .unknown:
            return .unknown
        case .notReachable:
            return .notReachable
        case .reachable(let connectionType):
            switch connectionType {
            case .ethernetOrWiFi:
                return .reachableViaWiFi
            case .cellular:
                return .reachableViaCellular
            }
        }
    }
    
    /// 恢复所有等待的 continuation
    private func resumeWaitingContinuations() {
        guard !waitingContinuations.isEmpty else { return }
        
        logDebug("✅ 网络已连接，恢复 \(waitingContinuations.count) 个等待任务")
        
        for continuation in waitingContinuations {
            continuation.resume(returning: true)
        }
        
        waitingContinuations.removeAll()
    }
    
    /// 通知所有监听器
    /// - Parameter status: 新的网络状态
    private func notifyListeners(_ status: NetworkConnectionStatus) {
        // 清理已释放的监听器
        listeners.removeAll { $0.listener == nil }
        
        // 通知所有监听器
        for weakListener in listeners {
            if let listener = weakListener.listener {
                DispatchQueue.main.async {
                    listener.networkStatusDidChange(status)
                }
            }
        }
    }
    
    // MARK: - 私有方法 - 日志
    
    /// 调试日志
    /// - Parameter message: 日志消息
    private func logDebug(_ message: String) {
        #if DEBUG
        if configuration.enableDebugLog {
            print("🌐 NetworkMonitor: \(message)")
        }
        #endif
    }
}

// MARK: - 弱引用监听器包装

/// 弱引用监听器包装
private class WeakListener {
    weak var listener: NetworkStatusListener?
    
    init(listener: NetworkStatusListener) {
        self.listener = listener
    }
}

// MARK: - 一次性监听器

/// 一次性监听器（用于回调方式）
private class OneShotListener: NetworkStatusListener {
    private let completion: (Bool) -> Void
    private var hasInvoked = false
    
    init(completion: @escaping (Bool) -> Void) {
        self.completion = completion
    }
    
    func networkStatusDidChange(_ status: NetworkConnectionStatus) {
        guard !hasInvoked, status.isReachable else { return }
        hasInvoked = true
        completion(true)
    }
}

// MARK: - 便捷扩展

extension NetworkMonitor {
    
    /// 检查网络是否可用（快速检查，不等待）
    /// - Returns: 是否可用
    static func checkConnectivity() -> Bool {
        return shared.isReachable
    }
    
    /// 等待网络可用（静态方法）
    /// - Parameter timeout: 超时时间
    /// - Returns: 网络是否可用
    static func waitForNetwork(timeout: TimeInterval? = nil) async -> Bool {
        return await shared.waitForConnection(timeout: timeout)
    }
}

// MARK: - 调试支持

#if DEBUG
extension NetworkMonitor {
    
    /// 打印网络状态
    func printStatus() {
        let status = currentStatus
        let listening = syncQueue.sync { isListening }
        let listenerCount = syncQueue.sync { listeners.count }
        let waitingCount = syncQueue.sync { waitingContinuations.count }
        
        print("""
        🌐 NetworkMonitor 状态:
        - 当前状态: \(status.description)
        - 是否可达: \(status.isReachable ? "是" : "否")
        - 正在监听: \(listening ? "是" : "否")
        - 监听器数量: \(listenerCount)
        - 等待任务数量: \(waitingCount)
        - 检测主机: \(configuration.checkHost)
        """)
    }
    
    /// 获取详细信息字典
    func getDetailedInfo() -> [String: Any] {
        let status = currentStatus
        let listening = syncQueue.sync { isListening }
        let listenerCount = syncQueue.sync { listeners.count }
        let waitingCount = syncQueue.sync { waitingContinuations.count }
        
        return [
            /*status*/"36ZbrE0EfsVpFsv48lGJsA==".dm_decrypt(): status.description,
            /*isReachable*/"Vwrycb1WsBMgJwVbOx9AVA==".dm_decrypt(): status.isReachable,
            /*isListening*/"CNDwUkVjx2lgI8v6z4/e6A==".dm_decrypt(): listening,
            /*listenerCount*/"8wjEdpxbpjUN5s1RdasBiw==".dm_decrypt(): listenerCount,
            /*waitingCount*/"tCr4CVzBi+0RdJuNtLS6jw==".dm_decrypt(): waitingCount,
            /*checkHost*/"WkLYje3/zNBrYqO2lT8qfg==".dm_decrypt(): configuration.checkHost
        ]
    }
}
#endif
