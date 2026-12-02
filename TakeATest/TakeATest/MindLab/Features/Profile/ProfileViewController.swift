import UIKit
import Combine

final class ProfileViewController: BaseViewController, HomeProfileDockProviding {
    var transitionDock: UIView { dock }
    var onOpenHistory: (() -> Void)?
    var onOpenFeedback: (() -> Void)?
    var onOpenAbout: (() -> Void)?
    var onOpenTerms: (() -> Void)?
    var onOpenPrivacy: (() -> Void)?
    var onOpenHome: (() -> Void)?
    var onOpenDiscover: (() -> Void)?
    var onOpenPsych: (() -> Void)?
    var onOpenGames: (() -> Void)?

    private let viewModel: ProfileViewModel
    private var cancellables = Set<AnyCancellable>()

    private let backgroundImageView = UIImageView()
    private let avatarView = UIView()
    private let avatarImageView = UIImageView()
    private let nicknameLabel = UILabel()
    private let menuScrollView = UIScrollView()
    private let menuStack = UIStackView()
    private let dock = UIView()
    private let dockGlass = DockGlassEffect.makeView()
    private let tabBar = SlidingDockTabBar()
    private var avatarTopConstraint: NSLayoutConstraint?
    private var avatarWidthConstraint: NSLayoutConstraint?
    private var avatarHeightConstraint: NSLayoutConstraint?
    private var nicknameTopConstraint: NSLayoutConstraint?
    private var nicknameLeadingConstraint: NSLayoutConstraint?
    private var nicknameTrailingConstraint: NSLayoutConstraint?
    private var menuTopConstraint: NSLayoutConstraint?
    private var menuWidthConstraint: NSLayoutConstraint?
    private var menuBottomConstraint: NSLayoutConstraint?
    private var dockWidthConstraint: NSLayoutConstraint?
    private var dockHeightConstraint: NSLayoutConstraint?
    private var dockBottomConstraint: NSLayoutConstraint?
    private var menuRows: [ProfileMenuRowControl] = []
    private var lastLayoutSize = CGSize.zero
    private var lastSafeAreaInsets = UIEdgeInsets.zero

    init(viewModel: ProfileViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        tabBar.select(index: 2, animated: false)
        viewModel.reload()
    }

    override func setupUI() {
        view.backgroundColor = .white

        backgroundImageView.image = UIImage(named: "ProfileBackground")
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundImageView)

        avatarView.backgroundColor = .white
        avatarView.layer.cornerRadius = 44
        avatarView.layer.borderWidth = 0
        avatarView.isUserInteractionEnabled = false
        avatarView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(avatarView)

        avatarImageView.image = UIImage(named: "ProfileAvatar")
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 44
        avatarImageView.isUserInteractionEnabled = false
        avatarImageView.translatesAutoresizingMaskIntoConstraints = false
        avatarView.addSubview(avatarImageView)

        nicknameLabel.font = UIFont(name: "PingFangSC-Semibold", size: 16) ?? .systemFont(ofSize: 16, weight: .semibold)
        nicknameLabel.textColor = UIColor(hex: 0x151515)
        nicknameLabel.textAlignment = .center
        nicknameLabel.isUserInteractionEnabled = false
        nicknameLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(nicknameLabel)

        menuStack.axis = .vertical
        menuStack.spacing = 12
        menuStack.translatesAutoresizingMaskIntoConstraints = false
        menuScrollView.alwaysBounceVertical = true
        menuScrollView.showsVerticalScrollIndicator = false
        menuScrollView.contentInsetAdjustmentBehavior = .never
        menuScrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(menuScrollView)
        menuScrollView.addSubview(menuStack)

