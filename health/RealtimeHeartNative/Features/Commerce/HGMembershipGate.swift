import Foundation
import UIKit

/// 会员门控：以 HelaGuadSDK（设备 UUID / 服务端 member）为准，对齐 DailyCamera `SubsHelper.refreshVIPStatusOnce`。
enum HGMembershipGate {
    private(set) static var didRefreshFromServerThisLaunch = false
    private static var oneTimeHealthMeasurementTrialCompletedKey: String {
        "health.measurement.oneTimeTrial.completed.v2.\(HGCommerceSDK.deviceId)"
    }

    /// 是否应走冷启动订阅 / 挽留漏斗（仅非会员）。
    static var shouldPresentSubscriptionFunnel: Bool {
        HGMemberCenter.shared.applyLocalExpiryIfNeeded()
        return !HGMemberCenter.shared.isVip
    }

    /// 冷启 `finishLaunchCommerce` 已拉过会员时跳过重复请求。
    static func markServerMemberRefreshedThisLaunch() {
        didRefreshFromServerThisLaunch = true
    }

    /// 非会员每个设备身份可完成一次首页假测量；A/B 样式不参与判断。
    static var isOneTimeHealthMeasurementTrialAvailable: Bool {
        HGMemberCenter.shared.applyLocalExpiryIfNeeded()
        return !HGMemberCenter.shared.isVip
            && !UserDefaults.standard.bool(forKey: oneTimeHealthMeasurementTrialCompletedKey)
    }

    static var hasCompletedOneTimeHealthMeasurementTrial: Bool {
        UserDefaults.standard.bool(forKey: oneTimeHealthMeasurementTrialCompletedKey)
    }

    /// 仅在假报告已经生成并准备展示时消耗机会；中途退出测量仍可重试。
    static func markOneTimeHealthMeasurementTrialCompleted() {
        UserDefaults.standard.set(true, forKey: oneTimeHealthMeasurementTrialCompletedKey)
    }

    /// SDK 就绪后拉服务端会员（同一 deviceId 确权）；未就绪则只读本地。
    @discardableResult
    static func refreshFromServerIfPossible() async -> Bool {
        guard HGCommerceSDK.isConfigured else {
            return HGMemberCenter.shared.isVip
        }
        return await withCheckedContinuation { continuation in
            HGCommerceSDK.refreshMemberStatus { isVip in
                didRefreshFromServerThisLaunch = true
                continuation.resume(returning: isVip)
            }
        }
    }

    /// 订阅 / 挽留页：已是会员则结束漏斗进主页。
    @MainActor
    static func finishSubscriptionFunnelIfVip(
        from viewController: UIViewController,
        onStartupFlowFinished: (() -> Void)?
    ) -> Bool {
        HGMemberCenter.shared.applyLocalExpiryIfNeeded()
        guard HGMemberCenter.shared.isVip else { return false }
        if let onStartupFlowFinished {
            onStartupFlowFinished()
            return true
        }
        if let nav = viewController.navigationController, nav.presentingViewController != nil {
            nav.dismiss(animated: true)
            return true
        }
        if viewController.presentingViewController != nil {
            viewController.dismiss(animated: true)
            return true
        }
        return true
    }
}
