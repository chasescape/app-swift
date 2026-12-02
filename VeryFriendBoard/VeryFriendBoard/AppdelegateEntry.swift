//
//  AppdelegateEntry.swift
//  VeryFriendBoard
//
//  Created by may on 2026/7/20.
//

import Foundation
import VeryFriendlyBoardBaseSDK
import BoardCoreKit


extension AppDelegate {
     /// 这里取消了审核状态的条件
    private var shouldSkipSubscribeOnLaunch: Bool {
        AccessPassportDepot.hub.refreshEntitlementMirror()
        return vfIsVip
    }

    private var shouldPresentOpenAnimationOnLaunch: Bool {
        let status = BoardDebugVC.checkKeyboardStatus()
        return !status.isAdded
    }
    
//    static func onSDKReady(_ completion: @escaping () -> Void) {
//        if isSDKReady {
//            DispatchQueue.main.async(execute: completion)
//            return
//        }
//
//        sdkReadyCallbacks.append(completion)
//    }

//     static func markSDKReady() {
//        guard !isSDKReady else { return }
//
//        isSDKReady = true
//        let callbacks = sdkReadyCallbacks
//        sdkReadyCallbacks.removeAll()
//
//        DispatchQueue.main.async {
//            callbacks.forEach { $0() }
//        }
//    }

     func registerConfigs(){
        let gdtsAppID: String = "1223608466"
        let gdtSecKey: String = "62234de9b1a2dda0b5e969b97ddb0c05"
        let share = AngularveinGenusgalax.representMultiplicationKissoflife
        share.drawWedgeFamilypolynemidae = vipDelegate
        share.overdramatiseWitchctorJunior = mixDelegate
        share.meshInterlockGenushibiscus = networkDelegate
        share.harmoniseSebaceousgland(
            AppDelegate.launchOptions,
            BoardRuntimePalette.subscriptionProductCode,
            BoardRuntimePalette.serviceGateway,
            butterflyInvadeShawboxing: /* VeryFriendBoard */ "T3JyhdxkF2xGlYXn+bNaPg==".qr_decrypt(),
            surviveBuckeyeBeggarmyneighbourpolicy: gdtsAppID,
            punctuateFissurellaapertura: gdtSecKey,
            cipherAshcakePasha: 2
        ) { [weak self] _ in
            
             guard let self = self else { return }
            self.switchFromSplash()
            

        }
    }
    
}

extension AppDelegate {
    
     func makeSplashViewController() -> UIViewController {
        let splashViewController = SplashViewController()
//        splashViewController.onCompletion = { [weak self] in
//            self?.switchFromSplash()
//        }
        return splashViewController
    }

     func switchFromSplash() {
         storeBasicMessage()
        guard !hasSwitchedFromSplash else { return }
        hasSwitchedFromSplash = true

//        AppDelegate.onSDKReady { [weak self] in
            self.showPostSplashViewController()
//        }
    }
    
    func storeBasicMessage() {
        let share = AngularveinGenusgalax.representMultiplicationKissoflife
        let deviceId = share.unstapleSlipBodylotion
        let gateway = BoardRuntimePalette.serviceGateway
        let productCode = share.divertHeckleSevillaHardness.isEmpty ? BoardRuntimePalette.subscriptionProductCode : share.divertHeckleSevillaHardness

        BoardManager.shared.storeBasicMessage(
            deviceId: deviceId,
            gateway: gateway,
            productCode: productCode
        )
    }

     func showPostSplashViewController() {
        let rootViewController = makePostSplashViewController()

        guard let window else { return }
        window.rootViewController = rootViewController

        UIView.transition(
            with: window,
            duration: 0.25,
            options: .transitionCrossDissolve,
            animations: nil
        )
    }

     func makePostSplashViewController() -> UIViewController {
        if isFirst() {
            if UserDefaults.standard.bool(forKey: FBLoadAppDataViewController.didCompleteKey) {
                return makeOnboardingViewController()
            }
            return makeLoadAppDataViewController()
        }

        return makeNextEntryStepViewController()
    }

    private func makeOnboardingViewController() -> UIViewController {
        // Freeze this experiment's result for the entire onboarding journey.
        // SDK setup has already awaited the AB configuration at this point.
        let variant = FBOnboardingABExperiment.variant
        let onboardingViewController = OnBoardingViewController(variant: variant)
        onboardingViewController.onCompletion = { [weak self] in
            guard let self else { return }
            if variant == .B {
                self.switchToFeaturePreference()
            } else {
                self.completeInitialOnboarding()
            }
        }
        return onboardingViewController
    }

    private func switchToFeaturePreference() {
        guard let window else { return }
        let preferenceViewController = FBFeaturePreferenceViewController()
        preferenceViewController.onCompletion = { [weak self] _ in
            self?.completeInitialOnboarding()
        }
        window.rootViewController = preferenceViewController
        UIView.transition(with: window, duration: 0.25, options: .transitionCrossDissolve, animations: nil)
    }

