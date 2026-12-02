import Foundation
import HelaGuadSDK
import UIKit

/// 业务埋点：`app_activity` → HelaGuad 神策（对齐 TVControl `TVAnalytics` / DailyCamera `TraceTool`）。
enum HGAnalytics {
    private static let eventName = /*app_activity*/"lYaUaBdFlwxfbhG2vmwQJg==".lb_decrypt()
    private static let keyActivityName = /*activity_name*/"SLzA/DbdOWMOlFP4fvAqUg==".lb_decrypt()
    private static let keyActivityState = /*activity_state*/"jmkk/gUXOIIJZD+0j4zRkA==".lb_decrypt()
    private static let keyOpenEntrance = /*open_entrance*/"rAgHy/K4cLGWt7GnYg6NbQ==".lb_decrypt()

    private struct PendingEvent {
        let name: String
        let properties: [String: Any]
    }

    private actor EventStore {
        private var pending: [PendingEvent] = []
        private var sdkReady = false

        func prepareSend(_ event: PendingEvent, configured: Bool) -> PendingEvent? {
            if sdkReady || configured {
                sdkReady = true
                return event
            }
            pending.append(event)
            return nil
        }

        func drainAfterReady() -> [PendingEvent] {
            sdkReady = true
            let batch = pending
            pending.removeAll()
            return batch
        }
    }

    private static let store = EventStore()
    private static var didInstallFlushObserver = false

    static func installIfNeeded() {
        guard !didInstallFlushObserver else { return }
        didInstallFlushObserver = true
        NotificationCenter.default.addObserver(
            forName: .hgCommerceSDKDidBecomeReady,
            object: nil,
            queue: .main
        ) { _ in
            Task { await flushPending() }
        }
    }

    static func flushPendingAfterLaunchCommerceReady() {
        Task { await flushPending() }
    }

    private static func flushPending() async {
        let batch = await store.drainAfterReady()
        for item in batch {
            HGCommerceSDK.track(event: item.name, properties: item.properties)
        }
    }

    static func track(activityName: String, activityState: String, extra: [String: Any] = [:]) {
        installIfNeeded()
        var params: [String: Any] = [
            keyActivityName: activityName,
            keyActivityState: activityState
        ]
        extra.forEach { params[$0.key] = $0.value }
        #if DEBUG
        print("[HGAnalytics] \(eventName) \(params)")
        #endif
        let pending = PendingEvent(name: eventName, properties: params)
        Task {
            if let ready = await store.prepareSend(pending, configured: HGCommerceSDK.isConfigured) {
                HGCommerceSDK.track(event: ready.name, properties: ready.properties)
            }
        }
    }

    // MARK: - 引导流程

    enum Guide {
        static let activityName = /*引导流程*/"3Lm26uW2Orp8T7Qj5Q/LfA==".lb_decrypt()

        static func track(_ state: String, extra: [String: Any] = [:]) {
            HGAnalytics.track(activityName: activityName, activityState: state, extra: extra)
        }
    }

    // MARK: - 订阅 / 付费

    enum SubscriptionPage {
        static let activityName = /*订阅页*/"CRkRUomxnKh03EsMne6OIg==".lb_decrypt()

        static func track(_ state: String, openEntrance: String? = nil) {
            var extra: [String: Any] = [:]
            if let openEntrance, !openEntrance.isEmpty {
                extra[keyOpenEntrance] = openEntrance
            }
            HGAnalytics.track(activityName: activityName, activityState: state, extra: extra)
        }
    }

    enum PaywallPage {
        static let activityName = /*付费页*/"6v4165yURnQnnAtg0FG94w==".lb_decrypt()

        static func track(_ state: String, openEntrance: String? = nil) {
            var extra: [String: Any] = [:]
            if let openEntrance, !openEntrance.isEmpty {
                extra[keyOpenEntrance] = openEntrance
            }
            HGAnalytics.track(activityName: activityName, activityState: state, extra: extra)
        }
    }

    enum SubscriptionRetention {
        static let activityName = /*订阅页挽留*/"j2zDNVfBkCLAGAqJ81O5tw==".lb_decrypt()

        static func track(_ state: String) {
            HGAnalytics.track(activityName: activityName, activityState: state)
        }
    }

    /// 一次性本地假试用独立上报；真实测量和原有付费页事件不变。
    enum FakeTrial {
        static let activityName = /*假试用流程*/"NmO+x1UgHexl4j2vz4Tb/g==".lb_decrypt()

        static func track(_ state: String) {
            HGAnalytics.track(activityName: activityName, activityState: state)
        }
    }

    // MARK: - 血压血糖 tab（表内 activity_name = 血压tab）

    enum BloodPressureTab {
        static let activityName = /*血压tab*/"bugMxVy1tK6rx3mN0vbSKQ==".lb_decrypt()

        static func track(_ state: String) {
            HGAnalytics.track(activityName: activityName, activityState: state)
        }
    }
}

/// 冷启动时间戳：启动页 → 免责声明停留
enum HGAnalyticsLaunchTiming {
    private static var launchTimestamp: Date?

    static func markApplicationLaunch() {
        if launchTimestamp == nil {
            launchTimestamp = Date()
        }
    }

