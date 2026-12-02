//
//  SubscriptionService.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation

// MARK: - 订单类型

/// 订单类型枚举
enum OrderType: Int {
    /// 普通订单
    case normal = 1
    /// 订阅订单
    case subscription = 2
    /// IAP订单
    case iap = 3
    
    var description: String {
        switch self {
        case .normal: return "普通订单"
        case .subscription: return "订阅订单"
        case .iap: return "IAP订单"
        }
    }
}

// MARK: - 支付状态

/// 支付状态枚举
enum PaymentStatus: String {
    /// 支付成功
    case success
    /// 支付失败
    case failure
    /// 支付中
    case pending
    /// 已取消
    case cancelled
    
    var rawValue: String{
        switch self {
        case .success:
            return /*PAY_SUCCESS*/"Lj7HLZIsEzm22dr/NxeN/g==".dm_decrypt()
        case .failure:
            return /*PAY_FAILURE*/"M4YCu4wtT6YZZnk3e/s15Q==".dm_decrypt()
        case .pending:
            return /*PAY_PENDING*/"cnEis8eEeOBOJtlrnG6V7w==".dm_decrypt()
        case .cancelled:
            return /*PAY_CANCELLED*/"q9L7v8UIzvRK/Bd6Q8pzYQ==".dm_decrypt()
        }
    }
    
    var description: String {
        switch self {
        case .success: return /*支付成功*/"9j5BmtcbrBsOEzsHpvJN3Q==".dm_decrypt()
        case .failure: return /*支付失败*/"yd5sZzDYNAirORygNHMbng==".dm_decrypt()
        case .pending: return /*支付中*/"8p/HIlvanjZn1ZqVqSb17Q==".dm_decrypt()
        case .cancelled: return /*已取消*/"br7w6rgPPQuUGi8jXLY8CA==".dm_decrypt()
        }
    }
}

// MARK: - 订阅配置

/// 订阅服务配置
struct SubscriptionConfiguration {
    /// 默认重试次数
    let defaultRetryCount: Int
    /// 会员信息缓存时长（秒）
    let memberInfoCacheDuration: TimeInterval
    /// 产品配置缓存文件名
    let productConfigFileName: String
    /// 是否启用调试日志
    let enableDebugLog: Bool
    
    /// 默认配置
    static let `default` = SubscriptionConfiguration(
        defaultRetryCount: 3,
        memberInfoCacheDuration: 300,
        productConfigFileName: "SubProductCfgModel",
        enableDebugLog: true
    )
}

// MARK: - 订单请求参数

/// 创建订单请求参数
struct CreateOrderRequest {
    /// 商品ID
    let commodityId: String
    /// 商品数量
    let quantity: Int
    /// 订单类型
    let orderType: OrderType
    /// 用户标识
    let identifier: String?
    /// 透传参数
    let transferParam: String?
    
    /// 转换为字典
    func toDictionary() -> [String: Any] {
        var params: [String: Any] = [
            /*commodityId*/"YnG07ph/TKmClfvxxL9AAg==".dm_decrypt(): commodityId,
            /*commoditNum*/"b8Pf19ysXrXmbAT7ZFTT9w==".dm_decrypt(): quantity,
            /*type*/"pDImgzkK3KaE0ZdwCYYITA==".dm_decrypt(): orderType.rawValue
        ]
        
        if let identifier = identifier {
            params[/*identifier*/"EuYz3wXUw7UkgAt15kk63w==".dm_decrypt()] = identifier
        }
        
        if let transferParam = transferParam {
            params[/*transferParameter*/"NgU17sFi2occ7RSDmzGi9xanxwrYE+4627c6P4up98o=".dm_decrypt()] = transferParam
        }
        
        return params
    }
}

/// 验证订阅请求参数
struct VerifySubscriptionRequest {
    /// 交易ID
    let transactionId: String
    /// 是否沙盒环境
    let isSandbox: Bool
    /// 用户标识
    let identifier: String?
    
    /// 转换为字典
    func toDictionary() -> [String: Any] {
        var params: [String: Any] = [
            /*transactionId*/"+h4Hzdu/NHUy8LDJQZOUqg==".dm_decrypt(): transactionId,
            /*simulatesAskToBuyInSandbox*/"gXg1nSunmAVCLPO/X0aSm4IgHdEQWdM0DmXt64tktc4=".dm_decrypt(): isSandbox
        ]
        
        if let identifier = identifier {
            params[/*identifier*/"EuYz3wXUw7UkgAt15kk63w==".dm_decrypt()] = identifier
        }
        
        return params
    }
}

