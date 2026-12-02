import Foundation

/// 赛博拟合单条记录（与 Prompt 输出 JSON 对齐，字段值为字符串）
struct HGSaiboFittedRecord: Codable, Equatable {
    let time: String
    let HR_BPM: String
    let IHB_COUNT: String
    let BR_BPM: String
    let BP_SYSTOLIC: String
    let BP_DIASTOLIC: String
    let HRV_SDNN: String
    let BP_RPP: String
    let BP_TAU: String
    let VITALITY: String
    let MSI: String
    let SLEEP_QUALITY: String
    let ANXIETY_INDEX: String
    let BMI_CALC: String
    let AGE: String
    let AGE_CVM: String
    let WAIST_TO_HEIGHT: String
    let ABSI: String
    let HEIGHT: String
    let WEIGHT: String
    let WAIST_CIRCUM: String
    let BP_CVD: String
    let CVD_MULTI_YEAR_RISK_YEARS: String
    let CVD_MULTI_YEAR_RISK_PROBS: String
    let BP_HEART_ATTACK: String
    let BP_STROKE: String
    let HPT_RISK_PROB: String
    let DBT_RISK_PROB: String
    let HDLTC_RISK_PROB: String
    let TG_RISK_PROB: String
    let FLD_RISK_PROB: String
    let OVERALL_METABOLIC_RISK_PROB: String
    let HBA1C_RISK_PROB: String
    let MFBG_RISK_PROB: String
    let HEALTH_SCORE: String
    let MENTAL_SCORE: String
    let PHYSICAL_SCORE: String
    let PHYSIO_SCORE: String
    let RISKS_SCORE: String
    let VITAL_SCORE: String

    /// 除 `time` 外，与创作平台 `extraParams` 键一致
    var metricFields: [String: String] {
        [
            "HR_BPM": HR_BPM,
            "IHB_COUNT": IHB_COUNT,
            "BR_BPM": BR_BPM,
            "BP_SYSTOLIC": BP_SYSTOLIC,
            "BP_DIASTOLIC": BP_DIASTOLIC,
            "HRV_SDNN": HRV_SDNN,
            "BP_RPP": BP_RPP,
            "BP_TAU": BP_TAU,
            "VITALITY": VITALITY,
            "MSI": MSI,
            "SLEEP_QUALITY": SLEEP_QUALITY,
            "ANXIETY_INDEX": ANXIETY_INDEX,
            "BMI_CALC": BMI_CALC,
            "AGE": AGE,
            "AGE_CVM": AGE_CVM,
            "WAIST_TO_HEIGHT": WAIST_TO_HEIGHT,
            "ABSI": ABSI,
            "HEIGHT": HEIGHT,
            "WEIGHT": WEIGHT,
            "WAIST_CIRCUM": WAIST_CIRCUM,
            "BP_CVD": BP_CVD,
            "CVD_MULTI_YEAR_RISK_YEARS": CVD_MULTI_YEAR_RISK_YEARS,
            "CVD_MULTI_YEAR_RISK_PROBS": CVD_MULTI_YEAR_RISK_PROBS,
            "BP_HEART_ATTACK": BP_HEART_ATTACK,
            "BP_STROKE": BP_STROKE,
            "HPT_RISK_PROB": HPT_RISK_PROB,
            "DBT_RISK_PROB": DBT_RISK_PROB,
            "HDLTC_RISK_PROB": HDLTC_RISK_PROB,
            "TG_RISK_PROB": TG_RISK_PROB,
            "FLD_RISK_PROB": FLD_RISK_PROB,
            "OVERALL_METABOLIC_RISK_PROB": OVERALL_METABOLIC_RISK_PROB,
            "HBA1C_RISK_PROB": HBA1C_RISK_PROB,
            "MFBG_RISK_PROB": MFBG_RISK_PROB,
            "HEALTH_SCORE": HEALTH_SCORE,
            "MENTAL_SCORE": MENTAL_SCORE,
            "PHYSICAL_SCORE": PHYSICAL_SCORE,
            "PHYSIO_SCORE": PHYSIO_SCORE,
            "RISKS_SCORE": RISKS_SCORE,
            "VITAL_SCORE": VITAL_SCORE
        ]
    }
}

