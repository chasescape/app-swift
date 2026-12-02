import Foundation

@MainActor
final class StartupStore {
    static let shared = StartupStore()

    private enum Key {
        static let acceptedDisclaimer = "startup.acceptedDisclaimer.v1"
        static let completedGuide = "startup.completedGuide.v1"
        static let completedFirstMeasurementGuide = "startup.completedFirstMeasurementGuide.v1"
        static let skipHealthGuide = "startup.skipHealthGuide.v1"
        static let subscriptionEntranceRecorded = "analytics.subscriptionEntranceRecorded.v1"
    }

    private let defaults = UserDefaults.standard

    private init() {}

    var hasAcceptedDisclaimer: Bool { defaults.bool(forKey: Key.acceptedDisclaimer) }
    var hasCompletedGuide: Bool { defaults.bool(forKey: Key.completedGuide) }
    var hasCompletedFirstMeasurementGuide: Bool { defaults.bool(forKey: Key.completedFirstMeasurementGuide) }
    /// 健康检测「下次不再提醒」
    var shouldSkipHealthGuide: Bool { defaults.bool(forKey: Key.skipHealthGuide) }

    func acceptDisclaimer() { defaults.set(true, forKey: Key.acceptedDisclaimer) }
    func completeGuide() { defaults.set(true, forKey: Key.completedGuide) }
    func completeFirstMeasurementGuide() { defaults.set(true, forKey: Key.completedFirstMeasurementGuide) }
    func skipHealthGuideNextTime() { defaults.set(true, forKey: Key.skipHealthGuide) }

    /// 调试页切换 deviceId：重走免责 + 三页引导，订阅埋点按「首次启动」计（对齐 TV 改设备号后清引导/订阅标记）。
    nonisolated func clearColdStartFlowForDebug() {
        defaults.removeObject(forKey: Key.acceptedDisclaimer)
        defaults.removeObject(forKey: Key.completedGuide)
        defaults.removeObject(forKey: Key.subscriptionEntranceRecorded)
    }

    /// 订阅页 `open_entrance`：首次为「首次启动」，之后为「二次启动」。
    func markSubscriptionPageTrackedEntrance() -> String {
        let first = !defaults.bool(forKey: Key.subscriptionEntranceRecorded)
        if first {
            defaults.set(true, forKey: Key.subscriptionEntranceRecorded)
        }
        return first ? HGAnalyticsState.Subscription.entranceFirstLaunch : HGAnalyticsState.Subscription.entranceSecondLaunch
    }
}
