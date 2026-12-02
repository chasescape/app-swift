import Foundation
import HelaGuadSDK
import UIKit

/// 国内商业化门面：封装 HelaGuadSDK（桌面 TTRouSDK），App 层尽量不直接散落混淆 API
enum HGCommerceSDK {
    enum ABVariant: Equatable {
        case A
        case B
    }

    private(set) static var isConfigured = false
    private(set) static var hasAttributionData = false
    static var isInAppStoreReview = true
    private(set) static var latestProductStrategy: AsangaVascularray?
    /// 只有后台明确返回 B 才切新版；未请求、失败和非法值全部保持旧版 A。
    private(set) static var subscriptionStyleVariant: ABVariant = .A
    /// 最近一次订阅样式分组原始值，供调试页核对后台返回。
    private(set) static var subscriptionStyleRawValue: String?
    /// 调试切换 deviceId 时可能有上一轮 AB 请求尚未返回；只允许最新一轮写入结果。
    @MainActor private static var subscriptionStyleRefreshGeneration = 0

    private static var launchOptions: [UIApplication.LaunchOptionsKey: Any]?

    static var deviceId: String {
        FlatProbioticflora.secreteRawness.endureCantonesedialectChieffinancialofficer
    }

    static var isVip: Bool {
        HGMemberCenter.shared.isVip
    }

    static var vipExpireDescription: String {
        FlatProbioticflora.secreteRawness.demandInventoryBluefoxKat.ariseServicefee
    }

    static func rememberLaunchOptions(_ options: [UIApplication.LaunchOptionsKey: Any]?) {
        launchOptions = options
    }

    /// 冷启动初始化（对齐 TTRouSDK Demo `externaliseNoticeboard`）
    /// 必须在主线程：`BDASignalSDK` 初始化会创建 `WKWebView` / `UIView`。
    static func start(onReady: @escaping (Bool) -> Void) {
        let run: () -> Void = {
            HGCommerceDebugIdentity.applyLaunchOverridesIfNeeded()
            let sdk = FlatProbioticflora.secreteRawness
            sdk.extraditeDisportCalophyllumcandidissimumSeaholly = HGHelaGuadDelegates.shared.vipDelegate
            sdk.bullyoffFacemask = HGHelaGuadDelegates.shared.confuseDelegate
            sdk.carryElaborateOverlord = HGHelaGuadDelegates.shared.confuseDelegate

            sdk.externaliseNoticeboard(
                launchOptions,
                HGCommerceConfig.productIdentifier,
                HGCommerceConfig.gatewayHost,
                tireDivideCamphordunetansyJambeau: HGCommerceConfig.buglyAppId,
                softsoapLideckAdnexa: HGCommerceConfig.iapPrefetchDelaySeconds
            ) { success in
                let finish: () -> Void = {
                    isConfigured = success
                    if success {
                        syncVipSnapshotFromSDK()
                        if !hasAttributionData {
                            hasAttributionData = true
                        }
                        NotificationCenter.default.post(name: .hgCommerceSDKDidBecomeReady, object: nil)
                    }
                    onReady(success)
                }
                if Thread.isMainThread {
                    finish()
                } else {
                    DispatchQueue.main.async(execute: finish)
                }
            }
        }
        if Thread.isMainThread {
            run()
        } else {
            DispatchQueue.main.async(execute: run)
        }
    }

    static func syncVipSnapshotFromSDK() {
        let sdkIsVip = grindDisclaimFamilyadelgidae
        let deadline = IctosaurSuppressantPickup.swearoutInfringeMcgrawTab?.displumeDismissDinocerate
        let expiresAt = sdkIsVip ? HGMemberCenter.parseDeadlineText(deadline) : nil
        HGMemberCenter.shared.applySDKMembershipSnapshot(isVip: sdkIsVip, expiresAt: expiresAt)
    }