/// 上传订阅状态请求参数
struct UploadSubscriptionStatusRequest {
    /// 订单ID
    let orderId: String
    /// 支付状态
    let paymentStatus: PaymentStatus
    /// 交易ID
    let transactionId: String
    /// 原始交易ID
    let originalTransactionId: String
    /// UUID字符串
    let uuidString: String
    
    /// 转换为字典
    func toDictionary() -> [String: Any] {
        return [
            /*orderId*/"yE0AQm7ZWWsER99lal3Zpw==".dm_decrypt(): orderId,
            /*orderState*/"uZF8QyBQvxEMScbYl5EItQ==".dm_decrypt(): paymentStatus.rawValue,
            /*tranId*/"A2F0qJYoazklN5HuDEKNNw==".dm_decrypt(): transactionId,
            /*oriTranId*/"i+K59mxCPExCkQVaKZWy9Q==".dm_decrypt(): originalTransactionId,
            /*uuidString*/"y2dXBodpe0DXWKOgb1Jn2w==".dm_decrypt(): uuidString
        ]
    }
}

// MARK: - 订阅服务

/// 订阅服务
/// 负责处理应用内购买和订阅相关的网络请求
///
/// 功能特性：
/// - 产品列表获取与缓存
/// - 会员信息查询
/// - 订单创建与验证
/// - 订阅状态上传
/// - 会员信息恢复
/// - 自动重试机制
///
/// 使用示例：
/// ```swift
/// // 获取产品列表
/// let products = await SubscriptionService.shared.fetchProductList()
///
/// // 创建订单
/// let order = await SubscriptionService.shared.createOrder(commodityId: "product_001")
/// ```
class SubscriptionService {
    
    // MARK: - 单例
    
    static let shared = SubscriptionService()
    
    // MARK: - 配置
    
    /// 配置信息
    private let configuration: SubscriptionConfiguration
    
    // MARK: - 线程安全队列
    
    /// 串行队列，用于保证数据访问的线程安全
    private let syncQueue = DispatchQueue(label: "com.sdk.subscription.service", qos: .userInitiated)
    
    // MARK: - 缓存数据
    
    /// 产品配置缓存
    private var _cachedProductConfig: ProductConfigModel?
    
    /// 会员信息缓存
    private var _cachedMemberInfo: MemberInfoModel?
    
    /// 会员信息缓存时间
    private var _memberInfoCacheTime: Date?
    
    // MARK: - 公开属性
    
    /// 产品配置缓存（线程安全访问）
    var cachedProductConfig: ProductConfigModel? {
        get {
            return syncQueue.sync { _cachedProductConfig }
        }
        set {
            syncQueue.sync { _cachedProductConfig = newValue }
        }
    }
    
    /// 会员信息缓存（线程安全访问）
    var cachedMemberInfo: MemberInfoModel? {
        return syncQueue.sync { _cachedMemberInfo }
    }
    
    // MARK: - 初始化
    
    /// 使用默认配置初始化
    private convenience init() {
        self.init(configuration: .default)
    }
    
    /// 使用自定义配置初始化
    /// - Parameter configuration: 订阅服务配置
    init(configuration: SubscriptionConfiguration) {
        self.configuration = configuration
    }
    
    // MARK: - 公开方法 - 产品管理
    
    /// 获取商品列表
    /// - Parameter forceRefresh: 是否强制刷新（忽略缓存）
    /// - Returns: 产品配置模型
    @discardableResult
    func fetchProductList(forceRefresh: Bool = false) async -> ProductConfigModel? {
        // 如果有缓存且不强制刷新，直接返回缓存
        if !forceRefresh, let cached = cachedProductConfig {
            logDebug("✅ 使用缓存的产品配置")
            return cached
        }
        
        logDebug("📤 开始获取产品列表")
        
        var result = await NetworkService<ProductConfigModel>.execute(
            endpoint: .productList,
            parameters: [:]
        )
        
        // 保存到本地文件
        if let result = result {
            result.saveToFile(fileName: configuration.productConfigFileName)
            logDebug("✅ 产品列表获取成功，已保存到本地")
        }
        
        // 如果网络请求失败，尝试从本地加载
        if result == nil {
            result = ProductConfigModel.loadFromFile(fileName: configuration.productConfigFileName)
            if result != nil {
                logDebug("📂 从本地文件加载产品配置")
            } else {
                logDebug("❌ 产品列表获取失败")
            }
        }
        
        // 更新缓存
        cachedProductConfig = result
        
        return result
    }
    
    // MARK: - 公开方法 - 会员管理
    
