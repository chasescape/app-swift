//
//  AnalyticsManager.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation
import FCUUID
import Combine

// MARK: - 配置协议

/// 分析管理器配置协议
protocol AnalyticsConfiguration {
    /// 批量上传阈值
    var uploadThreshold: Int { get }
    /// 主定时器间隔
    var primaryTimerInterval: TimeInterval { get }
    /// 活跃监控间隔
    var activityTimerInterval: TimeInterval { get }
    /// 首次活跃上传间隔
    var initialActivityInterval: TimeInterval { get }
    /// 后续活跃上传间隔
    var subsequentActivityInterval: TimeInterval { get }
    /// 后台切换最小间隔
    var backgroundSwitchMinInterval: TimeInterval { get }
}

// MARK: - 默认配置

/// 默认分析配置
struct DefaultAnalyticsConfiguration: AnalyticsConfiguration {
    let uploadThreshold: Int = 20
    let primaryTimerInterval: TimeInterval = 5.0
    let activityTimerInterval: TimeInterval = 1.0
    let initialActivityInterval: TimeInterval = 300.0
    let subsequentActivityInterval: TimeInterval = 1500.0
    let backgroundSwitchMinInterval: TimeInterval = 30.0
}

// MARK: - 事件数据模型

/// 事件数据模型
private struct EventData {
    let eventName: String
    let offset: String
    let params: [String: Any]
    
    func toDictionary() -> [String: Any] {
        return [
            /*eventName*/"A8b1ccVZlieP4V69n9f4ng==".dm_decrypt(): eventName,
            /*offset*/"gpte6fdK4gXMfmPGPEZkxA==".dm_decrypt(): offset,
            /*params*/"cUSxHO+4v4zZVFaRhyTD0g==".dm_decrypt(): params
        ]
    }
}

// MARK: - 活跃状态管理

/// 活跃状态管理器
private class ActivityStateManager {
    
    /// 活跃计数器（秒）
    private(set) var counter: Int = 0
    
    /// 是否首次活跃
    private(set) var isInitial: Bool = true
    
    /// 增加计数
    func increment() {
        counter += 1
    }
    
    /// 重置计数器
    func resetCounter() {
        counter = 0
    }
    
    /// 标记非首次活跃
    func markAsNonInitial() {
        isInitial = false
    }
    
    /// 完全重置
    func reset() {
        counter = 0
        isInitial = true
    }
}

// MARK: - 分析事件管理器

/// 分析事件管理器
/// 负责收集、存储和上传应用的分析事件
///
/// 功能特性：
/// - 自动批量上传事件
/// - 支持定时上传
/// - 活跃状态监控
/// - 后台/前台切换检测
/// - 线程安全的事件存储
class AnalyticsManager {
    
    // MARK: - 单例
    
    static let shared = AnalyticsManager()
    
    // MARK: - 配置
    
    /// 配置信息
    private let configuration: AnalyticsConfiguration
    
    // MARK: - 存储
    
    /// 事件存储容器
    private let eventContainer = ThreadSafeArray<[String: Any]>()
    
    // MARK: - 定时器
    
    /// 主定时器
    private var primaryTimer: BackgroundTimer?
    
    /// 活跃监控定时器
    private var activityTimer: BackgroundTimer?
    
    // MARK: - 状态管理
    
    /// 活跃状态管理器
    private let activityStateManager = ActivityStateManager()
    
    /// 启动事件上传标记
    private var launchEventUploaded = false
    
    /// 后台进入时间
    private var backgroundEntryTime: Date?
    
    // MARK: - 订阅管理
    
    /// 订阅取消集合
    private var subscriptions = Set<AnyCancellable>()
    
    // MARK: - 初始化
    
    /// 使用默认配置初始化
    private convenience init() {
        self.init(configuration: DefaultAnalyticsConfiguration())
    }
    
    /// 使用自定义配置初始化
    /// - Parameter configuration: 配置信息
    init(configuration: AnalyticsConfiguration) {
        self.configuration = configuration
        setupManager()
    }
    
    /// 设置管理器
    private func setupManager() {
        initializePrimaryTimer()
        registerNotifications()
    }
    
    // MARK: - 公开方法 - 事件追踪
    