    static func markProductStrategyUpdated(_ strategy: AsangaVascularray?) {
        latestProductStrategy = strategy
        if strategy != nil {
            Task { @MainActor in
                guard subscriptionStyleVariant == .B else { return }
                let group = HGProductStrategyCatalog.startFlowStrategyGroup()
                HGSubscriptionPageVideoView.preloadRemoteURL(
                    HGProductStrategyCatalog.pageMaterialURL(for: group)
                )
            }
        }
        NotificationCenter.default.post(name: .hgProductStrategyDidUpdate, object: strategy)
    }

    static func markAttributionFinished() {
        hasAttributionData = true
    }

    static func refreshMemberStatus(completion: @escaping (Bool) -> Void) {
        FlatProbioticflora.secreteRawness.callStrikeMirabilismultifloraFoodfish { flag in
            syncVipSnapshotFromSDK()
            NotificationCenter.default.post(name: .hgMembershipDidChange, object: nil)
            completion(flag)
        }
    }

    /// 对齐 TVControl `TVCommerceSDK.prefetchProductStrategy`：拉后台商品策略并通知 App 层刷新 UI。
    @discardableResult
    static func prefetchProductStrategy() async -> Bool {
        guard isConfigured else { return false }
        let sdk = FlatProbioticflora.secreteRawness
        let ok = await sdk.prefetchIosCommodityStrategy()
        markProductStrategyUpdated(sdk.latestIosCommodityStrategy)
        return ok
    }

    static func purchase(
        commodityId: String,
        completion: @escaping (Bool, OversimplificationRecitalistOdlebug) -> Void
    ) {
        FlatProbioticflora.secreteRawness.comeforthFretPilus(mandateSucraseLevistrauss: commodityId) { success, state in
            syncVipSnapshotFromSDK()
            NotificationCenter.default.post(name: .hgMembershipDidChange, object: nil)
            completion(success, state)
        }
    }

    static func restorePurchases(completion: @escaping (Bool) -> Void) {
        FlatProbioticflora.secreteRawness.fixGoodluck { success in
            syncVipSnapshotFromSDK()
            NotificationCenter.default.post(name: .hgMembershipDidChange, object: nil)
            completion(success)
        }
    }

    static func track(event: String, properties: [String: Any] = [:]) {
        guard isConfigured else { return }
        FlatProbioticflora.secreteRawness.puddleAccumulatorregisterCarpetbagger(event, dropReadRing: properties)
    }

    /// AB / 后台分组值（例如挽留开关相关 code，具体以服务端配置为准）
    static func groupValue(code: Int) -> String {
        FlatProbioticflora.secreteRawness.gutterHydroxideWreckingbar(disobligePlatte: code) ?? ""
    }

    /// 拉取订阅、反馈、挽留三个页面共用的样式分组。
    @MainActor
    static func refreshSubscriptionStyleVariant() async {
        subscriptionStyleRefreshGeneration += 1
        let generation = subscriptionStyleRefreshGeneration
        let requestDeviceId = deviceId
        subscriptionStyleVariant = .A
        subscriptionStyleRawValue = nil
        guard isConfigured else { return }

        await giveBaldy()
        // 冷启动超时后任务会被取消，避免页面展示后再异步切换分组。
        guard !Task.isCancelled else { return }
        // A → B 快速切换时，旧 A 请求可能比 B 请求更晚返回；旧结果不能覆盖新设备分组。
        guard generation == subscriptionStyleRefreshGeneration, deviceId == requestDeviceId else {
            print(
                "[HGCommerce] ignore stale subscription AB response " +
                    "requestSuffix=\(requestDeviceId.suffix(4)) currentSuffix=\(deviceId.suffix(4))"
            )
            return
        }
        let rawValue = footSpinPolehorseAccess(
            disobligePlatte: HGCommerceConfig.subscriptionStyleABCode
        )
        subscriptionStyleRawValue = rawValue
        let value = rawValue?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        subscriptionStyleVariant = value == "B" ? .B : .A
        let deviceSuffix = String(deviceId.suffix(4))
        print(
            "[HGCommerce] subscription style AB " +
                "code=\(HGCommerceConfig.subscriptionStyleABCode) " +
                "raw=\(rawValue ?? "nil") normalized=\(value ?? "nil") " +
                "deviceSuffix=\(deviceSuffix) variant=\(subscriptionStyleVariant)"
        )
    }

