import UIKit

/// 指标色阶（对齐产品区间表：红 / 浅红 / 黄 / 浅绿 / 绿）
enum HealthMetricTone: String {
    case red
    case lightRed
    case yellow
    case lightGreen
    case green
    case neutral

    var uiColor: UIColor {
        switch self {
        case .red:
            return UIColor(red: 232 / 255, green: 76 / 255, blue: 61 / 255, alpha: 1)
        case .lightRed:
            return UIColor(red: 254 / 255, green: 112 / 255, blue: 22 / 255, alpha: 1)
        case .yellow:
            return UIColor(red: 1, green: 187 / 255, blue: 0, alpha: 1)
        case .lightGreen:
            return UIColor(red: 163 / 255, green: 229 / 255, blue: 1 / 255, alpha: 1)
        case .green:
            return UIColor(red: 7 / 255, green: 162 / 255, blue: 150 / 255, alpha: 1)
        case .neutral:
            return UIColor(red: 51 / 255, green: 51 / 255, blue: 51 / 255, alpha: 1)
        }
    }

    /// 总分「整体状态」文案
    var scoreLevelTitle: String {
        switch self {
        case .red: return "偏低"
        case .lightRed: return "待改善"
        case .yellow: return "中等"
        case .lightGreen: return "良好"
        case .green: return "优秀"
        case .neutral: return "—"
        }
    }

    var scoreLevelEmoji: String {
        switch self {
        case .green, .lightGreen: return "👍"
        case .yellow: return "😷"
        case .lightRed, .red: return "🤒"
        case .neutral: return ""
        }
    }
}

enum HealthMetricKind {
    case healthScore
    case heartRate
    case hrv
    case systolic
    case diastolic
    case irregularHeartbeat
    case breathRate
    case stressIndex
    case anxietyIndex
    case vitalityIndex
    case cardiacWorkload
    case vascularCapacity
}

enum HealthMetricBands {
    struct Verdict {
        let tone: HealthMetricTone
        let comment: String?
    }

    static func evaluate(_ kind: HealthMetricKind, value: Double) -> Verdict {
        switch kind {
        case .healthScore:
            return healthScore(value)
        case .heartRate:
            return band(value, [(0, 60, .yellow), (60, 100, .green)], above: .yellow)
        case .hrv:
            return band(value, [
                (0, 11, .red), (11, 16, .lightRed), (16, 36, .yellow), (36, 52, .lightGreen)
            ], above: .green)
        case .systolic:
            return band(value, [
                (0, 90, .yellow), (90, 120, .green), (120, 130, .lightGreen), (130, 140, .yellow)
            ], above: .red)
        case .diastolic:
            return band(value, [
                (0, 60, .yellow), (60, 70, .green), (70, 80, .lightGreen), (80, 90, .yellow)
            ], above: .red)
        case .irregularHeartbeat:
            return Verdict(tone: .neutral, comment: nil)
        case .breathRate:
            return band(value, [(0, 12, .yellow), (12, 25, .green)], above: .yellow)
        case .stressIndex, .anxietyIndex:
            return band(normalizeIndex(value), [
                (1.0, 2.0, .green), (2.0, 3.0, .lightGreen), (3.0, 4.0, .yellow), (4.0, 5.0, .lightRed)
            ], above: .red, aboveInclusiveMax: 5.9, below: .green)
        case .vitalityIndex:
            return band(normalizeIndex(value), [
                (1.0, 2.0, .red), (2.0, 3.0, .lightRed), (3.0, 4.0, .yellow), (4.0, 5.0, .lightGreen)
            ], above: .green, aboveInclusiveMax: 5.9, below: .red)
        case .cardiacWorkload:
            return band(normalizeCardiacWorkload(value), [
                (3.71, 3.80, .green), (3.80, 3.90, .lightGreen), (3.90, 4.08, .yellow), (4.08, 4.18, .lightRed)
            ], above: .red, below: .green)
        case .vascularCapacity:
            return band(normalizeVascularCapacity(value), [
                (0, 0.79, .red), (0.79, 1.12, .lightRed), (1.12, 1.78, .yellow), (1.78, 2.11, .lightGreen)
            ], above: .green)
        }
    }

    static func worse(_ lhs: HealthMetricTone, _ rhs: HealthMetricTone) -> HealthMetricTone {
        let rank: [HealthMetricTone: Int] = [
            .green: 0, .lightGreen: 1, .yellow: 2, .lightRed: 3, .red: 4, .neutral: -1
        ]
        return (rank[lhs] ?? 0) >= (rank[rhs] ?? 0) ? lhs : rhs
    }

