import Foundation
import HelaGuadSDK

/// 赛博 AI：健康拍拟合数据（`chatNotStream/enc`，加密与下单接口一致）
enum HGSaiboChatService {
    /// 生成拟合数据（非流式）
    static func generateFittedData(
        baseline: HGSaiboHealthBaseline,
        sessionId: String? = nil,
        completion: @escaping (Result<[HGSaiboFittedRecord], Error>) -> Void
    ) {
        guard HGCommerceSDK.isConfigured else {
            completion(.failure(HGCommerceSDK.EncryptedRequestError.commerceNotReady))
            return
        }

        let sid = sessionId ?? makeSessionId()
        let body = requestBody(baseline: baseline, sessionId: sid)
        print("[HGSaibo] request chatNotStream times=\(baseline.times)")

        HGCommerceSDK.postEncrypted(path: HGSaiboChatConfig.chatNotStreamEncPath, body: body) { result in
            switch result {
            case let .success(payload):
                do {
                    let records = try HGSaiboFittedDataParser.parseRecords(from: payload)
                    guard !records.isEmpty else {
                        completion(.failure(HGSaiboChatError.emptyModelOutput))
                        return
                    }
                    print("[HGSaibo] parse OK records=\(records.count)")
                    completion(.success(records))
                } catch {
                    completion(.failure(error))
                }
            case let .failure(error):
                completion(.failure(error))
            }
        }
    }

    #if DEBUG
    /// 联调探针：仅尝试一次（成功/失败都记已完成），避免启动反复打赛博。
    static func runConnectivityProbeIfNeeded() {
        let probeKey = "healthguardian.saibo.probeDone.\(HGSaiboChatConfig.themeIdentifier)"
        guard !UserDefaults.standard.bool(forKey: probeKey) else { return }
        UserDefaults.standard.set(true, forKey: probeKey)
        Task { @MainActor in
            let baseline = HGSaiboBaselineStore.baselineForRequest()
            print("[HGSaibo] probe start (launch once)")
            generateFittedData(baseline: baseline) { result in
                switch result {
                case let .success(records):
                    print("[HGSaibo] probe OK theme=\(HGSaiboChatConfig.themeIdentifier) count=\(records.count)")
                case let .failure(error):
                    print("[HGSaibo] probe failed: \(error.localizedDescription)")
                }
            }
        }
    }
    #endif

    private static func requestBody(baseline: HGSaiboHealthBaseline, sessionId: String) -> [String: Any] {
        [
            "appName": HGSaiboChatConfig.appName,
            "enableCitation": false,
            "enableSystemMemory": false,
            "enableWebSearch": false,
            "extraParams": baseline.extraParamsDictionary(),
            "multiChat": false,
            "prdId": HGSaiboChatConfig.productId,
            "saveChatHistory": false,
            "sessionId": sessionId,
            "theme": HGSaiboChatConfig.themeIdentifier,
            "userImgs": [] as [String]
        ]
    }

    /// `prdId` + `deviceId` + 随机串，总长 32～64，每次请求重新生成
    private static func makeSessionId() -> String {
        let prefix = HGSaiboChatConfig.productId + HGCommerceSDK.deviceId
        let minLen = 32
        let maxLen = 64
        var sid = prefix
        if sid.count >= maxLen {
            return String(sid.prefix(maxLen))
        }
        let remaining = minLen - sid.count
        if remaining > 0 {
            sid += randomAlphanumeric(length: remaining)
        }
        let canAdd = maxLen - sid.count
        if canAdd > 0 {
            sid += randomAlphanumeric(length: Int.random(in: 0...canAdd))
        }
        return sid
    }

    private static func randomAlphanumeric(length: Int) -> String {
        guard length > 0 else { return "" }
        let chars = Array("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")
        return String((0..<length).map { _ in chars.randomElement()! })
    }
}