/// 第一次 SDK 真测基准，用于 `extraParams`
struct HGSaiboHealthBaseline: Codable, Equatable {
    var times: Int
    var metrics: [String: String]

    /// 创作平台配置的键顺序（不含 `times`）
    static let extraParamMetricKeys: [String] = [
        "HR_BPM", "IHB_COUNT", "BR_BPM", "BP_SYSTOLIC", "BP_DIASTOLIC", "HRV_SDNN",
        "BP_RPP", "BP_TAU", "VITALITY", "MSI", "SLEEP_QUALITY", "ANXIETY_INDEX",
        "BMI_CALC", "AGE", "AGE_CVM", "WAIST_TO_HEIGHT", "ABSI", "HEIGHT", "WEIGHT",
        "WAIST_CIRCUM", "BP_CVD", "CVD_MULTI_YEAR_RISK_YEARS", "CVD_MULTI_YEAR_RISK_PROBS",
        "BP_HEART_ATTACK", "BP_STROKE", "HPT_RISK_PROB", "DBT_RISK_PROB", "HDLTC_RISK_PROB",
        "TG_RISK_PROB", "FLD_RISK_PROB", "OVERALL_METABOLIC_RISK_PROB", "HBA1C_RISK_PROB",
        "MFBG_RISK_PROB", "HEALTH_SCORE", "MENTAL_SCORE", "PHYSICAL_SCORE", "PHYSIO_SCORE",
        "RISKS_SCORE", "VITAL_SCORE"
    ]

    static func demo(times: Int = 1) -> HGSaiboHealthBaseline {
        fromScanReport(
            HealthScanReport.makeDemo(from: PulseEstimate(bpm: 72, measuredAt: .now)),
            profile: UserProfile(),
            times: times
        )
    }

    /// 用首次（或当前）测量报告 + 用户资料生成平台所需键值
    static func fromScanReport(
        _ report: HealthScanReport,
        profile: UserProfile,
        times: Int
    ) -> HGSaiboHealthBaseline {
        let age = max(Calendar.current.component(.year, from: .now) - profile.birthYear, 18)
        let height = Double(profile.height)
        let weight = Double(profile.weight)
        let bmi = weight / pow(height / 100, 2)
        let waist = max(70, min(110, height * 0.5))
        let waistToHeight = waist / height
        let absi = 0.07 + (bmi - 22) * 0.002
        let score = Double(report.score)
        let hr = Double(report.heartRate)
        let riskBase = max(8, min(35, 100 - score))

        let metrics: [String: String] = [
            "HR_BPM": "\(report.heartRate)",
            "IHB_COUNT": "\(report.arrhythmia)",
            "BR_BPM": format1(Double(report.breathRate)),
            "BP_SYSTOLIC": "\(report.systolic)",
            "BP_DIASTOLIC": "\(report.diastolic)",
            "HRV_SDNN": format1(Double(report.hrv)),
            "BP_RPP": format2(3.5 + hr / 40),
            "BP_TAU": format2(1.1 + hr / 300),
            "VITALITY": format1(Double(report.vitality) / 10),
            "MSI": format1(Double(report.energy) / 10),
            "SLEEP_QUALITY": format1((score / 20) + 1),
            "ANXIETY_INDEX": format1(Double(report.stress) / 10),
            "BMI_CALC": format1(bmi),
            "AGE": "\(age)",
            "AGE_CVM": "\(age + 2)",
            "WAIST_TO_HEIGHT": format2(waistToHeight),
            "ABSI": format2(absi),
            "HEIGHT": format0(height),
            "WEIGHT": format1(weight),
            "WAIST_CIRCUM": format1(waist),
            "BP_CVD": format1(riskBase + 2),
            "CVD_MULTI_YEAR_RISK_YEARS": "10.0",
            "CVD_MULTI_YEAR_RISK_PROBS": format1(riskBase + 5),
            "BP_HEART_ATTACK": format1(riskBase - 4),
            "BP_STROKE": format1(riskBase - 6),
            "HPT_RISK_PROB": format1(riskBase + 8),
            "DBT_RISK_PROB": format1(riskBase - 2),
            "HDLTC_RISK_PROB": format1(riskBase + 3),
            "TG_RISK_PROB": format1(riskBase),
            "FLD_RISK_PROB": format1(riskBase + 6),
            "OVERALL_METABOLIC_RISK_PROB": format1(riskBase + 10),
            "HBA1C_RISK_PROB": format1(riskBase - 1),
            "MFBG_RISK_PROB": format1(riskBase + 1),
            "HEALTH_SCORE": "\(report.score)",
            "MENTAL_SCORE": format1((score / 20) + 1.2),
            "PHYSICAL_SCORE": format1(Double(report.energy) / 10),
            "PHYSIO_SCORE": format1((score / 22) + 1),
            "RISKS_SCORE": format1(Double(report.stress) / 10),
            "VITAL_SCORE": format1(Double(report.vitality) / 10)
        ]
        return HGSaiboHealthBaseline(times: times, metrics: metrics)
    }

