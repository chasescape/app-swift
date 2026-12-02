//
//  KeyboardViewController.swift
//  VeryFriendBoard
//
//  Created by smk on 2026/7/10.
//

import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

enum KeyboardTab: Int, CaseIterable {
    case pointRead
    case settings

    var title: String {
        switch self {
        case .pointRead: return /* 开启点读 */ "KuNwb6+PPDrYMeCZ+PEDxA==".qr_decrypt()
        case .settings: return /* 键盘设置 */ "yNnskwM3BnVgj8FIxpr4aA==".qr_decrypt()
        }
    }
}

final class KeyboardViewController: UIViewController {
    var initialTab: KeyboardTab = .pointRead

    private var isVipActivated = false

   /* private lazy var bottomBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.hex(/* #F2F1F8 */ "5gOK9ZmERdfrxSsKx/COrw==".qr_decrypt())
        return view
    }()

    private lazy var topBackgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: /* common_bg_top */ "JKpP3Gbegq0XCfCsFKPahw==".qr_decrypt())
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        return imageView
    }()*/
    
    private let headerBackgroundView = FBLinearFadeGradientView(
        colors: [
            UIColor(hex: /* EBEFFF */ "+3SCMW0lSGJOxGXa4Fh67A==".qr_decrypt()),
            UIColor(hex: /* EEF2FF */ "+Zua7TR4DXZTzw4Rmw16UQ==".qr_decrypt()),
            UIColor(hex: /* F2E6F5 */ "/dQ3cfPhayvQ8EVsti0/Ng==".qr_decrypt())
        ],
        bottomFadeColor: UIColor(hex: /* F2F1F8 */ "iuAu2WSfbbLAxcl09uIRjg==".qr_decrypt())
    )

    private let headerView = KeyboardHeaderView()
    private let contentContainerView = UIView()

    private lazy var pointReadViewController = KeyboardPointReadViewController()
    private lazy var settingsViewController = KeyboardSettingsViewController()

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.backBarButtonItem = UIBarButtonItem(title: "", style: .plain, target: nil, action: nil)
        setupUI()
        setupChildViewControllers()
        switchToTab(initialTab, animated: false)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
}

// MARK: - Setup

private extension KeyboardViewController {

    func setupUI() {
        view.backgroundColor = UIColor.hex(/* #F2F1F8 */ "5gOK9ZmERdfrxSsKx/COrw==".qr_decrypt())

        view.addSubview(headerBackgroundView)
       // view.addSubview(topBackgroundImageView)
        view.addSubview(headerView)
        view.addSubview(contentContainerView)

      //  bottomBackgroundView.snp.makeConstraints { make in
      //      make.edges.equalToSuperview()
      //  }

        headerBackgroundView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 249))
        }

       // topBackgroundImageView.snp.makeConstraints { make in
       //     make.top.leading.trailing.equalToSuperview()
        //    make.height.equalTo(adaptView(adapt: 249))
      //  }

        headerView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(adaptView(adapt: 7))
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(KeyboardHeaderView.height)
        }

        contentContainerView.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom).offset(adaptView(adapt: 9))
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }

        headerView.delegate = self
    }

    func setupChildViewControllers() {
        for child in [pointReadViewController, settingsViewController] {
            addChild(child)
            contentContainerView.addSubview(child.view)
            child.view.snp.makeConstraints { make in
                make.edges.equalToSuperview()
            }
            child.didMove(toParent: self)
        }
    }

    func switchToTab(_ tab: KeyboardTab, animated: Bool) {
        let showPointRead = tab == .pointRead
        let updates = {
            self.pointReadViewController.view.isHidden = !showPointRead
            self.settingsViewController.view.isHidden = showPointRead
            self.headerView.selectTab(tab, animated: animated)
        }

        if animated {
            UIView.transition(with: contentContainerView, duration: 0.2, options: .transitionCrossDissolve, animations: updates)
        } else {
            updates()
        }

        trackTabDisplay(tab)
    }

    func trackTabDisplay(_ tab: KeyboardTab) {
        let activityState: String
        switch tab {
        case .pointRead:
            activityState = "开启点读-展示"
        case .settings:
            activityState = "键盘设置-展示"
        }
        BuryUploadUtil.keyboardTabActivity(activityState: activityState)
    }
}

extension KeyboardViewController: KeyboardHeaderViewDelegate {

    func keyboardHeaderView(_ headerView: KeyboardHeaderView, didSelect tab: KeyboardTab) {
        switchToTab(tab, animated: true)
    }

    func keyboardHeaderViewDidTapVip(_ headerView: KeyboardHeaderView) {
        let payViewController = FBPayViewController(openEntrance: "键盘icon")
        payViewController.modalPresentationStyle = .fullScreen
        present(payViewController, animated: false)

      //  #if DEBUG
      //  isVipActivated.toggle()
      //  pointReadViewController.setVipUnlocked(isVipActivated)
       // #endif
    }
}