    /// 追踪分析事件（使用构建器）
    /// - Parameters:
    ///   - eventType: 事件类型
    ///   - builder: 事件构建器配置闭包
    func track(eventType: AnalyticsEventType = .activity,
               builder: @escaping (AnalyticsBuilder) -> Void) {
        let analyticsBuilder = AnalyticsBuilder()
        builder(analyticsBuilder)
        
        guard !analyticsBuilder.isEmpty else {
            #if DEBUG
            print("⚠️ 事件参数为空，跳过上传")
            #endif
            return
        }
        
        trackEvent(name: eventType.rawValue, parameters: analyticsBuilder.toDictionary)
    }
    
    /// 追踪分析事件（直接参数）
    /// - Parameters:
    ///   - eventType: 事件类型
    ///   - parameters: 事件参数
    func track(eventType: AnalyticsEventType, parameters: [String: Any]) {
        trackEvent(name: eventType.rawValue, parameters: parameters)
    }
    
    /// 追踪行为事件
    /// - Parameter builder: 行为构建器配置闭包
    func trackBehavior(builder: @escaping (BehaviorBuilder) -> Void) {
        let behaviorBuilder = BehaviorBuilder()
        builder(behaviorBuilder)
        
        guard !behaviorBuilder.isEmpty else {
            #if DEBUG
            print("⚠️ 行为事件参数为空，跳过上传")
            #endif
            return
        }
        
        uploadBehaviorEvent(parameters: behaviorBuilder.toDictionary)
    }
    
    /// 追踪启动事件
    func trackLaunch() {
        guard !launchEventUploaded else {
            #if DEBUG
            print("⚠️ 启动事件已上传，跳过重复上传")
            #endif
            return
        }
        
        launchEventUploaded = true
        track(eventType: .launch) { builder in
            builder.withBackgroundResume(false)
        }
        
        #if DEBUG
        print("✅ 启动事件已追踪")
        #endif
    }
    
    // MARK: - 公开方法 - 活跃监控
    
    /// 启动活跃监控
    func startActivityMonitoring() {
        guard activityTimer == nil else {
            #if DEBUG
            print("⚠️ 活跃监控已启动，跳过重复启动")
            #endif
            return
        }
        
        activityTimer = BackgroundTimer(queueLabel: "com.sdk.activity.monitor")
        activityTimer?.schedule(interval: configuration.activityTimerInterval) { [weak self] in
            self?.handleActivityTick()
        }
        
        #if DEBUG
        print("✅ 活跃监控已启动")
        #endif
    }
    
    /// 停止活跃监控
    func stopActivityMonitoring() {
        activityTimer?.cancel()
        activityTimer = nil
        
        #if DEBUG
        print("✅ 活跃监控已停止")
        #endif
    }
    
    // MARK: - 公开方法 - 状态查询
    
    /// 获取待上传事件数量
    var pendingEventCount: Int {
        return eventContainer.count
    }
    
    /// 是否有待上传事件
    var hasPendingEvents: Bool {
        return !eventContainer.isEmpty
    }
    
    /// 手动触发上传
    func flush() {
        performEventUpload()
    }
    
    // MARK: - 私有方法 - 初始化
    
    /// 初始化主定时器
    private func initializePrimaryTimer() {
        primaryTimer = BackgroundTimer(queueLabel: "com.sdk.primary.timer")
        primaryTimer?.schedule(interval: configuration.primaryTimerInterval) { [weak self] in
            self?.handlePrimaryTimerTick()
        }
    }
    
    /// 注册通知监听
    private func registerNotifications() {
        // 应用进入前台
        NotificationCenter.default
            .publisher(for: UIApplication.willEnterForegroundNotification)
            .sink { [weak self] _ in
                self?.handleForegroundEntry()
            }
            .store(in: &subscriptions)
        
        // 应用进入后台
        NotificationCenter.default
            .publisher(for: UIApplication.didEnterBackgroundNotification)
            .sink { [weak self] _ in
                self?.handleBackgroundEntry()
            }
            .store(in: &subscriptions)
    }
    
    // MARK: - 私有方法 - 定时器处理
    
    /// 处理主定时器触发
    private func handlePrimaryTimerTick() {
        #if DEBUG
        print("📊 主定时器触发，准备上传事件（待上传: \(pendingEventCount)）")
        #endif
        performEventUpload()
    }
    
