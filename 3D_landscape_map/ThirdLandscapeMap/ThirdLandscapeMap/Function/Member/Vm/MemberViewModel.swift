//
//  MemberViewModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/9/26.
//

import Foundation

class MemberViewModel{
    
    let showFromType: MemberShowFromType
    var pageConfigModel: PageConfigModel?

    private let dataSource = SDKCore.shared.productConfigModel()
    private let payProcesser = PaymentProcessor.shared
    weak var memberVc: MemberViewController?
    private var forceFilterValue: String?
    init(showFromType: MemberShowFromType, forceFilterValue: String? = nil){
        self.showFromType = showFromType
        self.forceFilterValue = forceFilterValue
        self.initData()
    }
    
    private func initData(){
        let filterValue = forceFilterValue ?? showFromType.filterKeyWord
        let model = dataSource?.pageConfigs?.first(where: { $0.pageType == filterValue})
        self.pageConfigModel = model
    }
}

//MARK: - Event
extension MemberViewModel{
    func attachVc(_ viewController: MemberViewController){
        self.memberVc = viewController
    }
    
    func memberClose(){
        if showFromType.isLaunch {
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*VIP订阅*/"yEHVQqfJa+9f2rpItQk0GQ==".dm_decrypt())
                builder.withActivityStatus(/*点击关闭*/"yPuXiRfiJak2DYN7Kj/fng==".dm_decrypt())
                builder.withEntryPoint(self.showFromType.eventEntranceValue)
            }
        } else {
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*启动流程*/"hAI7UpMnqRP9dPiOmizoZw==".dm_decrypt())
                builder.withActivityStatus(/*订阅页点击关闭*/"mpscznN/zrP8gTJNJ5IvDnDQ04cye0QMX61MrLQ1JKE=".dm_decrypt())
            }
        }
        
        guard !MemberManager.shared.isMember else {
            self.startMemberClose()
            return
        }

        // 原关闭路径会进入 internalMemberClose，再触发 MemberStayAlertViewController。
        // self.internalMemberClose()

        // 启动订阅页和端内付费页关闭后均直接退出；启动页由 SceneDelegate 回到首页。
        self.startMemberClose()
    }
    
    func forceCloseMemberPage(){
        self.startMemberClose()
    }
    
    func memberRestore(){
        Task{
            do{
                await MainActor.run {
                    LoadingView.show()
                }
               let result = try await payProcesser.restore()
                await MainActor.run {
                    LoadingView.hide()
                    switch result {
                    case .success(_):
                        MemberManager.shared.postNotificationMemberStatusChange()
                        self.forceCloseMemberPage()
                        ToastView.show("恢复订阅成功")
                    case .failure(_):
                        ToastView.show("无可恢复的订阅")
                    }
                }
            }catch{
                await MainActor.run {
                    LoadingView.hide()
                    ToastView.show("无可恢复的订阅")
                }
            }
        }
    }
    
    func memberStart(comdtyId: String, productId: String, isReten: Bool = false){
        let payment = resolvePaymentProduct(commodityId: comdtyId, productId: productId)
        let resolvedComdtyId = payment.commodityId
        let resolvedProductId = payment.productId
        let money = payment.unitPriceText
        
        if self.showFromType.isLaunch && !isReten{
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*启动流程*/"hAI7UpMnqRP9dPiOmizoZw==".dm_decrypt())
                builder.withActivityStatus(/*订阅页点击开通*/"mpscznN/zrP8gTJNJ5IvDtaf9J4epea/ky5WinXhGhc=".dm_decrypt())
            }
        }else{
            if !isReten{
                AnalyticsManager.track { builder in
                    builder.withActivityTitle(/*VIP订阅*/"yEHVQqfJa+9f2rpItQk0GQ==".dm_decrypt())
                    builder.withActivityStatus(/*点击开通*/"MLnwsiIC/Y7xmQs1NdrgXg==".dm_decrypt())
                    builder.withEntryPoint(self.showFromType.eventEntranceValue)
                    builder.withActivityPrice(money)
                }
            }
        }
        
        if resolvedComdtyId.isEmpty || resolvedProductId.isEmpty{
            ToastView.show("订阅失败，请重新启动应用试试")
            return
        }
        Task{
            await MainActor.run {
                LoadingView.show()
            }
            let result = await payProcesser.subscribe(commodityId: resolvedComdtyId, productId: resolvedProductId)
            await MainActor.run {
                LoadingView.hide()
                switch result {
                case .success:
                    let entryPoint = self.showFromType.eventEntranceValue

                    if MemberManager.shared.trackHomeBannerPayment && !isReten && !self.showFromType.isLaunch {
                        MemberAnalytics.trackHomeBannerPaySuccess()
                        MemberManager.shared.trackHomeBannerPayment = false
                    }
                    if MemberManager.shared.trackPrepayDiscountPayment && !isReten && !self.showFromType.isLaunch {
                        MemberAnalytics.trackPrepayDiscountPaySuccess(entryPoint: entryPoint)
                        MemberManager.shared.trackPrepayDiscountPayment = false
                    }
                    if MemberManager.shared.trackSubscriptionStayPayment && self.showFromType.isLaunch && !isReten {
                        MemberAnalytics.trackSubscriptionStayPaySuccess()
                        MemberManager.shared.trackSubscriptionStayPayment = false
                    }
                    if isReten {
                        MemberAnalytics.trackPostpayDiscountPaySuccess(entryPoint: entryPoint, price: money)
                    }
                    
                    if self.showFromType.isLaunch && !isReten {
                        AnalyticsManager.track { builder in
                            builder.withActivityTitle(/*启动流程*/"hAI7UpMnqRP9dPiOmizoZw==".dm_decrypt())
                            builder.withActivityStatus(/*付费成功*/"1j8/Kt4HH1IbruQWl53K6Q==".dm_decrypt())
                        }
                    }else{
                        if !isReten{
                            AnalyticsManager.track { builder in
                                builder.withActivityTitle(/*VIP订阅*/"yEHVQqfJa+9f2rpItQk0GQ==".dm_decrypt())
                                builder.withActivityStatus(/*付费成功*/"1j8/Kt4HH1IbruQWl53K6Q==".dm_decrypt())
                                builder.withEntryPoint(entryPoint)
                                builder.withActivityPrice(money)
                            }
                        }
                    }
                    
                    MemberManager.shared.clearTrackingFlags()
                    
                    MemberManager.shared.postNotificationMemberStatusChange()
                    ToastView.show("订阅成功")
                    self.forceCloseMemberPage()
                case .failure(let paymentFailureType):
                    ToastView.show(paymentFailureType == .cancelled ? "取消订阅" : "订阅失败")
                }
            }
        }
    }
}

