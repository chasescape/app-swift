//
//  PaymentProcessor.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation
import StoreKit
import Combine

/// 支付处理器
class PaymentProcessor {
    
    // MARK: - 单例
    
    static let shared = PaymentProcessor()
    
    @Published var memberInfo: MemberInfoModel?
    
    // MARK: - 属性
    
    /// 所有产品
    var allProducts: [Product] = []
    
    // MARK: - 私有属性
    
    /// 支付监听任务
    private var paymentListenerTask: Task<Void, Error>?
    
    // MARK: - 析构
    
    deinit {
        paymentListenerTask?.cancel()
    }
    
    // MARK: - 公开方法
    
    /// 订阅商品
    /// - Parameters:
    ///   - commodityId: 商品ID
    ///   - productId: 产品ID
    /// - Returns: 支付结果
    func subscribe(commodityId: String, productId: String) async -> PaymentResult {
        #if DEBUG
        print("💳 开始订阅流程 - commodityId: \(commodityId), productId: \(productId)")
        #endif
        
        guard canMakePayments() else {
            let errorMsg = "当前设备不支持支付"
            reportPaymentEvent(status: .statusTwo, orderId: "", uuid: "", transactionId: "", isSandbox: false, message: errorMsg)
            #if DEBUG
            print("💳 订阅失败：\(errorMsg)")
            #endif
            return .failure(.otherError)
        }
        
        guard let product = await fetchProduct(productId: productId) else {
            let errorMsg = "未找到商品：\(productId)"
            reportPaymentEvent(status: .statusTwo, orderId: "", uuid: "", transactionId: "", isSandbox: false, message: errorMsg)
            #if DEBUG
            print("💳 订阅失败：\(errorMsg)")
            #endif
            return .failure(.otherError)
        }
        
        #if DEBUG
        print("💳 成功获取商品信息 - productId: \(product.id), price: \(product.price)")
        #endif
        
        guard let orderModel = await createOrder(commodityId: commodityId) else {
            let errorMsg = "创建服务器订单失败"
            reportPaymentEvent(status: .statusTwo, orderId: "", uuid: "", transactionId: "", isSandbox: false, message: errorMsg)
            #if DEBUG
            print("💳 订阅失败：\(errorMsg)")
            #endif
            return .failure(.failed)
        }
        
        let orderId = orderModel.orderId ?? ""
        let uuid = orderModel.uuidString ?? ""
        
        #if DEBUG
        print("💳 成功创建服务器订单 - orderId: \(orderId), uuid: \(uuid)")
        #endif
        
        do {
            reportPaymentEvent(status: .statusOne, orderId: orderId, uuid: uuid, transactionId: "", isSandbox: false, message: "")
            let purchaseResult = try await executePurchase(product: product, uuid: uuid, orderId: orderId)
            
            return await processPurchaseResult(purchaseResult, orderId: orderId, uuid: uuid)
        } catch {
            let errorMsg = "执行购买失败: \(error.localizedDescription)"
            reportPaymentEvent(status: .statusTwo, orderId: orderId, uuid: uuid, transactionId: "", isSandbox: false, message: errorMsg)
            #if DEBUG
            print("💳 订阅失败：\(errorMsg)")
            #endif
            return .failure(.failed)
        }
    }
    
    /// 恢复购买
    /// - Returns: 支付结果
    func restore() async throws -> PaymentResult {
        #if DEBUG
        print("💳 开始恢复购买...")
        #endif
        
        try await AppStore.sync()
        
        let transactions = await fetchCurrentEntitlements()
        
        guard !transactions.isEmpty else {
            #if DEBUG
            print("💳 没有可恢复的购买")
            #endif
            return .failure(.noRestore)
        }
        
        let _ = await SubscriptionService.shared.restoreMemberInfo(orderList: transactions)
        
        let memberInfo = await refreshMemberInfo(retryCount: 3)
        
        updateMemberInfo(with: memberInfo)
        
        let isSuccess = memberInfo?.isVipUser == true
        #if DEBUG
        print("💳 恢复购买完成，结果：\(isSuccess ? "成功" : "失败")")
        #endif
        
        return isSuccess ? .success(.restore) : .failure(.noRestore)
    }
    
    /// 获取所有产品
    /// - Returns: 产品数组
    @discardableResult
    func fetchAllProducts() async throws -> [Product] {
        #if DEBUG
        print("💳 开始获取商品信息...")
        #endif
        
        let productIds = extractProductIds()
        
        guard !productIds.isEmpty else {
            let error = NSError(domain: "PaymentProcessor", code: 404, userInfo: [NSLocalizedDescriptionKey: "未找到商品"])
            #if DEBUG
            print("💳 获取商品失败：\(error.localizedDescription)")
            #endif
            throw error
        }
        
        let products = try await Product.products(for: productIds)
        self.allProducts = products
        
        #if DEBUG
        print("💳 成功获取 \(products.count) 个商品")
        #endif
        return products
    }
    