    static func splashDwellSecondsString() -> String {
        guard let launchTimestamp else { return "0" }
        let seconds = max(0, Date().timeIntervalSince(launchTimestamp))
        return String(format: "%.0f", seconds.rounded())
    }
}

enum HGAnalyticsPaywallEntrance {
    case settingsMemberCard
    case vipIcon
    case faceScanHealth
    case homeScoreMask
    case homeBloodPressureTrendMask
    case homeBloodPressureMask
    case homeWellbeingMask
    case homeHistoryMask

    var openEntranceValue: String {
        switch self {
        case .settingsMemberCard:
            return /*设置页-会员卡片*/"8Fjy4MCzJ6Nozn4Cwts+ApyfONuTmRkezbchJIsOqE8=".lb_decrypt()
        case .vipIcon:
            return /*VIP icon*/"i8ta7aiJJohvLEDP+oZaXQ==".lb_decrypt()
        case .faceScanHealth:
            return /*扫脸测健康*/"wuVxXBvvCcIg0jauY4CHeg==".lb_decrypt()
        case .homeScoreMask:
            return /*首页-解锁得分遮罩*/"mh/VlXmkyyjqNQPqmR9pbzYSQBGV+O4Md2/Q8zYxzL4=".lb_decrypt()
        case .homeBloodPressureTrendMask:
            return /*首页-血压趋势遮罩*/"IL+gWSggncJyn4Tl+os/vU5uU18DKx0PZ3wPNS1SfcE=".lb_decrypt()
        case .homeBloodPressureMask:
            return /*首页-血压遮罩*/"Bz4TMjLUK+DOzrLDcotCsPk52QOSiS5HJJnCxG8yZuA=".lb_decrypt()
        case .homeWellbeingMask:
            return /*首页-身心评估遮罩*/"GOg+nRwgruS6Wo/BHRpfQB6gHmtA+JpzO6h8hMLDNhU=".lb_decrypt()
        case .homeHistoryMask:
            return /*首页-历史记录遮罩*/"FSfeGt+jvd3OgE/yd2SJjL4gwvJRoKhpSLZiz/Lh8I4=".lb_decrypt()
        }
    }
}

/// 购买链路从 VC 解析 activity_name / open_entrance（须在主线程调用）
enum HGSubscriptionAnalyticsContext {
    case subscription(openEntrance: String)
    case paywall(openEntrance: String)
    case retention

    static func resolve(from host: UIViewController) -> HGSubscriptionAnalyticsContext? {
        guard Thread.isMainThread else { return nil }
        return MainActor.assumeIsolated {
            if let sub = host as? SubscriptionViewController {
                return .subscription(openEntrance: sub.analyticsOpenEntrance)
            }
            if let paywall = host as? SubscriptionPaywallViewController {
                return .paywall(openEntrance: paywall.analyticsOpenEntrance.openEntranceValue)
            }
            if host is HealthReportViewController {
                return .paywall(openEntrance: HGAnalyticsPaywallEntrance.faceScanHealth.openEntranceValue)
            }
            if host is SubscriptionTrialOfferViewController {
                return .retention
            }
            return nil
        }
    }

    var activityName: String {
        switch self {
        case .subscription: return HGAnalytics.SubscriptionPage.activityName
        case .paywall: return HGAnalytics.PaywallPage.activityName
        case .retention: return HGAnalytics.SubscriptionRetention.activityName
        }
    }

    func trackPurchaseState(_ state: String) {
        switch self {
        case let .subscription(entrance):
            HGAnalytics.SubscriptionPage.track(state, openEntrance: entrance)
        case let .paywall(entrance):
            HGAnalytics.PaywallPage.track(state, openEntrance: entrance)
        case .retention:
            HGAnalytics.SubscriptionRetention.track(state)
        }
    }

    func trackLaunchPay() {
        switch self {
        case .subscription:
            trackPurchaseState(HGAnalyticsState.Subscription.launchPay)
        case .paywall:
            trackPurchaseState(HGAnalyticsState.Paywall.launchPay)
        case .retention:
            trackPurchaseState(HGAnalyticsState.Retention.launchPay)
        }
    }

    func trackPaySuccess() {
        switch self {
        case .subscription:
            trackPurchaseState(HGAnalyticsState.Subscription.paySuccess)
        case .paywall:
            trackPurchaseState(HGAnalyticsState.Paywall.paySuccess)
        case .retention:
            trackPurchaseState(HGAnalyticsState.Retention.paySuccess)
        }
    }

    func trackPayCancel() {
        switch self {
        case .subscription:
            trackPurchaseState(HGAnalyticsState.Subscription.payCancel)
        case .paywall:
            trackPurchaseState(HGAnalyticsState.Paywall.payCancel)
        case .retention:
            break
        }
    }

    func trackPayFail() {
        switch self {
        case .subscription:
            trackPurchaseState(HGAnalyticsState.Subscription.payFail)
        case .paywall:
            trackPurchaseState(HGAnalyticsState.Paywall.payFail)
        case .retention:
            break
        }
    }

    func trackRestore() {
        switch self {
        case .subscription:
            trackPurchaseState(HGAnalyticsState.Subscription.restore)
        case .paywall:
            trackPurchaseState(HGAnalyticsState.Paywall.restore)
        case .retention:
            break
        }
    }
}
