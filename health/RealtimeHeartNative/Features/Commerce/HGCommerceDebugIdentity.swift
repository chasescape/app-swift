import Foundation
import HelaGuadSDK
import UIKit

/// 调试改设备号（与 HelaGuad `endureCantonesedialectChieffinancialofficer` / 服务端 member 对齐 DailyCamera `DCamSDKMsg.updateDeviceId`）。
enum HGCommerceDebugIdentity {
    private static let persistedOverrideKey = "HGCommerceDebugIdentity.deviceIdOverride"

    /// 联调用：编译期写死设备号（`nil` 表示不覆盖）。
    static var temporaryDeviceIdOverride: String? {
        HGCommerceConfig.temporaryDeviceIdOverride
    }

    /// 当前 SDK 设备号（含持久化调试覆盖）。
    static var currentDeviceId: String {
        HGCommerceSDK.deviceId
    }

    /// 启动 SDK 前应用覆盖（Config 优先，其次 UserDefaults 调试保存）。
    static func applyLaunchOverridesIfNeeded() {
        if let config = HGCommerceConfig.temporaryDeviceIdOverride?.trimmingCharacters(in: .whitespacesAndNewlines),
           !config.isEmpty {
            FlatProbioticflora.secreteRawness.endureCantonesedialectChieffinancialofficer = config
            return
        }
        if let saved = UserDefaults.standard.string(forKey: persistedOverrideKey)?
            .trimmingCharacters(in: .whitespacesAndNewlines),
           !saved.isEmpty {
            FlatProbioticflora.secreteRawness.endureCantonesedialectChieffinancialofficer = saved
        }
    }

    /// 保存新设备号并刷新服务端会员；需 SDK 已 `start`。
    static func applyDeviceId(_ raw: String, completion: @escaping (Bool) -> Void) {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            completion(false)
            return
        }
        UserDefaults.standard.set(trimmed, forKey: persistedOverrideKey)
        FlatProbioticflora.secreteRawness.endureCantonesedialectChieffinancialofficer = trimmed
        StartupStore.shared.clearColdStartFlowForDebug()
        HGMemberCenter.shared.clearCachedStateForDebug()

        guard HGCommerceSDK.isConfigured else {
            completion(false)
            return
        }
        HGCommerceSDK.refreshMemberStatus { isVip in
            Task { @MainActor in
                // deviceId 决定服务端 AB 分组。切换设备后必须重新拉取，不能沿用
                // 本进程里上一个设备的 A/B；完成后再重走免责、三页引导和订阅页。
                await HGCommerceSDK.refreshSubscriptionStyleVariant()
                _ = await HGCommerceSDK.prefetchProductStrategy()
                await HGProductStrategyCatalog.prefetchLaunchStoreKitPrices()
                NotificationCenter.default.post(name: .hgMembershipDidChange, object: nil)
                completion(isVip)
            }
        }
    }

    static func resetToVendorUUID(completion: @escaping (Bool) -> Void) {
        UserDefaults.standard.removeObject(forKey: persistedOverrideKey)
        let defaultId = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
        applyDeviceId(defaultId, completion: completion)
    }
}