    init(times: Int, metrics: [String: String]) {
        self.times = times
        self.metrics = metrics
    }

    init(record: HGSaiboFittedRecord, times: Int) {
        self.times = times
        self.metrics = record.metricFields
    }

    func extraParamsDictionary() -> [String: Any] {
        var dict: [String: Any] = ["times": String(times)]
        for key in Self.extraParamMetricKeys {
            dict[key] = metrics[key] ?? ""
        }
        return dict
    }

    private static func format0(_ value: Double) -> String {
        String(Int(value.rounded()))
    }

    private static func format1(_ value: Double) -> String {
        String(format: "%.1f", locale: Locale(identifier: "en_US_POSIX"), value)
    }

    private static func format2(_ value: Double) -> String {
        String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), value)
    }

    /// DeepAffex 最后一 chunk 指标 → 赛博 `extraParams` 键值
    static func fromAnuraResults(
        _ values: [String: Double],
        profile: UserProfile,
        times: Int
    ) -> HGSaiboHealthBaseline {
        var metrics: [String: String] = [:]
        for key in extraParamMetricKeys {
            guard let value = values[key] else { continue }
            metrics[key] = formatAnuraMetric(value)
        }
        let hr = Int(values["HR_BPM"] ?? 72)
        let filler = fromScanReport(
            HealthScanReport.makeDemo(from: PulseEstimate(bpm: hr, measuredAt: .now)),
            profile: profile,
            times: times
        )
        for key in extraParamMetricKeys where metrics[key]?.isEmpty != false {
            if let filled = filler.metrics[key] {
                metrics[key] = filled
            }
        }
        return HGSaiboHealthBaseline(times: times, metrics: metrics)
    }

    private static func formatAnuraMetric(_ value: Double) -> String {
        if abs(value.rounded() - value) < 0.0001 {
            return String(Int(value.rounded()))
        }
        if abs(value * 10 - (value * 10).rounded()) < 0.0001 {
            return format1(value)
        }
        return format2(value)
    }
}

/// 持久化「首次真测」基准，供赛博 `extraParams` 使用
enum HGSaiboBaselineStore {
    private static let storageKey = "healthguardian.saibo.firstBaseline"

    static func captureFirstMeasurementIfNeeded(report: HealthScanReport, profile: UserProfile) {
        guard load() == nil else { return }
        let baseline = HGSaiboHealthBaseline.fromScanReport(report, profile: profile, times: 1)
        save(baseline)
    }

    static func load() -> HGSaiboHealthBaseline? {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return nil }
        return try? JSONDecoder().decode(HGSaiboHealthBaseline.self, from: data)
    }

    /// 优先首次真测；否则用最新报告；联调/空数据时用 demo
    @MainActor
    static func baselineForRequest() -> HGSaiboHealthBaseline {
        if let first = load() { return first }
        let store = HealthStore.shared
        if let report = store.latestScanReport {
            return HGSaiboHealthBaseline.fromScanReport(report, profile: store.profile, times: 1)
        }
        return HGSaiboHealthBaseline.demo(times: 1)
    }

    static func captureFromBaselineIfNeeded(_ baseline: HGSaiboHealthBaseline) {
        guard load() == nil else { return }
        save(baseline)
    }

    /// 补池请求：沿用首次真测基准，仅更新 `times`
    static func baselineForRefill(times: Int) -> HGSaiboHealthBaseline? {
        guard let stored = load() else { return nil }
        return HGSaiboHealthBaseline(times: times, metrics: stored.metrics)
    }

    private static func save(_ baseline: HGSaiboHealthBaseline) {
        guard let data = try? JSONEncoder().encode(baseline) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}

