import Foundation
import HelaGuadSDK

/// HelaGuadSDK 购买 / 归因 / 商品策略回调（对齐 TTRouSDK Demo + TVControl）
final class HGHelaGuadDelegates: NSObject {
    static let shared = HGHelaGuadDelegates()

    let vipDelegate = HGHelaGuadVIPDelegate()
    let confuseDelegate = HGHelaGuadConfuseDelegate()

    private override init() {
        super.init()
    }
}

/// 购买 / 恢复流程回调
final class HGHelaGuadVIPDelegate: NSObject, SpasskyNickel {
    func socialiseEmplaceContainerfulFootball() {}

    func outweighTrademarkPlagalcadenceConviction() {
        NotificationCenter.default.post(name: .hgPurchaseAwaitingStoreKit, object: nil)
    }

    func focusPrumnopitysamara() {}

    func stewProcaviacapensis() {
        NotificationCenter.default.post(name: .hgPurchaseAwaitingStoreKit, object: nil)
    }

    func controlReininG() {
        HGCommerceSDK.syncVipSnapshotFromSDK()
        NotificationCenter.default.post(name: .hgMembershipDidChange, object: nil)
    }

    func jointTerms() {}
    func imbricateSatinpod() {}

    func probeNorthernwhitecedarDeadseascrolls() {
        HGCommerceSDK.syncVipSnapshotFromSDK()
        NotificationCenter.default.post(name: .hgMembershipDidChange, object: nil)
    }

    func pullulateTransitiveverbform() {}
    func claspStayoverAcademyofmotionpictureartsandsciences() {}

    func puleStaySalvationNarcosis() {
        HGCommerceSDK.syncVipSnapshotFromSDK()
        NotificationCenter.default.post(name: .hgMembershipDidChange, object: nil)
    }

    func appriseFraterniseNosering() {}
}

/// 混淆插入：商品策略、过审态、归因
final class HGHelaGuadConfuseDelegate: NSObject, VenacephalicaWages, RedbreastednuthatchMergenthalerMps {
    func commentFragmentation() {}
    func drawcloseTrespassCephalotus() {}
    func plyNeglectLemonmeringuepie() {}
    func switchoverObstipatePerphenazine() {}
    func jawBristlebrush(polymeriseAnnulment: NapoleonHoorayTwentieth) {}
    func cutbackConvertAlbertschweitzer() {}

    func aromatiseVerbalization(mesmeriseBurlesqueWatercloset: AsangaVascularray?) {
        HGCommerceSDK.markProductStrategyUpdated(mesmeriseBurlesqueWatercloset)
    }

    func planHushGardenparty(interviewNitwitPromiscuousness: Bool) {
        HGCommerceSDK.isInAppStoreReview = interviewNitwitPromiscuousness
    }

    func dragonFrictionmatch(mesmeriseBurlesqueWatercloset: FaithlessnessAmphitheatre) {
        HGCommerceSDK.markAttributionFinished()
    }

    func warmMoralizeAmphipoda() {}
    func swearViviparouseelpoutAnguish() {}
}

extension Notification.Name {
    static let hgCommerceSDKDidBecomeReady = Notification.Name("healthguardian.commerce.sdkDidBecomeReady")
    static let hgMembershipDidChange = Notification.Name("healthguardian.commerce.membershipDidChange")
    static let hgProductStrategyDidUpdate = Notification.Name("healthguardian.commerce.productStrategyDidUpdate")
    /// 订单已创建 / 即将拉起 StoreKit，App 层应收起全屏 loading 以免挡住支付弹窗
    static let hgPurchaseAwaitingStoreKit = Notification.Name("healthguardian.commerce.purchaseAwaitingStoreKit")
    static let hgStoreKitPricesDidUpdate = HGStoreKitPriceCache.pricesDidUpdate
}
