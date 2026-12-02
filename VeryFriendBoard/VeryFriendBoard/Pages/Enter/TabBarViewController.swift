//
//  TabBarViewController.swift
//  Demo
//
//  Created by xmiles on 10/7/2026.
//
import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

final class TabBarViewController: UITabBarController {
    var initialSelectedIndex = 0
    var initialKeyboardTab: KeyboardTab = .pointRead
    private let floatingTabBarHorizontalInset = adaptView(adapt: 16)
    private let floatingTabBarBottomInset = adaptView(adapt: 8)
    private let floatingTabBarHeight = adaptView(adapt: 58)
    private let floatingTabBarMaxWidth = adaptView(adapt: 343)
    private var hasResolvedReviewPopup = false
    private var isReviewPopupScheduling = false

    private var tabItems: [FloatingTabBar.Item] = []
    private lazy var floatingTabBarView = FloatingTabBar(items: tabItems)

    override var selectedIndex: Int {
        didSet {
            guard !tabItems.isEmpty else { return }
            floatingTabBarView.selectedIndex = selectedIndex
            updateFloatingTabBarVisibility()
        }
    }

    override var selectedViewController: UIViewController? {
        didSet {
            guard !tabItems.isEmpty else { return }
            if let selectedViewController,
               let index = viewControllers?.firstIndex(of: selectedViewController) {
                floatingTabBarView.selectedIndex = index
            }
            updateFloatingTabBarVisibility()
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        // Every entry (trial, keyboard activation, retention, or app launch)
        // must restore the same destination from the saved B-flow preference.
        if FBOnboardingABExperiment.variant == .B, let preference = FBFeaturePreference.saved {
            switch preference {
            case .screenReading:
                initialSelectedIndex = 2
                initialKeyboardTab = .pointRead
            case .loveKeyboard:
                initialSelectedIndex = 0
            }
        }
        delegate = self
        setupViewControllers()
        setupTabBarAppearance()
        setupFloatingTabBar()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        scheduleReviewPopupIfNeeded()
    }

    private func setupViewControllers() {
        tabItems = [
            FloatingTabBar.Item(title: /* AI回复 */ "ID5FCIO/cRQFg/hpq7FkfQ==".qr_decrypt(), imageName: /* huifu */ "wxE0H9M27gD1itb/u9vffA==".qr_decrypt(), selectedImageName: /* huifu_selected */ "t7wcrrIwzvRxg1ktkcLsxQ==".qr_decrypt()),
            FloatingTabBar.Item(title: /* 皮肤 */ "VU98z04TxehwX34RLTZcEw==".qr_decrypt(), imageName: /* pifu */ "84lseuPn4fk2h6T57aspkA==".qr_decrypt(), selectedImageName: /* pifu_selected */ "8wUrqxNn7zJUtJxNQqdK+Q==".qr_decrypt()),
            FloatingTabBar.Item(title: /* 键盘 */ "xTE07gKgdMqkFnDpqIohlw==".qr_decrypt(), imageName: /* jianpan */ "a+ujCBxOMKLhwmAkMaxmag==".qr_decrypt(), selectedImageName: /* jianpan__selected */ "XrPEext/p+rw4d+fApkHAhHjKB4oPuCNNc8sRGAmiLQ=".qr_decrypt()),
            FloatingTabBar.Item(title: /* 我的 */ "8EvXpD3ZrNewWrVYt5lMtA==".qr_decrypt(), imageName: /* wode */ "SALQwfxoQLh9LU1DXRP4fg==".qr_decrypt(), selectedImageName: /* wode__selected */ "LUCaiPJxQV7WVYplHdvi7w==".qr_decrypt())
        ]

        let aiReplyViewController = AIReplyViewController()
        aiReplyViewController.tabBarItem = UITabBarItem(title: tabItems[0].title, image: nil, selectedImage: nil)

        let skinHomeViewController = SkinHomeViewController()
        skinHomeViewController.tabBarItem = UITabBarItem(title: tabItems[1].title, image: nil, selectedImage: nil)

        let keyboardViewController = KeyboardViewController()
        keyboardViewController.initialTab = initialKeyboardTab
        keyboardViewController.tabBarItem = UITabBarItem(title: tabItems[2].title, image: nil, selectedImage: nil)

        let profileViewController = MineViewController()
        profileViewController.tabBarItem = UITabBarItem(title: tabItems[3].title, image: nil, selectedImage: nil)

        let nav1 = UINavigationController(rootViewController: aiReplyViewController)
        let nav2 = UINavigationController(rootViewController: skinHomeViewController)
        let nav3 = UINavigationController(rootViewController: keyboardViewController)
        let nav4 = UINavigationController(rootViewController: profileViewController)
        [nav1, nav2, nav3, nav4].forEach {
            $0.delegate = self
            $0.navigationBar.isHidden = true
        }

        viewControllers = [nav1, nav2, nav3, nav4]
        selectedIndex = initialSelectedIndex
    }

    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = .clear
        appearance.shadowColor = .clear
        appearance.backgroundEffect = nil

        let normalAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(hex: /* 999999 */ "NygNAhCXYBb5ghOfJv9v7w==".qr_decrypt()),
            .font: UIFont.systemFont(ofSize: adaptView(adapt: 10), weight: .medium)
        ]
        let selectedAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt()),
            .font: UIFont.systemFont(ofSize: adaptView(adapt: 10), weight: .medium)
        ]

        [appearance.stackedLayoutAppearance,
         appearance.inlineLayoutAppearance,
         appearance.compactInlineLayoutAppearance].forEach { itemAppearance in
            itemAppearance.normal.iconColor = nil
            itemAppearance.selected.iconColor = nil
            itemAppearance.normal.titleTextAttributes = normalAttributes
            itemAppearance.selected.titleTextAttributes = selectedAttributes
            itemAppearance.normal.titlePositionAdjustment = .zero
            itemAppearance.selected.titlePositionAdjustment = .zero
        }

        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }

        tabBar.backgroundImage = UIImage()
        tabBar.shadowImage = UIImage()
        tabBar.backgroundColor = .clear
        tabBar.barTintColor = .clear
        tabBar.isHidden = true
        tabBar.isTranslucent = true
        tabBar.itemPositioning = .fill
        tabBar.clipsToBounds = false
    }

    private func setupFloatingTabBar() {
        guard floatingTabBarView.superview == nil else { return }
        floatingTabBarView.onSelect = { [weak self] index in
            self?.selectedIndex = index
        }
        view.addSubview(floatingTabBarView)
        floatingTabBarView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(floatingTabBarMaxWidth)
            make.leading.greaterThanOrEqualToSuperview().offset(floatingTabBarHorizontalInset)
            make.trailing.lessThanOrEqualToSuperview().inset(floatingTabBarHorizontalInset)
            make.height.equalTo(floatingTabBarHeight)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).inset(floatingTabBarBottomInset)
        }
        view.bringSubviewToFront(floatingTabBarView)
    }

    private func updateFloatingTabBarVisibility() {

        tabBar.isHidden = true

        let shouldHide: Bool
        if let nav = selectedViewController as? UINavigationController {
            shouldHide = nav.viewControllers.count > 1 || nav.topViewController?.hidesBottomBarWhenPushed == true
        } else {
            shouldHide = selectedViewController?.hidesBottomBarWhenPushed == true
        }

        floatingTabBarView.isHidden = shouldHide
    }

    private func scheduleReviewPopupIfNeeded() {
        guard !hasResolvedReviewPopup,
              !isReviewPopupScheduling,
              !FBReviewPopupState.hasRequestedRemoteConfig(),
              !FBReviewPopupState.hasCompletedReview() else { return }

        isReviewPopupScheduling = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { [weak self] in
            guard let self, self.viewIfLoaded?.window != nil else {
                self?.isReviewPopupScheduling = false
                return
            }

            Task { @MainActor [weak self] in
                guard let self else { return }

                FBReviewPopupState.markRemoteConfigRequested()

                let remoteConfig = await imposePropitiationMull(
                    chaperonPomadeTrackball: "MARK"
                )
                let shouldDisplay = FBReviewPopupState.shouldDisplay(from: remoteConfig)
                switch FBReviewPopupPresenter.maybePresent(on: self, display: shouldDisplay) {
                case .presented, .skipped:
                    self.hasResolvedReviewPopup = true
                case .deferred, .configUnavailable:
                    self.isReviewPopupScheduling = false
                }
            }
        }
    }
}

