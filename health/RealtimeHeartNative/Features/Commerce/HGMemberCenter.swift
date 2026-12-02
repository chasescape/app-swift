import Foundation
import HelaGuadSDK

/// 会员状态中心（对齐 TVControl `TVMemberCenter`）：冷启动前恢复本地 VIP，并与 HelaGuadSDK 快照同步。
final class HGMemberCenter {
    static let shared = HGMemberCenter()

    private static let cachedIsVipKey = "HGMemberCenter.cachedIsVip"
    private static let cachedExpiresAtKey = "HGMemberCenter.cachedExpiresAt"

    private(set) var isVip = false
    private(set) var expiresAt: Date?

    private init() {}

    /// 首屏展示前调用：从 UserDefaults 恢复上次 SDK 同步的会员态。
    func restoreCachedStateIfNeeded() {
        guard UserDefaults.standard.object(forKey: Self.cachedIsVipKey) != nil else { return }
        isVip = UserDefaults.standard.bool(forKey: Self.cachedIsVipKey)
        if let millis = UserDefaults.standard.object(forKey: Self.cachedExpiresAtKey) as? Double, millis > 0 {
            expiresAt = Self.date(fromTimestamp: millis)
        }
        applyLocalExpiryIfNeeded()
    }

    /// SDK 本地 VIP 模型（未写入 App 缓存时兜底，例如升级后首次启动）。
    func applySDKLocalSnapshotIfAvailable() {
        guard !isVip else { return }
        guard SenselessnessForgerContraception.crossfertilizeCommonbarberryAmazona().backoffAntonyNewenglander else {
            return
        }
        let deadline = IctosaurSuppressantPickup.swearoutInfringeMcgrawTab?.displumeDismissDinocerate
        applySDKMembershipSnapshot(isVip: true, expiresAt: Self.parseDeadlineText(deadline))
    }

    static func parseDeadlineText(_ raw: String?) -> Date? {
        parseDeadlineTextInternal(raw)
    }

    @discardableResult
    func applyLocalExpiryIfNeeded() -> Bool {
        guard isVip, let expiresAt else { return false }
        guard Self.isPlausibleMembershipExpiry(expiresAt) else {
            if self.expiresAt != nil {
                update(isVip: true, expiresAt: nil)
            }
            return false
        }
        guard expiresAt <= Date() else { return false }
        update(isVip: false, expiresAt: nil)
        return true
    }

    func applySDKMembershipSnapshot(isVip: Bool, expiresAt: Date?) {
        update(isVip: isVip, expiresAt: expiresAt)
    }

    /// 调试改 deviceId 后清空 App 侧会员缓存（对齐 TV `clearCachedStateForDebug`）。
    func clearCachedStateForDebug() {
        update(isVip: false, expiresAt: nil)
    }

    private func update(isVip: Bool, expiresAt: Date?) {
        self.isVip = isVip
        self.expiresAt = expiresAt
        UserDefaults.standard.set(isVip, forKey: Self.cachedIsVipKey)
        if let expiresAt {
            UserDefaults.standard.set(expiresAt.timeIntervalSince1970 * 1000, forKey: Self.cachedExpiresAtKey)
        } else {
            UserDefaults.standard.removeObject(forKey: Self.cachedExpiresAtKey)
        }
    }

    private static func parseDeadlineTextInternal(_ raw: String?) -> Date? {
        guard let raw else { return nil }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed != "--" else { return nil }
        if let millis = Double(trimmed), millis > 0 {
            let seconds = millis > 1_000_000_000_000 ? millis / 1000 : millis
            let date = Date(timeIntervalSince1970: seconds)
            return isPlausibleMembershipExpiry(date) ? date : nil
        }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        if let date = formatter.date(from: trimmed), isPlausibleMembershipExpiry(date) {
            return date
        }
        return nil
    }

    private static func isPlausibleMembershipExpiry(_ date: Date) -> Bool {
        date.timeIntervalSince1970 >= 1_577_836_800
    }

    private static func date(fromTimestamp value: TimeInterval) -> Date {
        guard value > 0 else { return Date(timeIntervalSince1970: 0) }
        var seconds = value
        if seconds > 1_000_000_000_000 { seconds /= 1000 }
        return Date(timeIntervalSince1970: seconds)
    }
}