// MARK: - Header

protocol KeyboardHeaderViewDelegate: AnyObject {
    func keyboardHeaderView(_ headerView: KeyboardHeaderView, didSelect tab: KeyboardTab)
    func keyboardHeaderViewDidTapVip(_ headerView: KeyboardHeaderView)
}

final class KeyboardHeaderView: UIView {

    static let height = adapt(48)

    weak var delegate: KeyboardHeaderViewDelegate?

    private(set) var selectedTab: KeyboardTab = .pointRead

    private var tabButtons: [UIButton] = []
    private var tabUnderlines: [UIImageView] = []

    private lazy var tabStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = adapt(21)
        stack.alignment = .center
        return stack
    }()
/*
    private lazy var vipContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.85)
        view.layer.cornerRadius = adapt(12)
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.white.cgColor
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: adapt(4))
        view.layer.shadowRadius = adapt(4)
        view.layer.shadowOpacity = 0.05
        view.isUserInteractionEnabled = false
        return view
    }()

    private lazy var vipButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: /* keyboard_ic_vip */ "O0YcT1Asdsmjzc5z6RFaTQ==".qr_decrypt())?.withRenderingMode(.alwaysOriginal), for: .normal)
        button.imageView?.contentMode = .scaleAspectFit
        return button
    }()*/
    
    private lazy var crownButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = .clear
        button.layer.cornerRadius = 12
        button.layer.shadowColor = UIColor.black.withAlphaComponent(0.05).cgColor
        button.layer.shadowOpacity = 1
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 4
        button.setImage(UIImage(named: /* VIP_icon */ "OQsOts7moXuX4JByn18GMQ==".qr_decrypt()), for: .normal)
        button.imageView?.contentMode = .scaleAspectFit
        return button
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        updateTabAppearance(animated: false)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    func selectTab(_ tab: KeyboardTab, animated: Bool) {
        selectedTab = tab
        updateTabAppearance(animated: animated)
    }

    private func setupUI() {
        clipsToBounds = false

        addSubview(tabStackView)
       // addSubview(vipContainerView)
        addSubview(crownButton)
        
        crownButton.addTarget(self, action: #selector(handleCrownTap), for: .touchUpInside)

        for tab in KeyboardTab.allCases {
            let container = UIView()
            container.clipsToBounds = false

            let button = UIButton(type: .custom)
            button.setTitle(tab.title, for: .normal)
           // button.titleLabel?.font = UIFont(name: "PingFangSC-Regular", size: 20) ?? .systemFont(ofSize:adaptView(adapt: 20))
            button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 20), weight: .semibold)
            button.contentHorizontalAlignment = .leading
            button.contentVerticalAlignment = .center
            button.tag = tab.rawValue
            button.addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)

            let underline = UIImageView(image: UIImage(named: /* selected_img */ "tPuoRYYSfBRiCQ+SAR0qJw==".qr_decrypt()))
            underline.contentMode = .scaleAspectFit
            underline.clipsToBounds = false
            underline.isHidden = true

            container.addSubview(underline)
            container.addSubview(button)
            underline.isUserInteractionEnabled = false

            button.snp.makeConstraints { make in
                make.edges.equalToSuperview()
            }

            container.snp.makeConstraints { make in
                make.height.equalTo(KeyboardHeaderView.height)
            }

            tabStackView.addArrangedSubview(container)

            underline.snp.makeConstraints { make in
                make.centerX.equalTo(button).offset(adaptView(adapt: 6))
                make.bottom.equalTo(button).offset(adaptView(adapt: -8))
                make.width.equalTo(adaptView(adapt: 63))
                make.height.equalTo(adaptView(adapt: 12))
            }

            tabButtons.append(button)
            tabUnderlines.append(underline)
        }

        tabStackView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adapt(17))
            make.centerY.equalToSuperview()
            make.trailing.lessThanOrEqualTo(crownButton.snp.leading).offset(-adapt(8))
        }

       // vipContainerView.snp.makeConstraints { make in
         //   make.trailing.equalToSuperview().offset(-adapt(16))
         //   make.centerY.equalToSuperview()
        //    make.width.height.equalTo(adapt(38))
      //  }

     //   vipButton.snp.makeConstraints { make in
     //       make.edges.equalTo(vipContainerView)
     //   }
        
        crownButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.centerY.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 38), height: adaptView(adapt: 38)))
        }
    }

    private func updateTabAppearance(animated: Bool) {
        for (index, tab) in KeyboardTab.allCases.enumerated() {
            let isSelected = tab == selectedTab
            let button = tabButtons[index]

            button.setTitleColor(isSelected ? UIColor.hex(/* #333333 */ "DvnCHMstzPPyXwh3LfjI6Q==".qr_decrypt()) : UIColor.hex(/* #666666 */ "+0mlEejlbLy4uWY1tB6PSg==".qr_decrypt()), for: .normal)
            button.titleLabel?.font = isSelected
                ? .systemFont(ofSize: adaptView(adapt: 20), weight: .semibold)
                : .systemFont(ofSize: adaptView(adapt: 20))
            button.backgroundColor = .clear

            if isSelected {
                tabUnderlines[index].isHidden = false
            }
        }

        let updates = {
            for (index, tab) in KeyboardTab.allCases.enumerated() {
                self.tabUnderlines[index].alpha = tab == self.selectedTab ? 1 : 0
            }
        }

        let completion: (Bool) -> Void = { _ in
            for (index, tab) in KeyboardTab.allCases.enumerated() {
                self.tabUnderlines[index].isHidden = tab != self.selectedTab
            }
        }

        if animated {
            UIView.animate(withDuration: 0.2, animations: updates, completion: completion)
        } else {
            updates()
            completion(true)
        }
    }

    @objc private func tabTapped(_ sender: UIButton) {
        guard let tab = KeyboardTab(rawValue: sender.tag), tab != selectedTab else { return }
        delegate?.keyboardHeaderView(self, didSelect: tab)
    }

    @objc
    private func handleCrownTap() {
        delegate?.keyboardHeaderViewDidTapVip(self)
    }
}