    /// 处理活跃计数
    private func handleActivityTick() {
        activityStateManager.increment()
        
        let counter = activityStateManager.counter
        let isInitial = activityStateManager.isInitial
        
        if isInitial && counter % Int(configuration.initialActivityInterval) == 0 {
            uploadHeartbeatEvent(type: .initial)
            activityStateManager.markAsNonInitial()
            activityStateManager.resetCounter()
        } else if counter % Int(configuration.subsequentActivityInterval) == 0 {
            uploadHeartbeatEvent(type: .subsequent)
            activityStateManager.resetCounter()
        }
    }
    
    // MARK: - 私有方法 - 生命周期处理
    
    /// 处理前台进入
    private func handleForegroundEntry() {
        trackBackgroundToForegroundTransition()
        startActivityMonitoring()
        
        #if DEBUG
        print("📊 应用进入前台，开始上传事件")
        #endif
        
        performEventUpload()
    }
    
    /// 处理后台进入
    private func handleBackgroundEntry() {
        backgroundEntryTime = Date()
        stopActivityMonitoring()
        
        #if DEBUG
        print("📊 应用进入后台")
        #endif
    }
    
    // MARK: - 私有方法 - 事件追踪
    
    /// 追踪事件（内部方法）
    /// - Parameters:
    ///   - name: 事件名称
    ///   - parameters: 事件参数
    private func trackEvent(name: String, parameters: [String: Any]) {
        DispatchQueue.global().async { [weak self] in
            guard let self = self else { return }
            
            let baseParams = self.buildBaseParameters()
            let finalParams = baseParams + parameters
            
            let eventData = EventData(
                eventName: name,
                offset: "\(TimeHelper.currentMilliseconds())",
                params: finalParams
            )
            
            self.eventContainer.append(eventData.toDictionary())
            
            #if DEBUG
            print("📊 事件已添加: \(name)（待上传: \(self.pendingEventCount)）")
            #endif
            
            if self.eventContainer.reachedThreshold(self.configuration.uploadThreshold) {
                #if DEBUG
                print("📊 事件数量达到阈值(\(self.configuration.uploadThreshold))，触发上传")
                #endif
                self.performEventUpload()
            }
        }
    }
    
    /// 上传行为事件
    /// - Parameter parameters: 事件参数
    private func uploadBehaviorEvent(parameters: [String: Any]) {
        DispatchQueue.global().async {
            Task {
                let result = await AnalyticsService.uploadBehavior(parameters: parameters)
                #if DEBUG
                if result?.isSuccess == true {
                    print("✅ 行为事件上传成功")
                } else {
                    print("❌ 行为事件上传失败: \(result?.message ?? "未知错误")")
                }
                #endif
            }
        }
    }
    
    /// 上传心跳事件
    /// - Parameter type: 心跳类型
    private func uploadHeartbeatEvent(type: HeartbeatType) {
        #if DEBUG
        print("📊 \(type.description)心跳上传")
        #endif
        
        trackEvent(name: AnalyticsEventType.heartbeat.rawValue, parameters: [:])
    }
    
    /// 追踪后台到前台切换事件
    private func trackBackgroundToForegroundTransition() {
        guard let backgroundTime = backgroundEntryTime else { return }
        
        let backgroundDuration = Date().timeIntervalSince1970 - backgroundTime.timeIntervalSince1970
        
        guard backgroundDuration > configuration.backgroundSwitchMinInterval else {
            #if DEBUG
            print("⚠️ 后台时长不足(\(Int(backgroundDuration))秒)，跳过切换事件")
            #endif
            return
        }
        
        backgroundEntryTime = nil
        
        #if DEBUG
        print("📊 后台切换到前台（后台时长: \(Int(backgroundDuration))秒）")
        #endif
        
        track(eventType: .launch) { builder in
            builder.withBackgroundResume(true)
        }
    }
    
    // MARK: - 私有方法 - 事件上传
    
    /// 执行事件上传
    private func performEventUpload() {
        Task { [weak self] in
            guard let self = self else { return }
            guard self.eventContainer.count > 0 else { return }
            
            let events = self.eventContainer.removeAll()
            let processedEvents = self.processEvents(events)
            
            guard !processedEvents.isEmpty else { return }
            
            let uploadParams = ["sensorList": processedEvents]
            
            #if DEBUG
            print("📤 开始上传 \(processedEvents.count) 个事件")
            #endif
            
            let result = await AnalyticsService.uploadBatch(parameters: uploadParams)
            
            #if DEBUG
            if result?.isSuccess == true {
                print("✅ 批量上传成功: \(processedEvents.count) 个事件")
            } else {
                print("❌ 批量上传失败: \(result?.message ?? "未知错误")")
            }
            #endif
        }
    }
    
