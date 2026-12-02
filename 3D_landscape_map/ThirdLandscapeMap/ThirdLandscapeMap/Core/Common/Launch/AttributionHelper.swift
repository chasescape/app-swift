//
//  AttributionHelper.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation
import AppTrackingTransparency
import AdSupport
import BDASignalSDK
import du
import AdServices
import WebKit

// MARK: - 归因状态

/// 归因状态枚举
enum AttributionState {
    /// 未初始化
    case notInitialized
    /// 授权中
    case authorizing
    /// 已授权
    case authorized
    /// 已拒绝
    case denied
    /// 已完成
    case completed
    
    var description: String {
        switch self {
        case .notInitialized: return /*未初始化*/"0uO+OhoCCqgbgSgAdwHAzw==".dm_decrypt()
        case .authorizing: return /*授权中*/"cTib9NAJyBTi8U5mxig3qQ==".dm_decrypt()
        case .authorized: return /*已授权*/"ZazE40I9ePc61z85X+/PkQ==".dm_decrypt()
        case .denied: return /*已拒绝*/"HDDhzmuNI8kmGdS4lTlgGg==".dm_decrypt()
        case .completed: return /*已完成*/"crK/jhQ/FUnqYY0HgC+HlA==".dm_decrypt()
        }
    }
}

// MARK: - IDFA 来源

/// IDFA 来源枚举
enum IDFASource {
    /// 未知
    case unknown
    /// 系统IDFA
    case system
    /// 数盟IDFA
    case digitalUnion
    
    var description: String {
        switch self {
        case .unknown: return /*未知*/"CDWMtd40ByvKhI6RGEEa3Q==".dm_decrypt()
        case .system: return /*系统IDFA*/"PWJS9MxuOAP5AzDr8594Zw==".dm_decrypt()
        case .digitalUnion: return /*数盟IDFA*/"qTpvDIXpMPFS49q1VekgjA==".dm_decrypt()
        }
    }
}

// MARK: - 归因数据容器

/// 归因数据容器
struct AttributionDataContainer {
    /// 广告标识符
    var advertisingId: String = ""
    /// IDFA来源
    var idfaSource: IDFASource = .unknown
    /// 数盟标识符
    var digitalUnionId: String = ""
    /// 用户代理字符串
    var userAgent: String = ""
    /// 登录数据
    var loginData: LoginDataModel?
    /// 归因数据
    var attributionData: AttributionDataModel?
    /// 当前状态
    var state: AttributionState = .notInitialized
    
    /// 是否为系统IDFA
    var isSystemIdfa: Bool {
        return idfaSource == .system
    }
    
    /// 是否为数盟IDFA
    var isDigitalUnionIdfa: Bool {
        return idfaSource == .digitalUnion
    }
    
    /// 是否有有效的IDFA
    var hasValidIdfa: Bool {
        return !advertisingId.isEmpty && idfaSource != .unknown
    }
}

// MARK: - 归因配置

/// 归因配置
struct AttributionConfiguration {
    /// 数盟自定义标识符
    let digitalUnionCustomId: String
    /// 是否启用调试日志
    let enableDebugLog: Bool
    /// 超时时间
    let timeout: TimeInterval
    
    /// 默认配置
    static let `default` = AttributionConfiguration(
        digitalUnionCustomId: "map_du_id",
        enableDebugLog: false,
        timeout: 30.0
    )
}

// MARK: - 归因助手

/// 归因助手
/// 负责处理应用的广告归因和用户追踪授权
///
/// 功能特性：
/// - ATT授权请求
/// - IDFA获取（系统/数盟）
/// - 数盟ID获取
/// - 归因数据上传
/// - 线程安全（使用 DispatchQueue）
///
/// 使用示例：
/// ```swift
/// // 请求授权
/// await AttributionHelper.shared.requestAuthorization()
///
/// // 获取IDFA
/// let idfa = AttributionHelper.shared.advertisingId
/// ```
class AttributionHelper {
    
    // MARK: - 单例
    
    static let shared = AttributionHelper()
    
    // MARK: - 配置
    
    /// 配置信息
    private let configuration: AttributionConfiguration
    
    // MARK: - 线程安全队列
    
    /// 串行队列，用于保证数据访问的线程安全
    private let syncQueue = DispatchQueue(label: "com.sdk.attribution.sync", qos: .userInitiated)
    
    // MARK: - 数据存储
    
    /// 归因数据容器
    private var dataContainer = AttributionDataContainer()
    
    /// 是否已设置数盟标识符
    private var hasConfiguredDigitalUnion = false
    
