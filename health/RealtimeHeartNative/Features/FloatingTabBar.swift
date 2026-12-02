import UIKit

/// 优雅相机同款思路：自定义悬浮胶囊，不依赖系统 UITabBar 灰底
final class FloatingTabBar: UIView {
    enum Tab: Int, CaseIterable {
        case pulse = 0
        case health
        case reminder
        case relax
        case profile
    }

    private static let barHeight: CGFloat = 62
    private static let barCornerRadius: CGFloat = barHeight / 2

    /// 含上探，给 RootTabBar 约束用
    static var preferredSize: CGSize { CGSize(width: 0, height: 72) }
    /// 根页内容底部留白（系统 Tab 已压成 0 高，需自行留空）
    static let contentBottomInset: CGFloat = 72

    var onTabSelected: ((Tab) -> Void)?
    private(set) var selectedTab: Tab = .pulse

    private let blurView: UIVisualEffectView = {
        let view = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialLight))
        view.clipsToBounds = true
        view.backgroundColor = UIColor.white.withAlphaComponent(0.55)
        view.layer.cornerRadius = FloatingTabBar.barCornerRadius
        view.layer.cornerCurve = .continuous
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let stack = UIStackView()
    private var items: [FloatingTabItem] = []

    private let tabs: [(Tab, String, String)] = [
        (.pulse, "脉率", "heart.fill"),
        (.health, "健康", "drop.fill"),
        (.reminder, "提醒", "calendar"),
        (.relax, "放松", "wind"),
        (.profile, "我的", "person.fill"),
    ]

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        clipsToBounds = false
        isOpaque = false

        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.08
        layer.shadowRadius = 16
        layer.shadowOffset = CGSize(width: 0, height: 4)

        addSubview(blurView)
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.alignment = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        for (tab, title, symbol) in tabs {
            let item = FloatingTabItem(title: title, systemImage: symbol)
            item.tag = tab.rawValue
            item.addTarget(self, action: #selector(itemTapped(_:)), for: .touchUpInside)
            items.append(item)
            stack.addArrangedSubview(item)
        }

        // preferredSize.height=72 = top inset 8 + blur 62；勿再钉 bottom，否则与外层 height==72 冲突
        NSLayoutConstraint.activate([
            blurView.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            blurView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: trailingAnchor),
            blurView.heightAnchor.constraint(equalToConstant: Self.barHeight),

            stack.leadingAnchor.constraint(equalTo: blurView.leadingAnchor, constant: 6),
            stack.trailingAnchor.constraint(equalTo: blurView.trailingAnchor, constant: -6),
            stack.topAnchor.constraint(equalTo: blurView.topAnchor, constant: 4),
            stack.bottomAnchor.constraint(equalTo: blurView.bottomAnchor, constant: -4),
        ])

        setSelectedTab(.pulse, animated: false)
    }

    required init?(coder: NSCoder) { nil }

    func setSelectedTab(_ tab: Tab, animated: Bool = true) {
        selectedTab = tab
        for item in items {
            item.setSelected(item.tag == tab.rawValue)
        }
        guard animated, let selected = items.first(where: { $0.tag == tab.rawValue }) else { return }
        selected.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
        UIView.animate(
            withDuration: 0.22,
            delay: 0,
            usingSpringWithDamping: 0.65,
            initialSpringVelocity: 0.5
        ) {
            selected.transform = .identity
        }
    }

    @objc private func itemTapped(_ sender: UIControl) {
        guard let tab = Tab(rawValue: sender.tag), tab != selectedTab else { return }
        setSelectedTab(tab)
        onTabSelected?(tab)
    }
}

private final class FloatingTabItem: UIControl {
    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let selectionBackground = UIView()
    private let systemImage: String

    init(title: String, systemImage: String) {
        self.systemImage = systemImage
        super.init(frame: .zero)
        selectionBackground.backgroundColor = AppColor.primary.withAlphaComponent(0.16)
        selectionBackground.layer.cornerRadius = 14
        selectionBackground.layer.cornerCurve = .continuous
        selectionBackground.isUserInteractionEnabled = false
        selectionBackground.translatesAutoresizingMaskIntoConstraints = false

        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.isUserInteractionEnabled = false

        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 10, weight: .medium)
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.isUserInteractionEnabled = false

        addSubview(selectionBackground)
        addSubview(iconView)
        addSubview(titleLabel)

        NSLayoutConstraint.activate([
            selectionBackground.centerXAnchor.constraint(equalTo: centerXAnchor),
            selectionBackground.centerYAnchor.constraint(equalTo: centerYAnchor),
            selectionBackground.widthAnchor.constraint(equalToConstant: 52),
            selectionBackground.heightAnchor.constraint(equalToConstant: 48),

            iconView.topAnchor.constraint(equalTo: selectionBackground.topAnchor, constant: 6),
            iconView.centerXAnchor.constraint(equalTo: centerXAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 22),
            iconView.heightAnchor.constraint(equalToConstant: 22),

            titleLabel.topAnchor.constraint(equalTo: iconView.bottomAnchor, constant: 2),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
        ])
    }

    required init?(coder: NSCoder) { nil }

    func setSelected(_ selected: Bool) {
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
        iconView.image = UIImage(systemName: systemImage, withConfiguration: config)
        iconView.tintColor = selected ? AppColor.primary : UIColor.black.withAlphaComponent(0.35)
        titleLabel.textColor = selected ? AppColor.primary : UIColor.black.withAlphaComponent(0.4)
        selectionBackground.alpha = selected ? 1 : 0
    }
}