    /// 获取用户会员信息
    /// - Parameters:
    ///   - retryCount: 重试次数
    ///   - useCache: 是否使用缓存
    /// - Returns: 会员信息模型
    @discardableResult
    func fetchMemberInfo(retryCount: Int? = nil, useCache: Bool = false) async -> MemberInfoModel? {
        // 检查缓存
        if useCache, let cached = getCachedMemberInfoIfValid() {
            logDebug("✅ 使用缓存的会员信息")
            return cached
        }
        
        let retry = retryCount ?? configuration.defaultRetryCount
        
        logDebug("📤 开始获取会员信息（重试次数: \(retry)）")
        
        let encryptedDeviceId = SDKCore.shared.uniqueDeviceId().sdk_aesEncrypt(
            key: SDKEnvironment.encryptionKey,
            iv: SDKEnvironment.encryptionIV
        )
        
        let params: [String: Any] = [
            /*markId*/"4VisM0N5ef5sTt3NdHEXSQ==".dm_decrypt(): "SEC-\(encryptedDeviceId)",
            /*showBuyCount*/"41eIajLDiWKiCz8kPB26Pg==".dm_decrypt(): true
        ]
        
        let result = await NetworkService<MemberInfoModel>.execute(
            endpoint: .memberInfo,
            parameters: params
        )
        
        // 如果失败或非VIP用户，且还有重试次数，则重试
        if (result == nil || result?.isVipUser == false) && retry > 1 {
            logDebug("⚠️ 会员信息获取失败或非VIP，重试中...")
            return await fetchMemberInfo(retryCount: retry - 1, useCache: false)
        }
        
        // 更新缓存
        if let result = result {
            updateMemberInfoCache(result)
            logDebug("✅ 会员信息获取成功")
        } else {
            logDebug("❌ 会员信息获取失败")
        }
        return result
    }
    
    // MARK: - 公开方法 - 订单管理
    
    /// 创建订单
    /// - Parameter request: 创建订单请求参数
    /// - Returns: 新订单模型
    @discardableResult
    func createOrder(_ request: CreateOrderRequest) async -> NewOrderModel? {
        logDebug("📤 开始创建订单: \(request.commodityId)")
        
        let result = await NetworkService<NewOrderModel>.execute(
            endpoint: .createOrder,
            parameters: request.toDictionary()
        )
        
        if result != nil {
            logDebug("✅ 订单创建成功")
        } else {
            logDebug("❌ 订单创建失败")
        }
        
        return result
    }
    
    /// 创建订单（便捷方法）
    /// - Parameters:
    ///   - commodityId: 商品ID
    ///   - quantity: 商品数量
    ///   - orderType: 订单类型
    ///   - identifier: 用户标识
    ///   - transferParam: 透传参数
    /// - Returns: 新订单模型
    @discardableResult
    func createOrder(commodityId: String,
                     quantity: Int = 1,
                     orderType: OrderType = .iap,
                     identifier: String? = nil,
                     transferParam: String? = nil) async -> NewOrderModel? {
        let request = CreateOrderRequest(
            commodityId: commodityId,
            quantity: quantity,
            orderType: orderType,
            identifier: identifier,
            transferParam: transferParam
        )
        return await createOrder(request)
    }
    
    // MARK: - 公开方法 - 订阅验证
    
    /// 服务器验证订阅
    /// - Parameter request: 验证订阅请求参数
    /// - Parameter retryCount: 重试次数
    /// - Returns: 服务器响应模型
    @discardableResult
    func verifySubscription(_ request: VerifySubscriptionRequest, retryCount: Int? = nil) async -> ServerResponseModel? {
        let retry = retryCount ?? configuration.defaultRetryCount
        
        logDebug("📤 开始验证订阅: \(request.transactionId)（重试次数: \(retry)）")
        
        let result = await NetworkService<ServerResponseModel>.execute(
            endpoint: .verifyOrder,
            parameters: request.toDictionary()
        )
        
        // 如果失败且还有重试次数，则重试
        if (result == nil || result?.isSuccess == false) && retry > 1 {
            logDebug("⚠️ 订阅验证失败，重试中...")
            return await verifySubscription(request, retryCount: retry - 1)
        }
        
        if result?.isSuccess == true {
            logDebug("✅ 订阅验证成功")
        } else {
            logDebug("❌ 订阅验证失败")
        }
        
        return result
    }
    