    /// 处理事件列表（计算时间偏移）
    /// - Parameter events: 原始事件列表
    /// - Returns: 处理后的事件列表
    private func processEvents(_ events: [[String: Any]]) -> [[String: Any]] {
        let currentTimestamp = CLongLong(Date().timeIntervalSince1970 * 1000)
        let offsetKey = /*offset*/"gpte6fdK4gXMfmPGPEZkxA==".dm_decrypt()
        
        return events.map { event in
            var updatedEvent = event
            
            if let timeString = event[offsetKey] as? String,
               let timeLong = CLongLong(timeString) {
                let offset = timeLong == 0 ? 0 : currentTimestamp - timeLong
                updatedEvent[offsetKey] = "\(offset)"
            }
            
            return updatedEvent
        }
    }
    
    // MARK: - 私有方法 - 参数构建
    
    /// 构建基础参数
    /// - Returns: 基础参数字典
    private func buildBaseParameters() -> [String: Any] {
        let deviceId = SDKCore.shared.uniqueDeviceId()
        let productId = SDKCore.shared.productId()
        
        return [
            // 渠道信息
            /*s_channel*/"QEHzQRdSTwcRfhulURKumg==".dm_decrypt(): "61",
            /*cur_channel*/"e+d52PetB+uPxEt+ne2vaw==".dm_decrypt(): "61",
            /*prd_id*/"xWFGepPZQRegxoDNW0LJWw==".dm_decrypt(): productId,
            /*b_channel*/"iwqaGVZbRInMkxa0UGK17w==".dm_decrypt(): productId,
            
            // 制造商和系统
            /*xm_manufacturer*/"crpnvxTvr3++pMLzVNy0/Q==".dm_decrypt(): "Apple",
            /*$manufacturer*/"+pjqeQn7gsQB3riYi6+eiQ==".dm_decrypt(): "Apple",
            /*xm_os*/"xGtKV+4IZMweRl8YGXwD2w==".dm_decrypt(): "iOS",
            /*$os*/"9rpJ0O69ECf3LHRNzEHEFA==".dm_decrypt(): "iOS",
            /*xm_lib*/"MCRpAzg5+N7lHpPvX/gFkg==".dm_decrypt(): "iOS",
            
            // 设备标识
            /*device_id*/"x3S3w0MS+CyLTuNLPCafVg==".dm_decrypt(): deviceId,
            /*$device_id*/"IgUl0lK/BWcpcslln9kIKQ==".dm_decrypt(): deviceId,
            
            // SDK版本
            /*sdk_version_name*/"H8iMGS42/h5uBedjRme5bC1XHnehGI7MB2CsFPRS0Lw=".dm_decrypt(): "3.0.6.5",
            /*sdk_version*/"g60G4eAQLynV9vvh4JttmA==".dm_decrypt(): 3065,
            /*xm_lib_version*/"O0c+s66PPnW7hAEcL3YnIw==".dm_decrypt(): "3.0.6.5",
            /*xm_os_version*/"h31XNo6yoieLxnS0CybFcg==".dm_decrypt(): UIDevice.current.systemVersion,
            /*$os_version*/"otc65ntHfjLb0Vl5LBqbsQ==".dm_decrypt(): UIDevice.current.systemVersion,
            
            // 网络信息
            /*xm_network_type*/"Wx8gx1wndIm5PlnEne+Brg==".dm_decrypt(): SDKEnvironment.currentNetworkType(),
            /*$network_type*/"wl8Tl7fpkAiuqtYCHoyU9Q==".dm_decrypt(): SDKEnvironment.currentNetworkType(),
            /*$wifi*/"DoAjMQEjUGd4l+9vqw/SYA==".dm_decrypt(): SDKEnvironment.isWiFiConnected,
            
            // 位置和标识符
            /*user_location*/"UBWDWZkvRUemtitiGKgrRw==".dm_decrypt(): AttributionHelper.shared.attributionData?.cityNameStr ?? "",
            /*idfa*/"uk5dB5aaZ+3Y4iNimSCCVA==".dm_decrypt(): SDKEnvironment.advertisingIdentifier,
            /*idfv*/"1VDKzJ51SC4kgsEkvtHoDQ==".dm_decrypt(): UIDevice.current.identifierForVendor?.uuidString ?? "",
            /*idfa_s*/"TU3khbAv6NGFT92lVMPABg==".dm_decrypt(): AttributionHelper.shared.isDigitalUnionIdfa,
            /*idfa_u*/"aIm7qc9GXvmEOoM4ujmk8g==".dm_decrypt(): AttributionHelper.shared.isSystemIdfa,
            
            // 设备信息
            /*xm_model*/"s4PGX8UmiHjd/JjcuWPKPA==".dm_decrypt(): SDKEnvironment.deviceModelName,
            /*$model*/"BmtOTvE4pvTUJEQSVAKDnw==".dm_decrypt(): SDKEnvironment.deviceModelName,
            /*xm_screen_width*/"Yk+z2Q8hT34HVThI85PNyA==".dm_decrypt(): UIScreen.main.bounds.width,
            /*$screen_width*/"qRqMh35KY26bXRGbyTZyow==".dm_decrypt(): UIScreen.main.bounds.width,
            /*xm_screen_height*/"A1Igr5ejJLg7aeJOlJGfQo+knDX8220OOdE04ggQHug=".dm_decrypt(): UIScreen.main.bounds.height,
            /*$screen_height*/"p1jA1XbjAQpSLpYWOpMoLw==".dm_decrypt(): UIScreen.main.bounds.height,
            
            // 应用版本
            /*app_version_name*/"EGZ9xiddrWnFB2rkSRZM/ixHY6utx5t3/1wp9H4m+/E=".dm_decrypt(): SDKEnvironment.appVersion,
            /*$app_version*/"N9RCbfntD9BsPYtnL9VOhA==".dm_decrypt(): SDKEnvironment.appVersion,
            /*app_version*/"V5+FZmbsBj+FEW28JyoKnQ==".dm_decrypt(): SDKEnvironment.appBuildNumber,
            /*$is_first_day*/"fizzJh+1Moz/Z1DgbODh+w==".dm_decrypt(): true,
        ]
    }
}