/// 赛博拟合池：真测后装填；84h 内消费本地条，批次用尽可赛博补池，累计装填超上限须再真测。
enum HGSaiboFittedPoolStore {
    private static let storageKey = "healthguardian.saibo.fittedPool"
    private static let quotaKey = "healthguardian.saibo.fittedQuota"
    static let poolTTL: TimeInterval = 84 * 3600

    private struct Pool: Codable {
        var generatedAt: Date
        var records: [HGSaiboFittedRecord]
        var nextIndex: Int
    }

    private struct QuotaWindow: Codable {
        var startedAt: Date
        var totalInstalled: Int
    }

    static func isPoolValid() -> Bool {
        guard let pool = load() else { return false }
        return Date().timeIntervalSince(pool.generatedAt) < poolTTL && !pool.records.isEmpty && pool.nextIndex < pool.records.count
    }

    /// 当前批次内拟合条已消费完（仍可能在 84h 配额内赛博补池）
    static func isCurrentBatchExhausted() -> Bool {
        guard let pool = load() else { return true }
        guard isWithinPoolTTL(pool) else { return true }
        return pool.nextIndex >= pool.records.count
    }

    static func isWithinQuotaWindow() -> Bool {
        guard let quota = loadQuota() else { return false }
        return Date().timeIntervalSince(quota.startedAt) < poolTTL
    }

    static var totalInstalledInQuotaWindow: Int {
        guard isWithinQuotaWindow(), let quota = loadQuota() else { return 0 }
        return quota.totalInstalled
    }

    /// 本批次用尽后是否还能赛博补池（未超 84h 累计装填上限、有真测基准）
    static func canRefillFromSaibo() -> Bool {
        guard HGSaiboBaselineStore.baselineForRefill(times: 1) != nil else { return false }
        let batch = HGSaiboChatConfig.defaultFittedBatchCount
        guard isWithinQuotaWindow(), let quota = loadQuota() else { return false }
        return quota.totalInstalled + batch <= HGSaiboChatConfig.maxFittedRecordsPer84h
    }

    /// 下一步测量是否必须走 DeepAffex（无可用拟合条且不能补池 / 配额已满须真测）
    static func requiresRealDeepAffexMeasurement() -> Bool {
        if hasAvailableForSimulation() { return false }
        if canRefillFromSaibo() { return false }
        if !isWithinQuotaWindow() { return true }
        if let quota = loadQuota(),
           quota.totalInstalled >= HGSaiboChatConfig.maxFittedRecordsPer84h {
            return true
        }
        return isCurrentBatchExhausted()
    }

    /// 拟合池仍有可用条且未过期：可走「模拟测量」UI，不调用 DeepAffex
    static func hasAvailableForSimulation() -> Bool {
        guard let pool = load() else { return false }
        return isWithinPoolTTL(pool) && pool.nextIndex < pool.records.count
    }

    private static var simulationPickIndex: Int?

    static var hasActiveSimulationReservation: Bool { simulationPickIndex != nil }

    /// 开始模拟测量：随机选一条待消费记录（尚未写入 nextIndex）
    @discardableResult
    static func beginSimulatedMeasurement() -> HGSaiboFittedRecord? {
        guard var pool = load(),
              isWithinPoolTTL(pool),
              pool.nextIndex < pool.records.count else {
            return nil
        }
        let pick = Int.random(in: pool.nextIndex..<pool.records.count)
        simulationPickIndex = pick
        return pool.records[pick]
    }

    static func simulatedDisplayHeartRate() -> Int {
        guard let pool = load(), let pick = simulationPickIndex, pick < pool.records.count else {
            return 72
        }
        return intMetric(pool.records[pick].HR_BPM, default: 72)
    }

    /// 分析页落报告时确认消费（与 `beginSimulatedMeasurement` 配对）
    static func commitSimulatedMeasurement() -> HGSaiboFittedRecord? {
        guard var pool = load(), let pick = simulationPickIndex else { return nil }
        simulationPickIndex = nil
        guard pick >= pool.nextIndex, pick < pool.records.count else { return nil }
        if pick != pool.nextIndex {
            pool.records.swapAt(pool.nextIndex, pick)
        }
        let record = pool.records[pool.nextIndex]
        pool.nextIndex += 1
        save(pool)
        #if DEBUG
        print("[HGSaibo] simulated commit index=\(pool.nextIndex - 1) remaining=\(pool.records.count - pool.nextIndex)")
        #endif
        return record
    }

