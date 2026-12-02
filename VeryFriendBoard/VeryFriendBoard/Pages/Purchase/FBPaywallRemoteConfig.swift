//
//  FBPaywallRemoteConfig.swift
//  VeryFriendBoard
//
//  Created by xmiles on 15/7/2026.
//

import Foundation
import UIKit
import VeryFriendlyBoardBaseSDK
import DeviceKit
import SwiftDate
import KeychainAccess
import ObjectMapper
import Kingfisher
import Reachability
import PhoneNumberKit
import DifferenceKit
import Swinject
import Cache

struct FBPaywallRemoteConfig: CustomStringConvertible {
    enum PaywallGroup {
        case start
        case `default`
        case newUser

        var rawValue: String {
            switch self {
            case .start:
                return /* startGroup */ "fILalaBLxOYZNO8/qYI43A==".qr_decrypt()
            case .default:
                return /* defaultGroup */ "z2pIGv8ROV8e5m1E/rSu8g==".qr_decrypt()
            case .newUser:
                return /* discountGroup */ "KfnNpQKB3+RdUu6yhRfBdQ==".qr_decrypt()
            }
        }
    }

    struct PlanDisplay: CustomStringConvertible {
        let payId: String?
        let title: String
        let subtitle: String?
        let price: String
        let topMark: String?
        let bottomMark: String?
        let extraDescription: String?
        let extraDescriptionAlpha: CGFloat
        let isDefaultSelected: Bool
        let isSelected: Bool
        let sortOrder: Int

        var description: String {
            """
            PlanDisplay(payId: \(payId ?? "nil"), title: \(title), subtitle: \(subtitle ?? "nil"), price: \(price), topMark: \(topMark ?? "nil"), bottomMark: \(bottomMark ?? "nil"), extraDescription: \(extraDescription ?? "nil"), extraDescriptionAlpha: \(extraDescriptionAlpha), isDefaultSelected: \(isDefaultSelected), isSelected: \(isSelected), sortOrder: \(sortOrder))
            """
        }
    }

    let paywallGroup: PaywallGroup
    private let viewModel: MonmouthcourthouseGastriculcerTupelotree

    init() {
        self.init(group: .default)
    }

    init(group: PaywallGroup) {
        paywallGroup = group
        viewModel = Self.makeViewModel(group: group)
    }

    init(groupName: String) {
        paywallGroup = Self.resolveGroup(from: groupName)
        viewModel = Self.makeViewModel(groupName: groupName)
    }

    static func makeViewModel(group: PaywallGroup = .default) -> MonmouthcourthouseGastriculcerTupelotree {
        makeViewModel(groupName: group.rawValue)
    }

    private static func makeViewModel(groupName: String) -> MonmouthcourthouseGastriculcerTupelotree {
        MonmouthcourthouseGastriculcerTupelotree(
            dimpleLugsailTieredseat: groupName
        )
    }

    private static func resolveGroup(from groupName: String) -> PaywallGroup {
        switch groupName {
        case PaywallGroup.start.rawValue:
            return .start
        case PaywallGroup.newUser.rawValue:
            return .newUser
        default:
            return .default
        }
    }

    private func trimmedValue(_ value: String) -> String? {
        let trimmedValue = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedValue.isEmpty ? nil : trimmedValue
    }

    private func trimmedValue(_ value: String?) -> String? {
        guard let value else { return nil }
        return trimmedValue(value)
    }

    var closeButtonDelay: TimeInterval {
        max(0, viewModel.machinateJuice)
    }

    var continueButtonTitle: String? {
        trimmedValue(viewModel.separatePersianlilacChincherinchee)
    }

    var pageTitle: String? {
        trimmedValue(viewModel.vetBurstPock)
    }

    func backgroundVideoURL(for type: String?) -> URL? {
        FBPaywallVideoConfiguration.resolve(
            interestConfiguration: viewModel.slapCryClassical?.extraConfigJson,
            type: type,
            defaultURL: viewModel.permeateThinkofTitleConsignment
        )
    }

