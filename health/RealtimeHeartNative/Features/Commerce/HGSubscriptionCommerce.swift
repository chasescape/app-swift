import HelaGuadSDK
import StoreKit
import UIKit

/// 与 TVControl `zh-Hans.lproj/Localizable.strings` 订阅恢复 Toast 一致
private enum HGSubscriptionCommerceCopy {
    static let restoreSuccess = "恢复订阅成功"
    static let restoreFailure = "无可恢复的订阅"
}

/// 订阅 / 付费页购买与恢复的 UI 协调（loading、Toast / 提示；对齐 TVControl `SubscriptionCommerceSupport`）。
enum HGSubscriptionCommerce {
    private static let overlayTag = 884_201
    private static let purchaseToastTag = 884_202
    private static let purchaseCancelToastTag = 884_203
    private static let restoreToastTag = 884_204
    private static let purchaseTimeout: TimeInterval = 90
    /// 恢复后服务端会员确认（对齐 DailyCamera `refreshVIPStatusPolling`）
    private static let restoreMemberPollAttempts = 8
    private static let restoreMemberPollInterval: TimeInterval = 2

    enum PurchasePreflight {
        case ready
        case strategyNotReady
        case storeProductMissing
    }

    static func setLoading(_ loading: Bool, on host: UIViewController) {
        DispatchQueue.main.async {
            guard let container = host.view else { return }
            if loading {
                let overlay: UIView
                if let existing = container.viewWithTag(overlayTag) {
                    overlay = existing
                } else {
                    let shell = UIView()
                    shell.tag = overlayTag
                    shell.backgroundColor = UIColor.black.withAlphaComponent(0.35)
                    shell.isUserInteractionEnabled = true
                    let spinner = UIActivityIndicatorView(style: .large)
                    spinner.color = .white
                    spinner.startAnimating()
                    shell.addSubview(spinner)
                    spinner.translatesAutoresizingMaskIntoConstraints = false
                    NSLayoutConstraint.activate([
                        spinner.centerXAnchor.constraint(equalTo: shell.centerXAnchor),
                        spinner.centerYAnchor.constraint(equalTo: shell.centerYAnchor)
                    ])
                    container.addSubview(shell)
                    shell.translatesAutoresizingMaskIntoConstraints = false
                    NSLayoutConstraint.activate([
                        shell.topAnchor.constraint(equalTo: container.topAnchor),
                        shell.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                        shell.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                        shell.bottomAnchor.constraint(equalTo: container.bottomAnchor)
                    ])
                    overlay = shell
                }
                overlay.isHidden = false
                container.bringSubviewToFront(overlay)
            } else {
                container.viewWithTag(overlayTag)?.removeFromSuperview()
            }
        }
    }

    static func purchase(
        commodityId: String,
        from host: UIViewController,
        onSuccess: @escaping () -> Void,
        onFailure: (() -> Void)? = nil
    ) {
        guard HGCommerceSDK.isConfigured else {
            presentError("商业化尚未就绪，请稍后重试", on: host)
            onFailure?()
            return
        }

        #if DEBUG
        let appleId = HGProductStrategyCatalog.iosProductId(for: commodityId) ?? "?"
        print("[HGCommerce] purchase commodityId=\(commodityId) iosProductId=\(appleId)")
        #endif

        setLoading(true, on: host)
        Task {
            let preflight = await prepareForPurchase(commodityId: commodityId)
            await MainActor.run {
                switch preflight {
                case .ready:
                    beginPurchaseAfterStoreKitPreflight(
                        commodityId: commodityId,
                        from: host,
                        onSuccess: onSuccess,
                        onFailure: onFailure
                    )
                case .strategyNotReady:
                    setLoading(false, on: host)
                    presentError("商品信息加载中，请稍后再试", on: host)
                    onFailure?()
                case .storeProductMissing:
                    setLoading(false, on: host)
                    presentError("未找到 App Store 商品，请检查网络后重试", on: host)
                    onFailure?()
                }
            }
        }
    }

    /// 购买前：策略档位 + StoreKit 商品预热（对齐 TVControl `prepareForPurchase`）。
    static func prepareForPurchase(commodityId: String) async -> PurchasePreflight {
        guard let appleId = HGProductStrategyCatalog.iosProductId(for: commodityId), !appleId.isEmpty else {
            return .strategyNotReady
        }
        if await HGStoreKitPriceCache.hasStoreProduct(appleProductId: appleId) {
            return .ready
        }
        _ = await HGStoreKitPriceCache.loadProducts(productIds: [appleId])
        if await HGStoreKitPriceCache.hasStoreProduct(appleProductId: appleId) {
            return .ready
        }
        return .storeProductMissing
    }