    /// 检查是否可以支付
    /// - Returns: 是否可以支付
    func canMakePayments() -> Bool {
        if #available(iOS 18, *) {
            return AppStore.canMakePayments
        } else {
            return SKPaymentQueue.canMakePayments()
        }
    }
    
    // MARK: - 私有方法
    
    /// 设置支付监听器
    func setupPaymentListener() {
        guard paymentListenerTask == nil else { return }
        
        paymentListenerTask = Task.detached { [weak self] in
            await self?.handlePaymentUpdates()
        }
    }
    
    /// 处理支付更新
    private func handlePaymentUpdates() async {
        for await result in Transaction.updates {
            do {
                let transaction = try result.payloadValue
                #if DEBUG
                print("💳 收到交易更新：\(transaction.id)")
                #endif
                
                let isRenewal = await checkRenewal(transaction: transaction)
                
                if isRenewal {
                    #if DEBUG
                    print("💳 处理续订订单：\(transaction.id)")
                    #endif
                    await transaction.finish()
                }
            } catch {
                #if DEBUG
                print("💳 处理交易更新失败：\(error)")
                #endif
            }
        }
    }
    
    /// 检查是否为续订
    private func checkRenewal(transaction: Transaction) async -> Bool {
        if #available(iOS 17, *) {
            return transaction.reason == .renewal
        } else {
            return transaction.reasonStringRepresentation.lowercased().contains("renewal")
        }
    }
    
    /// 获取产品
    private func fetchProduct(productId: String) async -> Product? {
        do {
            let products = try await Product.products(for: [productId])
            return products.first
        } catch {
            #if DEBUG
            print("💳 获取商品失败：\(error)")
            #endif
            return nil
        }
    }
    
    /// 创建订单
    private func createOrder(commodityId: String) async -> NewOrderModel? {
        return await SubscriptionService.shared.createOrder(commodityId: commodityId)
    }
    
    /// 执行购买
    private func executePurchase(product: Product, uuid: String, orderId: String) async throws -> Product.PurchaseResult {
        var options: Set<Product.PurchaseOption> = [.quantity(1)]
        
        if !uuid.isEmpty, let uuidObject = UUID(uuidString: uuid) {
            options.insert(.appAccountToken(uuidObject))
        }
        
        #if DEBUG
        print("💳 开始执行购买 - productId: \(product.id), uuid: \(uuid)")
        #endif
        
        let maxRetries = 2
        var lastError: Error?
        
        reportPaymentEvent(status: .statusThree, orderId: orderId, uuid: uuid, transactionId: "", isSandbox: false, message: "")
        
        for attempt in 1...maxRetries {
            do {
                let result = try await product.purchase(options: options)
                #if DEBUG
                print("💳 购买执行成功 - 尝试次数: \(attempt)")
                #endif
                return result
            } catch {
                lastError = error
                #if DEBUG
                print("💳 购买执行失败 - 尝试次数: \(attempt), 错误: \(error.localizedDescription)")
                #endif
                
                if attempt < maxRetries {
                    try await Task.sleep(nanoseconds: 1_000_000_000)
                }
            }
        }
        
        throw lastError ?? NSError(domain: "PaymentProcessor", code: -1, userInfo: [NSLocalizedDescriptionKey: "购买执行失败"])
    }
    
    /// 处理购买结果
    private func processPurchaseResult(_ result: Product.PurchaseResult, orderId: String, uuid: String) async -> PaymentResult {
        switch result {
        case .success(let verification):
            return await handleSuccessfulPurchase(verification, orderId: orderId, uuid: uuid)
            
        case .userCancelled:
            return await handleCancelledPurchase(orderId: orderId, uuid: uuid)
            
        case .pending:
            return await handlePendingPurchase(orderId: orderId, uuid: uuid)
            
        @unknown default:
            return await handleUnknownResult(orderId: orderId, uuid: uuid)
        }
    }
    
    /// 处理成功购买
    private func handleSuccessfulPurchase(_ verification: VerificationResult<Transaction>, orderId: String, uuid: String) async -> PaymentResult {
        switch verification {
        case .verified(let transaction):
            return await processVerifiedTransaction(transaction, orderId: orderId, uuid: uuid)
            
        case .unverified(_, let error):
            return await handleUnverifiedTransaction(error, orderId: orderId, uuid: uuid)
        }
    }
    
    /// 处理已验证交易
    private func processVerifiedTransaction(_ transaction: Transaction, orderId: String, uuid: String) async -> PaymentResult {
        let transactionId = String(transaction.id)
        let uuidString = transaction.appAccountToken?.uuidString ?? ""
        let isSandbox = checkSandbox(transaction: transaction)
        
        await SubscriptionService.shared.uploadSubscriptionStatus(
            isSuccess: true,
            orderId: orderId,
            uuidString: uuidString,
            transactionId: transactionId
        )
        
        reportPaymentEvent(
            status: .statusFour,
            orderId: orderId,
            uuid: uuidString,
            transactionId: transactionId,
            isSandbox: isSandbox,
            message: ""
        )
        
        let verificationResult = await SubscriptionService.shared.verifySubscription(
            transactionId: transactionId,
            isSandbox: isSandbox
        )
        
        let isSuccess = verificationResult?.isSuccess ?? false
        let errorMsg = verificationResult?.message ?? ""
        
        if isSuccess {
            reportPaymentEvent(
                status: .statusSix,
                orderId: orderId,
                uuid: uuidString,
                transactionId: transactionId,
                isSandbox: isSandbox,
                message: ""
            )
        } else {
            reportPaymentEvent(
                status: .statusSeven,
                orderId: orderId,
                uuid: uuidString,
                transactionId: transactionId,
                isSandbox: isSandbox,
                message: errorMsg
            )
        }
        
        await refreshUserInfo()
        
        if isSuccess {
            await transaction.finish()
            return .success(.payment)
        } else {
            return .failure(.failed)
        }
    }
    
    /// 处理未验证交易
    private func handleUnverifiedTransaction(_ error: Error, orderId: String, uuid: String) async -> PaymentResult {
        await SubscriptionService.shared.uploadSubscriptionStatus(
            isSuccess: false,
            orderId: orderId,
            uuidString: uuid,
            transactionId: ""
        )
        
        reportPaymentEvent(
            status: .statusFive,
            orderId: orderId,
            uuid: uuid,
            transactionId: "",
            isSandbox: false,
            message: error.localizedDescription
        )
        
        return .failure(.failed)
    }
    
    /// 处理取消购买
    private func handleCancelledPurchase(orderId: String, uuid: String) async -> PaymentResult {
        await SubscriptionService.shared.uploadSubscriptionStatus(
            isSuccess: false,
            orderId: orderId,
            uuidString: uuid,
            transactionId: ""
        )
        
        reportPaymentEvent(
            status: .statusFive,
            orderId: orderId,
            uuid: uuid,
            transactionId: "",
            isSandbox: false,
            message: "用户取消了支付"
        )
        
        return .failure(.cancelled)
    }
    
    /// 处理待处理购买
    private func handlePendingPurchase(orderId: String, uuid: String) async -> PaymentResult {
        await SubscriptionService.shared.uploadSubscriptionStatus(
            isSuccess: false,
            orderId: orderId,
            uuidString: uuid,
            transactionId: ""
        )
        
        reportPaymentEvent(
            status: .statusFive,
            orderId: orderId,
            uuid: uuid,
            transactionId: "",
            isSandbox: false,
            message: "异常错误：支付Pending"
        )
        
        return .failure(.failed)
    }
    
    /// 处理未知结果
    private func handleUnknownResult(orderId: String, uuid: String) async -> PaymentResult {
        #if DEBUG
        print("⚠️ 支付返回未知状态 - orderId: \(orderId), uuid: \(uuid)")
        print("⚠️ 可能原因：StoreKit版本兼容性问题、网络异常、商品配置问题或沙盒环境异常")
        #endif
        
        let diagnosticInfo = await collectDiagnosticInfo()
        #if DEBUG
        print("⚠️ 诊断信息：\(diagnosticInfo)")
        #endif
        
        await SubscriptionService.shared.uploadSubscriptionStatus(
            isSuccess: false,
            orderId: orderId,
            uuidString: uuid,
            transactionId: ""
        )
        
        reportPaymentEvent(
            status: .statusFive,
            orderId: orderId,
            uuid: uuid,
            transactionId: "",
            isSandbox: false,
            message: "异常错误：支付返回未知状态 - \(diagnosticInfo)"
        )
        
        return .failure(.failed)
    }
    
    /// 收集诊断信息
    private func collectDiagnosticInfo() async -> String {
        var info: [String] = []
        
        info.append("iOS版本: \(UIDevice.current.systemVersion)")
        info.append("设备型号: \(UIDevice.current.model)")
        
        if let reachability = try? await checkNetworkStatus() {
            info.append("网络状态: \(reachability)")
        }
        
        let canMakePayments = canMakePayments()
        info.append("StoreKit可用: \(canMakePayments)")
        
        info.append("可用商品数量: \(allProducts.count)")
        
        return info.joined(separator: ", ")
    }
    
    /// 检查网络状态
    private func checkNetworkStatus() async throws -> String {
        let url = URL(string: "https://www.apple.com")!
        let (_, response) = try await URLSession.shared.data(from: url)
        
        if let httpResponse = response as? HTTPURLResponse {
            return "HTTP \(httpResponse.statusCode)"
        }
        return /*未知*/"CDWMtd40ByvKhI6RGEEa3Q==".dm_decrypt()
    }
    
    /// 检查是否为沙盒环境
    private func checkSandbox(transaction: Transaction) -> Bool {
        if #available(iOS 16.0, *) {
            return transaction.environment == .sandbox
        } else {
            return transaction.environmentStringRepresentation.lowercased().contains("sandbox")
        }
    }
    
    /// 刷新用户信息
    private func refreshUserInfo() async {
        let memberInfo = await SubscriptionService.shared.fetchMemberInfo(retryCount: 5)
        await MainActor.run {
            self.memberInfo = memberInfo
        }
        
        let isVip = memberInfo?.isVipUser ?? false
        
        if memberInfo == nil || !isVip {
            Task {
                let retryMemberInfo = await SubscriptionService.shared.fetchMemberInfo(retryCount: 5)
                await MainActor.run {
                    self.memberInfo = retryMemberInfo
                }
            }
        }
    }
    
    /// 获取当前有效交易
    private func fetchCurrentEntitlements() async -> [[String: Any]] {
        var transactions: [[String: Any]] = []
        
        for await transaction in Transaction.currentEntitlements {
            do {
                let payload = try transaction.payloadValue
                await payload.finish()
                
                if payload.productType != .nonRenewable {
                    #if DEBUG
                    print("💳 恢复购买：\(payload.productID)")
                    #endif
                    
                    let transactionData: [String: Any] = [
                        /*transactionId*/"+h4Hzdu/NHUy8LDJQZOUqg==".dm_decrypt(): payload.id,
                        "originTransactionId": payload.originalID
                    ]
                    transactions.append(transactionData)
                }
            } catch {
                #if DEBUG
                print("💳 处理恢复购买交易失败：\(error)")
                #endif
            }
        }
        
        return transactions
    }
    
    /// 刷新会员信息
    private func refreshMemberInfo(retryCount: Int) async -> MemberInfoModel? {
        return await SubscriptionService.shared.fetchMemberInfo(retryCount: retryCount)
    }
    
    /// 更新会员信息
    private func updateMemberInfo(with memberInfo: MemberInfoModel?) {
        self.memberInfo = memberInfo
    }
    
    /// 提取产品ID
    private func extractProductIds() -> [String] {
        let goodList = SubscriptionService.shared.cachedProductConfig?.pageConfigs ?? []
        var productIds: [String] = []
        
        for model in goodList {
            if let items = model.productList {
                for item in items {
                    if let id = item.detailInfo?.productId {
                        productIds.append(id)
                    }
                }
            }
        }
        
        return productIds
    }
}

