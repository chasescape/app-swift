import AnuraHealthBridge
import Foundation

/// 拟合池赛博装填 / 补池（不经过 DeepAffex）
enum HGSaiboPoolSaiboRefill {
    enum RefillPurpose {
        /// 分析页需要当次报告：首条给报告，其余进池
        case supplyReport
        /// 批次用尽后预装下一批，仅供后续模拟测量
        case prefetchOnly
        /// 真测后的首次装池
        case afterRealMeasure
    }

    @MainActor
    static func request(
        purpose: RefillPurpose,
        heartRate: Int,
        completion: @escaping (HealthScanReport?) -> Void
    ) {
        let batch = HGSaiboChatConfig.defaultFittedBatchCount

        switch purpose {
        case .afterRealMeasure:
            break
        case .supplyReport, .prefetchOnly:
            guard HGSaiboFittedPoolStore.canRefillFromSaibo() else {
                #if DEBUG
                print("[HGSaibo] refill blocked (quota or no baseline)")
                #endif
                completion(purpose == .supplyReport ? fallbackReport(heartRate: heartRate) : nil)
                return
            }
        }

        let baseline: HGSaiboHealthBaseline?
        switch purpose {
        case .afterRealMeasure:
            let profile = HealthStore.shared.profile
            let anura = HealthAnuraMeasurementCoordinator.shared.latestMeasurementValues
            baseline = HGSaiboHealthBaseline.fromAnuraResults(anura, profile: profile, times: batch)
            if let baseline {
                HGSaiboBaselineStore.captureFromBaselineIfNeeded(baseline)
            }
        case .supplyReport, .prefetchOnly:
            baseline = HGSaiboBaselineStore.baselineForRefill(times: batch)
        }

        guard let baseline else {
            completion(purpose == .supplyReport ? fallbackReport(heartRate: heartRate) : nil)
            return
        }

        guard HGCommerceSDK.isConfigured else {
            completion(purpose == .supplyReport ? fallbackReport(heartRate: heartRate) : nil)
            return
        }

        #if DEBUG
        print("[HGSaibo] saibo \(purpose) times=\(batch)")
        #endif

        HGSaiboChatService.generateFittedData(baseline: baseline) { result in
            DispatchQueue.main.async {
                switch result {
                case let .success(records) where !records.isEmpty:
                    let record = records[0]
                    switch purpose {
                    case .afterRealMeasure:
                        HGSaiboFittedPoolStore.installFreshPoolAfterRealMeasure(records)
                        HealthMeasurementReportSession.prepare(
                            .init(
                                source: .realDeepAffexSaibo,
                                saiboMetrics: record.metricFields,
                                anuraMetrics: HealthAnuraMeasurementCoordinator.shared.latestMeasurementValues,
                                measurementID: HealthAnuraMeasurementCoordinator.shared.latestDeepAffexMeasurementID
                            )
                        )
                        completion(HealthScanReport.fromFittedRecord(record))
                    case .supplyReport:
                        HGSaiboFittedPoolStore.installRefillPool(records, reserveFirstForReport: true)
                        HealthMeasurementReportSession.prepare(
                            .init(source: .saiboRefill, saiboMetrics: record.metricFields, anuraMetrics: nil)
                        )
                        completion(HealthScanReport.fromFittedRecord(record))
                    case .prefetchOnly:
                        HGSaiboFittedPoolStore.installRefillPool(records, reserveFirstForReport: false)
                        completion(nil)
                    }
                case .success, .failure:
                    #if DEBUG
                    if case let .failure(error) = result {
                        print("[HGSaibo] saibo refill failed: \(error.localizedDescription)")
                    }
                    #endif
                    completion(purpose == .supplyReport ? fallbackReport(heartRate: heartRate) : nil)
                }
            }
        }
    }

    static func prefetchNextBatchIfNeeded() {
        guard HGSaiboFittedPoolStore.isCurrentBatchExhausted(),
              HGSaiboFittedPoolStore.canRefillFromSaibo() else { return }
        Task { @MainActor in
            request(purpose: .prefetchOnly, heartRate: 72) { _ in }
        }
    }

    private static func fallbackReport(heartRate: Int) -> HealthScanReport {
        HealthMeasurementReportSession.prepare(
            .init(source: .demoFallback, saiboMetrics: nil, anuraMetrics: nil)
        )
        return HealthScanReport.makeDemo(from: PulseEstimate(bpm: heartRate, measuredAt: .now))
    }
}
