//
//  SDKCore.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation
import FCUUID
import BDASignalSDK
import Alamofire

/// SDK核心管理器
class SDKCore {
    
    // MARK: - 单例
    
    static let shared = SDKCore()
    
    // MARK: - 私有属性
    
    private var gdtActionIdentifier: String = ""
    private var gdtSecretKey: String = ""
    private var domainName: String = ""
    private var productIdentifier: String = ""
    
    private var openURLPath: String = ""
    private var gdtInitialized = false
    private var delayDuration: Double = 0
    private var requestTag: String = "custom_request"
    
    // MARK: - 初始化
    
    private init() {}
    
    // MARK: - 公开方法
    
    /// 初始化SDK
    /// - Parameters:
    ///   - productId: 产品ID
    ///   - domainName: 域名
    ///   - requestTag: 请求标签
    ///   - delaySeconds: 延迟秒数
    ///   - gdtActionId: 广点通Action ID
    ///   - gdtSecretKey: 广点通密钥
    func initialize(productId: String,
                   domainName: String,
                   requestTag: String,
                   delaySeconds: Double = 0,
                   gdtActionId: String = "",
                   gdtSecretKey: String = "") {
        self.productIdentifier = productId
        self.domainName = domainName
        self.requestTag = requestTag
        self.delayDuration = delaySeconds
        self.gdtActionIdentifier = gdtActionId
        self.gdtSecretKey = gdtSecretKey
    }
    
    /// 获取域名URL
    /// - Returns: 域名URL字符串
    func domainURL() -> String {
        return self.domainName
    }
    
    /// 获取产品ID
    /// - Returns: 产品ID
    func productId() -> String {
        return self.productIdentifier
    }
    
    /// 设置打开URL
    /// - Parameter urlString: URL字符串
    func setOpenURL(_ urlString: String) {
        openURLPath = urlString
    }
    
    /// 获取设备唯一标识
    /// - Returns: 设备ID
    func uniqueDeviceId() -> String {
        let cacheId = UserDefaults.standard.string(forKey: "uniqueDeviceId") ?? ""
        if !cacheId.isEmpty {
            return cacheId
        }
        return originUniqueDeviceId()
    }
    
    /// 获取原始设备ID
    func originUniqueDeviceId() -> String {
        return FCUUID.uuidForDevice() ?? ""
    }
    
    /// 设置设备唯一标识
    /// - Parameter deviceId: 设备ID
    func setUniqueDeviceId(_ deviceId: String) {
        UserDefaults.standard.set(deviceId, forKey: "uniqueDeviceId")
        UserDefaults.standard.synchronize()
    }
    
    /// 移除设备唯一标识
    func removeCacheUniqueDeviceId() {
        UserDefaults.standard.removeObject(forKey: "uniqueDeviceId")
        UserDefaults.standard.synchronize()
    }
    
    /// 获取产品配置
    func productConfigModel() -> ProductConfigModel?{
        return SubscriptionService.shared.cachedProductConfig
    }
    
    /// 获取评审状态
    func reviewStatus() -> Bool{
        return ReviewService.cachedReviewStatus.reviewState
    }
    
    /// 获取反馈URL
    func feedbackURLString() -> String{
        struct Empty: Codable {}
        let client = NetworkClient<Empty>()
        let baseURL = client.baseURL
        let path = /*/tool_frontend_service/iCustomerServiceSub*/"27014eIIsW66uPsxClnIzyv3+FdyhpZ/60gp0lwVcp4RHYYRGIgDH92Wh1urYcmx".dm_decrypt()
        
        // 获取请求头参数
        let header = client.buildHeader(endpointPath: "placeholder", method: .post)
        
        // 构建查询参数
        let parameters: [String: String] = [
            /*prdId*/"xthiY0sJ16Y6aqnIIpefmw==".dm_decrypt(): SDKCore.shared.productId(),
            /*deviceId*/"bos97cB1IDgnlxYp5ns8Dg==".dm_decrypt(): SDKCore.shared.uniqueDeviceId(),
            /*appVersion*/"/VAFkC3CMghisQxKqSSRNg==".dm_decrypt(): SDKEnvironment.appVersion,
            /*activityChannel*/"RliRGH/9mdv/pFAm9tvRjw==".dm_decrypt(): header[/*activityChannel*/"RliRGH/9mdv/pFAm9tvRjw==".dm_decrypt()] as? String ?? "",
            /*currentChannel*/"8yuhkZj/0PgsOpCYFMz+Cg==".dm_decrypt(): header[/*currentChannel*/"8yuhkZj/0PgsOpCYFMz+Cg==".dm_decrypt()] as? String ?? "",
            /*signature*/"92VHtnfVxpD08VvmQEDg0g==".dm_decrypt(): header[/*signature*/"92VHtnfVxpD08VvmQEDg0g==".dm_decrypt()] as? String ?? "",
            /*appVersionCode*/"XCvwK4NQ9T1hONe/gSFUcA==".dm_decrypt(): header[/*appVersionCode*/"XCvwK4NQ9T1hONe/gSFUcA==".dm_decrypt()] as? String ?? ""
        ]
        
        // 拼接查询字符串
        let queryString = parameters
            .map { "\($0.key)=\($0.value)" }
            .joined(separator: "&")
        
        return "\(baseURL)\(path)?\(queryString)"
    }
    
