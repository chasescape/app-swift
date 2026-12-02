import UIKit


//这个类处理开屏和插屏的展示逻辑

final class PASplashCoordinator: NSObject {
    private var coldSplashLoader:PAGMLoader?
    private enum ColdSplashState {
        case idle, loading, showing, finished
    }
    private var coldSplashState: ColdSplashState = .idle
    private var coldSplashTimeout: DispatchWorkItem?
    private enum HotSplashState {
        case idle, loading, ready, showing
    }
    private var hotSplashState: HotSplashState = .idle
    private var hotSplashLoader: PAGMLoader?
    private var shouldShowHotSplash = false
    private var hotSplashFailedForEntry = false

    private var coldCompletion: (() -> Void)?
    private let hasEnteredKey = "pa_hasEnteredForLaunchInterstitial"
    private var entryInterstitialLoader: PAGMLoader?
    private var entryInterstitialShowing = false
    private var entryInterstitialReady = false
    private weak var visibleHome: UIViewController?

    override init() {
        super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(pa_enterBackground(_:)), name: UIApplication.didEnterBackgroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(pa_enterForeground(_:)), name: UIApplication.willEnterForegroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(pa_didBecomeActive(_:)), name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    func pa_startColdSplash(completion: @escaping () -> Void) {
        guard coldSplashState == .idle else { return }
        coldCompletion = completion
        guard let rootViewController = PARuntimeContext.pa_appWindow?.rootViewController else {
            pa_finishColdSplash()
            return
        }

        let loader = PAGMLoader(placementID: PAConfiguration.GMAdCode.coldSplash.code, adType: .splash, presentingController: rootViewController)
        coldSplashLoader = loader
        coldSplashState = .loading

        let timeout = DispatchWorkItem { [weak self] in
            guard let self = self, self.coldSplashState == .loading else { return }
            self.pa_finishColdSplash()
        }
        coldSplashTimeout = timeout
        DispatchQueue.main.asyncAfter(deadline: .now() + 10, execute: timeout)

        loader.onLoadSuccess = { [weak self] _ in
            DispatchQueue.main.async {
                guard let self = self, self.coldSplashState == .loading else { return }
                self.coldSplashState = .showing
                self.coldSplashTimeout?.cancel()
                self.coldSplashTimeout = nil
                self.coldSplashLoader?.showAd()
            }
        }
        loader.onLoadError = { [weak self] _, _ in
            DispatchQueue.main.async {
                guard let self = self, self.coldSplashState == .loading else { return }
                self.pa_finishColdSplash()
            }
        }
        loader.onShowError = { [weak self] _ in
            DispatchQueue.main.async { self?.pa_finishColdSplash() }
        }
        loader.onComplete = { [weak self] _ in
            DispatchQueue.main.async {
                guard let self = self, self.coldSplashState == .showing else { return }
                self.pa_finishColdSplash()
            }
        }
        loader.loadAd()
    }

    private func pa_finishColdSplash() {
        guard coldSplashState != .finished else { return }
        coldSplashState = .finished
        coldSplashTimeout?.cancel()
        coldSplashTimeout = nil
        coldSplashLoader = nil
        let completion = coldCompletion
        coldCompletion = nil
        let hasEntered = UserDefaults.standard.bool(forKey: hasEnteredKey)
            || DependencyContainer.shared.userPreference.classification != nil
        UserDefaults.standard.set(true, forKey: hasEnteredKey)
        completion?()
        pa_cacheHotSplash()
        if hasEntered {
            pa_loadEntryInterstitial()
        }
    }

    //进入后台
    @objc private func pa_enterBackground(_ notification: Notification){
        shouldShowHotSplash = false
        hotSplashFailedForEntry = false
        if !entryInterstitialShowing {
            entryInterstitialLoader = nil
            entryInterstitialReady = false
        }
    }

    //进入前台
    @objc private func pa_enterForeground(_ notification: Notification){
        guard coldSplashState == .finished, hotSplashState != .showing else { return }
        shouldShowHotSplash = true
    }

    @objc private func pa_didBecomeActive(_ notification: Notification) {
        if !shouldShowHotSplash {
            pa_showEntryInterstitialIfReady()
        }
        guard shouldShowHotSplash else { return }
        if hotSplashFailedForEntry {
            shouldShowHotSplash = false
            hotSplashFailedForEntry = false
            pa_loadEntryInterstitial()
            return
        }
        if hotSplashState == .idle {
            pa_cacheHotSplash()
        } else {
            pa_showHotSplashIfReady()
        }
    }

    private func pa_cacheHotSplash() {
        guard coldSplashState == .finished, hotSplashState == .idle else { return }
        let loader = PAGMLoader(
            placementID: PAConfiguration.GMAdCode.hotSplash.code,
            adType: .splash,
            presentingController: nil
        )
        hotSplashLoader = loader
        hotSplashState = .loading

        loader.onLoadSuccess = { [weak self] loader in
            DispatchQueue.main.async {
                guard let self = self, let loader = loader,
                      self.hotSplashLoader === loader, self.hotSplashState == .loading else { return }
                self.hotSplashState = .ready
                self.pa_showHotSplashIfReady()
            }
        }
        loader.onLoadError = { [weak self] loader, _ in
            DispatchQueue.main.async {
                guard let self = self, let loader = loader,
                      self.hotSplashLoader === loader, self.hotSplashState == .loading else { return }
                self.hotSplashLoader = nil
                self.hotSplashState = .idle
                if self.shouldShowHotSplash {
                    if UIApplication.shared.applicationState == .active {
                        self.shouldShowHotSplash = false
                        self.pa_loadEntryInterstitial()
                    } else {
                        self.hotSplashFailedForEntry = true
                    }
                }
            }
        }
        loader.onShowError = { [weak self] loader in
            DispatchQueue.main.async {
                self?.pa_finishHotSplash(loader)
            }
        }
        loader.onComplete = { [weak self] loader in
            DispatchQueue.main.async {
                self?.pa_finishHotSplash(loader)
            }
        }
        loader.loadAd()
    }

    private func pa_showHotSplashIfReady() {
        guard shouldShowHotSplash, hotSplashState == .ready,
              UIApplication.shared.applicationState == .active,
              let rootViewController = PARuntimeContext.pa_appWindow?.rootViewController,
              let loader = hotSplashLoader else { return }
        shouldShowHotSplash = false
        hotSplashState = .showing
        loader.showAd(from: rootViewController)
    }

    private func pa_finishHotSplash(_ loader: PAGMLoader?) {
        guard let loader = loader, hotSplashLoader === loader,
              hotSplashState == .showing || hotSplashState == .ready || hotSplashState == .loading else { return }
        let wasShowing = hotSplashState == .showing
        let shouldEnter = wasShowing || shouldShowHotSplash
        hotSplashLoader = nil
        hotSplashState = .idle
        shouldShowHotSplash = false
        if wasShowing {
            pa_cacheHotSplash()
        }
        if shouldEnter, UIApplication.shared.applicationState == .active {
            pa_loadEntryInterstitial()
        }
    }

    private func pa_loadEntryInterstitial() {
        guard UserDefaults.standard.bool(forKey: hasEnteredKey),
              UIApplication.shared.applicationState == .active,
              entryInterstitialLoader == nil else { return }
        let loader = PAGMLoader(
            placementID: PAConfiguration.GMAdCode.interstitial_main.code,
            adType: .interstitial,
            presentingController: nil
        )
        entryInterstitialLoader = loader
        loader.onLoadSuccess = { [weak self] loader in
            DispatchQueue.main.async {
                guard let self = self, let loader = loader,
                      self.entryInterstitialLoader === loader, !self.entryInterstitialShowing else { return }
                self.entryInterstitialReady = true
                self.pa_showEntryInterstitialIfReady()
            }
        }
        loader.onLoadError = { [weak self] loader, _ in
            DispatchQueue.main.async {
                guard let self = self, !self.entryInterstitialShowing else { return }
                self.pa_finishEntryInterstitial(loader)
            }
        }
        loader.onShowError = { [weak self] loader in
            DispatchQueue.main.async { self?.pa_finishEntryInterstitial(loader) }
        }
        loader.onComplete = { [weak self] loader in
            DispatchQueue.main.async { self?.pa_finishEntryInterstitial(loader) }
        }
        loader.loadAd()
    }

    private func pa_finishEntryInterstitial(_ loader: PAGMLoader?) {
        guard let loader = loader, entryInterstitialLoader === loader else { return }
        entryInterstitialLoader = nil
        entryInterstitialReady = false
        entryInterstitialShowing = false
    }

    private func pa_showEntryInterstitialIfReady() {
        guard entryInterstitialReady, !shouldShowHotSplash, hotSplashState != .showing,
              !entryInterstitialShowing,
              UIApplication.shared.applicationState == .active,
              let loader = entryInterstitialLoader,
              let window = PARuntimeContext.pa_appWindow,
              let navigationController = window.rootViewController as? UINavigationController,
              let home = visibleHome, navigationController.visibleViewController === home,
              home.viewIfLoaded?.window === window,
              navigationController.presentedViewController == nil,
              home.presentedViewController == nil else { return }
        entryInterstitialReady = false
        entryInterstitialShowing = true
        loader.showAd(from: navigationController)
    }

    func pa_homeDidAppear(_ viewController: UIViewController) {
        visibleHome = viewController
        pa_showEntryInterstitialIfReady()
    }

    func pa_homeWillDisappear(_ viewController: UIViewController) {
        if visibleHome === viewController {
            visibleHome = nil
        }
    }
}