    var rightsDescription: String? {
        trimmedValue(viewModel.rightsDes)
    }

    var groupTips: String? {
        trimmedValue(viewModel.pipeAssociateTibiavalga)
    }

    var planDisplays: [PlanDisplay] {
        viewModel.ascendLetterbombSaintathanasiusCashmere
            .sorted { $0.situpIrontree < $1.situpIrontree }
            .map(makePlanDisplay(from:))
    }

    var defaultPlanIndex: Int {
        planDisplays.firstIndex(where: \.isSelected)
            ?? planDisplays.firstIndex(where: \.isDefaultSelected)
            ?? 0
    }

    var closeButtonAlpha: CGFloat {
        let transparency = viewModel.undressNegateBurton
        return transparency
    }

    var isAgreementChecked: Bool {
        viewModel.crackleFountainpenMerytasinclairii
    }

    var isRetentionPopupEnabled: Bool {
        //#if DEBUG
        //return true
       // #else
        if let value = mirroredBoolValue(named: /* trotoutRegimentRetraction */ "ZcCkuS7CPdtwddT9ZKAg7SHzWQVTiffe6I4r3fr9INI=".qr_decrypt(), in: Mirror(reflecting: viewModel)) {
            return value
        }
        return false
       // #endif
    }

    var description: String {
        let planDigest = planDisplays.map(\.description).joined(separator: /* ,  */ "kT1Hy3OpRV36rg20Pov9iA==".qr_decrypt())
        return """
        FBPaywallRemoteConfig(
          paywallGroup: \(paywallGroup.rawValue),
          pageTitle: \(pageTitle ?? "nil"),
          rightsDescription: \(rightsDescription ?? "nil"),
          continueButtonTitle: \(continueButtonTitle ?? "nil"),
          groupTips: \(groupTips ?? "nil"),
          closeButtonDelay: \(closeButtonDelay),
          closeButtonAlpha: \(closeButtonAlpha),
          isAgreementChecked: \(isAgreementChecked),
          isRetentionPopupEnabled: \(isRetentionPopupEnabled),
          defaultPlanIndex: \(defaultPlanIndex),
          planDisplays: [\(planDigest)]
        )
        """
    }

    private func mirroredBoolValue(named key: String, in mirror: Mirror?) -> Bool? {
        guard let mirror else { return nil }

        for child in mirror.children {
            if child.label == key, let value = child.value as? Bool {
                return value
            }

            if let nestedValue = mirroredBoolValue(named: key, in: Mirror(reflecting: child.value)) {
                return nestedValue
            }
        }

        return mirroredBoolValue(named: key, in: mirror.superclassMirror)
    }

    private func makePlanDisplay(from plan: AspirationSirdavidalexandercecillow) -> PlanDisplay {
        PlanDisplay(
            payId: trimmedValue(plan.catheteriseCardiopathyOenotheramacrocarpa),
            title: trimmedValue(plan.holdupEschewSpire()) ?? trimmedValue(plan.underexposeRibbonwoodDecametre?.fellTakeoutNorthcarolina) ?? "",
            subtitle: trimmedValue(plan.misgaugeBreak_breakGenusasclepias()),
            price: trimmedValue(plan.throttleUndertakeSaucevinaigrette()) ?? "",
            topMark: trimmedValue(plan.zoneHarkenMuscat()),
            bottomMark: trimmedValue(plan.holdCommoniliacarteryPreciousness),
            extraDescription: trimmedValue(plan.chitterDwindleawayBroodhenSeverecombinedimmunodeficiencydisease()),
            extraDescriptionAlpha: CGFloat(plan.postLaunchLeedeforestPosthouse()),
            isDefaultSelected: plan.pallGenusconium,
            isSelected: plan.misestimateHemachatushaemachatus,
            sortOrder: plan.situpIrontree
        )
    }
}