    static func cancelSimulatedMeasurement() {
        simulationPickIndex = nil
    }

    private static func intMetric(_ raw: String, default defaultValue: Int) -> Int {
        guard let value = Double(raw.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            return defaultValue
        }
        return Int(value.rounded())
    }

    /// 84h 内且仍有未消费记录时取下一条（不再调赛博）
    static func consumeNextIfAvailable() -> HGSaiboFittedRecord? {
        guard var pool = load(),
              isWithinPoolTTL(pool),
              pool.nextIndex < pool.records.count else {
            return nil
        }
        let record = pool.records[pool.nextIndex]
        pool.nextIndex += 1
        save(pool)
        #if DEBUG
        print("[HGSaibo] fitted pool consume index=\(pool.nextIndex - 1) remaining=\(pool.records.count - pool.nextIndex)")
        #endif
        return record
    }

    /// 真测后赛博装填：新开 84h 配额窗口，首条已用于当次报告
    static func installFreshPoolAfterRealMeasure(_ records: [HGSaiboFittedRecord]) {
        guard !records.isEmpty else { return }
        beginNewQuotaWindow(installed: records.count)
        save(Pool(generatedAt: .now, records: records, nextIndex: 1))
        print("[HGSaibo] fitted pool installed (real) count=\(records.count) quota=\(records.count)/\(HGSaiboChatConfig.maxFittedRecordsPer84h)")
    }

    /// 赛博补池：不重置配额窗口；`reserveFirstForReport` 时首条留给当次报告
    static func installRefillPool(_ records: [HGSaiboFittedRecord], reserveFirstForReport: Bool) {
        guard !records.isEmpty else { return }
        addToQuotaWindow(installed: records.count)
        let nextIndex = reserveFirstForReport ? 1 : 0
        save(Pool(generatedAt: .now, records: records, nextIndex: nextIndex))
        print("[HGSaibo] fitted pool refilled count=\(records.count) next=\(nextIndex) quota=\(totalInstalledInQuotaWindow)/\(HGSaiboChatConfig.maxFittedRecordsPer84h)")
    }

    static func debugStatus() -> String {
        let quota = isWithinQuotaWindow()
            ? "\(totalInstalledInQuotaWindow)/\(HGSaiboChatConfig.maxFittedRecordsPer84h)"
            : "expired"
        guard let pool = load() else { return "pool=nil quota=\(quota)" }
        let ageH = Date().timeIntervalSince(pool.generatedAt) / 3600
        return "pool count=\(pool.records.count) next=\(pool.nextIndex) ageH=\(String(format: "%.1f", ageH)) quota=\(quota)"
    }

    private static func isWithinPoolTTL(_ pool: Pool) -> Bool {
        Date().timeIntervalSince(pool.generatedAt) < poolTTL
    }

    private static func beginNewQuotaWindow(installed: Int) {
        saveQuota(QuotaWindow(startedAt: .now, totalInstalled: installed))
    }

    private static func addToQuotaWindow(installed: Int) {
        if var quota = loadQuota(), Date().timeIntervalSince(quota.startedAt) < poolTTL {
            quota.totalInstalled += installed
            saveQuota(quota)
        } else {
            beginNewQuotaWindow(installed: installed)
        }
    }

    private static func loadQuota() -> QuotaWindow? {
        guard let data = UserDefaults.standard.data(forKey: quotaKey) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        return try? decoder.decode(QuotaWindow.self, from: data)
    }