// MARK: - 心跳类型

/// 心跳类型
private enum HeartbeatType {
    case initial
    case subsequent
    
    var description: String {
        switch self {
        case .initial:
            return /*首次活跃*/"Wf67Kyi6xS/nWNnFGh3q5A==".dm_decrypt()
        case .subsequent:
            return /*后续活跃*/"Vbj+oNIHkJCkyEn04zp0Uw==".dm_decrypt()
        }
    }
}

// MARK: - 便捷扩展

extension AnalyticsManager {
    
    /// 便捷追踪方法
    /// - Parameters:
    ///   - eventType: 事件类型
    ///   - builder: 事件构建器配置闭包
    static func track(eventType: AnalyticsEventType = .activity,
                     builder: @escaping (AnalyticsBuilder) -> Void) {
        shared.track(eventType: eventType, builder: builder)
    }
    
    /// 便捷追踪行为事件
    /// - Parameter builder: 行为构建器配置闭包
    static func trackBehavior(builder: @escaping (BehaviorBuilder) -> Void) {
        shared.trackBehavior(builder: builder)
    }
    
    /// 便捷追踪启动事件
    static func trackLaunch() {
        shared.trackLaunch()
    }
    
    /// 便捷启动活跃监控
    static func startMonitoring() {
        shared.startActivityMonitoring()
    }
    
    /// 便捷停止活跃监控
    static func stopMonitoring() {
        shared.stopActivityMonitoring()
    }
    
    /// 便捷手动触发上传
    static func flush() {
        shared.flush()
    }
    
    /// 获取待上传事件数量
    static var pendingEventCount: Int {
        return shared.pendingEventCount
    }
}

// MARK: - 调试支持

#if DEBUG
extension AnalyticsManager {
    
    /// 打印当前状态
    func printStatus() {
        print("""
        📊 AnalyticsManager 状态:
        - 待上传事件: \(pendingEventCount)
        - 启动事件已上传: \(launchEventUploaded)
        - 活跃监控运行中: \(activityTimer != nil)
        - 活跃计数器: \(activityStateManager.counter)
        - 是否首次活跃: \(activityStateManager.isInitial)
        """)
    }
}
#endif
