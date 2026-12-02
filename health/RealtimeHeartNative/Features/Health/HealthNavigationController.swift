import UIKit

/// 健康 Tab 专用导航：首页隐藏系统导航栏，二级页显示；二级页随 push 隐藏 TabBar。
/// iOS 26：从隐藏到显示时若带动画，返回键玻璃底板会「散开」；显示栏用无动画，并提前装无底板返回键。
final class HealthNavigationController: AppNavigationController {
    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
        navigationBar.isTranslucent = true
        navigationBar.tintColor = AppColor.text
    }

    override func navigationController(
        _ navigationController: UINavigationController,
        willShow viewController: UIViewController,
        animated: Bool
    ) {
        // 先走基类：同步悬浮 Tab + 转场全程压住系统 TabBar
        super.navigationController(navigationController, willShow: viewController, animated: animated)

        let hideBar = viewController is HealthHomeViewController
            || viewController is HealthTOIPrincipleViewController
        if viewController is HealthMeasuringViewController
            || viewController is HealthMeasureAnalyzingViewController {
            navigationBar.setBackgroundImage(UIImage(), for: .default)
            navigationBar.shadowImage = UIImage()
            navigationBar.isTranslucent = true
        }
        if hideBar {
            setNavigationBarHidden(true, animated: animated)
        } else if isNavigationBarHidden {
            // 露出导航栏不要带动画，避免 Liquid Glass 展开/散开
            setNavigationBarHidden(false, animated: false)
        }
        guard !(viewController is HealthHomeViewController) else { return }
        if !(viewController is HealthTOIPrincipleViewController) {
            Self.installPlainBackButton(on: viewController, target: self, action: #selector(popTop))
        }
        interactivePopGestureRecognizer?.isEnabled = viewControllers.count > 1
        interactivePopGestureRecognizer?.delegate = nil
    }

    /// 自定义 chevron，关掉系统玻璃底板（须在 push 动画开始前装好）
    static func installPlainBackButton(on viewController: UIViewController, target: Any?, action: Selector) {
        if viewController.navigationItem.leftBarButtonItem != nil { return }
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        button.tintColor = AppColor.text
        button.backgroundColor = .clear
        button.frame = CGRect(x: 0, y: 0, width: 32, height: 32)
        button.addTarget(target, action: action, for: .touchUpInside)
        let item = UIBarButtonItem(customView: button)
        if #available(iOS 26.0, *) {
            item.hidesSharedBackground = true
        }
        viewController.navigationItem.leftBarButtonItem = item
        viewController.navigationItem.hidesBackButton = true
    }

    @objc private func popTop() {
        popViewController(animated: true)
    }
}