//MARK: - Private Methods
extension MemberViewModel{
    private func internalMemberClose(){
        if !DebugSettingsManager.shared.retentionPageEnabled{
            if MemberManager.shared.isMember{
                self.startMemberClose()
                return
            }
            
            if pageConfigModel?.showRetention == false{
                self.startMemberClose()
                return
            }
        }
        self.showReten()
    }
    
    private func startMemberClose(){
        MemberManager.shared.postNotificationMemberClose()
    }
    
    private func showReten(){
        MemberManager.shared.showNofiticaionShowRenten()
    }

    /// 解析支付商品：当前配置组 → 端内挽留回退 defaultGroup / 订阅挽留回退 startGroup
    func resolvePaymentProduct(commodityId: String, productId: String) -> PaymentProductSnapshot {
        let trimmedCommodityId = commodityId.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedProductId = productId.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedCommodityId.isEmpty, !trimmedProductId.isEmpty,
           let snapshot = paymentSnapshot(
            matchingCommodityId: trimmedCommodityId,
            productId: trimmedProductId
           ) {
            return snapshot
        }

        for config in paymentConfigFallbackChain() {
            if let product = IntegerPriceAnimationHelper.primaryProduct(from: config?.productList),
               let snapshot = paymentSnapshot(from: product) {
                return snapshot
            }
        }

        return PaymentProductSnapshot(
            commodityId: trimmedCommodityId,
            productId: trimmedProductId,
            unitPrice: 0
        )
    }

    private func paymentConfigFallbackChain() -> [PageConfigModel?] {
        var chain: [PageConfigModel?] = [pageConfigModel]
        let activeGroup = forceFilterValue ?? showFromType.filterKeyWord

        if activeGroup == MemberShowFromType.FilterValue.discount.rawValue {
            chain.append(pageConfig(for: .internal))
        } else if activeGroup == MemberShowFromType.FilterValue.newUser.rawValue {
            chain.append(pageConfig(for: .launch))
        }

        if !showFromType.isLaunch,
           activeGroup != MemberShowFromType.FilterValue.internal.rawValue {
            chain.append(pageConfig(for: .internal))
        }

        return chain
    }

    private func pageConfig(for group: MemberShowFromType.FilterValue) -> PageConfigModel? {
        dataSource?.pageConfigs?.first(where: { $0.pageType == group.rawValue })
    }

    private func paymentSnapshot(
        from product: ProductModel,
        commodityId: String? = nil,
        productId: String? = nil
    ) -> PaymentProductSnapshot? {
        let resolvedCommodityId = (
            commodityId
            ?? product.serverProductId
            ?? product.detailInfo?.serverProductId
            ?? ""
        ).trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedProductId = (productId ?? product.detailInfo?.productId ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !resolvedCommodityId.isEmpty, !resolvedProductId.isEmpty else { return nil }
        return PaymentProductSnapshot(
            commodityId: resolvedCommodityId,
            productId: resolvedProductId,
            unitPrice: product.detailInfo?.unitPrice ?? 0
        )
    }

    private func paymentSnapshot(
        matchingCommodityId commodityId: String,
        productId: String
    ) -> PaymentProductSnapshot? {
        for config in paymentConfigFallbackChain() {
            guard let products = config?.productList else { continue }
            if let product = products.first(where: { ($0.serverProductId ?? $0.detailInfo?.serverProductId) == commodityId }),
               let snapshot = paymentSnapshot(from: product, commodityId: commodityId, productId: productId) {
                return snapshot
            }
        }
        return PaymentProductSnapshot(commodityId: commodityId, productId: productId, unitPrice: 0)
    }
}

struct PaymentProductSnapshot {
    let commodityId: String
    let productId: String
    let unitPrice: Double

    var unitPriceText: String { "\(unitPrice)" }

    var isValid: Bool { !commodityId.isEmpty && !productId.isEmpty }
}