    /// 半环仪表针位置 0...1：左红 → 右绿（与 `health_home_gauge_line` 五段一致）
    /// - 活力：高值更优，直接映射
    /// - 压力 / 焦虑：低值更优，反向映射
    /// - 仅用于色阶/文案；指针角度请用 `gaugeNeedleDegrees(percent:)`
    static func gaugeArcProgress(kind: HealthMetricKind, value: Double) -> Double {
        let index = normalizeIndex(value)
        let ascending = (min(max(index, 1.0), 5.9) - 1.0) / 4.9
        switch kind {
        case .stressIndex, .anxietyIndex:
            return 1.0 - ascending
        case .vitalityIndex:
            return ascending
        default:
            return min(max(value / 100.0, 0), 1)
        }
    }

    /// 半环指针落点角度（度）：展示百分比 0→左端(-90°)，100→右端(+90°)。
    /// 针身倾角修正见 `HealthGaugeNeedle.artBiasDegrees`（绕针尖逆时针，不叠在这里）。
    static func gaugeNeedleDegrees(percent: Double, needleArtBiasDegrees: Double = 0) -> Double {
        let p = min(max(percent, 0), 100) / 100.0
        return -90.0 + p * 180.0 + needleArtBiasDegrees
    }

    /// 血压色条指针 0...1（资产四段：蓝 / 绿 / 黄 / 橙，按收缩压区间落点）
    static func bloodPressureScaleProgress(systolic: Int) -> Double {
        let x = Double(systolic)
        if x < 90 {
            return lerp(x, from: 60, to: 90, start: 0, end: 0.25)
        }
        if x < 120 {
            return lerp(x, from: 90, to: 120, start: 0.25, end: 0.5)
        }
        if x < 140 {
            return lerp(x, from: 120, to: 140, start: 0.5, end: 0.75)
        }
        return lerp(x, from: 140, to: 180, start: 0.75, end: 1)
    }

    // MARK: - PRIVATE

    private static func lerp(_ x: Double, from lo: Double, to hi: Double, start: Double, end: Double) -> Double {
        let t = hi > lo ? (min(max(x, lo), hi) - lo) / (hi - lo) : 0
        return start + (end - start) * t
    }

    private static func healthScore(_ x: Double) -> Verdict {
        if x < 20 {
            return Verdict(tone: .red, comment: "当前综合健康得分偏低，建议持续关注自身身体状态。")
        }
        if x < 40 {
            return Verdict(tone: .lightRed, comment: "综合健康状态有待改善，可留意日常身体感受。")
        }
        if x < 60 {
            return Verdict(tone: .yellow, comment: "综合健康状态处于中等水平，保持持续观察。")
        }
        if x < 80 {
            return Verdict(tone: .lightGreen, comment: "综合健康状态良好，继续维持当前的生活状态。")
        }
        return Verdict(tone: .green, comment: "综合健康状态优秀，身体整体状态表现稳定。")
    }

    /// 区间半开 [lo, hi)；最后一档用 `above`；可选 `aboveInclusiveMax` 封顶
    private static func band(
        _ x: Double,
        _ ranges: [(Double, Double, HealthMetricTone)],
        above: HealthMetricTone,
        aboveInclusiveMax: Double? = nil,
        below: HealthMetricTone? = nil
    ) -> Verdict {
        if let first = ranges.first, x < first.0, let below {
            return Verdict(tone: below, comment: nil)
        }
        for (lo, hi, tone) in ranges where x >= lo && x < hi {
            return Verdict(tone: tone, comment: nil)
        }
        if let max = aboveInclusiveMax, x > max {
            return Verdict(tone: above, comment: nil)
        }
        return Verdict(tone: above, comment: nil)
    }

    /// 身心指数：官方 1~5.9；存量 0~100  guage 值自动换算
    private static func normalizeIndex(_ raw: Double) -> Double {
        if raw > 5.9 {
            return min(5.9, max(1.0, 1.0 + raw / 100.0 * 4.9))
        }
        return raw
    }

    /// 心脏负荷：官方约 3.7~4.2+ dE；存量大整数按 0~100 映射到该区间
    private static func normalizeCardiacWorkload(_ raw: Double) -> Double {
        if raw >= 10 {
            return 3.71 + min(max(raw, 0), 100) / 100.0 * 0.6
        }
        return raw
    }

    /// 血管容量：官方单位秒；存量大整数按 0~100 映射到 0~2.5s
    private static func normalizeVascularCapacity(_ raw: Double) -> Double {
        if raw >= 5 {
            return min(max(raw, 0), 100) / 100.0 * 2.5
        }
        return raw
    }
}

extension HealthScanReport {
    var scoreTone: HealthMetricTone {
        HealthMetricBands.evaluate(.healthScore, value: Double(score)).tone
    }

    /// 用产品区间表回填等级与评语（写入 / 预览数据均可调用）
    static func scorePresentation(for score: Int) -> (level: String, tip: String) {
        let verdict = HealthMetricBands.evaluate(.healthScore, value: Double(score))
        return (verdict.tone.scoreLevelTitle, verdict.comment ?? "")
    }
}