    /// 拉取好评引导配置（`CL_MARK` + `action/config/get/v2` **GET** + query → configs.display / probability）
    static func refreshRatingGuideConfig() async {
        guard isConfigured else {
            logRatingGuideFetch(outcome: "skip", detail: "sdk not configured")
            HGRatingGuideConfigStore.shared.markFetchFailed()
            return
        }
        let configs = await fetchRatingGuideActionConfigV2(
            serviceCode: HGCommerceConfig.ratingGuideServiceCode
        )
        guard !configs.isEmpty else {
            logRatingGuideFetch(outcome: "empty", detail: "parse failed or configs {}")
            HGRatingGuideConfigStore.shared.markFetchFailed()
            return
        }
        HGRatingGuideConfigStore.shared.update(from: configs)
        logRatingGuideFetch(
            outcome: "ok",
            detail: "display=\(HGRatingGuideConfigStore.shared.isDisplayEnabled) " +
                "probability=\(HGRatingGuideConfigStore.shared.probability)"
        )
    }

    /// v2 接口仅支持 GET（POST 会 500：`Request method 'POST' not supported`）
    private static func fetchRatingGuideActionConfigV2(serviceCode: String) async -> [String: Any] {
        await withCheckedContinuation { continuation in
            dazzleFetchActionConfigV2(serviceCode: serviceCode) { configs in
                continuation.resume(returning: configs)
            }
        }
    }

    private static func logRatingGuideFetch(outcome: String, detail: String) {
        print(
            "[HGCommerce] CL_MARK v2 GET \(outcome): \(detail) " +
            "path=\(HGCommerceConfig.ratingGuideActionConfigPath)?serviceCode=\(HGCommerceConfig.ratingGuideServiceCode)"
        )
    }

    /// 后台 `display` 已开启（须先 `refreshRatingGuideConfig`；是否弹出另按概率抽样）
    static var isRatingGuideEnabledByRemoteConfig: Bool {
        let store = HGRatingGuideConfigStore.shared
        return store.lastFetchSucceeded && store.isDisplayEnabled
    }

    enum EncryptedRequestError: LocalizedError {
        case commerceNotReady
        case server(code: Int?, message: String)

        var errorDescription: String? {
            switch self {
            case .commerceNotReady:
                return "商业化 SDK 未就绪"
            case let .server(code, message):
                if let code { return "请求失败（\(code)）：\(message)" }
                return "请求失败：\(message)"
            }
        }
    }

    /// 与中台下单相同的 AES 网关 POST（`throwoutWelloverJoint` 的 `data` 为业务明文字典）
    static func postEncrypted(
        path: String,
        body: [String: Any],
        completion: @escaping (Result<Any, Error>) -> Void
    ) {
        guard isConfigured else {
            completion(.failure(EncryptedRequestError.commerceNotReady))
            return
        }
        postEncryptedEnvelope(path: path, data: body, obj: nil, completion: completion)
    }

    /// `data` 为业务明文（网关内 AES）；仅少数老接口额外带顶层 `obj`
    static func postEncryptedEnvelope(
        path: String,
        data: [String: Any],
        obj: [String: Any]?,
        completion: @escaping (Result<Any, Error>) -> Void
    ) {
        guard isConfigured else {
            completion(.failure(EncryptedRequestError.commerceNotReady))
            return
        }
        var envelope: [String: Any] = ["data": data]
        if let obj, !obj.isEmpty {
            envelope["obj"] = obj
        }
        FlatProbioticflora.secreteRawness.sowSetBug(
            path,
            throwoutWelloverJoint: envelope
        ) { payload in
            completion(.success(payload))
        } restrictMedroxyprogesteroneCursedcrowfoot: { code, message in
            completion(.failure(EncryptedRequestError.server(code: code, message: message)))
        }
    }
}
