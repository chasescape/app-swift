//
//  BackgroundTimer.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation

// MARK: - 定时器状态

/// 定时器状态枚举
enum TimerState {
    /// 未启动
    case idle
    /// 运行中
    case running
    /// 已暂停
    case suspended
    /// 已取消
    case cancelled
    
    var description: String {
        switch self {
        case .idle:
            return /*未启动*/"rAUyo/pLqzlT1GI1A0OE5A==".dm_decrypt()
        case .running:
            return /*运行中*/"hRfyK9pdeCs7XzwEEGQ0qg==".dm_decrypt()
        case .suspended:
            return /*已暂停*/"ToXfo9yToWfBagKbxzzrTA==".dm_decrypt()
        case .cancelled:
            return /*已取消*/"br7w6rgPPQuUGi8jXLY8CA==".dm_decrypt()
        }
    }
}

// MARK: - 定时器配置

/// 定时器配置
struct TimerConfiguration {
    /// 队列标签
    let queueLabel: String
    /// 队列服务质量
    let qos: DispatchQoS
    /// 时间间隔
    let interval: TimeInterval
    /// 是否立即触发
    let fireImmediately: Bool
    /// 时间容差（用于节能）
    let leeway: DispatchTimeInterval
    
    /// 默认配置
    static let `default` = TimerConfiguration(
        queueLabel: "com.sdk.background.timer",
        qos: .background,
        interval: 1.0,
        fireImmediately: false,
        leeway: .milliseconds(100)
    )
    
    /// 创建配置
    /// - Parameters:
    ///   - queueLabel: 队列标签
    ///   - qos: 队列服务质量
    ///   - interval: 时间间隔
    ///   - fireImmediately: 是否立即触发
    ///   - leeway: 时间容差
    init(queueLabel: String = "com.sdk.background.timer",
         qos: DispatchQoS = .background,
         interval: TimeInterval = 1.0,
         fireImmediately: Bool = false,
         leeway: DispatchTimeInterval = .milliseconds(100)) {
        self.queueLabel = queueLabel
        self.qos = qos
        self.interval = interval
        self.fireImmediately = fireImmediately
        self.leeway = leeway
    }
}

// MARK: - 定时器协议

/// 定时器协议
protocol Timer: AnyObject {
    /// 定时器状态
    var state: TimerState { get }
    
    /// 启动定时器
    /// - Parameters:
    ///   - interval: 时间间隔
    ///   - handler: 触发回调
    func schedule(interval: TimeInterval, handler: @escaping () -> Void)
    
    /// 取消定时器
    func cancel()
    
    /// 暂停定时器
    func suspend()
    
    /// 恢复定时器
    func resume()
}

// MARK: - 后台定时器

/// 后台定时器
/// 基于 GCD 的后台定时器，支持暂停、恢复和重新调度
///
/// 特性：
/// - 线程安全
/// - 支持暂停/恢复
/// - 自动内存管理
/// - 可配置的服务质量
/// - 节能优化（leeway）
///
/// 使用示例：
/// ```swift
/// let timer = BackgroundTimer(queueLabel: "com.app.timer")
/// timer.schedule(interval: 5.0) {
///     print("定时器触发")
/// }
/// ```
class BackgroundTimer: Timer {
    
    // MARK: - 私有属性
    
    /// 内部定时器源
    private var timerSource: DispatchSourceTimer?
    
    /// 后台队列
    private let queue: DispatchQueue
    
    /// 当前状态
    private var currentState: TimerState = .idle
    
    /// 是否已暂停（用于处理 suspend/resume 配对）
    private var isSuspended: Bool = false
    
    /// 配置信息
    private var configuration: TimerConfiguration?
    
    /// 事件处理器
    private var eventHandler: (() -> Void)?
    
    /// 触发次数
    private var fireCount: Int = 0
    
    /// 同步锁
    private let lock = NSLock()
    
    // MARK: - 公开属性
    
    /// 定时器状态
    var state: TimerState {
        lock.lock()
        defer { lock.unlock() }
        return currentState
    }
    
    /// 定时器是否正在运行
    var isRunning: Bool {
        return state == .running
    }
    
    /// 定时器是否已暂停
    var isPaused: Bool {
        return state == .suspended
    }
    
    /// 定时器是否空闲
    var isIdle: Bool {
        return state == .idle
    }
    
    /// 获取触发次数
    var executionCount: Int {
        lock.lock()
        defer { lock.unlock() }
        return fireCount
    }
    
