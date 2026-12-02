import UIKit

/// 订阅 / 付费流程入口
/// - 订阅页：无档位（`SubscriptionViewController`）
/// - 付费页：有周/年档位（`SubscriptionPaywallViewController`）
enum SubscriptionFlowPresenter {
    enum HealthMeasurementAccess {
        case denied
        case member
        case oneTimeTrial

        var isAllowed: Bool { self != .denied }
        var usesLocalTrialReport: Bool { self == .oneTimeTrial }
    }

    /// 订阅 / 挽留链：服务端会员则结束漏斗（重装后 deviceId 确权）。
    static func guardSubscriptionFunnelForVip(
        from viewController: UIViewController,
        onStartupFlowFinished: (() -> Void)?
    ) {
        Task { @MainActor in
            if HGLaunchCommerce.isReady || HGCommerceSDK.isConfigured {
                _ = await HGMembershipGate.refreshFromServerIfPossible()
            }
            _ = HGMembershipGate.finishSubscriptionFunnelIfVip(
                from: viewController,
                onStartupFlowFinished: onStartupFlowFinished
            )
        }
    }

    /// 健康模块测量等付费能力：会员直接放行；非会员每个设备身份可完成一次假测量；否则弹出付费页。
    @discardableResult
    static func requireVipForHealthMeasurement(
        from presenter: UIViewController,
        allowsOneTimeTrial: Bool = false
    ) -> Bool {
        requestHealthMeasurementAccess(
            from: presenter,
            allowsOneTimeTrial: allowsOneTimeTrial
        ).isAllowed
    }

    static func requestHealthMeasurementAccess(
        from presenter: UIViewController,
        allowsOneTimeTrial: Bool
    ) -> HealthMeasurementAccess {
        if HGCommerceSDK.isVip { return .member }
        if allowsOneTimeTrial, HGMembershipGate.isOneTimeHealthMeasurementTrialAvailable {
            print("[HGMembership] one-time health measurement trial started")
            return .oneTimeTrial
        }
        present(from: presenter, entrance: .faceScanHealth)
        return .denied
    }

    /// 端内 VIP / 功能入口：打开「付费页」（有档位）
    static func present(
        from presenter: UIViewController,
        entrance: HGAnalyticsPaywallEntrance = .vipIcon
    ) {
        let host = topMost(from: presenter)
        guard host.presentedViewController == nil else { return }
        guard !HGCommerceSDK.isVip else { return }
        let paywall = SubscriptionPaywallViewController()
        paywall.analyticsOpenEntrance = entrance
        let nav = UINavigationController(rootViewController: paywall)
        nav.setNavigationBarHidden(true, animated: false)
        nav.modalPresentationStyle = .fullScreen
        host.present(nav, animated: true)
    }

    /// 冷启动根流程：打开「订阅页」（无档位），结束后切主 Tab
    static func makeStartupRoot(onFinished: @escaping () -> Void) -> UIViewController {
        let subscription = SubscriptionViewController()
        subscription.onStartupFlowFinished = onFinished
        let nav = UINavigationController(rootViewController: subscription)
        nav.setNavigationBarHidden(true, animated: false)
        return nav
    }

    private static func topMost(from root: UIViewController) -> UIViewController {
        if let presented = root.presentedViewController {
            return topMost(from: presented)
        }
        if let nav = root as? UINavigationController, let top = nav.topViewController {
            return topMost(from: top)
        }
        if let tab = root as? UITabBarController, let selected = tab.selectedViewController {
            return topMost(from: selected)
        }
        return root
    }
}
