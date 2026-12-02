import Foundation

extension Notification.Name {
    static let healthCloudReportsDidSync = Notification.Name("healthguardian.health.cloudReportsDidSync")
}

@MainActor
final class HealthStore {
    static let shared = HealthStore()
    private let defaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    /// 避免上报成功拉列表后，首页 `viewWillAppear` 立刻再拉一遍
    private var lastCloudListFetchAt: Date?
    private var isCloudListFetchInFlight = false
    private let cloudListFetchMinInterval: TimeInterval = 3
    /// 重装后本地无数据时，首页在首次列表接口返回前不展示空态（避免闪一下）
    private(set) var didCompleteInitialCloudListFetch = false
    var shouldDeferHealthHomeEmptyState: Bool {
        scanReports.isEmpty && !didCompleteInitialCloudListFetch
    }

    private init() {
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
        migratePulseToScanReportsIfNeeded()
    }

    /// 已有脉率记录时补齐健康报告，便于进入非空态
    private func migratePulseToScanReportsIfNeeded() {
        guard scanReports.isEmpty, !pulseRecords.isEmpty else { return }
        let reports = pulseRecords.map(HealthScanReport.makeDemo(from:))
        write(reports, key: "health.scan.reports")
        if bloodPressureRecords.isEmpty {
            let pressures = reports.map {
                BloodPressureRecord(systolic: $0.systolic, diastolic: $0.diastolic, measuredAt: $0.measuredAt)
            }
            write(pressures, key: "pressure.records")
        }
    }

    var pulseRecords: [PulseEstimate] { read("pulse.records") }
    var bloodPressureRecords: [BloodPressureRecord] { read("pressure.records") }
    var bloodSugarRecords: [BloodSugarRecord] { read("sugar.records") }
    var sleepRecords: [SleepRecord] { read("sleep.records").sorted { $0.wakeTime > $1.wakeTime } }
    var reminders: [CalendarReminder] { read("calendar.reminders").sorted { ($0.hour, $0.minute) < ($1.hour, $1.minute) } }
    var profile: UserProfile { read("user.profile").first ?? UserProfile() }
    var scanReports: [HealthScanReport] { read("health.scan.reports").sorted { $0.measuredAt > $1.measuredAt } }
    var latestScanReport: HealthScanReport? { scanReports.first }

    func save(_ estimate: PulseEstimate) {
        write(prune([estimate] + pulseRecords) { $0.measuredAt }, key: "pulse.records")
        let report = HealthScanReport.makeDemo(from: estimate)
        save(report)
        save(BloodPressureRecord(systolic: report.systolic, diastolic: report.diastolic, measuredAt: report.measuredAt))
    }
    func save(_ report: HealthScanReport) {
        write(prune([report] + scanReports) { $0.measuredAt }, key: "health.scan.reports")
        HGSaiboBaselineStore.captureFirstMeasurementIfNeeded(report: report, profile: profile)
    }

    /// 一次完整测量落库：报告 + 脉率（避免 `save(PulseEstimate)` 再走 `makeDemo` 假数据）
    func saveScanMeasurement(_ report: HealthScanReport) {
        save(report)
        appendPulse(PulseEstimate(bpm: report.heartRate, measuredAt: report.measuredAt))
        save(BloodPressureRecord(systolic: report.systolic, diastolic: report.diastolic, measuredAt: report.measuredAt))

        let extras = HealthMeasurementReportSession.consumePendingExtras()
        NSLog("[HGHealthMeasurement] saveScanMeasurement localId=%@", report.id.uuidString)
        NotificationCenter.default.post(name: .healthCloudReportsDidSync, object: nil)
        HGHealthMeasurementCloudService.upload(report: report, extras: extras)
    }

    /// 冷启动 / 进主 Tab 时预拉列表（本地已有数据则跳过）
    func warmUpCloudMeasurementsAtLaunch() {
        guard scanReports.isEmpty else {
            didCompleteInitialCloudListFetch = true
            return
        }
        refreshCloudMeasurements()
    }