    /// 获取IDFA
    func idfaValue() -> String{
        return AttributionHelper.shared.advertisingId
    }
    
    /// 获取数盟ID
    func digitalUnitId() -> String{
        return AttributionHelper.shared.digitalUnionId
    }
    
    /// 启动SDK
    func launch() async {
        PaymentProcessor.shared.setupPaymentListener()
        let isConnected = await NetworkMonitor.shared.waitForConnection()
        guard isConnected else { return }
        
        let actionId = self.gdtActionIdentifier
        let secretKey = self.gdtSecretKey
        
        if !actionId.isEmpty && !secretKey.isEmpty {
            await MainActor.run {
                GDTAction.`init`(actionId, secretKey: secretKey)
                GDTAction.start()
                self.gdtInitialized = true
            }
            
            if !self.openURLPath.isEmpty {
                GDTAction.logAction(/*START_APP*/"kzxO7pVnXO2CPPOC8pCqiQ==".dm_decrypt(), actionParam: [/*open_url*/"rCJfh5ChC7NNL1YgHq8V4w==".dm_decrypt(): self.openURLPath])
            }
        }
        
        AnalyticsManager.trackLaunch()
        AnalyticsManager.startMonitoring()
        try? await Task.sleep(nanoseconds: 1000_000_000)
        await AttributionHelper.shared.requestAuthorization()
        let reviewModel = await ReviewService.fetchReviewStatus()
        if !(reviewModel?.reviewState ?? true) {
            await AttributionHelper.shared.requestDigitalUnionId()
            await AttributionHelper.shared.uploadAttribution()
            #if DEBUG
            print("🚀 SDK已启动归因返回：\(Date())")
            #endif
            let hasExecuted = SDKEnvironment.hasExecutedDelay
            if !hasExecuted {
                SDKEnvironment.hasExecutedDelay = true
                let time = UInt64(self.delayDuration * 1000_000_000)
                try? await Task.sleep(nanoseconds: time)
            }
        }
        #if DEBUG
        print("🚀 SDK已启动请求商品信息：\(Date())")
        #endif
        await SubscriptionService.shared.fetchProductList(forceRefresh: true)
        await MemberABHelper.shared.fetchConfig()
        let model = await SubscriptionService.shared.fetchMemberInfo()
        PaymentProcessor.shared.memberInfo = model
    }
    
    /// 场景连接
    /// - Parameters:
    ///   - scene: 场景
    ///   - session: 会话
    ///   - connectionOptions: 连接选项
    func sceneWillConnect(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        BDASignalManager.register(withOptionalData: [kBDADSignalSDKUserUniqueId: self.uniqueDeviceId()])
        BDASignalManager.didFinishLaunching(options: nil, connect: connectionOptions)
        BDASignalManager.startSendingEvents()
    }
    
    /// 打开URL
    /// - Parameters:
    ///   - scene: 场景
    ///   - URLContexts: URL上下文集合
    func sceneOpenURLContexts(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        let context = URLContexts.first
        let urlString = context?.url.absoluteString ?? ""
        BDASignalManager.anylyseDeeplinkClickid(withOpenUrl: urlString)
        if !self.gdtActionIdentifier.isEmpty && !self.gdtSecretKey.isEmpty{
            if self.gdtInitialized{
                GDTAction.logAction(/*START_APP*/"kzxO7pVnXO2CPPOC8pCqiQ==".dm_decrypt(), actionParam: [/*open_url*/"rCJfh5ChC7NNL1YgHq8V4w==".dm_decrypt(): urlString])
            }else{
                self.openURLPath = urlString
            }
        }
    }
    
    /// 用户活动
    /// - Parameters:
    ///   - scene: 场景
    ///   - userActivity: 用户活动
    func sceneUserActivity(_ scene: UIScene, continue userActivity: NSUserActivity) {
        if userActivity.activityType == NSUserActivityTypeBrowsingWeb{
            if let urlString = userActivity.webpageURL?.absoluteString{
                if !self.gdtActionIdentifier.isEmpty && !self.gdtSecretKey.isEmpty{
                    if self.gdtInitialized{
                        GDTAction.logAction(/*START_APP*/"kzxO7pVnXO2CPPOC8pCqiQ==".dm_decrypt(), actionParam: [/*open_url*/"rCJfh5ChC7NNL1YgHq8V4w==".dm_decrypt(): urlString])
                    }else{
                        self.openURLPath = urlString
                    }
                }
            }
        }
    }
}
