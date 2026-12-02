import UIKit

class ThemedViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(applyTheme), name: .themeDidChange, object: nil)
        applyTheme()
    }

    @objc func applyTheme() {
        view.backgroundColor = AppTheme.current.background
        setNeedsStatusBarAppearanceUpdate()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { AppTheme.current == .dark ? .lightContent : .darkContent }
}

final class MainTabBarController: UITabBarController {
    private var lastAppliedTheme: AppTheme?

    override func viewDidLoad() {
        super.viewDidLoad()
        configureTabs()
        NotificationCenter.default.addObserver(self, selector: #selector(applyTheme), name: .themeDidChange, object: nil)
        applyTheme()
    }

    private func configureTabs(selectedIndex: Int = 0) {
        viewControllers = [
            wrap(HomeViewController(), "首页", "house", "house.fill"),
            wrap(DiscoverViewController(), "发现", "safari", "safari.fill"),
            wrap(ProgressViewController(), "进度", "doc.text", "doc.text.fill"),
            wrap(ProfileViewController(), "我的", "person", "person.fill")
        ]
        self.selectedIndex = selectedIndex
        // Preload every root view so the first tab switch never exposes the
        // navigation controller's default white background for one frame.
        viewControllers?.forEach { controller in
            controller.view.backgroundColor = AppTheme.current.background
            if let navigation = controller as? UINavigationController {
                navigation.view.backgroundColor = AppTheme.current.background
                navigation.topViewController?.loadViewIfNeeded()
            }
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateSelectionIndicator()
    }

    private func wrap(_ controller: UIViewController, _ title: String, _ image: String, _ selected: String) -> UIViewController {
        let nav = UINavigationController(rootViewController: controller)
        nav.view.backgroundColor = AppTheme.current.background
        nav.setNavigationBarHidden(true, animated: false)
        nav.tabBarItem = UITabBarItem(title: title, image: UIImage(systemName: image), selectedImage: UIImage(systemName: selected))
        return nav
    }

    @objc private func applyTheme() {
        let theme = AppTheme.current
        let previousTheme = lastAppliedTheme
        lastAppliedTheme = theme
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = theme == .dark ? .white : .nhBlack
        appearance.shadowColor = .clear
        let normal = theme == .dark ? UIColor.nhBlack.withAlphaComponent(0.72) : UIColor.white.withAlphaComponent(0.72)
        let selected = theme == .dark ? UIColor.white : UIColor.nhBlack
        appearance.stackedLayoutAppearance.normal.iconColor = normal
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: normal, .font: UIFont.systemFont(ofSize: 10, weight: .medium)]
        appearance.stackedLayoutAppearance.selected.iconColor = selected
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: selected, .font: UIFont.systemFont(ofSize: 10, weight: .semibold)]
        appearance.stackedLayoutAppearance.normal.titlePositionAdjustment = UIOffset(horizontal: 0, vertical: 1)
        appearance.stackedLayoutAppearance.selected.titlePositionAdjustment = UIOffset(horizontal: 0, vertical: 1)
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        tabBar.tintColor = selected
        tabBar.unselectedItemTintColor = normal
        tabBar.itemPositioning = .fill
        tabBar.isTranslucent = true
        tabBar.layer.cornerRadius = 24
        tabBar.layer.cornerCurve = .continuous
        tabBar.layer.masksToBounds = true
        tabBar.layer.borderWidth = 0
        updateSelectionIndicator()
        if let previousTheme, previousTheme != theme {
            let currentIndex = selectedIndex
            configureTabs(selectedIndex: currentIndex)
        }
    }

    private func updateSelectionIndicator() {
        guard let count = tabBar.items?.count, count > 0, tabBar.bounds.width > 0 else { return }
        let color: UIColor = AppTheme.current == .dark ? .nhBlack : .white
        let itemWidth = tabBar.bounds.width / CGFloat(count)
        let indicatorSize = CGSize(width: max(56, itemWidth - 18), height: 48)
        let renderer = UIGraphicsImageRenderer(size: indicatorSize)
        let image = renderer.image { context in
            color.setFill()
            UIBezierPath(roundedRect: CGRect(origin: .zero, size: indicatorSize), cornerRadius: 24).fill()
        }
        tabBar.selectionIndicatorImage = image.resizableImage(withCapInsets: UIEdgeInsets(top: 23, left: 27, bottom: 23, right: 27))
    }
}