    /// 从中台拉取检测列表并合并到本地展示
    func refreshCloudMeasurements(force: Bool = false, completion: ((Bool) -> Void)? = nil) {
        if !force {
            if isCloudListFetchInFlight {
                completion?(true)
                return
            }
            if let last = lastCloudListFetchAt,
               Date().timeIntervalSince(last) < cloudListFetchMinInterval {
                NSLog("[HGHealthMeasurement] list refresh skipped (debounce %.0fs)", cloudListFetchMinInterval)
                completion?(true)
                return
            }
        }

        isCloudListFetchInFlight = true
        HGHealthMeasurementCloudService.fetchList { result in
            Task { @MainActor in
                self.isCloudListFetchInFlight = false
                self.didCompleteInitialCloudListFetch = true
                switch result {
                case let .success(cloudReports):
                    self.lastCloudListFetchAt = Date()
                    self.mergeCloudReportsFromSync(cloudReports)
                    NotificationCenter.default.post(name: .healthCloudReportsDidSync, object: nil)
                    completion?(true)
                case .failure:
                    NotificationCenter.default.post(name: .healthCloudReportsDidSync, object: nil)
                    completion?(false)
                }
            }
        }
    }

    func mergeCloudReportsFromSync(_ cloud: [HealthScanReport]) {
        guard !cloud.isEmpty else { return }
        var merged: [HealthScanReport] = []
        var seenCloudIds = Set<String>()
        var seenLocalIds = Set<UUID>()

        for report in cloud {
            if let cloudId = report.cloudMeasurementId {
                guard !seenCloudIds.contains(cloudId) else { continue }
                seenCloudIds.insert(cloudId)
            }
            merged.append(report)
            seenLocalIds.insert(report.id)
        }

        for local in scanReports {
            if seenLocalIds.contains(local.id) { continue }
            if let cloudId = local.cloudMeasurementId, seenCloudIds.contains(cloudId) { continue }
            merged.append(local)
        }

        write(merged.sorted { $0.measuredAt > $1.measuredAt }, key: "health.scan.reports")
    }

    private func appendPulse(_ estimate: PulseEstimate) {
        write(prune([estimate] + pulseRecords) { $0.measuredAt }, key: "pulse.records")
    }
    func save(_ record: BloodPressureRecord) { write(prune([record] + bloodPressureRecords) { $0.measuredAt }, key: "pressure.records") }
    func save(_ record: BloodSugarRecord) { write(prune([record] + bloodSugarRecords) { $0.measuredAt }, key: "sugar.records") }
    func save(_ record: SleepRecord) { write(prune([record] + sleepRecords) { $0.wakeTime }, key: "sleep.records") }
    func save(reminders: [CalendarReminder]) { write(reminders, key: "calendar.reminders") }
    func save(profile: UserProfile) { write([profile], key: "user.profile") }

    func delete(_ estimate: PulseEstimate) { write(pulseRecords.filter { $0 != estimate }, key: "pulse.records") }
    func delete(_ record: BloodPressureRecord) { write(bloodPressureRecords.filter { $0 != record }, key: "pressure.records") }
    func delete(_ record: BloodSugarRecord) { write(bloodSugarRecords.filter { $0 != record }, key: "sugar.records") }
    func delete(_ record: SleepRecord) { write(sleepRecords.filter { $0 != record }, key: "sleep.records") }

    private func prune<T: Codable>(_ records: [T], date: (T) -> Date) -> [T] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -30, to: .now) ?? .distantPast
        return Array(records.filter { date($0) >= cutoff }.prefix(100))
    }
    private func read<T: Codable>(_ key: String) -> [T] {
        guard let data = defaults.data(forKey: key), let value = try? decoder.decode([T].self, from: data) else { return [] }
        return value
    }
    private func write<T: Codable>(_ value: [T], key: String) {
        guard let data = try? encoder.encode(value) else { return }
        defaults.set(data, forKey: key)
    }
}
