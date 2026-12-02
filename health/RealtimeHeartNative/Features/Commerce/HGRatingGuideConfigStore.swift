import Foundation

/// 好评引导后台配置（`CL_MARK` + `/tool-appbase-service/api/action/config/get/v2` → configs）
final class HGRatingGuideConfigStore {
    static let shared = HGRatingGuideConfigStore()

    private(set) var didFetch = false
    /// 最近一次 `CL_MARK` 是否成功解析到有效 configs（`{}` 视为失败，可重试）
    private(set) var lastFetchSucceeded = false
    /// `display == true` 时才参与概率抽样
    private(set) var isDisplayEnabled = false
    /// 弹出概率 0...1
    private(set) var probability: Double = 0

    private init() {}

    func markFetchFailed() {
        didFetch = true
        lastFetchSucceeded = false
        isDisplayEnabled = false
        probability = 0
    }

    func update(from payload: [String: Any]) {
        didFetch = true
        let normalized = Self.normalizedPayload(payload)
        guard !normalized.isEmpty else {
            markFetchFailed()
            return
        }
        lastFetchSucceeded = true
        isDisplayEnabled = Self.parseDisplayFlag(from: normalized)

        if let raw = normalized["probability"] ?? normalized["rate"] ?? normalized["percent"] ?? normalized["ratio"],
           let parsed = Self.probabilityValue(raw) {
            probability = isDisplayEnabled ? parsed : 0
        } else {
            // 仅下发 display 时：true=100%，false=0%
            probability = isDisplayEnabled ? 1 : 0
        }
        print(
            "[HGCommerce] ratingGuide CL_MARK display=\(isDisplayEnabled) " +
            "probability=\(probability) payload=\(normalized)"
        )
    }

    /// 后台 `display=true` 且概率命中（未下发概率视为 100%）
    func shouldPresentByRemoteConfig() -> Bool {
        guard lastFetchSucceeded, isDisplayEnabled else { return false }
        return shouldShowByRoll()
    }

    /// 按后台概率抽样是否展示
    func shouldShowByRoll() -> Bool {
        guard didFetch, isDisplayEnabled, probability > 0 else { return false }
        if probability >= 1 { return true }
        return Double.random(in: 0..<1) < probability
    }

    private static func normalizedPayload(_ payload: [String: Any]) -> [String: Any] {
        if let nested = payload["configs"] as? [String: Any] {
            return nested
        }
        if let text = payload["configs"] as? String,
           let data = text.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            return json
        }
        return payload
    }

    private static func parseDisplayFlag(from payload: [String: Any]) -> Bool {
        if let value = boolValue(payload["display"]) { return value }
        if let value = boolValue(payload["isDisplay"]) { return value }
        if let value = boolValue(payload["show"]) { return value }
        return false
    }

    private static func boolValue(_ raw: Any?) -> Bool? {
        switch raw {
        case let v as Bool: return v
        case let v as NSNumber: return v.boolValue
        case let v as String:
            let s = v.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if ["1", "true", "yes", "y"].contains(s) { return true }
            if ["0", "false", "no", "n"].contains(s) { return false }
            return nil
        default:
            return nil
        }
    }

    /// 支持 0...1 或 0...100
    private static func probabilityValue(_ raw: Any) -> Double? {
        let number: Double?
        switch raw {
        case let v as Double: number = v
        case let v as Float: number = Double(v)
        case let v as Int: number = Double(v)
        case let v as NSNumber: number = v.doubleValue
        case let v as String: number = Double(v.trimmingCharacters(in: .whitespacesAndNewlines))
        default: number = nil
        }
        guard var p = number, p >= 0 else { return nil }
        if p > 1 { p /= 100.0 }
        return min(max(p, 0), 1)
    }
}
