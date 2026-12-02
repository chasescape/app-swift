import AnuraHealthBridge
import Foundation

/// 健康检测中台：上报存储 + 拉取列表
enum HGHealthMeasurementCloudService {
    private static func log(_ message: String) {
        NSLog("%@", message)
    }
    private static let isoFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    private struct ResultsPayload: Codable {
        let localId: String
        let measurementID: String
        let measuredAt: String
        let source: String
        let report: HealthScanReport
        let saiboMetrics: [String: String]?
        let anuraMetrics: [String: Double]?
    }

    @MainActor
    static func upload(
        report: HealthScanReport,
        extras: HealthMeasurementReportSession.UploadExtras?
    ) {
        guard HGCommerceSDK.isConfigured else {
            log("[HGHealthMeasurement] upload skipped (commerce not ready)")
            return
        }

        log("[HGHealthMeasurement] upload begin heartRate=\(report.heartRate)")

        let resolvedExtras = extras ?? HealthMeasurementReportSession.UploadExtras(
            source: .demoFallback,
            saiboMetrics: nil,
            anuraMetrics: nil,
            measurementID: nil
        )
        var anura = resolvedExtras.anuraMetrics
        if anura == nil || anura?.isEmpty == true {
            let latest = HealthAnuraMeasurementCoordinator.shared.latestMeasurementValues
            if !latest.isEmpty {
                anura = latest
            }
        }

        let measurementID = resolveMeasurementID(report: report, extras: resolvedExtras)

        let payload = ResultsPayload(
            localId: report.id.uuidString,
            measurementID: measurementID,
            measuredAt: isoFormatter.string(from: report.measuredAt),
            source: resolvedExtras.source.rawValue,
            report: report,
            saiboMetrics: resolvedExtras.saiboMetrics,
            anuraMetrics: anura
        )

        guard let resultsJSON = encodeResultsJSON(payload) else {
            log("[HGHealthMeasurement] upload encode failed")
            return
        }

        log(
            "[HGHealthMeasurement] upload post source=\(resolvedExtras.source.rawValue) measurementID=\(measurementID) bytes=\(resultsJSON.count)"
        )

        HGCommerceSDK.postEncryptedEnvelope(
            path: HGHealthMeasurementConfig.reportRecordPath,
            data: [
                "results": resultsJSON,
                "measurementID": measurementID,
            ],
            obj: nil
        ) { result in
            switch result {
            case let .success(payload):
                let ok = parseReportSuccess(payload)
                log("[HGHealthMeasurement] upload response stored=\(ok) payload=\(payloadSummary(payload))")
                if ok {
                    Task { @MainActor in
                        HealthStore.shared.refreshCloudMeasurements()
                    }
                }
            case let .failure(error):
                log("[HGHealthMeasurement] upload failed: \(error.localizedDescription)")
            }
        }
    }

    static func fetchList(
        pageNum: Int = HGHealthMeasurementConfig.defaultListPageNum,
        pageSize: Int = HGHealthMeasurementConfig.defaultListPageSize,
        completion: @escaping (Result<[HealthScanReport], Error>) -> Void
    ) {
        guard HGCommerceSDK.isConfigured else {
            log("[HGHealthMeasurement] list skipped (commerce not ready)")
            completion(.failure(HGCommerceSDK.EncryptedRequestError.commerceNotReady))
            return
        }

        log("[HGHealthMeasurement] list request pageNum=\(pageNum) pageSize=\(pageSize)")

        // 中台文档：分页在加密 `data` 内，`obj` 仅为字段说明、不应单独传
        HGCommerceSDK.postEncryptedEnvelope(
            path: HGHealthMeasurementConfig.listPath,
            data: ["pageNum": pageNum, "pageSize": pageSize],
            obj: nil
        ) { result in
            switch result {
            case let .success(payload):
                let reports = parseListReports(payload)
                let data = nestedDataDictionary(payload)
                let rawCount = (data["healthMeasurementDtoList"] as? [Any])?.count ?? 0
                log(
                    "[HGHealthMeasurement] list pageNum=\(pageNum) raw=\(rawCount) parsed=\(reports.count) keys=\(dictionaryKeys(payload))"
                )
                completion(.success(reports))
            case let .failure(error):
                log("[HGHealthMeasurement] list failed pageNum=\(pageNum): \(error.localizedDescription)")
                completion(.failure(error))
            }
        }
    }

    // MARK: - Parsing