    private static func saveQuota(_ quota: QuotaWindow) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .secondsSince1970
        guard let data = try? encoder.encode(quota) else { return }
        UserDefaults.standard.set(data, forKey: quotaKey)
    }

    private static func clearQuotaIfExpired() {
        guard let quota = loadQuota(),
              Date().timeIntervalSince(quota.startedAt) >= poolTTL else { return }
        UserDefaults.standard.removeObject(forKey: quotaKey)
        UserDefaults.standard.removeObject(forKey: storageKey)
    }

    private static func load() -> Pool? {
        clearQuotaIfExpired()
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return nil }
        // 兼容旧缓存（默认 Date 数值）与 iso8601
        for strategy: JSONDecoder.DateDecodingStrategy in [.secondsSince1970, .iso8601, .deferredToDate] {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = strategy
            if let pool = try? decoder.decode(Pool.self, from: data) {
                return pool
            }
        }
        #if DEBUG
        print("[HGSaibo] fitted pool decode failed, clearing key")
        #endif
        UserDefaults.standard.removeObject(forKey: storageKey)
        return nil
    }

    private static func save(_ pool: Pool) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .secondsSince1970
        guard let data = try? encoder.encode(pool) else {
            print("[HGSaibo] fitted pool encode failed")
            return
        }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}

enum HGSaiboFittedDataParser {
    static func parseRecords(from payload: Any) throws -> [HGSaiboFittedRecord] {
        let text = extractModelText(from: payload)
        guard !text.isEmpty, text != "null" else {
            throw HGSaiboChatError.emptyModelOutput
        }
        let sanitized = stripMarkdownFence(text)
        guard let data = sanitized.data(using: .utf8) else {
            throw HGSaiboChatError.invalidJSON
        }
        if let list = decodeRecordArray(from: sanitized), !list.isEmpty {
            return list
        }
        throw HGSaiboChatError.invalidJSON
    }

    /// 赛博批量 `times` 较大时 content 可能被截断，尽量解析已完整的对象
    private static func decodeRecordArray(from text: String) -> [HGSaiboFittedRecord]? {
        let decoder = JSONDecoder()
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let data = trimmed.data(using: .utf8) else { return nil }
        if let list = try? decoder.decode([HGSaiboFittedRecord].self, from: data), !list.isEmpty {
            return list
        }
        guard let open = trimmed.firstIndex(of: "[") else { return nil }
        var closeIndices: [String.Index] = []
        var idx = trimmed.startIndex
        while idx < trimmed.endIndex {
            if trimmed[idx] == "}" { closeIndices.append(idx) }
            idx = trimmed.index(after: idx)
        }
        for close in closeIndices.reversed() {
            let candidate = String(trimmed[open...close]) + "]"
            guard let candidateData = candidate.data(using: .utf8),
                  let list = try? decoder.decode([HGSaiboFittedRecord].self, from: candidateData),
                  !list.isEmpty else { continue }
            if list.count < HGSaiboChatConfig.defaultFittedBatchCount {
                print("[HGSaibo] parse salvaged partial records=\(list.count) (response may be truncated)")
            }
            return list
        }
        return nil
    }

    private static func extractModelText(from payload: Any) -> String {
        if let string = payload as? String { return string.trimmingCharacters(in: .whitespacesAndNewlines) }
        if let dict = payload as? [String: Any] {
            if let message = dict["message"] as? [String: Any],
               let content = message["content"] as? String {
                return content.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            for key in ["content", "answer", "result", "data", "msg"] {
                if let nested = dict[key] as? String { return nested.trimmingCharacters(in: .whitespacesAndNewlines) }
            }
            if let nested = dict["content"] as? [String: Any],
               let text = nested["text"] as? String {
                return text.trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        if let data = try? JSONSerialization.data(withJSONObject: payload),
           let string = String(data: data, encoding: .utf8) {
            return string
        }
        return ""
    }

    private static func stripMarkdownFence(_ text: String) -> String {
        var s = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("```") {
            s = s.replacingOccurrences(of: "```json", with: "")
            s = s.replacingOccurrences(of: "```", with: "")
            s = s.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return s
    }
}

enum HGSaiboChatError: LocalizedError {
    case commerceNotReady
    case transport(code: Int?, message: String)
    case emptyModelOutput
    case invalidJSON

    var errorDescription: String? {
        switch self {
        case .commerceNotReady:
            return "商业化 SDK 未就绪，无法调用赛博 AI"
        case let .transport(code, message):
            if let code { return "赛博 AI 请求失败（\(code)）：\(message)" }
            return "赛博 AI 请求失败：\(message)"
        case .emptyModelOutput:
            return "赛博 AI 返回为空，请确认 theme（默认 Health_Scanner）已发布并绑定 prdId"
        case .invalidJSON:
            return "赛博 AI 返回内容不是有效的拟合 JSON 数组"
        }
    }
}
