import Foundation

/// 商业化冷启动编排（对齐 TVControl `TVLaunchHandle` / DailyCamera `SplashViewController`）。
enum HGLaunchCommerce {
    private enum Timing {
        static let sdkStartTimeout: TimeInterval = 12
        static let postInitStepTimeout: TimeInterval = 6
        static let overallTimeout: TimeInterval = 20
    }

    private(set) static var isReady = false

    /// 冷启动路由页等待商业化就绪（超时仍返回，避免卡死）。
    @MainActor
    static func awaitCommerceReady(timeout: TimeInterval = Timing.overallTimeout) async {
        if isReady { return }
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if isReady { return }
            if HGCommerceSDK.isConfigured { return }
            try? await Task.sleep(nanoseconds: 100_000_000)
        }
    }

    /// 等待冷启动后置步骤完成；非会员的订阅样式 AB 会在 `isReady` 前解析完毕。
    @MainActor
    static func awaitSubscriptionStyleReady(timeout: TimeInterval = Timing.overallTimeout) async {
        if isReady { return }
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if isReady { return }
            try? await Task.sleep(nanoseconds: 100_000_000)
        }
    }

    /// 同步、轻量：首屏路由前恢复本地会员态（对齐 TVControl `TVLaunchHandle.prepareForUI`）。
    static func prepareForUI() {
        HGMemberCenter.shared.restoreCachedStateIfNeeded()
        HGMemberCenter.shared.applySDKLocalSnapshotIfAvailable()
    }

    /// 与 TVControl 一致：SDK → 会员 → 好评配置 → StoreKit 预热；超时仍 `isReady = true` 避免卡死。
    static func finishLaunchCommerce(completion: (() -> Void)? = nil) {
        Task { @MainActor in
            await finishLaunchCommerceAsync()
            completion?()
        }
    }

    @MainActor
    static func finishLaunchCommerceAsync() async {
        guard !isReady else { return }
        await finishLaunchCommerceBounded()
    }

    /// 付费 / 订阅页展示前等待策略（DailyCamera：`await viewModel.reload` 后再 `buildView`）。
    @MainActor
    static func awaitPaywallStrategyReady(timeout: TimeInterval = Timing.overallTimeout) async {
        if paywallStrategyIsUsable { return }

        if HGCommerceSDK.isConfigured {
            _ = await HGCommerceSDK.prefetchProductStrategy()
            await HGProductStrategyCatalog.prefetchLaunchStoreKitPrices()
            if paywallStrategyIsUsable { return }
        }

        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if paywallStrategyIsUsable { return }
            if isReady, HGCommerceSDK.isConfigured {
                _ = await HGCommerceSDK.prefetchProductStrategy()
                await HGProductStrategyCatalog.prefetchLaunchStoreKitPrices()
                if paywallStrategyIsUsable { return }
            }
            try? await Task.sleep(nanoseconds: 120_000_000)
        }
    }

    static var paywallStrategyIsUsable: Bool {
        guard HGCommerceSDK.isConfigured else { return false }
        let group = HGProductStrategyCatalog.startFlowStrategyGroup()
        if HGProductStrategyCatalog.subscriptionCardDescription(for: group) != nil { return true }
        if HGProductStrategyCatalog.startFlowCommodity() != nil { return true }
        return false
    }

    private static func finishLaunchCommerceBounded() async {
        await waitForCommerceSDKStart(timeout: Timing.sdkStartTimeout)
        await runPostCommerceInit(timeout: Timing.postInitStepTimeout)
        isReady = true
        HGAnalytics.flushPendingAfterLaunchCommerceReady()
    }

    private static func waitForCommerceSDKStart(timeout: TimeInterval) async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            var finished = false
            let finish: () -> Void = {
                guard !finished else { return }
                finished = true
                continuation.resume()
            }

            Task {
                let nanoseconds = UInt64(max(timeout, 0) * 1_000_000_000)
                try? await Task.sleep(nanoseconds: nanoseconds)
                finish()
            }

            HGCommerceSDK.start { _ in
                finish()
            }
        }
    }

    private static func runPostCommerceInit(timeout: TimeInterval) async {
        await withTimeout(timeout) {
            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                HGCommerceSDK.refreshMemberStatus { _ in
                    HGMembershipGate.markServerMemberRefreshedThisLaunch()
                    continuation.resume()
                }
            }
        }

        HGMemberCenter.shared.applyLocalExpiryIfNeeded()
        if HGMemberCenter.shared.isVip {
            prefetchNonCriticalLaunchAssetsInBackground()
            return
        }

        await withTimeout(timeout) {
            await HGCommerceSDK.refreshSubscriptionStyleVariant()
        }
        await withTimeout(timeout) {
            _ = await HGCommerceSDK.prefetchProductStrategy()
        }
        await withTimeout(timeout) {
            await HGProductStrategyCatalog.prefetchLaunchStoreKitPrices()
        }
    }

    /// 会员冷启：套餐 / StoreKit / 好评不挡进主页（非会员仍在上方同步等待）。
    private static func prefetchNonCriticalLaunchAssetsInBackground() {
        Task {
            _ = await HGCommerceSDK.prefetchProductStrategy()
            await HGProductStrategyCatalog.prefetchLaunchStoreKitPrices()
        }
    }

    private static func withTimeout(
        _ timeout: TimeInterval,
        operation: @escaping () async -> Void
    ) async {
        guard timeout > 0 else {
            await operation()
            return
        }

        await withTaskGroup(of: Bool.self) { group in
            group.addTask {
                await operation()
                return true
            }
            group.addTask {
                let nanoseconds = UInt64(timeout * 1_000_000_000)
                try? await Task.sleep(nanoseconds: nanoseconds)
                return false
            }
            _ = await group.next()
            group.cancelAll()
        }
    }
}