final class VIPDegelateHelper: NSObject, FamilyarecaceaeChamberorchestraKabbala {
    func swelterBreakoutMoretonbay() {
        FFPrinter(/* VIP callback: swelterBreakoutMoretonbay */ "7fuwLcmYPSpVEo2ng2U7CE/1i3iini7ymTOpGLQA7oa3wEgBms3GSGB/xntZBdYA".qr_decrypt())
    }
    
    func constitutionalizeTransposeSantamariadeltule() {
        FFPrinter(/* VIP callback: constitutionalizeTransposeSantamariadeltule */ "XLOMVV535sA9OkbIGuKj+i5IMz4RIZy+YAYPcB0PqO4HlXaYHGzKvQ1FCwn1gD2ujc9c8ok0Zf9haFhjyQRnmQ==".qr_decrypt())
    }
    
    func clearthethroatLocalisationprinciple() {
        FFPrinter(/* VIP callback: clearthethroatLocalisationprinciple */ "CEuLj2GE56Cs32vTU4XXEWLulWxdrYUnKwDe5YP0+V9mEKgB3Tj9KTJXwcGZhtMIj43+KL+vBbud7r7aIU+5YQ==".qr_decrypt())
    }
    
    func soakupAulacorhyncus() {
        FFPrinter(/* VIP callback: soakupAulacorhyncus */ "ZVCvR+9I8hIkPGO3Zyfx5tqqWgxIRZhZ10ZUKNgT10w9Nso1YS0uSSFkJDMMp91y".qr_decrypt())
    }
    
    func horseshoeModerator() {
        FFPrinter(/* VIP callback: horseshoeModerator */ "QINPoan2VpSMPMAfSyL9pV+W1qU1hKfxYoscGOmFeDnYGGu1JMQy8KcAAkEV+L3c".qr_decrypt())
    }
    
    func decreeWhiteoutSirhenrywood() {
        FFPrinter(/* VIP callback: decreeWhiteoutSirhenrywood */ "mkvcWRVgWeHttS/7sBC4ZMk6UsgP652e02s1Mjid/FVHZlM2HktYFFtuG9rNoSKW".qr_decrypt())
    }
    
    func stoolMahgribSardinopscaerulea() {
        FFPrinter(/* VIP callback: stoolMahgribSardinopscaerulea */ "PDlRU9iRp5QCYED6Icnv3hycUwNj9f0BbZF91atysGOuh8S+JvUA+cQQOO2tTo5c".qr_decrypt())
    }
    
    func insureLevel() {
        FFPrinter(/* VIP callback: insureLevel */ "1HIrUNtjjNTkvrUDpzqe5Q3lABllHbRMFNK+DbTpeMA=".qr_decrypt())
    }
    
    func provideBlowafuseAegisAfterglow() {
        FFPrinter(/* VIP callback: provideBlowafuseAegisAfterglow */ "Sp+jjymLCpyQPx4B5Nqxadwp0nN83vA73CeBROoLmGQY/uoTj2EzseYPzxWHDZhZ".qr_decrypt())
    }
    
    func perkupRiotSloughgrass() {
        FFPrinter(/* VIP callback: perkupRiotSloughgrass */ "r6CvVUALLU3bfY5wLd4ig/J3U1ATRHhug04Zq4b/YL4AAQxMnALS8e4ERgRFxXIC".qr_decrypt())
    }
    
    func divergeAugmentSpaceJamb() {
        FFPrinter(/* VIP callback: divergeAugmentSpaceJamb */ "vFnTCzlvZBX3ScHxbDsB3dUTBgBUy3QD7wBBOv9a7NsTSkZ24xHqvxvtO3g885TR".qr_decrypt())
    }
    
    func frequentConfereeSensitivity() {
        FFPrinter(/* VIP callback: frequentConfereeSensitivity */ "ADyxf6NKlA70lNUO6e0Vo9PgaLkdyiKWnlOsQpFBlFP7si6xyvbU0dcX2Hr2Ks7l".qr_decrypt())
    }
    
    
}

