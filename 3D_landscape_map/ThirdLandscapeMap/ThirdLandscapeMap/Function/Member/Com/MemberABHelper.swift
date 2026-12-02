//
//  MemberABHelper.swift
//  ThirdLandscapeMap
//
//  订阅页 AB：测试 code 1232 / 正式 code 1231
//  付费页 AB：测试 code 1234 / 正式 code 1233
//

import Foundation
import Alamofire

enum MemberABExperimentCode {
    /// 与 BaseConfig.servicePrdId 一致：129011 测试 / 129010 正式
    private static var isTestEnvironment: Bool {
        BaseConfig.servicePrdId == "129011"
    }

    /// 订阅页样式 AB — 测试 1232 / 正式 1231
    static var subscription: String {
        isTestEnvironment ? "1232" : "1231"
    }

    /// 付费页样式 AB — 测试 1234 / 正式 1233
    static var payment: String {
        isTestEnvironment ? "1234" : "1233"
    }
}

final class MemberABHelper {

    static let shared = MemberABHelper()

    private(set) var subscriptionVariant: DebugSettingsManager.ABVariant = .A
    private(set) var paymentVariant: DebugSettingsManager.ABVariant = .A

    private let kSubscriptionVariantKey = "member_ab_subscription_variant"
    private let kPaymentVariantKey = "member_ab_payment_variant"

    private init() {
        loadCachedVariants()
    }

    func fetchConfig() async {
        let response = await requestConfig()
        subscriptionVariant = Self.parseVariant(
            from: response,
            serviceCode: MemberABExperimentCode.subscription
        )
        paymentVariant = Self.parseVariant(
            from: response,
            serviceCode: MemberABExperimentCode.payment
        )
        cacheVariants()

        TLLog("MemberABHelper: 订阅页=\(subscriptionVariant.rawValue) 付费页=\(paymentVariant.rawValue)")
    }

    // MARK: - Private

    private func requestConfig() async -> [String: Any]? {
        let params: [String: Any] = [
            /*serviceCode*/"F+2yCOJ0IRa+X29XeHHanA==".dm_decrypt(): MemberABExperimentCode.subscription
        ]
        let response = await SDKCoreOriService.request(
            method: .get,
            path: APIEndpoint.abTestConfig.rawValue,
            parameters: params
        )
        return response as? [String: Any]
    }

    private func loadCachedVariants() {
        if let raw = UserDefaults.standard.string(forKey: kSubscriptionVariantKey),
           let v = DebugSettingsManager.ABVariant(rawValue: raw) {
            subscriptionVariant = v
        }
        if let raw = UserDefaults.standard.string(forKey: kPaymentVariantKey),
           let v = DebugSettingsManager.ABVariant(rawValue: raw) {
            paymentVariant = v
        }
    }

    private func cacheVariants() {
        UserDefaults.standard.set(subscriptionVariant.rawValue, forKey: kSubscriptionVariantKey)
        UserDefaults.standard.set(paymentVariant.rawValue, forKey: kPaymentVariantKey)
    }

    /// 从响应中按实验 code + 设备尾号取对应项，读 configData.abValue
    static func parseVariant(from response: [String: Any]?, serviceCode: String) -> DebugSettingsManager.ABVariant {
        guard let response else {
            TLLog("MemberABHelper: code=\(serviceCode) 响应为空")
            return .A
        }

        if matchesExperimentCode(response, serviceCode: serviceCode),
           matchesDeviceLastLetter(response) {
            let variant = variant(from: response)
            logMatchedItem(serviceCode: serviceCode, item: response, variant: variant)
            return variant
        }

        let items = extractExperimentItems(from: response)
        let matchedItems = items.filter { matchesExperimentCode($0, serviceCode: serviceCode) }

        if let item = selectItem(from: matchedItems) {
            let variant = variant(from: item)
            logMatchedItem(serviceCode: serviceCode, item: item, variant: variant)
            return variant
        }

        // 按 serviceCode 请求时，接口可能只返回单条且不带 code 字段
        if items.count == 1, let item = items.first {
            let variant = variant(from: item)
            logMatchedItem(serviceCode: serviceCode, item: item, variant: variant)
            return variant
        }
        if response["configData"] != nil {
            let variant = variant(from: response)
            logMatchedItem(serviceCode: serviceCode, item: response, variant: variant)
            return variant
        }

        TLLog("MemberABHelper: 未找到 code=\(serviceCode) 的实验配置")
        return .A
    }

    private static func logMatchedItem(
        serviceCode: String,
        item: [String: Any],
        variant: DebugSettingsManager.ABVariant
    ) {
        let code = item["code"] ?? serviceCode
        let letters = item["deviceLastLetter"] as? String ?? "-"
        TLLog("MemberABHelper: code=\(code) deviceLastLetter=\(letters) -> \(variant.rawValue)")
    }

    private static func selectItem(from items: [[String: Any]]) -> [String: Any]? {
        guard !items.isEmpty else { return nil }
        if items.count == 1 { return items[0] }
        return items.first(where: { matchesDeviceLastLetter($0) }) ?? items[0]
    }

    private static func deviceLastCharacter() -> String {
        SDKCore.shared.uniqueDeviceId()
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .last
            .map { String($0).lowercased() } ?? ""
    }

    private static func matchesDeviceLastLetter(_ item: [String: Any]) -> Bool {
        guard let letters = item["deviceLastLetter"] as? String,
              !letters.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return true
        }

        let lastChar = deviceLastCharacter()
        guard !lastChar.isEmpty else { return true }

        let allowed = letters
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
            .filter { !$0.isEmpty }

        guard !allowed.isEmpty else { return true }
        return allowed.contains(lastChar)
    }

    private static func extractExperimentItems(from response: [String: Any]) -> [[String: Any]] {
        let customKey = /*customDataKey*/"/A6qM0K/jPOCywOdkum9HA==".dm_decrypt()

        if let array = response[customKey] as? [[String: Any]] {
            return array
        }
        if let array = response[customKey] as? [Any] {
            return array.compactMap { $0 as? [String: Any] }
        }
        if let dict = response[customKey] as? [String: Any] {
            if dict["configData"] != nil || dict["code"] != nil {
                return [dict]
            }
        }
        if let list = response["list"] as? [[String: Any]]
            ?? response["groupingConfigList"] as? [[String: Any]] {
            return list
        }
        if response["configData"] != nil || response["code"] != nil {
            return [response]
        }
        return []
    }

    private static func matchesExperimentCode(_ item: [String: Any], serviceCode: String) -> Bool {
        for key in ["code", "serviceCode", "experimentCode"] {
            if let code = item[key] as? Int, "\(code)" == serviceCode {
                return true
            }
            if let code = item[key] as? String, code == serviceCode {
                return true
            }
        }
        return false
    }

    private static func variant(from item: [String: Any]) -> DebugSettingsManager.ABVariant {
        if let json = configDataJSON(from: item),
           let abValue = json["abValue"] as? String {
            return abValue.uppercased() == "B" ? .B : .A
        }
        if let abValue = item["abValue"] as? String {
            return abValue.uppercased() == "B" ? .B : .A
        }
        return .A
    }

    private static func configDataJSON(from item: [String: Any]) -> [String: Any]? {
        if let configData = item["configData"] as? [String: Any] {
            return configData
        }
        if let configData = item["configData"] as? String,
           let data = configData.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            return json
        }
        return nil
    }
}