        let rows: [(String, String, UIColor, Selector)] = [
            ("doc.fill", "测试报告", UIColor(hex: 0x4C8DFF), #selector(didTapReports)),
//            ("bubble.left.and.bubble.right.fill", "意见反馈", UIColor(hex: 0x8B7CFF), #selector(didTapFeedback)),
            ("info.circle.fill", "关于我们", UIColor(hex: 0xFF7A45), #selector(didTapAbout)),
            ("doc.text.fill", "用户协议", UIColor(hex: 0x34C759), #selector(didTapTerms)),
            ("hand.raised.fill", "隐私政策", UIColor(hex: 0x14B1FF), #selector(didTapPrivacy))
        ]
        rows.forEach { symbol, title, color, action in
            let row = ProfileMenuRowControl(symbol: symbol, title: title, tint: color)
            row.addTarget(self, action: action, for: .touchUpInside)
            menuRows.append(row)
            menuStack.addArrangedSubview(row)
        }

        buildDock()

        avatarTopConstraint = avatarView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 86)
        avatarWidthConstraint = avatarView.widthAnchor.constraint(equalToConstant: 88)
        avatarHeightConstraint = avatarView.heightAnchor.constraint(equalToConstant: 88)
        nicknameTopConstraint = nicknameLabel.topAnchor.constraint(equalTo: avatarView.bottomAnchor, constant: 22)
        nicknameLeadingConstraint = nicknameLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24)
        nicknameTrailingConstraint = nicknameLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -24)
        menuTopConstraint = menuScrollView.topAnchor.constraint(equalTo: nicknameLabel.bottomAnchor, constant: 54)
        menuWidthConstraint = menuStack.widthAnchor.constraint(equalToConstant: 343)
        menuBottomConstraint = menuScrollView.bottomAnchor.constraint(equalTo: dock.topAnchor, constant: -16)
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            avatarView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            avatarTopConstraint!,
            avatarWidthConstraint!,
            avatarHeightConstraint!,
            avatarImageView.topAnchor.constraint(equalTo: avatarView.topAnchor),
            avatarImageView.leadingAnchor.constraint(equalTo: avatarView.leadingAnchor),
            avatarImageView.trailingAnchor.constraint(equalTo: avatarView.trailingAnchor),
            avatarImageView.bottomAnchor.constraint(equalTo: avatarView.bottomAnchor),

            nicknameLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            nicknameTopConstraint!,
            nicknameLeadingConstraint!,
            nicknameTrailingConstraint!,

            // 列表跟随头像和昵称；小屏幕时在底栏上方滚动。
            menuTopConstraint!,
            menuScrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            menuScrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            menuBottomConstraint!,

            menuStack.topAnchor.constraint(equalTo: menuScrollView.contentLayoutGuide.topAnchor),
            menuStack.centerXAnchor.constraint(equalTo: menuScrollView.frameLayoutGuide.centerXAnchor),
            menuWidthConstraint!,
            menuStack.bottomAnchor.constraint(equalTo: menuScrollView.contentLayoutGuide.bottomAnchor)
        ])
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard view.bounds.size != lastLayoutSize || view.safeAreaInsets != lastSafeAreaInsets else { return }
        lastLayoutSize = view.bounds.size
        lastSafeAreaInsets = view.safeAreaInsets
        applyAdaptiveLayout()
    }

    private func applyAdaptiveLayout() {
        let metrics = UIAdapter.metrics(for: view.bounds.size)
        let availableWidth = max(metrics.contentWidth - metrics.homeSideInset * 2, 0)

        avatarTopConstraint?.constant = metrics.h(86)
        avatarWidthConstraint?.constant = metrics.s(88)
        avatarHeightConstraint?.constant = metrics.s(88)
        avatarView.layer.cornerRadius = metrics.s(44)
        avatarImageView.layer.cornerRadius = metrics.s(44)

        nicknameTopConstraint?.constant = metrics.h(22)
        nicknameLeadingConstraint?.constant = metrics.w(24)
        nicknameTrailingConstraint?.constant = -metrics.w(24)
        let nicknameFont = UIFont(name: "PingFangSC-Semibold", size: metrics.s(16))
            ?? .systemFont(ofSize: metrics.s(16), weight: .semibold)
        nicknameLabel.font = UIFontMetrics(forTextStyle: .headline).scaledFont(for: nicknameFont)
        nicknameLabel.adjustsFontForContentSizeCategory = true

        menuTopConstraint?.constant = metrics.h(54)
        menuBottomConstraint?.constant = -metrics.h(16)
        menuWidthConstraint?.constant = metrics.usesRegularWidth
            ? min(800, availableWidth)
            : min(metrics.w(343), availableWidth)
        menuStack.spacing = metrics.h(12)
        menuRows.forEach { $0.applyAdaptiveLayout(metrics: metrics) }

        dockWidthConstraint?.constant = metrics.dockWidth
        dockHeightConstraint?.constant = metrics.dockHeight
        dockBottomConstraint?.constant = metrics.h(2)
        dock.layer.cornerRadius = metrics.dockHeight / 2
        dockGlass.layer.cornerRadius = metrics.dockHeight / 2
    }

    override func bindViewModel() {
        viewModel.$profile
            .receive(on: DispatchQueue.main)
            .sink { [weak self] profile in
                self?.nicknameLabel.text = profile.nickname
            }
            .store(in: &cancellables)
    }

    private func buildDock() {
        dock.backgroundColor = .clear
        dock.layer.cornerRadius = 32
        dock.layer.shadowColor = UIColor.black.cgColor
        dock.layer.shadowOpacity = 0.07
        dock.layer.shadowRadius = 12
        dock.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(dock)
        dockWidthConstraint = dock.widthAnchor.constraint(equalToConstant: 311)
        dockHeightConstraint = dock.heightAnchor.constraint(equalToConstant: 64)
        dockBottomConstraint = dock.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: 2)
        NSLayoutConstraint.activate([
            dock.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            dockWidthConstraint!,
            dockBottomConstraint!,
            dockHeightConstraint!
        ])
        dockGlass.layer.cornerRadius = 32
        dockGlass.clipsToBounds = true
        dockGlass.translatesAutoresizingMaskIntoConstraints = false
        dock.addSubview(dockGlass)
        NSLayoutConstraint.activate([
            dockGlass.topAnchor.constraint(equalTo: dock.topAnchor),
            dockGlass.bottomAnchor.constraint(equalTo: dock.bottomAnchor),
            dockGlass.leadingAnchor.constraint(equalTo: dock.leadingAnchor),
            dockGlass.trailingAnchor.constraint(equalTo: dock.trailingAnchor)
        ])
        tabBar.translatesAutoresizingMaskIntoConstraints = false
        dockGlass.contentView.addSubview(tabBar)
        NSLayoutConstraint.activate([
            tabBar.topAnchor.constraint(equalTo: dockGlass.contentView.topAnchor),
            tabBar.bottomAnchor.constraint(equalTo: dockGlass.contentView.bottomAnchor),
            tabBar.leadingAnchor.constraint(equalTo: dockGlass.contentView.leadingAnchor, constant: 5),
            tabBar.trailingAnchor.constraint(equalTo: dockGlass.contentView.trailingAnchor, constant: -5)
        ])
        tabBar.configure(
            items: [
                .init(title: "心理测试", normalIcon: "tab_ic_psych_nor", selectedIcon: "tab_ic_psych_pre", fallback: "heart.fill", action: #selector(didTapPsych)),
                .init(title: "思维游戏", normalIcon: "tab_ic_game_nor", selectedIcon: "tab_ic_game_pre", fallback: "puzzlepiece.fill", action: #selector(didTapGames)),
                .init(title: "我的", normalIcon: "tab_ic_me_nor", selectedIcon: "tab_ic_me_pre", fallback: "face.smiling", action: #selector(didTapProfileTab))
            ],
            target: self,
            selectedIndex: 2
        )
    }

    @objc private func didTapReports() { onOpenHistory?() }
    @objc private func didTapFeedback() { onOpenFeedback?() }
    @objc private func didTapAbout() { onOpenAbout?() }
    @objc private func didTapTerms() { onOpenTerms?() }
    @objc private func didTapPrivacy() { onOpenPrivacy?() }
    @objc private func didTapHome() { onOpenHome?() }
    @objc private func didTapPsych() { (onOpenPsych ?? onOpenHome)?() }
    @objc private func didTapGames() { (onOpenGames ?? onOpenDiscover)?() }
    @objc private func didTapProfileTab() {}
}

private final class ProfileMenuRowControl: UIControl {
    private let feedbackGenerator = UIImpactFeedbackGenerator(style: .light)
    private let iconWrap = UIView()
    private let icon = UIImageView()
    private let titleLabel = UILabel()
    private let chevron = UIImageView(image: UIImage(systemName: "arrow.right"))
    private var heightConstraint: NSLayoutConstraint!
    private var iconLeadingConstraint: NSLayoutConstraint!
    private var iconWidthConstraint: NSLayoutConstraint!
    private var iconHeightConstraint: NSLayoutConstraint!
    private var iconSizeConstraint: NSLayoutConstraint!
    private var labelLeadingConstraint: NSLayoutConstraint!
    private var chevronTrailingConstraint: NSLayoutConstraint!
    private var chevronWidthConstraint: NSLayoutConstraint!
    private var chevronHeightConstraint: NSLayoutConstraint!

    init(symbol: String, title: String, tint: UIColor) {
        super.init(frame: .zero)
        backgroundColor = UIColor(hex: 0xF6F6F6)
        layer.cornerCurve = .continuous
        iconWrap.backgroundColor = .white
        iconWrap.translatesAutoresizingMaskIntoConstraints = false
        icon.image = UIImage(systemName: symbol)
        icon.tintColor = tint
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        iconWrap.addSubview(icon)
        titleLabel.text = title
        titleLabel.textColor = UIColor(hex: 0x151515)
        titleLabel.numberOfLines = 0
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        chevron.tintColor = UIColor(hex: 0xC5C5C7)
        chevron.contentMode = .scaleAspectFit
        chevron.translatesAutoresizingMaskIntoConstraints = false
        [iconWrap, titleLabel, chevron].forEach { addSubview($0) }

        heightConstraint = heightAnchor.constraint(greaterThanOrEqualToConstant: 64)
        iconLeadingConstraint = iconWrap.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16)
        iconWidthConstraint = iconWrap.widthAnchor.constraint(equalToConstant: 32)
        iconHeightConstraint = iconWrap.heightAnchor.constraint(equalToConstant: 32)
        iconSizeConstraint = icon.widthAnchor.constraint(equalToConstant: 16)
        labelLeadingConstraint = titleLabel.leadingAnchor.constraint(equalTo: iconWrap.trailingAnchor, constant: 12)
        chevronTrailingConstraint = chevron.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16)
        chevronWidthConstraint = chevron.widthAnchor.constraint(equalToConstant: 24)
        chevronHeightConstraint = chevron.heightAnchor.constraint(equalToConstant: 24)
        NSLayoutConstraint.activate([
            heightConstraint,
            iconLeadingConstraint,
            iconWrap.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconWidthConstraint,
            iconHeightConstraint,
            icon.centerXAnchor.constraint(equalTo: iconWrap.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: iconWrap.centerYAnchor),
            iconSizeConstraint,
            icon.heightAnchor.constraint(equalTo: icon.widthAnchor),
            labelLeadingConstraint,
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            titleLabel.topAnchor.constraint(greaterThanOrEqualTo: topAnchor, constant: 8),
            titleLabel.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -8),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: chevron.leadingAnchor, constant: -8),
            chevronTrailingConstraint,
            chevron.centerYAnchor.constraint(equalTo: centerYAnchor),
            chevronWidthConstraint,
            chevronHeightConstraint
        ])
        addTarget(self, action: #selector(pressBegan), for: .touchDown)
        addTarget(self, action: #selector(pressCommitted), for: .touchUpInside)
        addTarget(self, action: #selector(pressCancelled), for: [.touchUpOutside, .touchCancel, .touchDragExit])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func applyAdaptiveLayout(metrics: UIAdapter.Metrics) {
        heightConstraint.constant = metrics.h(64)
        iconLeadingConstraint.constant = metrics.w(16)
        iconWidthConstraint.constant = metrics.s(32)
        iconHeightConstraint.constant = metrics.s(32)
        iconSizeConstraint.constant = metrics.s(16)
        labelLeadingConstraint.constant = metrics.w(12)
        chevronTrailingConstraint.constant = -metrics.w(16)
        chevronWidthConstraint.constant = metrics.s(24)
        chevronHeightConstraint.constant = metrics.s(24)
        layer.cornerRadius = metrics.s(20)
        iconWrap.layer.cornerRadius = metrics.s(8)
        let baseFont = UIFont(name: "PingFangSC-Regular", size: metrics.s(16))
            ?? .systemFont(ofSize: metrics.s(16))
        titleLabel.font = UIFontMetrics(forTextStyle: .body).scaledFont(for: baseFont)
    }

    @objc private func pressBegan() {
        feedbackGenerator.prepare()
        setPressed(true)
    }

    @objc private func pressCommitted() {
        feedbackGenerator.impactOccurred(intensity: 0.6)
        setPressed(false)
    }

    @objc private func pressCancelled() {
        setPressed(false)
    }

    private func setPressed(_ pressed: Bool) {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        UIView.animate(
            withDuration: pressed ? 0.1 : 0.22,
            delay: 0,
            usingSpringWithDamping: pressed ? 1 : 0.72,
            initialSpringVelocity: pressed ? 0 : 0.45,
            options: [.allowUserInteraction, .beginFromCurrentState]
        ) {
            self.transform = pressed ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
            self.alpha = pressed ? 0.82 : 1
        }
    }
}