    // MARK: - 公开属性（线程安全访问）
    
    /// 广告标识符
    var advertisingId: String {
        return syncQueue.sync { dataContainer.advertisingId }
    }
    
    /// 是否为系统IDFA
    var isSystemIdfa: Bool {
        return syncQueue.sync { dataContainer.isSystemIdfa }
    }
    
    /// 是否为数盟IDFA
    var isDigitalUnionIdfa: Bool {
        return syncQueue.sync { dataContainer.isDigitalUnionIdfa }
    }
    
    /// 数盟标识符
    var digitalUnionId: String {
        return syncQueue.sync { dataContainer.digitalUnionId }
    }
    
    /// 登录数据
    var loginData: LoginDataModel? {
        return syncQueue.sync { dataContainer.loginData }
    }
    
    /// 归因数据
    var attributionData: AttributionDataModel? {
        return syncQueue.sync { dataContainer.attributionData }
    }
    
    /// 归因状态
    var state: AttributionState {
        return syncQueue.sync { dataContainer.state }
    }
    
    /// IDFA来源
    var idfaSource: IDFASource {
        return syncQueue.sync { dataContainer.idfaSource }
    }
    
    // MARK: - 初始化
    
    /// 使用默认配置初始化
    private convenience init() {
        self.init(configuration: .default)
    }
    
    /// 使用自定义配置初始化
    /// - Parameter configuration: 归因配置
    init(configuration: AttributionConfiguration) {
        self.configuration = configuration
    }
    
    // MARK: - 公开方法 - 授权请求
    
    /// 请求ATT授权
    /// - Returns: 授权结果
    @discardableResult
    func requestAuthorization() async -> Bool {
        updateState(.authorizing)
        
        let status = await ATTrackingManager.requestTrackingAuthorization()
        
        switch status {
        case .authorized:
            return await handleAuthorizedStatus()
            
        case .denied, .restricted:
            return await handleDeniedStatus()
            
        case .notDetermined:
            logDebug("⚠️ ATT状态未确定")
            return await handleDeniedStatus()
            
        @unknown default:
            logDebug("⚠️ ATT状态未知")
            return await handleDeniedStatus()
        }
    }
    
    /// 请求数盟ID
    func requestDigitalUnionId() async {
        guard let duEntry = configureDigitalUnionIfNeeded() else {
            logDebug("❌ 数盟SDK初始化失败")
            return
        }
        
        await withCheckedContinuation { continuation in
            duEntry.getQueryID(SDKCore.shared.productId()) { [weak self] id in
                self?.updateDigitalUnionId(id ?? "none")
                self?.logDebug("🆔 数盟ID已更新: \(id ?? "none")")
                continuation.resume()
            }
        }
    }
    
    /// 上传归因数据到服务器
    func uploadAttribution() async {
        let params = await buildAttributionParameters()
        let requestParams = ["appStartNewRequest": params]
        
        logDebug("📤 开始上传归因数据")
        
        let result = await AttributionService.fetchLoginAttribution(parameters: requestParams)
        
        syncQueue.sync {
            dataContainer.loginData = result?.loginModel
            dataContainer.attributionData = result?.attModel
            dataContainer.state = .completed
        }
        
        if result != nil {
            logDebug("✅ 归因数据上传成功")
        } else {
            logDebug("❌ 归因数据上传失败")
        }
    }
    
    // MARK: - 公开方法 - 数据查询
    
    /// 获取完整的归因数据容器
    /// - Returns: 归因数据容器副本
    func getDataContainer() -> AttributionDataContainer {
        return syncQueue.sync { dataContainer }
    }
    
    /// 检查是否有有效的IDFA
    /// - Returns: 是否有效
    func hasValidIdfa() -> Bool {
        return syncQueue.sync { dataContainer.hasValidIdfa }
    }
    
    /// 重置归因数据
    func reset() {
        syncQueue.sync {
            dataContainer = AttributionDataContainer()
            hasConfiguredDigitalUnion = false
        }
        logDebug("🔄 归因数据已重置")
    }
    
    // MARK: - 私有方法 - 授权处理
    
    /// 处理已授权状态
    /// - Returns: 是否成功
    private func handleAuthorizedStatus() async -> Bool {
        let idfa = ASIdentifierManager.shared().advertisingIdentifier.uuidString
        
        syncQueue.sync {
            dataContainer.advertisingId = idfa
            dataContainer.idfaSource = .system
            dataContainer.state = .authorized
        }
        
        await MainActor.run {
            BDASignalManager.enableIdfa(true)
        }
        
        logDebug("✅ ATT授权成功，获取到系统IDFA: \(idfa)")
        return true
    }
    
