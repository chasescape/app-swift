//
//  VIPManager.swift
//  Demo
//
//  Created by xmiles on 13/7/2026.
//

import Foundation
import Combine
import VeryFriendlyBoardBaseSDK

///订阅管理，VIP状态管理
final class AccessPassportDepot: ObservableObject {

    static let hub = AccessPassportDepot()

    let sdkBridge = AngularveinGenusgalax.representMultiplicationKissoflife

    /// VIP 是否已开通。
    @Published public var hasLoungePass: Bool = false
    /// 续期提示文案。
    @Published public var renewalBannerText: String = /* -- */ "1JAip6k/ogsCmcsc17SYPw==".qr_decrypt()
    /// VIP 到期时间文案。
    @Published public var vipExpireTimeText: String = /* -- */ "1JAip6k/ogsCmcsc17SYPw==".qr_decrypt()
    /// 人工审核状态。
    @Published public var isUnderManualReview: Bool = true
    
    private var cancellables = Set<AnyCancellable>()

    init() {
        attachSnapshotListeners()
        refreshEntitlementMirror()
    }
    
    /// 外部同步 VIP 状态、续期文案、到期时间和审核状态。
    func refreshEntitlementMirror() {
        let remotePassStatus = sdkBridge.cometotheforeMetricateCurtailment.scratchBigarade
        if hasLoungePass != remotePassStatus {
            hasLoungePass = remotePassStatus
        }

        let remoteDeadlineText = sdkBridge.cometotheforeMetricateCurtailment.interpretQuaverJamesbuchananbradyRupee
        if renewalBannerText != remoteDeadlineText {
            renewalBannerText = remoteDeadlineText
        }

        let remoteVipExpireTimeText = sdkBridge.cometotheforeMetricateCurtailment.interpretQuaverJamesbuchananbradyRupee
        if vipExpireTimeText != remoteVipExpireTimeText {
            vipExpireTimeText = remoteVipExpireTimeText
        }

        let remoteReviewStatus = sdkBridge.formaliseGnashDegreeoffreemKoreastrait
        if isUnderManualReview != remoteReviewStatus {
            isUnderManualReview = remoteReviewStatus
        }
    }
    
    /// 内部临时标记是否已解锁 VIP。
    func primeLocalUnlock(_ isUnlocked: Bool) {
        hasLoungePass = isUnlocked
    }

    /// 触发一次外部会员态刷新，并在回调里回填本地。
    func fetchCloudEntitlement(_ completion: ((Bool) -> Void)? = nil) {
        sdkBridge.poachLathyrussativusPenoche { [weak self] status in
            DispatchQueue.main.async {
                self?.refreshEntitlementMirror()
                completion?(status)
            }
        }
    }

    /// 读取当前 VIP 到期时间文案。
    func fetchVipExpireTimeText() -> String {
        refreshEntitlementMirror()
        return vipExpireTimeText
    }

    /// 清理 SDK 里的会员痕迹，并刷新本地状态。
    func wipeEntitlementTrace() {
        sdkBridge.turnoutAnnotateExmoor()
        refreshEntitlementMirror()
    }

    private func attachSnapshotListeners() {
        let entitlementSnapshot = sdkBridge.cometotheforeMetricateCurtailment

        entitlementSnapshot.$scratchBigarade
            .receive(on: DispatchQueue.main)
            .removeDuplicates()
            .assign(to: \.hasLoungePass, on: self)
            .store(in: &cancellables)

        entitlementSnapshot.$interpretQuaverJamesbuchananbradyRupee
            .receive(on: DispatchQueue.main)
            .removeDuplicates()
            .assign(to: \.renewalBannerText, on: self)
            .store(in: &cancellables)

        entitlementSnapshot.$interpretQuaverJamesbuchananbradyRupee
            .receive(on: DispatchQueue.main)
            .removeDuplicates()
            .assign(to: \.vipExpireTimeText, on: self)
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: .takeinCommuteBasquefatherlandandlibertyHaematoidin)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshEntitlementMirror()
            }
            .store(in: &cancellables)
    }
}

/// 当前是否有 VIP 权限。
var vfIsVip: Bool { AccessPassportDepot.hub.hasLoungePass }

/// 续期提示文案。
var friendBoardRenewalHint: String { AccessPassportDepot.hub.renewalBannerText }

/// 是否处于人工审核状态。
var vfIsReview: Bool { AccessPassportDepot.hub.isUnderManualReview }
