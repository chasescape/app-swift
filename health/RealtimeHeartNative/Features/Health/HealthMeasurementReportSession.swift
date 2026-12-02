import Foundation

/// 单次测量落库前附带的上报上下文（由解析链路写入，落库时消费）
enum HealthMeasurementReportSession {
    struct UploadExtras: Equatable {
        enum Source: String, Codable {
            case realDeepAffexSaibo = "real_deepaffex_saibo"
            case simulatedPool = "simulated_pool"
            case saiboRefill = "saibo_refill"
            case demoFallback = "demo_fallback"
        }

        let source: Source
        let saiboMetrics: [String: String]?
        let anuraMetrics: [String: Double]?
        /// DeepAffex 测量 ID；模拟/补池无真测时用 `nil`，上报时回退为本地 `report.id`
        let measurementID: String?

        init(
            source: Source,
            saiboMetrics: [String: String]?,
            anuraMetrics: [String: Double]?,
            measurementID: String? = nil
        ) {
            self.source = source
            self.saiboMetrics = saiboMetrics
            self.anuraMetrics = anuraMetrics
            self.measurementID = measurementID
        }
    }

    private static var pendingExtras: UploadExtras?

    static func prepare(_ extras: UploadExtras) {
        pendingExtras = extras
    }

    static func consumePendingExtras() -> UploadExtras? {
        let extras = pendingExtras
        pendingExtras = nil
        return extras
    }
}