    // MARK: - 初始化
    
    /// 使用队列标签初始化
    /// - Parameter queueLabel: 队列标签
    convenience init(queueLabel: String = "com.sdk.background.timer") {
        let config = TimerConfiguration(queueLabel: queueLabel)
        self.init(configuration: config)
    }
    
    /// 使用配置初始化
    /// - Parameter configuration: 定时器配置
    init(configuration: TimerConfiguration = .default) {
        self.queue = DispatchQueue(
            label: configuration.queueLabel,
            qos: configuration.qos
        )
        self.configuration = configuration
    }
    
    // MARK: - 公开方法 - 生命周期控制
    
    /// 启动定时器
    /// - Parameters:
    ///   - interval: 时间间隔（秒）
    ///   - handler: 定时器触发回调
    func schedule(interval: TimeInterval, handler: @escaping () -> Void) {
        schedule(interval: interval, fireImmediately: false, handler: handler)
    }
    
    /// 启动定时器（可选立即触发）
    /// - Parameters:
    ///   - interval: 时间间隔（秒）
    ///   - fireImmediately: 是否立即触发一次
    ///   - handler: 定时器触发回调
    func schedule(interval: TimeInterval, fireImmediately: Bool, handler: @escaping () -> Void) {
        lock.lock()
        
        guard currentState == .idle || currentState == .cancelled else {
            lock.unlock()
            #if DEBUG
            print("⚠️ 定时器已在运行（状态: \(currentState.description)），忽略启动请求")
            #endif
            return
        }
        
        // 保存配置和处理器
        self.eventHandler = handler
        self.fireCount = 0
        
        // 创建定时器源
        let timer = DispatchSource.makeTimerSource(queue: queue)
        self.timerSource = timer
        
        // 配置定时器
        let deadline: DispatchTime = fireImmediately ? .now() : .now() + interval
        let leeway = configuration?.leeway ?? .milliseconds(100)
        
        timer.schedule(deadline: deadline, repeating: interval, leeway: leeway)
        
        // 设置事件处理器
        timer.setEventHandler { [weak self] in
            self?.handleTimerFire()
        }
        
        // 设置取消处理器
        timer.setCancelHandler { [weak self] in
            self?.handleTimerCancel()
        }
        
        // 启动定时器
        timer.resume()
        currentState = .running
        isSuspended = false
        
        lock.unlock()
        
        #if DEBUG
        print("✅ 后台定时器已启动（间隔: \(interval)秒，立即触发: \(fireImmediately)）")
        #endif
    }
    
    /// 取消定时器
    func cancel() {
        lock.lock()
        
        guard currentState != .idle && currentState != .cancelled else {
            lock.unlock()
            #if DEBUG
            print("⚠️ 定时器未运行（状态: \(currentState.description)），忽略取消请求")
            #endif
            return
        }
        
        // 如果定时器被暂停，需要先恢复才能取消
        if isSuspended {
            timerSource?.resume()
            isSuspended = false
        }
        
        timerSource?.cancel()
        currentState = .cancelled
        
        lock.unlock()
        
        #if DEBUG
        print("✅ 后台定时器已取消（触发次数: \(fireCount)）")
        #endif
    }
    
    /// 暂停定时器
    func suspend() {
        lock.lock()
        
        guard currentState == .running else {
            lock.unlock()
            #if DEBUG
            print("⚠️ 定时器未运行（状态: \(currentState.description)），无法暂停")
            #endif
            return
        }
        
        guard !isSuspended else {
            lock.unlock()
            #if DEBUG
            print("⚠️ 定时器已暂停，忽略重复暂停请求")
            #endif
            return
        }
        
        timerSource?.suspend()
        currentState = .suspended
        isSuspended = true
        
        lock.unlock()
        
        #if DEBUG
        print("⏸️ 后台定时器已暂停（触发次数: \(fireCount)）")
        #endif
    }
    
    /// 恢复定时器
    func resume() {
        lock.lock()
        
        guard currentState == .suspended else {
            lock.unlock()
            #if DEBUG
            print("⚠️ 定时器未暂停（状态: \(currentState.description)），无法恢复")
            #endif
            return
        }
        
        guard isSuspended else {
            lock.unlock()
            #if DEBUG
            print("⚠️ 定时器未处于暂停状态，忽略恢复请求")
            #endif
            return
        }
        
        timerSource?.resume()
        currentState = .running
        isSuspended = false
        
        lock.unlock()
        
        #if DEBUG
        print("▶️ 后台定时器已恢复")
        #endif
    }
    
