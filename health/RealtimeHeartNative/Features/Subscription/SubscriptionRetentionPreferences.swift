import Foundation

/// 关闭订阅页后的挽留询问偏好（本地优先于后台配置）
enum SubscriptionRetentionPreferences {
    private static let askKey = "subscription.retention.askAgain"

    /// 默认开启：下次关闭订阅页仍询问拒绝原因
    static var shouldAskOnReject: Bool {
        get {
            if UserDefaults.standard.object(forKey: askKey) == nil { return true }
            return UserDefaults.standard.bool(forKey: askKey)
        }
        set { UserDefaults.standard.set(newValue, forKey: askKey) }
    }
}

enum SubscriptionRejectReason: Int, CaseIterable {
    case priceTooHigh
    case wantTrialFirst
    case notNeededNow

    var title: String {
        switch self {
        case .priceTooHigh: return "价格超出预算"
        case .wantTrialFirst: return "想先体验再决定"
        case .notNeededNow: return "暂时不需要"
        }
    }

    var subtitle: String {
        switch self {
        case .priceTooHigh: return "当前定价偏高或不符合预期"
        case .wantTrialFirst: return "希望提供免费试用或体验期"
        case .notNeededNow: return "功能很好，但近期没有使用场景"
        }
    }

    /// 选此项后进入匹配过渡 → 挽留方案；「暂时不需要」直接回首页
    var shouldShowOffer: Bool {
        self != .notNeededNow
    }
}
