import Foundation

struct PulseEstimate: Codable, Equatable {
    let bpm: Int
    let measuredAt: Date
}

struct BloodPressureRecord: Codable, Equatable {
    let systolic: Int
    let diastolic: Int
    let measuredAt: Date
}

enum BloodSugarKind: String, Codable, CaseIterable {
    case fasting = "空腹血糖"
    case postprandial = "餐后血糖"
}

struct BloodSugarRecord: Codable, Equatable {
    let kind: BloodSugarKind
    let value: Double
    let measuredAt: Date
}

struct SleepRecord: Codable, Equatable, Identifiable {
    let id: UUID
    let bedtime: Date
    let wakeTime: Date

    var durationMinutes: Int {
        max(Int(wakeTime.timeIntervalSince(bedtime) / 60), 0)
    }
}

enum HealthReminderCategory: String, Codable, CaseIterable {
    case heartRate = "测量心率"
    case bloodPressure = "测量血压"
    case bloodSugar = "测量血糖"
    case medication = "服药"

    var displayTitle: String {
        switch self {
        case .heartRate: "记录脉率"
        default: rawValue
        }
    }

    var symbolName: String {
        switch self {
        case .heartRate: "heart.fill"
        case .bloodPressure: "waveform.path.ecg"
        case .bloodSugar: "drop.fill"
        case .medication: "pills.fill"
        }
    }

    var tintColorName: String {
        switch self {
        case .heartRate: "heart"
        case .bloodPressure: "pressure"
        case .bloodSugar: "sugar"
        case .medication: "medication"
        }
    }
}

struct CalendarReminder: Codable, Equatable, Identifiable {
    let id: UUID
    var title: String
    var hour: Int
    var minute: Int
    var isEnabled: Bool
    var eventIdentifier: String?
    var calendarIdentifier: String?
    var category: HealthReminderCategory? = nil
}

struct UserProfile: Codable, Equatable {
    var gender = "男"
    var birthYear = Calendar.current.component(.year, from: .now) - 30
    var height = 170
    var weight = 65
    var hasSmokingHistory = false
    var takesBloodPressureMedicine = false
}

/// 健康模块一次完整测量报告（非空态首页）
struct HealthScanReport: Codable, Equatable, Identifiable {
    let id: UUID
    let measuredAt: Date
    let score: Int
    let scoreLevel: String
    let scoreTip: String
    let systolic: Int
    let diastolic: Int
    let hrv: Int
    let heartRate: Int
    let arrhythmia: Int
    let breathRate: Int
    let heartLoad: Int
    let vesselVolume: Int
    let stress: Int
    let energy: Int
    let vitality: Int
    /// 中台 `measurementId`（列表同步后写入）
    var cloudMeasurementId: String?

    var bloodPressureText: String { "\(systolic)/\(diastolic)" }

    /// 血压色条上的相对位置 0...1（对齐产品收缩压色阶 + 首页四段色条）
    var bloodPressureScaleProgress: Double {
        HealthMetricBands.bloodPressureScaleProgress(systolic: systolic)
    }

    /// 赛博拟合单条 → 首页/报告展示（核心指标来自拟合 JSON）
    static func fromFittedRecord(_ record: HGSaiboFittedRecord, measuredAt: Date = .now) -> HealthScanReport {
        let heartRate = intMetric(record.HR_BPM, default: 72)
        let score = intMetric(record.HEALTH_SCORE, default: 80)
        let presentation = scorePresentation(for: score)
        return HealthScanReport(
            id: UUID(),
            measuredAt: measuredAt,
            score: score,
            scoreLevel: presentation.level,
            scoreTip: presentation.tip,
            systolic: intMetric(record.BP_SYSTOLIC, default: 120),
            diastolic: intMetric(record.BP_DIASTOLIC, default: 80),
            hrv: intMetric(record.HRV_SDNN, default: 45),
            heartRate: heartRate,
            arrhythmia: intMetric(record.IHB_COUNT, default: 0),
            breathRate: intMetric(record.BR_BPM, default: 16),
            heartLoad: intMetric(record.BP_RPP, default: 50),
            vesselVolume: intMetric(record.BP_TAU, default: 80),
            stress: wellbeingPercent(from: record.ANXIETY_INDEX, default: 30),
            energy: wellbeingPercent(from: record.PHYSICAL_SCORE, default: 70),
            vitality: wellbeingPercent(from: record.VITALITY, default: 65)
        )
    }

    /// 赛博/Anura 身心指数为 1~5.9；首页与报告仪表盘为 0~100（与 `HealthMetricBands.normalizeIndex` 互逆）
    private static func wellbeingPercent(from raw: String, default defaultValue: Int) -> Int {
        guard let value = Double(raw.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            return defaultValue
        }
        if value > 5.9 {
            return Int(min(max(value, 0), 100).rounded())
        }
        let clamped = min(max(value, 1.0), 5.9)
        return Int(((clamped - 1.0) / 4.9 * 100).rounded())
    }

    private static func intMetric(_ raw: String, default defaultValue: Int) -> Int {
        guard let value = Double(raw.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            return defaultValue
        }
        return Int(value.rounded())
    }

    static func makeDemo(from pulse: PulseEstimate) -> HealthScanReport {
        let bpm = pulse.bpm
        let score = min(max(100 - abs(bpm - 72) / 2, 55), 98)
        let presentation = scorePresentation(for: score)
        return HealthScanReport(
            id: UUID(),
            measuredAt: pulse.measuredAt,
            score: score,
            scoreLevel: presentation.level,
            scoreTip: presentation.tip,
            systolic: min(max(100 + bpm / 5, 100), 150),
            diastolic: min(max(65 + bpm / 8, 60), 100),
            hrv: min(max(120 - bpm / 2, 40), 100),
            heartRate: bpm,
            arrhythmia: max(0, (bpm - 70) / 10),
            breathRate: min(max(12 + bpm / 20, 12), 28),
            heartLoad: min(max(bpm / 2, 40), 90),
            vesselVolume: min(max(80 + bpm / 4, 60), 140),
            stress: min(max(100 - score, 20), 90),
            energy: min(max(score - 5, 40), 95),
            vitality: min(max(score - 15, 35), 90)
        )
    }
}