    /// 重新调度定时器
    /// - Parameters:
    ///   - interval: 新的时间间隔（秒）
    ///   - handler: 定时器触发回调
    func reschedule(interval: TimeInterval, handler: @escaping () -> Void) {
        cancel()
        // 等待取消完成
        queue.sync(flags: .barrier) {}
        schedule(interval: interval, handler: handler)
    }
    
    /// 重新调度定时器（保持原有处理器）
    /// - Parameter interval: 新的时间间隔（秒）
    func reschedule(interval: TimeInterval) {
        guard let handler = eventHandler else {
            #if DEBUG
            print("⚠️ 没有保存的事件处理器，无法重新调度")
            #endif
            return
        }
        reschedule(interval: interval, handler: handler)
    }
    
    // MARK: - 私有方法
    
    /// 处理定时器触发
    private func handleTimerFire() {
        lock.lock()
        fireCount += 1
        let handler = eventHandler
        lock.unlock()
        
        handler?()
    }
    
    /// 处理定时器取消
    private func handleTimerCancel() {
        lock.lock()
        timerSource = nil
        eventHandler = nil
        lock.unlock()
    }
    
    // MARK: - 析构
    
    deinit {
        cancel()
    }
}

// MARK: - 便捷扩展

extension BackgroundTimer {
    
    /// 创建并启动定时器
    /// - Parameters:
    ///   - interval: 时间间隔
    ///   - queueLabel: 队列标签
    ///   - handler: 触发回调
    /// - Returns: 定时器实例
    static func start(interval: TimeInterval,
                     queueLabel: String = "com.sdk.background.timer",
                     handler: @escaping () -> Void) -> BackgroundTimer {
        let timer = BackgroundTimer(queueLabel: queueLabel)
        timer.schedule(interval: interval, handler: handler)
        return timer
    }
    
    /// 创建重复执行指定次数的定时器
    /// - Parameters:
    ///   - interval: 时间间隔
    ///   - repeatCount: 重复次数
    ///   - queueLabel: 队列标签
    ///   - handler: 触发回调（参数为当前执行次数）
    /// - Returns: 定时器实例
    static func repeating(interval: TimeInterval,
                         repeatCount: Int,
                         queueLabel: String = "com.sdk.background.timer",
                         handler: @escaping (Int) -> Void) -> BackgroundTimer {
        let timer = BackgroundTimer(queueLabel: queueLabel)
        var count = 0
        
        timer.schedule(interval: interval) { [weak timer] in
            count += 1
            handler(count)
            
            if count >= repeatCount {
                timer?.cancel()
            }
        }
        
        return timer
    }
    
    /// 创建延迟执行的定时器
    /// - Parameters:
    ///   - delay: 延迟时间
    ///   - queueLabel: 队列标签
    ///   - handler: 触发回调
    /// - Returns: 定时器实例
    static func delayed(delay: TimeInterval,
                       queueLabel: String = "com.sdk.background.timer",
                       handler: @escaping () -> Void) -> BackgroundTimer {
        let timer = BackgroundTimer(queueLabel: queueLabel)
        
        timer.schedule(interval: delay) { [weak timer] in
            handler()
            timer?.cancel()
        }
        
        return timer
    }
}

// MARK: - 调试支持

#if DEBUG
extension BackgroundTimer: CustomStringConvertible {
    var description: String {
        return """
        BackgroundTimer(
            state: \(state.description),
            executionCount: \(executionCount),
            isPaused: \(isPaused)
        )
        """
    }
    
    /// 打印定时器状态
    func printStatus() {
        print("""
        ⏱️ BackgroundTimer 状态:
        - 状态: \(state.description)
        - 触发次数: \(executionCount)
        - 是否暂停: \(isPaused)
        - 是否运行: \(isRunning)
        """)
    }
}
#endif

// MARK: - 线程安全扩展

extension BackgroundTimer {
    
    /// 线程安全地执行操作
    /// - Parameter block: 要执行的操作
    func sync(_ block: () -> Void) {
        queue.sync(execute: block)
    }
    
    /// 线程安全地异步执行操作
    /// - Parameter block: 要执行的操作
    func async(_ block: @escaping () -> Void) {
        queue.async(execute: block)
    }
}
