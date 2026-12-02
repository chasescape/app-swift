import UIKit
import SnapKit

private final class TabBarButton: UIControl {
    private let contentView = UIView()
    private let iconView = UIImageView()
    private let textLabel = UILabel()
    private var contentWidthConstraint: NSLayoutConstraint!
    private var titleWidthConstraint: NSLayoutConstraint!
    private var showsTitle = false

    init(symbol: String, title: String) {
        super.init(frame: .zero)

        iconView.image = .symbol(symbol, size: 17, weight: .medium)
        iconView.contentMode = .scaleAspectFit
        textLabel.text = title
        textLabel.useAppFont(AppTheme.Typography.captionStrong)
        textLabel.numberOfLines = 1
        textLabel.alpha = 0
        textLabel.clipsToBounds = true

        addSubview(contentView)
        contentView.addSubview(iconView)
        contentView.addSubview(textLabel)
        contentView.translatesAutoresizingMaskIntoConstraints = false
        iconView.translatesAutoresizingMaskIntoConstraints = false
        textLabel.translatesAutoresizingMaskIntoConstraints = false

        contentWidthConstraint = contentView.widthAnchor.constraint(equalToConstant: 22)
        titleWidthConstraint = textLabel.widthAnchor.constraint(equalToConstant: 0)
        NSLayoutConstraint.activate([
            contentView.centerXAnchor.constraint(equalTo: centerXAnchor),
            contentView.centerYAnchor.constraint(equalTo: centerYAnchor),
            contentView.heightAnchor.constraint(equalToConstant: 24),
            contentWidthConstraint,
            iconView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            iconView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 22),
            iconView.heightAnchor.constraint(equalToConstant: 22),
            textLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 5),
            textLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            titleWidthConstraint
        ])

        accessibilityLabel = title
        isAccessibilityElement = true
        accessibilityTraits = .button
        accessibilityIdentifier = "tab-\(title)"
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func prepareSelection(_ selected: Bool) {
        showsTitle = selected
        let titleWidth = selected ? ceil(textLabel.intrinsicContentSize.width) : 0
        titleWidthConstraint.constant = titleWidth
        contentWidthConstraint.constant = 22 + (selected ? 5 + titleWidth : 0)
        accessibilityTraits = selected ? [.button, .selected] : .button
    }

    func applySelectionAppearance() {
        textLabel.alpha = showsTitle ? 1 : 0
        iconView.tintColor = showsTitle ? AppTheme.cream : AppTheme.muted
        textLabel.textColor = showsTitle ? AppTheme.cream : AppTheme.muted
        alpha = showsTitle ? 1 : 0.7
    }
}