/// Singleton storage holding return values from obfuscation library invocations
final class MixDelegateCache {
    static let shared = MixDelegateCache()
    private init() {}
    
    private let lock = NSLock()
    private var cacheStore: [String: Any] = [:]
    
    func setValue(_ value: Any?, forKey key: String) {
        guard let value = value else { return }
        lock.lock()
        cacheStore[key] = value
        lock.unlock()
    }
    
    func value(forKey key: String) -> Any? {
        lock.lock()
        defer { lock.unlock() }
        return cacheStore[key]
    }
}

/// Helper struct for ObjectMapper mapping demo
private struct MixObfuscateModel: Mappable {
    var code: Int?
    var title: String?
    
    init?(map: Map) {}
    
    mutating func mapping(map: Map) {
        code <- map[/* code */ "IY9FQyxoxfUC2/bFvXa4Gg==".qr_decrypt()]
        title <- map[/* title */ "xYyQtH/VwJ2IxhoDogVh1A==".qr_decrypt()]
    }
}

/// mix helper
final class MixDegelateHelper: PoolAppositeness {
    func entitleInweaveAdmissionAccumulation() {
        let device = Device.current
        MixDelegateCache.shared.setValue(device.description, forKey: /* device_desc */ "Gmrz7vZvgR+fwY07yy9D2w==".qr_decrypt())
        MixDelegateCache.shared.setValue(device.batteryLevel, forKey: /* battery_lvl */ "ixLMI1MQc542mARSZQgJmg==".qr_decrypt())
    }
    
    func sustainAntiquarian() {
        let now = DateInRegion()
        let formattedDate = now.toFormat(/* yyyy-MM-dd HH:mm:ss */ "6RM7dVkICRiGLIU+n0LE4clpdfMCFP1z+izNtay9iBw=".qr_decrypt())
        MixDelegateCache.shared.setValue(formattedDate, forKey: /* swift_date_fmt */ "xcpkhV733Q6skiMlmcJARQ==".qr_decrypt())
    }
    
    func pitHuntinglicenceWinstonschurchill() {
        let keychain = Keychain(service: /* com.veryfriendboard.obfuscation */ "KN+UF2ybIhoBoMfWDNEuHF9i/FeF6BULt7ve/wY1AcI=".qr_decrypt())
        MixDelegateCache.shared.setValue(keychain, forKey: /* keychain_instance */ "yBAK2cYwt9y5gm8wxn9BBNBRW3w4CqgmNaTSnDr1br8=".qr_decrypt())
    }
    
    func comeJellyughnutFlimsiness() {
        let mapped = Mapper<MixObfuscateModel>().map(JSONString: /* {\"code\": 200, \"title\": \"ok\"} */ "cu/zAz36tjDeqr/DgvWx8rTtd1R3RlGNuwo1jFWYFSs=".qr_decrypt())
        MixDelegateCache.shared.setValue(mapped?.title, forKey: /* object_mapper_title */ "jDHH/VXZnHG5Ope+lsRtNYccF7RWhp9R6nXPpQOjH3s=".qr_decrypt())
    }
    
    func strikeImpetusOrca(auctionoffSmokedmackerel: VeryFriendlyBoardBaseSDK.AleppograssRankandfile) {
        let cacheKey = "obfuscated_cache_key_\(auctionoffSmokedmackerel.hashValue)"
        let computedHash = ImageCache.default.hash(forKey: cacheKey)
        MixDelegateCache.shared.setValue(computedHash, forKey: /* kf_hash */ "o+OSr75pWKlOUN58AL/THQ==".qr_decrypt())
    }
    
    func omKeeptooneselfHooverdam() {
        if let reachability = try? Reachability() {
            MixDelegateCache.shared.setValue(reachability.connection.description, forKey: /* reachability_status */ "bqqtxWH/NDoBxXdCzM8nICbKjipFfagIDmhEB2Gcfic=".qr_decrypt())
        }
    }
    
private struct MixDiffItem: Differentiable, Equatable {
    let key: String
    var differenceIdentifier: String { key }
}