    /// 服务器验证订阅（便捷方法）
    /// - Parameters:
    ///   - transactionId: 交易ID
    ///   - isSandbox: 是否沙盒环境
    ///   - identifier: 用户标识
    ///   - retryCount: 重试次数
    /// - Returns: 服务器响应模型
    @discardableResult
    func verifySubscription(transactionId: String,
                           isSandbox: Bool,
                           identifier: String? = nil,
                           retryCount: Int? = nil) async -> ServerResponseModel? {
        let request = VerifySubscriptionRequest(
            transactionId: transactionId,
            isSandbox: isSandbox,
            identifier: identifier
        )
        return await verifySubscription(request, retryCount: retryCount)
    }
    
    // MARK: - 公开方法 - 订阅状态
    
    /// 上传用户订阅状态
    /// - Parameter request: 上传订阅状态请求参数
    /// - Returns: 服务器响应模型
    @discardableResult
    func uploadSubscriptionStatus(_ request: UploadSubscriptionStatusRequest) async -> ServerResponseModel? {
        logDebug("📤 开始上传订阅状态: \(request.paymentStatus.description)")
        
        let result = await NetworkService<ServerResponseModel>.execute(
            endpoint: .uploadPaymentStatus,
            parameters: request.toDictionary()
        )
        
        if result?.isSuccess == true {
            logDebug("✅ 订阅状态上传成功")
        } else {
            logDebug("❌ 订阅状态上传失败")
        }
        
        return result
    }
    
    /// 上传用户订阅状态（便捷方法）
    /// - Parameters:
    ///   - isSuccess: 是否成功
    ///   - orderId: 订单ID
    ///   - uuidString: UUID字符串
    ///   - transactionId: 交易ID
    ///   - originalTransactionId: 原始交易ID
    /// - Returns: 服务器响应模型
    @discardableResult
    func uploadSubscriptionStatus(isSuccess: Bool,
                                  orderId: String,
                                  uuidString: String,
                                  transactionId: String,
                                  originalTransactionId: String = "") async -> ServerResponseModel? {
        let request = UploadSubscriptionStatusRequest(
            orderId: orderId,
            paymentStatus: isSuccess ? .success : .failure,
            transactionId: transactionId,
            originalTransactionId: originalTransactionId,
            uuidString: uuidString
        )
        return await uploadSubscriptionStatus(request)
    }
    
    // MARK: - 公开方法 - 恢复购买
    
    /// 恢复用户会员信息
    /// - Parameters:
    ///   - orderList: 订单列表
    ///   - identifier: 用户标识
    /// - Returns: 服务器响应模型
    @discardableResult
    func restoreMemberInfo(orderList: [[String: Any]], identifier: String? = nil) async -> ServerResponseModel? {
        logDebug("📤 开始恢复会员信息（订单数量: \(orderList.count)）")
        
        var params: [String: Any] = [
            /*orderInfoList*/"SJpj9lMp7Z4PmYnEJVRoeA==".dm_decrypt(): orderList
        ]
        
        if let identifier = identifier {
            params[/*identifier*/"EuYz3wXUw7UkgAt15kk63w==".dm_decrypt()] = identifier
        }
        
        let result = await NetworkService<ServerResponseModel>.execute(
            endpoint: .restoreOrder,
            parameters: params
        )
        
        if result?.isSuccess == true {
            logDebug("✅ 会员信息恢复成功")
        } else {
            logDebug("❌ 会员信息恢复失败")
        }
        
        return result
    }
    
    // MARK: - 公开方法 - 缓存管理
    
    /// 清除产品配置缓存
    func clearProductConfigCache() {
        syncQueue.sync {
            _cachedProductConfig = nil
        }
        logDebug("🗑️ 已清除产品配置缓存")
    }
    
    /// 清除会员信息缓存
    func clearMemberInfoCache() {
        syncQueue.sync {
            _cachedMemberInfo = nil
            _memberInfoCacheTime = nil
        }
        logDebug("🗑️ 已清除会员信息缓存")
    }
    
    /// 清除所有缓存
    func clearAllCache() {
        clearProductConfigCache()
        clearMemberInfoCache()
        logDebug("🗑️ 已清除所有缓存")
    }
    
    // MARK: - 私有方法 - 缓存管理
    
    /// 获取缓存的会员信息（如果有效）
    /// - Returns: 会员信息模型
    private func getCachedMemberInfoIfValid() -> MemberInfoModel? {
        return syncQueue.sync {
            guard let cached = _cachedMemberInfo,
                  let cacheTime = _memberInfoCacheTime else {
                return nil
            }
            
            let elapsed = Date().timeIntervalSince(cacheTime)
            if elapsed < configuration.memberInfoCacheDuration {
                return cached
            }
            
            // 缓存已过期
            _cachedMemberInfo = nil
            _memberInfoCacheTime = nil
            return nil
        }
    }
    