    /// 处理拒绝状态
    /// - Returns: 是否成功获取替代IDFA
    private func handleDeniedStatus() async -> Bool {
        updateState(.denied)
        
        guard let duEntry = configureDigitalUnionIfNeeded() else {
            logDebug("❌ 数盟SDK初始化失败")
            return false
        }
        
        return await withCheckedContinuation { continuation in
            duEntry.getAdsID { [weak self] idfa in
                guard let self = self else {
                    continuation.resume(returning: false)
                    return
                }
                
                let hasIdfa = idfa != nil
                
                self.syncQueue.sync {
                    self.dataContainer.advertisingId = idfa ?? ""
                    self.dataContainer.idfaSource = hasIdfa ? .digitalUnion : .unknown
                }
                
                if hasIdfa {
                    self.logDebug("✅ 获取到数盟IDFA: \(idfa!)")
                } else {
                    self.logDebug("⚠️ 未获取到数盟IDFA")
                }
                
                continuation.resume(returning: hasIdfa)
            }
        }
    }
    
    // MARK: - 私有方法 - 数盟配置
    
    /// 配置数盟SDK（如果需要）
    /// - Returns: 数盟入口实例
    private func configureDigitalUnionIfNeeded() -> DUEntry? {
        guard let duEntry = DUEntry.sharedInstance() else {
            return nil
        }
        
        syncQueue.sync {
            if !hasConfiguredDigitalUnion {
                hasConfiguredDigitalUnion = true
                duEntry.setCustomerId(configuration.digitalUnionCustomId)
                logDebug("⚙️ 数盟SDK已配置")
            }
        }
        
        return duEntry
    }
    
    // MARK: - 私有方法 - 参数构建
    
    /// 构建归因参数
    /// - Returns: 参数字典
    private func buildAttributionParameters() async -> [String: Any] {
        let userAgent = await fetchUserAgentIfNeeded()
        let attributionToken = fetchAttributionToken()
        let gdtDict = GDTAction.getCaid() ?? [:]
        
        let (idfa, duId) = syncQueue.sync {
            (dataContainer.advertisingId, dataContainer.digitalUnionId)
        }
        
        var params: [String: Any] = [
            /*uaWeb*/"3K1s9C/b4DldTDi/kTAlwg==".dm_decrypt(): userAgent,
            /*adsToken*/"Q1JJk5Jkxmlj3b6aRQuZIw==".dm_decrypt(): attributionToken ?? "",
            /*idfa*/"uk5dB5aaZ+3Y4iNimSCCVA==".dm_decrypt(): idfa,
            /*idfaDigitalUnion*/"mWl90DvUYBVGuxDRZAZ75gu66HtbzX7A+3Ah3D5JPYY=".dm_decrypt(): duId,
            /*zgxMap*/"U5aCJofpnXOW3nQfNAYIEg==".dm_decrypt(): gdtDict
        ]
        
        if let idfv = UIDevice.current.identifierForVendor?.uuidString {
            params[/*idfv*/"1VDKzJ51SC4kgsEkvtHoDQ==".dm_decrypt()] = idfv
        }
        
        return params
    }
    
    /// 获取用户代理（如果需要）
    /// - Returns: 用户代理字符串
    private func fetchUserAgentIfNeeded() async -> String {
        let cachedUA = syncQueue.sync { dataContainer.userAgent }
        if !cachedUA.isEmpty {
            return cachedUA
        }
        
        // 在主线程获取 UserAgent
        let userAgent = await MainActor.run {
            return WKWebView().value(forKey: "userAgent") as? String ?? ""
        }
        
        syncQueue.sync {
            dataContainer.userAgent = userAgent
        }
        
        logDebug("📱 已获取UserAgent")
        return userAgent
    }
    
    /// 获取归因Token
    /// - Returns: 归因Token
    private func fetchAttributionToken() -> String? {
        guard #available(iOS 14.3, *) else {
            return nil
        }
        
