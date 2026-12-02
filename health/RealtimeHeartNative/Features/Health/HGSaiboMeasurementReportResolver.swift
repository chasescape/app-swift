import AnuraHealthBridge
import Foundation

/// 测量结束：84h 内消费拟合池；批次用尽可赛博补池；累计装填超 50 条须再真测。
enum HGSaiboMeasurementReportResolver {
    static func resolve(heartRate: Int, completion: @escaping (HealthScanReport) -> Void) {
        #if DEBUG
        print("[HGSaibo] resolve begin \(HGSaiboFittedPoolStore.debugStatus())")
        #endif

        if let simulated = HGSaiboFittedPoolStore.commitSimulatedMeasurement() {
            #if DEBUG
            print("[HGSaibo] path=simulated pool (no DeepAffex / no Saibo)")
            #endif
            HealthMeasurementReportSession.prepare(
                .init(source: .simulatedPool, saiboMetrics: simulated.metricFields, anuraMetrics: nil)
            )
            completion(HealthScanReport.fromFittedRecord(simulated))
            HGSaiboPoolSaiboRefill.prefetchNextBatchIfNeeded()
            return
        }

        if HGSaiboFittedPoolStore.isCurrentBatchExhausted(),
           HGSaiboFittedPoolStore.canRefillFromSaibo() {
            #if DEBUG
            print("[HGSaibo] path=saibo refill (batch exhausted, quota OK)")
            #endif
            Task { @MainActor in
                HGSaiboPoolSaiboRefill.request(purpose: .supplyReport, heartRate: heartRate) { report in
                    completion(report ?? fallbackReport(heartRate: heartRate))
                }
            }
            return
        }

        if HGSaiboFittedPoolStore.isCurrentBatchExhausted(),
           HGSaiboFittedPoolStore.isWithinQuotaWindow(),
           !HGSaiboFittedPoolStore.canRefillFromSaibo() {
            #if DEBUG
            print("[HGSaibo] path=fallback demo (quota full, need real DeepAffex next)")
            #endif
            prepareDemoFallbackUpload()
            completion(fallbackReport(heartRate: heartRate))
            return
        }

        Task { @MainActor in
            let profile = HealthStore.shared.profile
            let anura = HealthAnuraMeasurementCoordinator.shared.latestMeasurementValues
            #if DEBUG
            print("[HGSaibo] path=saibo API after real measure anuraKeys=\(anura.keys.sorted())")
            #endif
            HGSaiboPoolSaiboRefill.request(purpose: .afterRealMeasure, heartRate: heartRate) { report in
                completion(report ?? fallbackReport(heartRate: heartRate))
            }
        }
    }

    private static func fallbackReport(heartRate: Int) -> HealthScanReport {
        return HealthScanReport.makeDemo(from: PulseEstimate(bpm: heartRate, measuredAt: .now))
    }

    private static func prepareDemoFallbackUpload() {
        HealthMeasurementReportSession.prepare(
            .init(source: .demoFallback, saiboMetrics: nil, anuraMetrics: nil)
        )
    }
}
