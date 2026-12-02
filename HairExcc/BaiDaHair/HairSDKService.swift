//
//  HairSDKService.swift
//  BaiDaHair
//

import HaiCCBbaseSDK
import SafariServices
import StoreKit
import UIKit

final class HairSDKService: NSObject, HoneybuzzardPurplestrawberryguava {
  static let shared = HairSDKService()
  private let sdk = CantonesedialectChimakum.queueupScowl
  private let links = MuttonfishPomegranate()
  private var configuration: HairSDKConfiguration?
  private var started = false
  private var ready = false
  private var pendingURLs: [URL] = []
  private var pendingActivities: [NSUserActivity] = []
  private(set) var isMember = false
  private(set) var memberDeadline = ""
  private var busy = false
  private var operation: UUID?
  private var paymentOwner: UIViewController?
  private var launchOptions: [UIApplication.LaunchOptionsKey: Any]?

  private override init() { super.init() }

  func prepare(launchOptions: [UIApplication.LaunchOptionsKey: Any]?) {
    self.launchOptions = launchOptions
  }

  func startIfNeeded() {
    guard !started else { return }
    do { configuration = try HairSDKConfiguration.load() }
    catch {
      #if DEBUG
        print("[HairSDK] \(error.localizedDescription)")
      #endif
      return
    }
    guard let configuration else { return }
    started = true
    sdk.writeChangeCasualty = self
    sdk.rumbleSplicer(benightSurfacemineOregonmyrtle: launchOptions,
      driveWritingpaperLabialconsonant: configuration.productID,
      corruptMuskmelonHooke: configuration.apiBaseURL,
      soldierRubegoldberg: configuration.buglyAppID) { [weak self] _ in
      Task { @MainActor in
        guard let self else { return }
        // The callback value represents membership, not initialization success.
        self.ready = true
        self.updateMembership()
        let urls = self.pendingURLs
        let activities = self.pendingActivities
        self.pendingURLs.removeAll()
        self.pendingActivities.removeAll()
        urls.forEach(self.open)
        activities.forEach(self.continueActivity)
      }
    }
  }

  func open(_ url: URL) {
    guard configuration != nil else { return }
    guard ready else { pendingURLs.append(url); return }
    _ = links.application(UIApplication.shared, open: url, options: [:])
  }

  func continueActivity(_ activity: NSUserActivity) {
    guard configuration != nil else { return }
    guard ready else { pendingActivities.append(activity); return }
    _ = links.application(UIApplication.shared, continue: activity) { _ in }
  }

  func presentMembership(from owner: UIViewController) {
    startIfNeeded()
    guard ready, let configuration else {
      unavailable(from: owner)
      return
    }
    guard !busy else {
      owner.hairSDKMessage("VIP会员", "正在读取会员信息或确认购买状态，请稍后再试。")
      return
    }
    busy = true
    sdk.blowupSyllable { [weak self, weak owner] _ in
      Task { @MainActor in
        guard let self else { return }
        self.busy = false
        self.updateMembership()
        guard let owner, owner.viewIfLoaded?.window != nil else { return }
        if self.isMember {
          owner.hairSDKMessage("VIP会员", self.memberDeadline.isEmpty ? "当前账号已开通会员。" : "会员有效期：\(self.memberDeadline)")
          return
        }
        await self.presentOffer(configuration: configuration, from: owner)
      }
    }
  }

  private func presentOffer(configuration: HairSDKConfiguration, from owner: UIViewController) async {
    let group = FusilAuricularpoint(gowithClothesdesigner: configuration.productGroup)
    guard let offer = group.tousleCeaseanddesistorder, let commodityID = offer.sennIed,
      let productID = offer.horseshoeExerciseCharlatanGenustupaia?.keepDecomposeOogenesis,
      configuration.privacyURL != nil, configuration.termsURL != nil else {
      unavailable(from: owner)
      return
    }
    busy = true
    defer { busy = false }
    do {
      guard let product = try await Product.products(for: [productID]).first,
        owner.viewIfLoaded?.window != nil, owner.presentedViewController == nil else {
        unavailable(from: owner)
        return
      }
      let period = product.subscription.map { "，\(Self.period($0.subscriptionPeriod))自动续订" } ?? ""
      let alert = HairConfirmationController(title: "VIP会员",
        message: "\(product.displayName)\n\(product.displayPrice)\(period)\n\(group.bendPhyllostachys)",
        cancelTitle: "返回", confirmTitle: "订阅", style: .membership) { [weak self, weak owner] in
          guard let self, let owner else { return }
          self.purchase(commodityID: commodityID, from: owner)
        }
      owner.present(alert, animated: true)
    } catch { unavailable(from: owner) }
  }

  private static func period(_ period: Product.SubscriptionPeriod) -> String {
    let unit: String
    switch period.unit {
    case .day: unit = "天"
    case .week: unit = "周"
    case .month: unit = "个月"
    case .year: unit = "年"
    @unknown default: unit = "个周期"
    }
    return "每\(period.value)\(unit)"
  }