    private static func beginPurchaseAfterStoreKitPreflight(
        commodityId: String,
        from host: UIViewController,
        onSuccess: @escaping () -> Void,
        onFailure: (() -> Void)?
    ) {
        var timeoutWork: DispatchWorkItem?
        let timeout = DispatchWorkItem {
            setLoading(false, on: host)
            presentError("购买等待超时，请检查网络或稍后重试", on: host)
            onFailure?()
        }
        timeoutWork = timeout
        DispatchQueue.main.asyncAfter(deadline: .now() + purchaseTimeout, execute: timeout)

        // Loading 保持到 SDK 回调（成功 / 取消 / 失败），不在拉起 StoreKit 时提前收起
        setPurchaseLoadingOverlayInteraction(enabled: false, on: host)
        HGSubscriptionAnalyticsContext.resolve(from: host)?.trackLaunchPay()
        if (host as? HealthReportViewController)?.isLocalTrialReport == true {
            HGAnalytics.FakeTrial.track(HGAnalyticsState.FakeTrial.launchPay)
        }
        HGCommerceSDK.purchase(commodityId: commodityId) { success, state in
            timeoutWork?.cancel()

            DispatchQueue.main.async {
                setLoading(false, on: host)

                if state == .canopyRiel {
                    HGSubscriptionAnalyticsContext.resolve(from: host)?.trackPayCancel()
                    presentPurchaseCancelledToast(on: host)
                    onFailure?()
                    return
                }

                guard success else {
                    HGSubscriptionAnalyticsContext.resolve(from: host)?.trackPayFail()
                    presentPurchaseFailureToast(message: purchaseFailureMessage(state: state), on: host)
                    onFailure?()
                    return
                }

                syncMembershipAfterPurchaseOrRestore {
                    if (host as? HealthReportViewController)?.isLocalTrialReport == true {
                        HGAnalytics.FakeTrial.track(HGAnalyticsState.FakeTrial.paySuccess)
                    }
                    if HGCommerceSDK.isVip {
                        HGSubscriptionAnalyticsContext.resolve(from: host)?.trackPaySuccess()
                        presentPurchaseSuccessToast(on: host)
                        onSuccess()
                    } else {
                        presentToast(
                            message: "支付已完成，会员权益同步中，请稍后查看",
                            duration: 2.2,
                            tag: purchaseToastTag,
                            position: .bottom,
                            on: host
                        )
                        onSuccess()
                    }
                }
            }
        }
    }

    /// 购买全程保持遮罩可见；拉起系统支付后关闭遮罩拦截，避免挡住 Apple 弹窗操作。
    private static func setPurchaseLoadingOverlayInteraction(enabled: Bool, on host: UIViewController) {
        DispatchQueue.main.async {
            host.view?.viewWithTag(overlayTag)?.isUserInteractionEnabled = enabled
        }
    }

    static func restorePurchases(
        from host: UIViewController,
        onSuccess: (() -> Void)? = nil,
        onLoadingChanged: ((Bool) -> Void)? = nil
    ) {
        guard HGCommerceSDK.isConfigured else {
            presentError("商业化尚未就绪，请稍后重试", on: host)
            return
        }

        setRestoreLoading(true, on: host, onLoadingChanged: onLoadingChanged)
        setPurchaseLoadingOverlayInteraction(enabled: false, on: host)
        HGSubscriptionAnalyticsContext.resolve(from: host)?.trackRestore()
        HGCommerceSDK.restorePurchases { storeKitSucceeded in
            // StoreKit 已失败（无权益/未调 recover）时轮询无意义；仅 recover 成功后再等多拉几次会员
            syncMembershipAfterPurchaseOrRestore(pollAfterRestore: storeKitSucceeded) {
                setPurchaseLoadingOverlayInteraction(enabled: true, on: host)
                setRestoreLoading(false, on: host, onLoadingChanged: onLoadingChanged)
                let isVip = HGCommerceSDK.isVip
                print(
                    "[HGCommerce] restore finished storeKit=\(storeKitSucceeded) isVip=\(isVip) " +
                    "deviceId=\(HGCommerceSDK.deviceId)"
                )
                // 文案对齐 TVControl `zh-Hans`：`subscription_restore_success` / `subscription_restore_failure_toast`
                if isVip {
                    presentRestoreToast(message: HGSubscriptionCommerceCopy.restoreSuccess, on: host)
                    onSuccess?()
                } else {
                    presentRestoreToast(message: HGSubscriptionCommerceCopy.restoreFailure, on: host)
                }
            }
        }
    }

    /// 恢复购买须始终有全屏 loading（TV 订阅页用 `SubscriptionCommerceLoadingOverlay`；付费页在 `onLoadingChanged` 里自管 overlay）。
    /// 本工程订阅/付费页也传了 `onLoadingChanged`，若只回调不铺遮罩，网络恢复时会像「点了没反应」。
    private static func setRestoreLoading(
        _ loading: Bool,
        on host: UIViewController,
        onLoadingChanged: ((Bool) -> Void)?
    ) {
        setLoading(loading, on: host)
        onLoadingChanged?(loading)
    }

