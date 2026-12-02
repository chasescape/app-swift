import UIKit

/// 二级页隐藏自定义悬浮 TabBar（优雅相机同款：只做 alpha 动画，不碰布局）
class AppNavigationController: UINavigationController, UINavigationControllerDelegate {
    override func viewDidLoad() {
        super.viewDidLoad()
        if delegate == nil {
            delegate = self
        }
    }

    func navigationController(
        _ navigationController: UINavigationController,
        willShow viewController: UIViewController,
        animated: Bool
    ) {
        syncFloatingTabBar(for: viewController, animated: animated)
        // 转场全程压住系统 TabBar，避免 pop 时原生条与悬浮条叠成双条
        let rootTab = tabBarController as? RootTabBarController
        rootTab?.suppressSystemTabBar()
        transitionCoordinator?.animate(alongsideTransition: { _ in
            rootTab?.suppressSystemTabBar()
        }, completion: { _ in
            rootTab?.suppressSystemTabBar()
            self.syncFloatingTabBar(for: self.topViewController ?? viewController, animated: false)
        })
    }

    func navigationController(
        _ navigationController: UINavigationController,
        didShow viewController: UIViewController,
        animated: Bool
    ) {
        (tabBarController as? RootTabBarController)?.suppressSystemTabBar()
        syncFloatingTabBar(for: viewController, animated: false)
    }

    func syncFloatingTabBar(for viewController: UIViewController, animated: Bool) {
        let isRoot = viewControllers.first === viewController
        (tabBarController as? RootTabBarController)?.setFloatingTabBarHidden(!isRoot, animated: animated)
    }
}
