import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    #if REVIA_COMMERCE
    private var shipmentTimer: Timer?
    #endif

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        window.overrideUserInterfaceStyle = .light
        window.rootViewController = WholesaleTabController()
        self.window = window
        window.makeKeyAndVisible()
    }
    #if REVIA_COMMERCE
    func sceneDidBecomeActive(_ scene: UIScene) {
        // Observe existing payments only; opening the app never initiates a purchase.
        _ = LocalInAppPurchase.shared
        WholesaleStore.shared.refreshShipmentStatuses()
        shipmentTimer?.invalidate()
        shipmentTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { _ in
            WholesaleStore.shared.refreshShipmentStatuses()
        }
    }
    func sceneWillResignActive(_ scene: UIScene) {
        shipmentTimer?.invalidate(); shipmentTimer = nil
    }
    #endif

}