// MARK: - Content Card

enum KeyboardContentCard {

    static func makeView() -> UIView {
        let view = UIView()
        view.backgroundColor = UIColor.hex(/* #FEFEFE */ "6k5+SVo3JdmWYJQss3OuUg==".qr_decrypt())
        view.layer.cornerRadius = adapt(16)
        view.layer.borderWidth = 2
        view.layer.borderColor = UIColor.white.cgColor
        view.clipsToBounds = true
        return view
    }

    static func applyScrollStyle(to scrollView: UIScrollView) {
        scrollView.backgroundColor = .clear
        scrollView.alwaysBounceVertical = false
        scrollView.bounces = true
    }

    static func makeScrollView() -> KeyboardContentScrollView {
        KeyboardContentScrollView()
    }

    static func applyFixedConstraints(to cardView: UIView) {
        guard let containerView = cardView.superview else { return }
        cardView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.centerX.equalToSuperview()
            make.width.equalTo(adapt(343))
            make.bottom.equalTo(containerView.snp.bottom).offset(-adaptView(adapt: 120))
        }
    }

    static let bottomFadeMaskHeight = adapt(122)

    static func makeBottomFadeMaskView() -> KeyboardBottomFadeMaskView {
        KeyboardBottomFadeMaskView()
    }

    static func addBottomFadeMask(to cardView: UIView) -> KeyboardBottomFadeMaskView {
        let maskView = makeBottomFadeMaskView()
        cardView.addSubview(maskView)
        maskView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(bottomFadeMaskHeight)
        }
        return maskView
    }

    static func installBackground(on contentView: UIView) {
        let backgroundImageView = UIImageView(image: UIImage(named: /* keyboard_content_bg */ "z4vYsdisWPvLcF1Q3a5LA3P914/Kg5b8ow2v2sRlZa0=".qr_decrypt()))
        backgroundImageView.contentMode = .scaleToFill
        backgroundImageView.backgroundColor = UIColor.hex(/* #FEFEFE */ "6k5+SVo3JdmWYJQss3OuUg==".qr_decrypt())
        backgroundImageView.isUserInteractionEnabled = false
        contentView.insertSubview(backgroundImageView, at: 0)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
}

/// 底部半透明渐变遮罩
final class KeyboardBottomFadeMaskView: UIView {

    override class var layerClass: AnyClass { CAGradientLayer.self }

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        updateGradient()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    private func updateGradient() {
        guard let gradientLayer = layer as? CAGradientLayer else { return }
        let solidColor = UIColor.hex(/* #FEFEFE */ "6k5+SVo3JdmWYJQss3OuUg==".qr_decrypt())
        gradientLayer.colors = [
            solidColor.withAlphaComponent(0).cgColor,
            solidColor.cgColor
        ]
        gradientLayer.locations = [0, 1]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 0.95)
    }
}

final class KeyboardContentScrollView: UIScrollView, UIScrollViewDelegate {

    override init(frame: CGRect) {
        super.init(frame: frame)
        delegate = self
        showsVerticalScrollIndicator = false
        alwaysBounceVertical = false
        backgroundColor = .clear
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if scrollView.contentOffset.y < 0 {
            scrollView.contentOffset.y = 0
        }
    }
}