// MARK: - 支付事件上报

extension PaymentProcessor {
    
    /// 支付事件状态
    enum PaymentEventStatus: Int, CaseIterable {
        case statusOne = 1
        case statusTwo = 2
        case statusThree = 3
        case statusFour = 4
        case statusFive = 5
        case statusSix = 6
        case statusSeven = 7
    }
    
    /// 上报支付事件
    /// - Parameters:
    ///   - status: 事件状态
    ///   - orderId: 订单ID
    ///   - uuid: UUID
    ///   - transactionId: 交易ID
    ///   - isSandbox: 是否沙盒环境
    ///   - message: 错误消息
    private func reportPaymentEvent(
        status: PaymentEventStatus,
        orderId: String,
        uuid: String,
        transactionId: String,
        isSandbox: Bool,
        message: String
    ) {
        let params: [String: Any] = [
            /*state*/"yuPGzqoes6iOMuI2BrZIrQ==".dm_decrypt(): status.rawValue,
            /*orderId*/"yE0AQm7ZWWsER99lal3Zpw==".dm_decrypt(): orderId,
            /*uuidString*/"y2dXBodpe0DXWKOgb1Jn2w==".dm_decrypt(): uuid,
            "transactionIdentifier": transactionId,
            "sandbox": isSandbox,
            "msg": message
        ]
        
        #if DEBUG
        print("💳 上报支付事件：\(status.rawValue) - \(params)")
        #endif
        
        AnalyticsManager.track(eventType: .purchase) { builder in
            builder.withCustomParams(params)
        }
    }
}

// MARK: - 支付结果

extension PaymentProcessor {
    
    /// 支付结果
    enum PaymentResult {
        case success(PaymentSuccessType)
        case failure(PaymentFailureType)
    }
    
    /// 支付成功类型
    enum PaymentSuccessType: Int {
        case payment
        case restore
    }
    
    /// 支付失败类型
    enum PaymentFailureType: Int {
        case cancelled
        case failed
        case noRestore
        case otherError
    }
}

