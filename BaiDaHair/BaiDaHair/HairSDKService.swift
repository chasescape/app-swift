//
//  HairSDKService.swift
//  BaiDaHair
//

import HaiCCBbaseSDK
import SafariServices
import StoreKit
import UIKit

struct HairPaywallPlan {
  let title: String
  let price: String
  let commodityID: String
  let subtitle: String
  let billingUnit: String
}

struct HairPaywallData {
  let videoURL: URL?
  let plans: [HairPaywallPlan]
  let rightsDescription: String
}

enum HairPaywallPlacement {
  case introduction
  case purchase
}

final class HairSDKService: NSObject, HoneybuzzardPurplestrawberryguava {
  static let shared = HairSDKService()
  private let sdk = CantonesedialectChimakum.queueupScowl
  private let links = MuttonfishPomegranate()
  private var configuration: HairSDKConfiguration?
  private var started = false
  private var ready = false
  var canRequestBusinessAPI: Bool { ready && configuration != nil }

  /// nil means the entitlement could not be checked, rather than a non-member.
  func refreshCreationMembership() async -> Bool? {
    guard canRequestBusinessAPI else { return nil }
    guard await SyrianbearKaffiyeh.masticateLimnChristianbibleTranslation(
      fizzUbleMassnumberSnocat: 1) else { return nil }
    updateMembership()
    return isMember
  }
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
        #if DEBUG
          print("[HairSDK] ready; paywall groups: \(ResponseAralianudicaulisAsiaticcockroach.communeSootPhanerogamae()?.seetheWorker.compactMap(\.findArcticarchipelago) ?? [])")
        #endif
        self.updateMembership()
        NotificationCenter.default.post(name: .hairSDKReady, object: nil)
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

  func loadPaywallData(for placement: HairPaywallPlacement) async -> HairPaywallData {
    startIfNeeded()
    guard ready, let configuration else {
      return HairPaywallData(videoURL: nil, plans: [], rightsDescription: "")
    }
    // Refresh page materials and offers when opening either subscription page,
    // so newly published backend configuration does not require an app restart.
    _ = await ResponseAralianudicaulisAsiaticcockroach.netmailGearCeratopsiaAupair()
    let preferredGroup = placement == .introduction ? "newUserGroup" : configuration.productGroup
    let groupNames = ResponseAralianudicaulisAsiaticcockroach.communeSootPhanerogamae()?
      .seetheWorker.compactMap(\.findArcticarchipelago) ?? []
    let groupName = placement == .introduction && !groupNames.contains(preferredGroup)
      ? (groupNames.first ?? preferredGroup) : preferredGroup
    let group = FusilAuricularpoint(gowithClothesdesigner: groupName)
    #if DEBUG
      print("[HairSDK] paywall \(groupName): video URL \(group.cackleTailgateAudiologyBaltoslavonic.isEmpty ? "empty" : "provided"), offers \(group.slackCallBlankcheck.count)")
    #endif
    let pageURL = URL(string: group.cackleTailgateAudiologyBaltoslavonic.trimmingCharacters(in: .whitespacesAndNewlines))
    let videoURL: URL?
    if let pageURL, pageURL.scheme?.lowercased() == "https", pageURL.host != nil {
      videoURL = pageURL
    } else {
      videoURL = nil
    }
    let offers = group.slackCallBlankcheck
    let ids = offers.compactMap { $0.horseshoeExerciseCharlatanGenustupaia?.keepDecomposeOogenesis }
    guard !ids.isEmpty, let products = try? await Product.products(for: ids) else {
      return HairPaywallData(videoURL: videoURL, plans: [], rightsDescription: group.bendPhyllostachys)
    }
    let byID = Dictionary(uniqueKeysWithValues: products.map { ($0.id, $0) })
    let plans = offers.compactMap { offer -> HairPaywallPlan? in
      guard let commodityID = offer.sennIed,
        let id = offer.horseshoeExerciseCharlatanGenustupaia?.keepDecomposeOogenesis,
        let product = byID[id] else { return nil }
      let subscriptionPeriod = product.subscription?.subscriptionPeriod
      let title = subscriptionPeriod.map(Self.paywallTitle) ?? product.displayName
      let billingUnit = subscriptionPeriod.map(Self.paywallBillingUnit) ?? ""
      let subtitle = subscriptionPeriod.flatMap { Self.paywallDailyAverage(product: product, period: $0) } ?? ""
      return HairPaywallPlan(title: title, price: product.displayPrice,
        commodityID: commodityID, subtitle: subtitle, billingUnit: billingUnit)
    }
    // The introduction page buys the group's default offer without opening a plan picker.
    var displayedPlans = plans
    if placement == .introduction, let defaultID = group.tousleCeaseanddesistorder?.sennIed,
      let index = displayedPlans.firstIndex(where: { $0.commodityID == defaultID }) {
      let preferred = displayedPlans.remove(at: index)
      displayedPlans.insert(preferred, at: 0)
    }
    return HairPaywallData(videoURL: videoURL, plans: displayedPlans, rightsDescription: group.bendPhyllostachys)
  }

  func purchase(plan: HairPaywallPlan, from owner: UIViewController) {
    guard ready, configuration?.privacyURL != nil, configuration?.termsURL != nil else {
      owner.hairSDKMessage("订阅暂不可用", "请先配置会员服务和用户协议、隐私政策链接。")
      return
    }
    purchase(commodityID: plan.commodityID, from: owner)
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

  private static func paywallTitle(_ period: Product.SubscriptionPeriod) -> String {
    switch period.unit {
    case .week: return period.value == 1 ? "周会员" : "\(period.value)周会员"
    case .year: return period.value == 1 ? "年会员" : "\(period.value)年会员"
    case .month: return period.value == 1 ? "月会员" : "\(period.value)月会员"
    case .day: return period.value == 1 ? "日会员" : "\(period.value)日会员"
    @unknown default: return "会员"
    }
  }

  private static func paywallBillingUnit(_ period: Product.SubscriptionPeriod) -> String {
    let unit: String
    switch period.unit {
    case .week: unit = "周"
    case .year: unit = "年"
    case .month: unit = "月"
    case .day: unit = "天"
    @unknown default: return ""
    }
    return period.value == 1 ? unit : "\(period.value)\(unit)"
  }

  private static func paywallDailyAverage(product: Product, period: Product.SubscriptionPeriod) -> String? {
    guard product.priceFormatStyle.currencyCode == "CNY" else { return nil }
    let days: Double
    switch period.unit {
    case .day: days = Double(period.value)
    case .week: days = Double(period.value * 7)
    case .month: days = Double(period.value) * 30.44
    case .year: days = Double(period.value) * 365
    @unknown default: return nil
    }
    guard days > 0 else { return nil }
    let daily = NSDecimalNumber(decimal: product.price).doubleValue / days
    return String(format: "平均每天只需¥%.1f元", daily)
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
  static let hairSDKReady = Notification.Name("hairSDKReady")
}

private extension UIViewController {
  func hairSDKMessage(_ title: String, _ text: String) {
    guard presentedViewController == nil else { return }
    let alert = UIAlertController(title: title, message: text, preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: "知道了", style: .cancel))
    present(alert, animated: true)
  }
}