        do {
            let token = try AAAttribution.attributionToken()
            logDebug("🎫 已获取归因Token")
            return token
        } catch {
            logDebug("⚠️ 获取归因Token失败: \(error.localizedDescription)")
            return nil
        }
    }
    
    // MARK: - 私有方法 - 数据更新
    
    /// 更新状态
    /// - Parameter newState: 新状态
    private func updateState(_ newState: AttributionState) {
        syncQueue.sync {
            dataContainer.state = newState
        }
    }
    
    /// 更新数盟ID
    /// - Parameter id: 数盟ID
    private func updateDigitalUnionId(_ id: String) {
        syncQueue.sync {
            dataContainer.digitalUnionId = id
        }
    }
    
    // MARK: - 私有方法 - 日志
    
    /// 调试日志
    /// - Parameter message: 日志消息
    private func logDebug(_ message: String) {
        #if DEBUG
        if configuration.enableDebugLog {
            print("🎯 AttributionHelper: \(message)")
        }
        #endif
    }
}

// MARK: - 便捷扩展

extension AttributionHelper {
    
    /// 执行完整的归因流程
    /// - Returns: 是否成功
    @discardableResult
    static func performFullAttribution() async -> Bool {
        let helper = shared
        
        // 1. 请求授权
        let authorized = await helper.requestAuthorization()
        
        // 2. 如果未授权，获取数盟ID
        if !authorized {
            await helper.requestDigitalUnionId()
        }
        
        // 3. 上传归因数据
        await helper.uploadAttribution()
        
        return helper.hasValidIdfa()
    }
    
    /// 获取当前追踪状态
    /// - Returns: ATT状态
    static func currentTrackingStatus() -> ATTrackingManager.AuthorizationStatus {
        return ATTrackingManager.trackingAuthorizationStatus
    }
    
    /// 检查是否可以请求授权
    /// - Returns: 是否可以请求
    static func canRequestAuthorization() -> Bool {
        return ATTrackingManager.trackingAuthorizationStatus == .notDetermined
    }
}

// MARK: - 调试支持

#if DEBUG
extension AttributionHelper {
    
    /// 打印归因状态
    func printStatus() {
        let container = getDataContainer()
        print("""
        🎯 AttributionHelper 状态:
        - 状态: \(container.state.description)
        - IDFA: \(container.advertisingId.isEmpty ? "无" : container.advertisingId)
        - IDFA来源: \(container.idfaSource.description)
        - 数盟ID: \(container.digitalUnionId.isEmpty ? "无" : container.digitalUnionId)
        - 有效IDFA: \(container.hasValidIdfa ? "是" : "否")
        - 登录数据: \(container.loginData != nil ? "已获取" : "未获取")
        - 归因数据: \(container.attributionData != nil ? "已获取" : "未获取")
        - ATT状态: \(ATTrackingManager.trackingAuthorizationStatus.debugDescription)
        """)
    }
    
    /// 获取详细信息字典
    func getDetailedInfo() -> [String: Any] {
        let container = getDataContainer()
        
        return [
            /*state*/"yuPGzqoes6iOMuI2BrZIrQ==".dm_decrypt(): container.state.description,
            /*advertisingId*/"K4q6qO/ah1SSOqgvrc0Msw==".dm_decrypt(): container.advertisingId,
            /*idfaSource*/"VTN427qvIx8HdNnquow4fA==".dm_decrypt(): container.idfaSource.description,
            /*digitalUnionId*/"F1usZMBPyi3oJqvv4VPu7Q==".dm_decrypt(): container.digitalUnionId,
            /*hasValidIdfa*/"T92Ip06yKJHMKzQMmVCe9Q==".dm_decrypt(): container.hasValidIdfa,
            /*hasLoginData*/"qACTYqzGsknwOv44jCA1AA==".dm_decrypt(): container.loginData != nil,
            /*hasAttributionData*/"K2jZDHAcaTrWEBOoJ45WpLHpepFH+NHRiovPVgGfvBE=".dm_decrypt(): container.attributionData != nil,
            /*attStatus*/"BQNKjRgwfJpH0Wm+QKUFDg==".dm_decrypt(): ATTrackingManager.trackingAuthorizationStatus.rawValue
        ]
    }
}

extension ATTrackingManager.AuthorizationStatus {
    var debugDescription: String {
        switch self {
        case .notDetermined:
            return /*未确定*/"yKK1p+8SkHWp8GrBoJGmkw==".dm_decrypt()
        case .restricted:
            return /*受限*/"IafVs4IGXmBU5+NzdRxQlA==".dm_decrypt()
        case .denied:
            return /*已拒绝*/"HDDhzmuNI8kmGdS4lTlgGg==".dm_decrypt()
        case .authorized:
            return /*已授权*/"ZazE40I9ePc61z85X+/PkQ==".dm_decrypt()
        @unknown default:
            return /*未知*/"CDWMtd40ByvKhI6RGEEa3Q==".dm_decrypt()
        }
    }
}
#endif