extension TabBarViewController: UITabBarControllerDelegate, UINavigationControllerDelegate {
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        floatingTabBarView.selectedIndex = tabBarController.selectedIndex
        updateFloatingTabBarVisibility()
    }

    func navigationController(_ navigationController: UINavigationController, willShow viewController: UIViewController, animated: Bool) {
        updateFloatingTabBarVisibility()
    }

    func navigationController(_ navigationController: UINavigationController, didShow viewController: UIViewController, animated: Bool) {
        updateFloatingTabBarVisibility()
    }
}

private final class FloatingTabBar: UIView {
    struct Item {
        let title: String
        let imageName: String
        let selectedImageName: String
    }

    var onSelect: ((Int) -> Void)?
    var selectedIndex: Int = 0 {
        didSet {
            updateSelection()
        }
    }

    private let normalIconSize = CGSize(width: adaptView(adapt: 28), height: adaptView(adapt: 28))
    private let selectedIconSize = CGSize(width: adaptView(adapt: 54), height: adaptView(adapt: 54))
    private let normalIconTopOffset: CGFloat = adaptView(adapt: 8)
    private let selectedIconTopOffset: CGFloat = adaptView(adapt: -5)
    private let titleTopOffset: CGFloat = adaptView(adapt: 36)

    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.alignment = .fill
        return stack
    }()

    private let items: [Item]
    private var itemViews: [UIControl] = []
    private var iconViews: [UIImageView] = []
    private var titleLabels: [UILabel] = []

    init(items: [Item]) {
        self.items = items
        super.init(frame: .zero)
        setupView()
        setupItems()
    }

    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: adaptView(adapt: 343), height: adaptView(adapt: 58))
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.height / 2
        layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: bounds.height / 2).cgPath
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        let touchBounds = bounds.insetBy(dx: 0, dy: min(0, selectedIconTopOffset))
        return touchBounds.contains(point)
    }

    private func setupView() {
        backgroundColor = .white
        clipsToBounds = false
        layer.masksToBounds = false
        layer.shadowColor = UIColor(red: 16 / 255, green: 24 / 255, blue: 40 / 255, alpha: 1).cgColor
        layer.shadowOpacity = 0.1
        layer.shadowOffset = CGSize(width: 0, height: 8)
        layer.shadowRadius = 16

        addSubview(stackView)
        stackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupItems() {
        items.enumerated().forEach { index, item in
            let itemView = UIControl()
            itemView.tag = index
            itemView.clipsToBounds = false
            itemView.addTarget(self, action: #selector(handleTap(_:)), for: .touchUpInside)

            let iconView = UIImageView()
            iconView.contentMode = .scaleAspectFit
            iconView.isUserInteractionEnabled = false

            let titleLabel = UILabel()
            titleLabel.font = UIFont.systemFont(ofSize: adaptView(adapt: 10), weight: .medium)
            titleLabel.text = item.title
            titleLabel.textAlignment = .center
            titleLabel.isUserInteractionEnabled = false

            itemView.addSubview(iconView)
            itemView.addSubview(titleLabel)
            stackView.addArrangedSubview(itemView)

            iconView.snp.makeConstraints { make in
                make.top.equalToSuperview().offset(normalIconTopOffset)
                make.centerX.equalToSuperview()
                make.size.equalTo(normalIconSize)
            }

            titleLabel.snp.makeConstraints { make in
                make.top.equalToSuperview().offset(titleTopOffset)
                make.leading.trailing.equalToSuperview()
                make.bottom.lessThanOrEqualToSuperview().inset(adaptView(adapt: 4))
            }

            itemViews.append(itemView)
            iconViews.append(iconView)
            titleLabels.append(titleLabel)
        }

        updateSelection()
    }

    private func updateSelection() {
        guard itemViews.count == items.count else { return }

        for (index, item) in items.enumerated() {
            let isSelected = index == selectedIndex
            iconViews[index].image = UIImage(named: isSelected ? item.selectedImageName : item.imageName)
            if isSelected {
                applySelectedLayout(to: iconViews[index])
            } else {
                iconViews[index].snp.remakeConstraints { make in
                    make.top.equalToSuperview().offset(normalIconTopOffset)
                    make.centerX.equalToSuperview()
                    make.size.equalTo(normalIconSize)
                }
            }
            titleLabels[index].textColor = isSelected ? UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt()) : UIColor(hex: /* 999999 */ "NygNAhCXYBb5ghOfJv9v7w==".qr_decrypt())
        }
    }

    private func applySelectedLayout(to iconView: UIImageView) {
        iconView.snp.remakeConstraints { make in
            make.top.equalToSuperview().offset(selectedIconTopOffset)
            make.centerX.equalToSuperview()
            make.size.equalTo(selectedIconSize)
        }
    }

    @objc
    private func handleTap(_ sender: UIControl) {
        guard sender.tag != selectedIndex else { return }
        selectedIndex = sender.tag
        onSelect?(sender.tag)
    }
}