    private static func resolveMeasurementID(
        report: HealthScanReport,
        extras: HealthMeasurementReportSession.UploadExtras
    ) -> String {
        if let id = extras.measurementID, !id.isEmpty { return id }
        if let id = HealthAnuraMeasurementCoordinator.shared.latestDeepAffexMeasurementID, !id.isEmpty {
            return id
        }
        if let id = report.cloudMeasurementId, !id.isEmpty { return id }
        return report.id.uuidString
    }

    private static func encodeResultsJSON(_ payload: ResultsPayload) -> String? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        guard let data = try? encoder.encode(payload) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private static func parseReportSuccess(_ payload: Any) -> Bool {
        let dict = nestedDataDictionary(payload)
        if let stored = dict["result"] as? Bool { return stored }
        if let stored = dict["results"] as? Bool { return stored }
        if let stored = dict["result"] as? NSNumber { return stored.boolValue }
        return false
    }

    private static func parseListReports(_ payload: Any) -> [HealthScanReport] {
        let data = nestedDataDictionary(payload)
        let list = data["healthMeasurementDtoList"] as? [[String: Any]]
            ?? data["list"] as? [[String: Any]]
            ?? []
        guard !list.isEmpty else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        return list.compactMap { item -> HealthScanReport? in
            let measurementId = stringValue(item["measurementId"])
            guard let resultText = extractResultJSONText(from: item), !resultText.isEmpty else {
                log("[HGHealthMeasurement] list item skip keys=\(item.keys.sorted())")
                return nil
            }

            if let report = decodeReportFromResultsJSON(resultText, decoder: decoder) {
                if let measurementId, !measurementId.isEmpty {
                    return report.withCloudMeasurementId(measurementId)
                }
                return report
            }
            return nil
        }
    }

    private static func decodeReportFromResultsJSON(_ json: String, decoder: JSONDecoder) -> HealthScanReport? {
        guard let data = json.data(using: .utf8) else { return nil }
        if let payload = try? decoder.decode(ResultsPayload.self, from: data) {
            return payload.report
        }
        if let report = try? decoder.decode(HealthScanReport.self, from: data) {
            return report
        }
        return nil
    }

    private static func nestedDataDictionary(_ payload: Any) -> [String: Any] {
        if let dict = payload as? [String: Any] {
            if let data = dict["data"] as? [String: Any] { return data }
            return dict
        }
        if let text = payload as? String {
            return dictionaryFromJSONText(text) ?? [:]
        }
        return [:]
    }

    private static func dictionaryFromJSONText(_ text: String) -> [String: Any]? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let data = trimmed.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) else {
            return nil
        }
        if let dict = object as? [String: Any] {
            if let inner = dict["data"] as? [String: Any] { return inner }
            return dict
        }
        return nil
    }

    private static func payloadSummary(_ payload: Any) -> String {
        if let dict = payload as? [String: Any] {
            return String(describing: dict)
        }
        if let text = payload as? String {
            return text.prefix(500).description
        }
        return String(describing: payload)
    }

    private static func stringValue(_ value: Any?) -> String? {
        if let s = value as? String { return s }
        if let n = value as? NSNumber { return n.stringValue }
        return nil
    }

    private static func extractResultJSONText(from item: [String: Any]) -> String? {
        for key in ["result", "results", "Result"] {
            if let text = stringValue(item[key]), !text.isEmpty { return text }
            if let object = item[key] as? [String: Any],
               let data = try? JSONSerialization.data(withJSONObject: object),
               let text = String(data: data, encoding: .utf8) {
                return text
            }
        }
        return nil
    }

    private static func dictionaryKeys(_ payload: Any) -> String {
        guard let dict = payload as? [String: Any] else { return "non-dict" }
        return dict.keys.sorted().joined(separator: ",")
    }
}

private extension HealthScanReport {
    func withCloudMeasurementId(_ id: String) -> HealthScanReport {
        HealthScanReport(
            id: self.id,
            measuredAt: measuredAt,
            score: score,
            scoreLevel: scoreLevel,
            scoreTip: scoreTip,
            systolic: systolic,
            diastolic: diastolic,
            hrv: hrv,
            heartRate: heartRate,
            arrhythmia: arrhythmia,
            breathRate: breathRate,
            heartLoad: heartLoad,
            vesselVolume: vesselVolume,
            stress: stress,
            energy: energy,
            vitality: vitality,
            cloudMeasurementId: id
        )
    }
}
