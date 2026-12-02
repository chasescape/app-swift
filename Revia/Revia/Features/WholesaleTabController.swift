import UIKit
import SnapKit

final class WholesaleTabController: UITabBarController, UINavigationControllerDelegate {
    private let dock = UIView()
    private let buttons = UIStackView()
    private var token: NSObjectProtocol?
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        #if REVIA_COMMERCE
        let roots: [UIViewController] = [CatalogController(isHome: true), CatalogController(isHome: false), CartController(), InboxController(), ProfileController()]
        #else
        let roots: [UIViewController] = [CatalogController(isHome: true), CatalogController(isHome: false), FavoritesController(), ProfileController()]
        #endif
        viewControllers = roots.map { root in
            let nav = UINavigationController(rootViewController: root)
            nav.delegate = self
            nav.navigationBar.tintColor = Palette.ink
            let appearance = UINavigationBarAppearance(); appearance.configureWithOpaqueBackground(); appearance.backgroundColor = .white; appearance.shadowColor = .clear; appearance.titleTextAttributes = [.foregroundColor: Palette.ink]
            nav.navigationBar.standardAppearance = appearance; nav.navigationBar.scrollEdgeAppearance = appearance
            return nav
        }
        if #available(iOS 18.0, *) {
            mode = .tabBar
            setTabBarHidden(true, animated: false)
        } else {
            tabBar.isHidden = true
        }
        let a = UIAdapter(size: view.bounds.size)
        dock.backgroundColor = .white; dock.layer.cornerRadius = a.s(29); dock.layer.borderColor = Palette.border.cgColor; dock.layer.borderWidth = 0.5
        dock.layer.shadowColor = Palette.ink.cgColor; dock.layer.shadowOpacity = 0.06; dock.layer.shadowRadius = a.s(16); dock.layer.shadowOffset = CGSize(width: 0, height: 4)
        view.addSubview(dock)
        dock.snp.makeConstraints { $0.leading.trailing.equalToSuperview().inset(a.w(14)); $0.bottom.equalTo(view.safeAreaLayoutGuide).offset(-a.h(4)); $0.height.equalTo(max(65, a.h(69))) }
        buttons.axis = .horizontal; buttons.distribution = .fillEqually; buttons.alignment = .center
        dock.addSubview(buttons); buttons.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 0, left: a.w(6), bottom: 0, right: a.w(6))) }
        token = NotificationCenter.default.addObserver(forName: WholesaleStore.changed, object: nil, queue: .main) { [weak self] _ in self?.refreshDock() }
        refreshDock()
    }
    deinit { if let token = token { NotificationCenter.default.removeObserver(token) } }
    func select(_ index: Int) { selectedIndex = index; (selectedViewController as? UINavigationController)?.popToRootViewController(animated: false); refreshDock(); dock.isHidden = false }
    func refreshDock() {
        guard isViewLoaded else { return }
        let a = UIAdapter(size: view.bounds.size)
        buttons.arrangedSubviews.forEach { $0.removeFromSuperview() }
        #if REVIA_COMMERCE
        let titles = ["首页", "找货", "进货单", "消息", "我的"]
        let symbols = ["house", "magnifyingglass", "basket", "bubble.left", "person"]
        #else
        let titles = ["首页", "找货", "收藏", "我的"]
        let symbols = ["house", "magnifyingglass", "heart", "person"]
        #endif
        for index in titles.indices {
            let button = ActionButton(action: { [weak self] in self?.select(index) }); button.accessibilityLabel = titles[index]
            let stack = column(spacing: a.h(6)); stack.alignment = .center; stack.isUserInteractionEnabled = false
            #if REVIA_COMMERCE
            let isFeatured = index == 2
            #else
            let isFeatured = false
            #endif
            let mark = surface(a, color: isFeatured ? Palette.brand : index == selectedIndex ? Palette.soft : .clear, radius: isFeatured ? 24 : 10)
            let image = icon(symbols[index], adapter: a, size: isFeatured ? 23 : 20, color: isFeatured ? .white : index == selectedIndex ? Palette.pressed : Palette.secondary)
            mark.addSubview(image); image.snp.makeConstraints { $0.center.equalToSuperview() }
            mark.snp.makeConstraints { $0.size.equalTo(a.s(isFeatured ? 47 : 28)) }
            stack.addArrangedSubview(mark); stack.addArrangedSubview(label(titles[index], 9, a, color: index == selectedIndex ? Palette.pressed : Palette.secondary))
            button.addSubview(stack); stack.snp.makeConstraints { $0.centerX.equalToSuperview(); $0.bottom.equalToSuperview().offset(-a.h(9)); $0.top.greaterThanOrEqualToSuperview().offset(isFeatured ? -a.h(13) : 0) }
            button.snp.makeConstraints { $0.height.equalTo(a.h(69)) }
            if isFeatured {
                mark.layer.borderColor = UIColor.white.cgColor; mark.layer.borderWidth = 4

            }
            buttons.addArrangedSubview(button)
        }
    }
    func navigationController(_ navigationController: UINavigationController, willShow viewController: UIViewController, animated: Bool) {
        let root = navigationController.viewControllers.first === viewController
        navigationController.setNavigationBarHidden(root, animated: animated)
        dock.isHidden = !root
        if root { view.bringSubviewToFront(dock); refreshDock() }
    }
}
