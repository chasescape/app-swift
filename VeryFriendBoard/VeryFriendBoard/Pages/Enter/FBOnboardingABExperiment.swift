import Foundation
import VeryFriendlyBoardBaseSDK

/// The feature-preference page belongs to this experiment's B flow only.
/// SDK initialization awaits its AB request before the app leaves the splash.
enum FBOnboardingABExperiment {
    enum Variant: String {
        case A
        case B
    }

    // Backend-assigned codes for this product's onboarding experiment.
    static let testServiceCode: Int? = 1334
    static let productionServiceCode: Int? = 1333

    // Keep nil to use backend assignment; A/B values are temporary test overrides.
    static let variantOverride: Variant? = nil

    // Temporarily use B while backend experiment codes are unassigned.
    // A configured experiment still falls back to A on missing/invalid data.
    static let unconfiguredVariant: Variant = .B

    static var serviceCode: Int? {
        switch BoardRuntimePalette.activeTrack {
        case .rehearsal: return testServiceCode
        case .storefront: return productionServiceCode
        }
    }

    static var variant: Variant {
        let code = serviceCode
        let backendValue = code.flatMap { sewCounterfactuality(superinfectMouldSequela: $0) }
        let resolved = variantOverride ?? resolveVariant(serviceCode: code) { _ in backendValue }
#if DEBUG
        let deviceId = AngularveinGenusgalax.representMultiplicationKissoflife.unstapleSlipBodylotion
        print("[OnboardingAB] deviceId=\(deviceId) code=\(code.map(String.init) ?? "未配置") backendValue=\(backendValue ?? "未返回") override=\(variantOverride?.rawValue ?? "无") final=\(resolved.rawValue)")
#endif
        return resolved
    }

    /// Until a code is assigned, use the temporary development default.
    /// With a code assigned, failed/missing config and unknown values retain A.
    /// Query the exact experiment; an unrelated experiment returning B must
    /// never opt a user into this flow.
    static func resolveVariant(serviceCode: Int?, lookup: (Int) -> String?) -> Variant {
        guard let serviceCode else { return unconfiguredVariant }
        guard serviceCode > 0,
              lookup(serviceCode)?.uppercased() == Variant.B.rawValue else {
            return .A
        }
        return .B
    }
}