    /// 更新会员信息缓存
    /// - Parameter memberInfo: 会员信息模型
    private func updateMemberInfoCache(_ memberInfo: MemberInfoModel) {
        syncQueue.sync {
            _cachedMemberInfo = memberInfo
            _memberInfoCacheTime = Date()
        }
    }
    
    // MARK: - 私有方法 - 日志
    
    /// 调试日志
    /// - Parameter message: 日志消息
    private func logDebug(_ message: String) {
        #if DEBUG
        if configuration.enableDebugLog {
            print("💳 SubscriptionService: \(message)")
        }
        #endif
    }
}

// MARK: - 便捷扩展

extension SubscriptionService {
    
    /// 检查用户是否为VIP
    /// - Returns: 是否为VIP
    func checkVIPStatus() async -> Bool {
        if let memberInfo = await fetchMemberInfo() {
            return memberInfo.isVipUser ?? false
        }
        return false
    }
    
    /// 完整的购买流程
    /// - Parameters:
    ///   - commodityId: 商品ID
    ///   - transactionId: 交易ID
    ///   - isSandbox: 是否沙盒环境
    /// - Returns: 是否成功
    func completePurchaseFlow(commodityId: String, transactionId: String, isSandbox: Bool) async -> Bool {
        // 1. 创建订单
        guard let order = await createOrder(commodityId: commodityId) else {
            logDebug("❌ 购买流程失败：订单创建失败")
            return false
        }
        
        // 2. 验证订阅
        guard let verifyResult = await verifySubscription(
            transactionId: transactionId,
            isSandbox: isSandbox
        ), verifyResult.isSuccess else {
            logDebug("❌ 购买流程失败：订阅验证失败")
            return false
        }
        
        // 3. 上传订阅状态
        let uploadResult = await uploadSubscriptionStatus(
            isSuccess: true,
            orderId: order.orderId ?? "",
            uuidString: UUID().uuidString,
            transactionId: transactionId
        )
        
        let success = uploadResult?.isSuccess == true
        if success {
            logDebug("✅ 购买流程完成")
        } else {
            logDebug("⚠️ 购买流程部分完成：状态上传失败")
        }
        
        return success
    }
}

// MARK: - 调试支持

#if DEBUG
extension SubscriptionService {
    
    /// 打印服务状态
    func printStatus() {
        let hasProductConfig = cachedProductConfig != nil
        let hasMemberInfo = cachedMemberInfo != nil
        
        syncQueue.sync {
            let cacheAge: String
            if let cacheTime = _memberInfoCacheTime {
                let elapsed = Date().timeIntervalSince(cacheTime)
                cacheAge = String(format: "%.1f秒前", elapsed)
            } else {
                cacheAge = "无"
            }
            
            print("""
            💳 SubscriptionService 状态:
            - 产品配置缓存: \(hasProductConfig ? "有" : "无")
            - 会员信息缓存: \(hasMemberInfo ? "有" : "无")
            - 会员信息缓存时间: \(cacheAge)
            - 缓存有效期: \(configuration.memberInfoCacheDuration)秒
            - 默认重试次数: \(configuration.defaultRetryCount)
            """)
        }
    }
    
    /// 获取详细信息字典
    func getDetailedInfo() -> [String: Any] {
        let hasProductConfig = cachedProductConfig != nil
        let hasMemberInfo = cachedMemberInfo != nil
        
        return syncQueue.sync {
            var info: [String: Any] = [
                /*hasProductConfig*/"IUd3xXC+LZ5T3TrpwKBjmb47xrEnQ45K5rUJdNtCkhs=".dm_decrypt(): hasProductConfig,
                /*hasMemberInfo*/"mfCMWS416cVhPYHSeWLNpw==".dm_decrypt(): hasMemberInfo,
                /*cacheDuration*/"5ITvBb7PrB9MrfsPPFF+4Q==".dm_decrypt(): configuration.memberInfoCacheDuration,
                /*defaultRetryCount*/"4MBJhSveXH13qCpl0mA+7X5jJNjHGI3cIw9qVLTwbfg=".dm_decrypt(): configuration.defaultRetryCount
            ]
            
            if let cacheTime = _memberInfoCacheTime {
                info[/*cacheAge*/"MRX5WKJS52xPwXiOGa0aDQ==".dm_decrypt()] = Date().timeIntervalSince(cacheTime)
            }
            
            return info
        }
    }
}
#endif