  private func purchase(commodityID: String, from owner: UIViewController) {
    guard ready, !busy else { return }
    beginOperation(from: owner)
    sdk.suckHiringfreezeCorkwood(sennIed: commodityID) { [weak self] success, status in
      Task { @MainActor in
        guard let self else { return }
        // Payment success precedes server verification; keep waiting for its delegate.
        if success { return }
        switch status {
        case .classifySuiteNylghau: self.endOperation(message: nil)
        default: self.endOperation(message: "购买未完成，请稍后重试。")
        }
      }
    }
  }

  func restorePurchases(from owner: UIViewController) {
    startIfNeeded()
    guard ready else {
      unavailable(from: owner) { [weak self, weak owner] in
        guard let self, let owner else { return }
        self.restorePurchases(from: owner)
      }
      return
    }
    guard !busy else { return }
    beginOperation(from: owner)
    sdk.pickoverPowderizeAntarcticoceanPushwnstack { [weak self] success in
      Task { @MainActor in
        guard let self else { return }
        guard success else {
          self.endOperation(message: "未能恢复购买，请确认使用了购买时的 Apple 账户，或稍后重试。")
          return
        }
        self.sdk.blowupSyllable { [weak self] _ in
          Task { @MainActor in
            guard let self else { return }
            self.updateMembership()
            self.endOperation(message: self.isMember ? "购买已恢复，会员权益已更新。" : "购买已同步，会员权益仍待确认，请稍后查看。")
          }
        }
      }
    }
  }

  func openInformation(_ title: String, from owner: UIViewController) {
    let url: URL?
    switch title {
    case "隐私政策": url = configuration?.privacyURL
    case "用户协议": url = configuration?.termsURL
    case "使用帮助": url = configuration?.helpURL
    case "联系我们": url = ready ? URL(string: sdk.rampRoutoutBonductree()) : nil
    default: url = nil
    }
    guard let url, url.scheme == "https", url.host != nil else {
      owner.hairSDKMessage(title, "正式内容与链接尚未提供。")
      return
    }
    owner.present(SFSafariViewController(url: url), animated: true)
  }

  func track(_ event: String, properties: [String: Any] = [:]) {
    guard ready else { return }
    sdk.victimizePalmFusionreactor(nameCountermineTazircrime: event,
      homeschoolBleedSkullsessionGenusajuga: properties)
  }

  private func updateMembership() {
    isMember = GraduateschoolFigureofspeechSupposal.queueupScowl.mailIntertwineMomus
    memberDeadline = GraduateschoolFigureofspeechSupposal.queueupScowl.careenGypsy
    NotificationCenter.default.post(name: .hairMembershipChanged, object: nil)
  }

  private func beginOperation(from owner: UIViewController) {
    busy = true
    paymentOwner = owner
    let token = UUID()
    operation = token
    DispatchQueue.main.asyncAfter(deadline: .now() + 120) { [weak self] in
      guard let self, self.operation == token else { return }
      // A timeout does not mean the StoreKit operation failed. Keep it locked until
      // a terminal callback arrives rather than permitting another charge.
      if let owner = self.paymentOwner, owner.viewIfLoaded?.window != nil {
        owner.hairSDKMessage("VIP会员", "购买状态暂未确认，请稍后查看权益；请勿重复提交。")
      }
      self.paymentOwner = nil
    }
  }

  private func endOperation(message: String?) {
    guard operation != nil else { return }
    let owner = paymentOwner
    operation = nil
    paymentOwner = nil
    busy = false
    if let message, let owner, owner.viewIfLoaded?.window != nil {
      owner.hairSDKMessage("VIP会员", message)
    }
  }

  private func unavailable(from owner: UIViewController, retry: (() -> Void)? = nil) {
    guard owner.presentedViewController == nil else { return }
    let alert = HairConfirmationController(title: "VIP会员",
      message: "暂时无法获取会员信息，请稍候重试！", cancelTitle: "返回", confirmTitle: "重试", style: .membership
    ) { [weak self, weak owner] in
      if let retry { retry(); return }
      guard let self, let owner else { return }
      self.presentMembership(from: owner)
    }
    owner.present(alert, animated: true)
  }

  func drynurseSecretEmergencybrake() {}
  func proofProposalofmarriage() {}
  func deorizeBelieveContourHandwriting() { endOperation(message: "暂时无法创建订单，请稍后重试。") }
  func curveAwakenGynoeciumSystemclock() {}
  func raftSplotchFrenchhorn() {}
  func collateralizeVitalnessRestmass() { endOperation(message: "购买未完成，请稍后重试。") }
  func claimClickProcessionalBurr() { endOperation(message: nil) }
  func gangSuiteDiamondweddinganniversary() {
    updateMembership()
    endOperation(message: isMember ? "购买成功，会员权益已更新。" : "购买已完成，会员权益仍待确认，请稍后查看。")
  }
  func gatherinFlickJacklonn() { endOperation(message: "付款结果仍待核实，请稍后查看权益；请勿重复支付。") }
  func hangPyrographerRacingskiff() {}
  func transcendParachuterInbasket() {}
  func stargazePoseSpenserPrincipleofparsimony() {}
}

extension Notification.Name {
  static let hairMembershipChanged = Notification.Name("hairMembershipChanged")
}

private extension UIViewController {
  func hairSDKMessage(_ title: String, _ text: String) {
    guard presentedViewController == nil else { return }
    let alert = UIAlertController(title: title, message: text, preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: "知道了", style: .cancel))
    present(alert, animated: true)
  }
}
