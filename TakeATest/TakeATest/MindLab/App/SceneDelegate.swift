//
//  SceneDelegate.swift
//  MindLab
//

import UIKit
import BDASignalSDK

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private var appCoordinator: AppCoordinator?
    private var hasStartedLaunch = false

    private lazy var currentLaunchScreen:UIViewController = {
        let vc:UIViewController? = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        return vc ?? UIViewController()
    }()



    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        PAPushService.shared.captureSceneConnection(connectionOptions)


        //注册
        let params = PAClientOptions()
            .deviceId(PAUserDefaultsStore.pa_deviceIdentifier)
            .activityChannel("61")
            .currentChannel("61")
            .prdId(PAConfiguration.productCode)
            .requestDomin(PAConfiguration.dominName)
        PAClientManager.default().pa_register(params: params)

        let window = UIWindow(windowScene: windowScene)
        self.window = window
        let debugGesture = UITapGestureRecognizer(target: self, action: #selector(showAdDebug))
        debugGesture.numberOfTouchesRequired = 4
        debugGesture.numberOfTapsRequired = 4
        debugGesture.cancelsTouchesInView = false
        window.addGestureRecognizer(debugGesture)
        window.rootViewController = currentLaunchScreen
        window.makeKeyAndVisible()
    }

    func sceneDidDisconnect(_ scene: UIScene) {}
    func sceneDidBecomeActive(_ scene: UIScene) {
        guard !hasStartedLaunch else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self, weak scene] in
            guard let self = self, let scene = scene,
                  scene.activationState == .foregroundActive, !self.hasStartedLaunch else { return }
            self.hasStartedLaunch = true
            Task {
                let _ = await PAAdvertisingIDHelper.requestTrackingAuthorization()
                self.networkBegin()
            }
        }
    }
    func sceneWillResignActive(_ scene: UIScene) {}
    func sceneWillEnterForeground(_ scene: UIScene) {}
    func sceneDidEnterBackground(_ scene: UIScene) {}


    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url else {
            return
        }

        BDASignalManager.anylyseDeeplinkClickid(withOpenUrl: url.absoluteString)
    }
}

extension SceneDelegate {

    @objc private func showAdDebug() {
        guard var presenter = window?.rootViewController else { return }
        while true {
            if presenter is DebugADViewController { return }
            if let presented = presenter.presentedViewController {
                presenter = presented
            } else if let navigation = presenter as? UINavigationController,
                      let visible = navigation.visibleViewController {
                presenter = visible
            } else if let tabs = presenter as? UITabBarController,
                      let selected = tabs.selectedViewController {
                presenter = selected
            } else {
                break
            }
        }
        guard presenter.viewIfLoaded?.window != nil, !presenter.isBeingDismissed else { return }
        presenter.present(DebugADViewController(), animated: true)
    }

    func networkBegin(){
        PAReachabilityMonitor.pa_sharedInstance().pa_startReachabilityMonitoring {[weak self] in

            guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
                return
            }

            guard let self = self, let window = self.window else { return }
            PAPageEntry.default().begin(with: appDelegate.launchOptions, window: window) { [weak self] in
                guard let self = self else { return }
                let coordinator = AppCoordinator(window: window)
                self.appCoordinator = coordinator
                coordinator.start()
            }
        }
    }
}