    private static func syncMembershipAfterPurchaseOrRestore(
        pollAfterRestore: Bool = false,
        completion: @escaping () -> Void
    ) {
        if pollAfterRestore {
            pollMemberStatusAfterRestore(completion: completion)
            return
        }
        refreshMemberStatusOnce {
            DispatchQueue.main.async {
                completion()
            }
        }
    }

    private static func refreshMemberStatusOnce(completion: @escaping () -> Void) {
        HGCommerceSDK.refreshMemberStatus { _ in
            alignMemberCenterWithSDKIfNeeded()
            completion()
        }
    }

    /// 恢复后多次拉会员（StoreKit 已成功但中台 `orderInfoList` 同步有延迟时常见）
    private static func pollMemberStatusAfterRestore(completion: @escaping () -> Void) {
        var remaining = restoreMemberPollAttempts

        func step() {
            HGCommerceSDK.refreshMemberStatus { _ in
                alignMemberCenterWithSDKIfNeeded()
                remaining -= 1
                if HGCommerceSDK.isVip || remaining <= 0 {
                    completion()
                    return
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + restoreMemberPollInterval) {
                    step()
                }
            }
        }

        step()
    }

    /// 对齐 TVControl `TVMemberCenter.alignWithSDKSubscriptionIfNeeded`
    private static func alignMemberCenterWithSDKIfNeeded() {
        if !HGCommerceSDK.isVip {
            HGMemberCenter.shared.applySDKLocalSnapshotIfAvailable()
        }
    }

    private static func purchaseFailureMessage(state: OversimplificationRecitalistOdlebug) -> String {
        switch state {
        case .aerosolizeCircularizeDryIncident:
            return "购买失败，请稍后重试"
        case .canopyRiel:
            return "已取消购买"
        case .clearSubtractReservefundWorm:
            return "购买处理异常，请稍后重试"
        }
    }

    // MARK: - Toast / Alert

    private enum ToastPosition {
        case center
        case bottom
    }

    private static func presentError(_ message: String, on host: UIViewController) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "知道了", style: .default))
        host.present(alert, animated: true)
    }

    private static func presentPurchaseCancelledToast(on host: UIViewController) {
        presentToast(
            message: "已取消订阅",
            duration: 1.5,
            tag: purchaseCancelToastTag,
            position: .bottom,
            on: host
        )
    }

    private static func presentPurchaseSuccessToast(on host: UIViewController) {
        presentToast(
            message: "会员开通成功",
            duration: 2.0,
            tag: purchaseToastTag,
            position: .bottom,
            on: host
        )
    }

    private static func presentPurchaseFailureToast(message: String, on host: UIViewController) {
        presentToast(
            message: message,
            duration: 2.8,
            tag: purchaseToastTag,
            position: .bottom,
            on: host
        )
    }

    private static func presentRestoreToast(message: String, on host: UIViewController) {
        presentToast(
            message: message,
            duration: 2.0,
            tag: restoreToastTag,
            position: .center,
            on: host
        )
    }

    private static func presentToast(
        message: String,
        duration: TimeInterval,
        tag: Int,
        position: ToastPosition,
        on host: UIViewController
    ) {
        let hostView = host.view.window ?? host.view
        guard let hostView else { return }

        [purchaseToastTag, purchaseCancelToastTag, restoreToastTag]
            .filter { $0 != tag }
            .forEach { hostView.viewWithTag($0)?.removeFromSuperview() }
        hostView.viewWithTag(tag)?.removeFromSuperview()

        let toast = HGSubscriptionPillToastView()
        toast.tag = tag
        hostView.addSubview(toast)
        toast.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            toast.centerXAnchor.constraint(equalTo: hostView.centerXAnchor),
            toast.leadingAnchor.constraint(greaterThanOrEqualTo: hostView.leadingAnchor, constant: 24),
            toast.trailingAnchor.constraint(lessThanOrEqualTo: hostView.trailingAnchor, constant: -24)
        ])
        switch position {
        case .center:
            toast.centerYAnchor.constraint(equalTo: hostView.centerYAnchor).isActive = true
        case .bottom:
            toast.bottomAnchor.constraint(
                equalTo: hostView.safeAreaLayoutGuide.bottomAnchor,
                constant: -24
            ).isActive = true
        }
        hostView.bringSubviewToFront(toast)
        toast.show(message: message, duration: duration)
    }
}

// MARK: - Pill toast

private final class HGSubscriptionPillToastView: UIView {
    private let label = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor.black.withAlphaComponent(0.78)
        layer.cornerRadius = 22
        layer.cornerCurve = .continuous
        clipsToBounds = true
        label.font = .systemFont(ofSize: 15, weight: .medium)
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        addSubview(label)
        label.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20)
        ])
        alpha = 0
    }

    required init?(coder: NSCoder) { nil }

    func show(message: String, duration: TimeInterval) {
        label.text = message
        UIView.animate(withDuration: 0.2) { self.alpha = 1 }
        UIView.animate(withDuration: 0.25, delay: duration, options: []) {
            self.alpha = 0
        } completion: { _ in
            self.removeFromSuperview()
        }
    }
}
