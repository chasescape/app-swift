import UIKit

/// 冷启动编排：系统 LaunchScreen → 自定义启动页 → 首业务屏；商业化与会员状态在后台完成。
@MainActor
enum HGColdStartLaunch {
    private static let minimumDisplayNanoseconds: UInt64 = 800_000_000
    private static var launchID = 0
    private static var commerceReady = false

    static func begin(window: UIWindow) {
        launchID += 1
        let currentLaunchID = launchID
        commerceReady = false
        HGAnalyticsLaunchTiming.markApplicationLaunch()
        HGAnalytics.Guide.track(HGAnalyticsState.Guide.splashShow)
        HGLaunchCommerce.prepareForUI()

        let launchPage = HGLaunchPageViewController()
        window.backgroundColor = .white
        window.rootViewController = launchPage
        window.makeKeyAndVisible()

        Task {
            try? await Task.sleep(nanoseconds: minimumDisplayNanoseconds)
            guard currentLaunchID == launchID, window.rootViewController === launchPage else { return }
            StartupFlow.transitionFromLaunchScreen(in: window)
            if commerceReady {
                StartupFlow.reconcileRootAfterCommerceReady(in: window)
            }
        }

        Task {
            await finishLaunchPipeline(window: window, launchID: currentLaunchID)
        }
    }

    private static func finishLaunchPipeline(window: UIWindow, launchID currentLaunchID: Int) async {
        await HGLaunchCommerce.finishLaunchCommerceAsync()
        HealthStore.shared.warmUpCloudMeasurementsAtLaunch()
        if !HGMembershipGate.didRefreshFromServerThisLaunch {
            _ = await HGMembershipGate.refreshFromServerIfPossible()
        }

        if HGLaunchFlow.shouldPresentSubscriptionOnLaunch {
            await HGLaunchCommerce.awaitPaywallStrategyReady()
        }

        guard currentLaunchID == launchID else { return }
        commerceReady = true
        if !(window.rootViewController is HGLaunchPageViewController) {
            StartupFlow.reconcileRootAfterCommerceReady(in: window)
        }
    }
}