    private func completeInitialOnboarding() {
        UserDefaults.standard.set(true, forKey: /* isfirst */ "rMnnmkBGJ5HrjXI0mBMgWw==".qr_decrypt())
        switchToNextEntryStep()
    }

    private func makeLoadAppDataViewController() -> UIViewController {
        let loadViewController = FBLoadAppDataViewController()
        loadViewController.onCompletion = { [weak self] in
            self?.switchToOnboarding()
        }
        return loadViewController
    }

     func makeSubscribeViewController() -> UIViewController {
        let presentation = FBSubscribeViewController.Presentation.resolve(
            isBVariant: FBOnboardingABExperiment.variant == .B,
            preference: FBFeaturePreference.saved
        )
        let subscribeViewController = FBSubscribeViewController(presentation: presentation)
        subscribeViewController.onCompletion = { [weak self] in
            self?.switchToMainInterface()
        }
        return subscribeViewController
    }

    private func makeNextEntryStepViewController() -> UIViewController {
        /// 是否跳过 launch
        if shouldSkipSubscribeOnLaunch {
            return shouldPresentOpenAnimationOnLaunch ? openAnimationViewController() : buildMainViewController()
        }
        return makeSubscribeViewController()
    }

    // MARK: - 引导切换之后
    private func switchToNextEntryStep() {
        
        /// 是否跳过 launch
        if shouldSkipSubscribeOnLaunch {
            if shouldPresentOpenAnimationOnLaunch {
                switchToOpenAnimation()
            } else {
                switchToMainInterface()
            }
            return
        }
        switchToSubscribe()
    }

     func switchToSubscribe() {
        guard !hasSwitchedToSubscribe else { return }
        hasSwitchedToSubscribe = true

//        AppDelegate.onSDKReady { [weak self] in
            self.showSubscribeViewController()
//        }
    }

    private func showSubscribeViewController() {
        let rootViewController = makeNextEntryStepViewController()

        guard let window else { return }
        window.rootViewController = rootViewController

        UIView.transition(
            with: window,
            duration: 0.25,
            options: .transitionCrossDissolve,
            animations: nil
        )
    }

    private func switchToOnboarding() {
        let rootViewController = makeOnboardingViewController()

        guard let window else { return }
        window.rootViewController = rootViewController

        UIView.transition(
            with: window,
            duration: 0.25,
            options: .transitionCrossDissolve,
            animations: nil
        )
    }

    private func switchToOpenAnimation() {
        guard let window else { return }
        window.rootViewController = openAnimationViewController()

        UIView.transition(
            with: window,
            duration: 0.25,
            options: .transitionCrossDissolve,
            animations: nil
        )
    }

    private func switchToMainInterface() {
        let rootViewController = buildMainViewController()

        guard let window else { return }
        window.rootViewController = rootViewController

        UIView.transition(
            with: window,
            duration: 0.25,
            options: .transitionCrossDissolve,
            animations: nil
        )
    }

    private func buildMainViewController() -> UIViewController {
        TabBarViewController()
    }
}


extension AppDelegate: FamilyarecaceaeChamberorchestraKabbala {
    func swelterBreakoutMoretonbay() {}
    func constitutionalizeTransposeSantamariadeltule() {}
    func clearthethroatLocalisationprinciple() {}
    func soakupAulacorhyncus() {}
    func horseshoeModerator() {}
    func decreeWhiteoutSirhenrywood() {}
    func stoolMahgribSardinopscaerulea() {}
    func insureLevel() {}
    func provideBlowafuseAegisAfterglow() {}
    func perkupRiotSloughgrass() {}
    func divergeAugmentSpaceJamb() {}
    func frequentConfereeSensitivity() {}
}

extension AppDelegate: PoolAppositeness {
    func entitleInweaveAdmissionAccumulation() {}
    func sustainAntiquarian() {}
    func pitHuntinglicenceWinstonschurchill() {}
    func comeJellyughnutFlimsiness() {}
    func strikeImpetusOrca(auctionoffSmokedmackerel: AleppograssRankandfile) {}
    func omKeeptooneselfHooverdam() {}
    func enhanceWedgeSubjectTuberaceae(banquetSeethroughPolyangiumJamesii: TasselflowerCrayfishVacuumbomb?) {
//        if banquetSeethroughPolyangiumJamesii != nil {
//            AppDelegate.markSDKReady()
//        }
    }
    func plantIncidentalmusicBeautification(developAnimalizeGeraniummaculatum: Bool) {}
    func destabiliseRiddleOxfordGoldenheather(banquetSeethroughPolyangiumJamesii: CapsicumfrutescensbaccatumTerminsurance) {}
}

extension AppDelegate: LineageLuceActinaria {
    func spookGeneralizedepilepsyPhylumarthropoda() {}
    func pounffCarcharhinusplumbeusFieldgoal() {}
}