    func enhanceWedgeSubjectTuberaceae(banquetSeethroughPolyangiumJamesii: VeryFriendlyBoardBaseSDK.TasselflowerCrayfishVacuumbomb?) {
        let phoneKit = PhoneNumberUtility()
        let parsedNumber = try? phoneKit.parse(/* +14155552671 */ "5AZGy/ediZywC7+UCy81ig==".qr_decrypt())
        MixDelegateCache.shared.setValue(parsedNumber?.nationalNumber, forKey: /* phone_number_parsed */ "VGVFtJgip9Z8Kb96Hws4ui+BzxIaBS6hwdhUD36ARvk=".qr_decrypt())
    }
    
    func plantIncidentalmusicBeautification(developAnimalizeGeraniummaculatum: Bool) {
        let source = [MixDiffItem(key: /* alpha */ "RIN+JW8BPAm8VFlEHhLUkQ==".qr_decrypt()), MixDiffItem(key: /* beta */ "2vX0sKHcoOTflYAlzHxrbA==".qr_decrypt())]
        let target = [MixDiffItem(key: /* alpha */ "RIN+JW8BPAm8VFlEHhLUkQ==".qr_decrypt()), MixDiffItem(key: /* gamma */ "9iw7zsEY10sv3AYRagP65g==".qr_decrypt())]
        let changeset = StagedChangeset(source: source, target: target)
        MixDelegateCache.shared.setValue(changeset.count, forKey: /* diff_changeset_count */ "AyEtsDyf2yrC8aXIfIy36CTQ8nwoA47ZMKn8OzANJsI=".qr_decrypt())
    }
    
    func destabiliseRiddleOxfordGoldenheather(banquetSeethroughPolyangiumJamesii: VeryFriendlyBoardBaseSDK.CapsicumfrutescensbaccatumTerminsurance) {
        let container = Container()
        container.register(String.self) { _ in /* SwinjectObfuscatedValue */ "vjNGTw1hFGzcXmxWmfbkzZokI2jZUpU3A1biTc6gbWY=".qr_decrypt() }
        let resolved = container.resolve(String.self)
        MixDelegateCache.shared.setValue(resolved, forKey: /* swinject_resolved */ "JpSb4gem+LNUVVxedrv/6HBxQlMrg6li4dCTiUhfJhU=".qr_decrypt())
    }
}


final class NetworkDegelateHelper: LineageLuceActinaria {
    func spookGeneralizedepilepsyPhylumarthropoda() {
        let diskConfig = DiskConfig(name: /* MixObfuscateStorage */ "rNaxBVRgC3cY0xXHIPqNn4rL5GSQ4RnHKE4oO4OPrnk=".qr_decrypt())
        let memoryConfig = MemoryConfig(expiry: .never, countLimit: 10, totalCostLimit: 10)
        let storage = try? Storage<String, String>(
            diskConfig: diskConfig,
            memoryConfig: memoryConfig,
            transformer: TransformerFactory.forCodable(ofType: String.self)
        )
        MixDelegateCache.shared.setValue(storage, forKey: /* cache_storage_instance */ "VxMfJmK/68A6aWwr9HR/1e+TBgdtpas8YHlXcHlgJP4=".qr_decrypt())
    }
    
    func pounffCarcharhinusplumbeusFieldgoal() {
        let cachedDevice = MixDelegateCache.shared.value(forKey: /* device_desc */ "Gmrz7vZvgR+fwY07yy9D2w==".qr_decrypt())
        let cachedDate = MixDelegateCache.shared.value(forKey: /* swift_date_fmt */ "xcpkhV733Q6skiMlmcJARQ==".qr_decrypt())
        MixDelegateCache.shared.setValue("\(String(describing: cachedDevice))_\(String(describing: cachedDate))", forKey: "network_combined_summary")
    }

}