final class MainTabBarController: UIViewController {
    private let contentView = UIView()
    private let bar = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialLight))
    private let glassIndicator = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialLight))
    private let stack = UIStackView()
    private var buttons: [TabBarButton] = []
    private var currentController: UIViewController?
    private var hasPositionedIndicator = false
    private(set) var selectedIndex = 0

    private lazy var controllers: [UIViewController] = [
        navigation(HomeViewController()),
        navigation(CategoryViewController()),
        navigation(SearchViewController()),
        navigation(FavoritesViewController()),
        navigation(ProfileViewController())
    ]

    override var childForStatusBarStyle: UIViewController? { currentController }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.background
        buildLayout()
        selectTab(0)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        // The initial selection is configured before the tab bar has a real frame.
        // Only enable movement animations after that first layout pass so the first
        // tap starts from the visible indicator position instead of a zero-sized one.
        guard !hasPositionedIndicator else { return }
        view.layoutIfNeeded()
        hasPositionedIndicator = true
    }

    private func navigation(_ root: UIViewController) -> UINavigationController {
        let navigation = UINavigationController(rootViewController: root)
        navigation.setNavigationBarHidden(true, animated: false)
        navigation.view.backgroundColor = AppTheme.background
        return navigation
    }

    private func buildLayout() {
        view.addSubview(contentView)
        contentView.snp.makeConstraints { $0.edges.equalToSuperview() }

        bar.backgroundColor = UIColor.white.withAlphaComponent(0.44)
        bar.layer.cornerRadius = 29
        bar.layer.cornerCurve = .continuous
        bar.layer.borderWidth = 0.7
        bar.layer.borderColor = UIColor.white.withAlphaComponent(0.82).cgColor
        bar.clipsToBounds = true
        view.addSubview(bar)
        bar.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.width.equalTo(308).priority(.high)
            $0.leading.greaterThanOrEqualTo(view.safeAreaLayoutGuide).offset(14)
            $0.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-14)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(10)
            $0.height.equalTo(60)
        }

        glassIndicator.backgroundColor = UIColor(hex: 0xE7CA8B, alpha: 0.36)
        glassIndicator.layer.cornerRadius = 25
        glassIndicator.layer.cornerCurve = .continuous
        glassIndicator.layer.borderWidth = 0
        glassIndicator.clipsToBounds = true
        glassIndicator.isUserInteractionEnabled = false
        bar.contentView.addSubview(glassIndicator)

        stack.axis = .horizontal
        stack.alignment = .fill
        stack.distribution = .fill
        stack.spacing = 4
        bar.contentView.addSubview(stack)
        stack.snp.makeConstraints { $0.center.equalToSuperview(); $0.top.bottom.equalToSuperview().inset(6) }

        glassIndicator.snp.makeConstraints {
            $0.top.bottom.equalToSuperview().inset(5)
            $0.width.equalTo(92)
            $0.centerX.equalToSuperview().offset(-104)
        }

        let items = [("house", "首页"), ("square.grid.2x2", "分类"), ("magnifyingglass", "搜索"), ("heart", "收藏"), ("person", "我的")]
        for (index, item) in items.enumerated() {
            let button = TabBarButton(symbol: item.0, title: item.1)
            button.tag = index
            button.prepareSelection(index == 0)
            button.applySelectionAppearance()
            button.addTarget(self, action: #selector(tabPressed(_:)), for: .touchUpInside)
            button.snp.makeConstraints { $0.width.equalTo(index == 0 ? 92 : 46) }
            stack.addArrangedSubview(button)
            buttons.append(button)
        }

        let barTap = UITapGestureRecognizer(target: self, action: #selector(barPressed(_:)))
        barTap.cancelsTouchesInView = false
        bar.addGestureRecognizer(barTap)
    }

    func selectTab(_ index: Int) {
        guard controllers.indices.contains(index), index != selectedIndex || currentController == nil else { return }
        currentController?.willMove(toParent: nil)
        currentController?.view.removeFromSuperview()
        currentController?.removeFromParent()

        let controller = controllers[index]
        addChild(controller)
        contentView.addSubview(controller.view)
        controller.view.snp.makeConstraints { $0.edges.equalToSuperview() }
        controller.didMove(toParent: self)
        currentController = controller
        selectedIndex = index
        updateButtons()
    }

    func openCategory(_ category: String) {
        selectTab(1)
        guard
            let navigation = controllers[1] as? UINavigationController,
            let categoryController = navigation.viewControllers.first as? CategoryViewController
        else { return }
        categoryController.applyCategory(category)
    }

    func setBarHidden(_ hidden: Bool, animated: Bool) {
        let changes = {
            self.bar.alpha = hidden ? 0 : 1
            self.bar.transform = hidden ? CGAffineTransform(translationX: 0, y: 80) : .identity
        }
        self.bar.isUserInteractionEnabled = !hidden
        if animated { UIView.animate(withDuration: 0.22, animations: changes) }
        else { changes() }
    }

    private func updateButtons() {
        bar.contentView.layoutIfNeeded()

        for (index, button) in buttons.enumerated() {
            let selected = index == selectedIndex
            button.prepareSelection(selected)
            button.snp.remakeConstraints { $0.width.equalTo(selected ? 92 : 46) }
        }

        guard buttons.indices.contains(selectedIndex) else { return }
        glassIndicator.snp.remakeConstraints {
            $0.top.bottom.equalToSuperview().inset(5)
            $0.width.equalTo(92)
            $0.centerX.equalTo(buttons[selectedIndex])
        }
        let animations = {
            self.buttons.forEach { $0.applySelectionAppearance() }
            self.bar.contentView.layoutIfNeeded()
        }
        if hasPositionedIndicator {
            UIView.animate(
                withDuration: 0.28,
                delay: 0,
                options: [.allowUserInteraction, .beginFromCurrentState, .curveEaseInOut],
                animations: animations
            )
        } else {
            animations()
        }
    }

    @objc private func tabPressed(_ sender: TabBarButton) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        selectTab(sender.tag)
    }

    @objc private func barPressed(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: bar.contentView)
        guard let nearest = buttons.min(by: { lhs, rhs in
            let lhsCenter = lhs.convert(CGPoint(x: lhs.bounds.midX, y: lhs.bounds.midY), to: bar.contentView)
            let rhsCenter = rhs.convert(CGPoint(x: rhs.bounds.midX, y: rhs.bounds.midY), to: bar.contentView)
            return abs(lhsCenter.x - location.x) < abs(rhsCenter.x - location.x)
        }), nearest.tag != selectedIndex else { return }

        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        selectTab(nearest.tag)
    }
}
