//
//  AIReplyViewController.swift
//  Demo
//
//  Created by xmiles on 13/7/2026.
//

import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

final class AIReplyViewController: UIViewController {

    private let pageTitles = ["回复TA", "表达我"]
    private lazy var pageViewControllers: [UIViewController] = [
        replyViewController(),
        expressViewController()
    ]

    private var currentIndex = 0

    private let scrollView = UIScrollView()
    private let scrollContentView = UIView()

    private let headerBackgroundView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "home_top_bg"))
        imageView.contentMode = .scaleToFill
        imageView.clipsToBounds = true
        return imageView
    }()

    private let titleImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "title_img"))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let personaCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0
        return UICollectionView(frame: .zero, collectionViewLayout: layout)
    }()

    private let tabsContainerView = UIView()
    private var tabButtons: [UIButton] = []
    private var tabUnderlines: [UIImageView] = []
    private var tabStars: [UIImageView] = []

    private lazy var crownButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = .clear
        button.layer.cornerRadius = 16
        button.layer.shadowColor = UIColor.black.withAlphaComponent(0.05).cgColor
        button.layer.shadowOpacity = 1
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 4
        button.setImage(UIImage(named: "vip_icon"), for: .normal)
        button.imageView?.contentMode = .scaleAspectFit
        return button
    }()

    private let contentContainerView = UIView()
    private var contentContainerHeightConstraint: Constraint?

    private let profileManagerButton = UIButton(type: .custom)
    private let profileManagerSectionLabel = UILabel()
    private let profileManagerCardView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hex: "FEFEFE").withAlphaComponent(0.77)
        view.layer.cornerRadius = adaptView(adapt: 16)
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.white.cgColor
        return view
    }()
    private let profileManagerImageView: UIImageView = {
        let imageView = UIImageView(image: FBPersonaArtwork.managerCollage)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    private let profileManagerTitleLabel = UILabel()
    private let profileManagerSubtitleLabel = UILabel()
    private let profileManagerArrowImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "right_icon"))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        extendedLayoutIncludesOpaqueBars = true
        view.backgroundColor = UIColor(hex: /* F2F1F8 */ "iuAu2WSfbbLAxcl09uIRjg==".qr_decrypt())
        setupViews()
        setupConstraints()
        updateTabSelection(animated: false)
        displayPage(at: 0, animated: false)

        let dismissKeyboardTap = UITapGestureRecognizer(target: self, action: #selector(dismissSearchKeyboard))
        dismissKeyboardTap.cancelsTouchesInView = false
        dismissKeyboardTap.delegate = self
        view.addGestureRecognizer(dismissKeyboardTap)
    }

    @objc private func dismissSearchKeyboard() {
        view.endEditing(true)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        PersonaProfileStore.shared.restoreCurrentProfileIfNeeded()
        personaCollectionView.collectionViewLayout.invalidateLayout()
        personaCollectionView.reloadData()
        updateProfileManagerSummary()
    }

    private func setupViews() {
        view.addSubview(scrollView)
        scrollView.addSubview(scrollContentView)

        scrollContentView.addSubview(headerBackgroundView)
        scrollContentView.addSubview(titleImageView)
        scrollContentView.addSubview(personaCollectionView)
        scrollContentView.addSubview(tabsContainerView)
        scrollContentView.addSubview(crownButton)
        scrollContentView.addSubview(contentContainerView)
        scrollContentView.addSubview(profileManagerButton)
        scrollContentView.bringSubviewToFront(profileManagerButton)

        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        scrollView.contentInsetAdjustmentBehavior = .never
        // Floating tab bar (58pt), its 8pt inset, and the requested 20pt gap.
        scrollView.contentInset.bottom = adaptView(adapt: 86)
        scrollView.verticalScrollIndicatorInsets.bottom = adaptView(adapt: 86)

        personaCollectionView.backgroundColor = .clear
        personaCollectionView.clipsToBounds = false
        personaCollectionView.showsHorizontalScrollIndicator = false
        personaCollectionView.dataSource = self
        personaCollectionView.delegate = self
        personaCollectionView.register(PersonaPreviewCell.self, forCellWithReuseIdentifier: PersonaPreviewCell.reuseIdentifier)
        personaCollectionView.register(AddPersonaPreviewCell.self, forCellWithReuseIdentifier: AddPersonaPreviewCell.reuseIdentifier)

        profileManagerButton.addSubview(profileManagerSectionLabel)
        profileManagerButton.addSubview(profileManagerCardView)
        profileManagerCardView.addSubview(profileManagerImageView)
        profileManagerCardView.addSubview(profileManagerTitleLabel)
        profileManagerCardView.addSubview(profileManagerSubtitleLabel)
        profileManagerCardView.addSubview(profileManagerArrowImageView)
        profileManagerButton.isEnabled = true
        profileManagerButton.isUserInteractionEnabled = true
        profileManagerButton.addTarget(self, action: #selector(showProfileManager), for: .touchUpInside)

        // Keep the visible card independently tappable when it is embedded in
        // the scrolling home surface. The button target remains the primary
        // action; this is a second, direct route for the card itself.
        profileManagerCardView.isUserInteractionEnabled = true
        let managerCardTap = UITapGestureRecognizer(target: self, action: #selector(showProfileManager))
        profileManagerCardView.addGestureRecognizer(managerCardTap)

        profileManagerSectionLabel.text = "管理我的人设"
        profileManagerSectionLabel.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .medium)
        profileManagerSectionLabel.textColor = UIColor(hex: "333333")
        profileManagerTitleLabel.text = "共0个人设"
        profileManagerTitleLabel.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .medium)
        profileManagerTitleLabel.textColor = UIColor(hex: "333333")
        profileManagerSubtitleLabel.text = "点击新建与管理"
        profileManagerSubtitleLabel.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        profileManagerSubtitleLabel.textColor = UIColor(hex: "666666")

        pageTitles.enumerated().forEach { index, title in
            let underline = UIImageView(image: UIImage(named: "reply_selected_icon"))
            underline.contentMode = .scaleAspectFit
            underline.alpha = 0
            underline.isHidden = true
            tabsContainerView.addSubview(underline)
            tabUnderlines.append(underline)

            let star = UIImageView(image: UIImage(named: "star_selected_icon"))
            star.contentMode = .scaleAspectFit
            star.alpha = 0
            star.isHidden = true
            tabsContainerView.addSubview(star)
            tabStars.append(star)

            let button = UIButton(type: .custom)
            button.tag = index
            button.setTitle(title, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 18), weight: .medium)
            button.addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
            tabsContainerView.addSubview(button)
            tabButtons.append(button)
        }

        crownButton.addTarget(self, action: #selector(handleCrownTap), for: .touchUpInside)
    }

    private func setupConstraints() {
        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        scrollContentView.snp.makeConstraints { make in
            // Use the scroll view's content guide so the profile-manager
            // button determines the real content height. Pinning this view to
            // the scroll view itself made its height fixed to the viewport and
            // conflicted with the dynamic result-card constraints.
            make.edges.equalTo(scrollView.contentLayoutGuide)
            make.width.equalTo(scrollView.frameLayoutGuide)
        }

        headerBackgroundView.snp.makeConstraints { make in
            make.top.leading.trailing.equalTo(scrollContentView)
            make.height.equalTo(adaptView(adapt: 274))
        }

        titleImageView.snp.makeConstraints { make in
            make.leading.equalTo(scrollContentView).offset(adaptView(adapt: 16))
            make.top.equalTo(scrollContentView).offset(adaptView(adapt: 52))
            make.size.equalTo(CGSize(width: adaptView(adapt: 117), height: adaptView(adapt: 48)))
        }

        personaCollectionView.snp.makeConstraints { make in
            make.top.equalTo(scrollContentView).offset(adaptView(adapt: 114))
            make.leading.trailing.equalTo(scrollContentView)
            make.height.equalTo(adaptView(adapt: 77))
        }

        tabsContainerView.snp.makeConstraints { make in
            make.leading.equalTo(scrollContentView).offset(adaptView(adapt: 16))
            make.top.equalTo(personaCollectionView.snp.bottom).offset(adaptView(adapt: 19))
            make.height.equalTo(adaptView(adapt: 35))
        }

        tabButtons[0].snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
        }

        tabButtons[1].snp.makeConstraints { make in
            make.leading.equalTo(tabButtons[0].snp.trailing).offset(adaptView(adapt: 28))
            make.top.bottom.trailing.equalToSuperview()
        }

        tabUnderlines.enumerated().forEach { index, underline in
            let button = tabButtons[index]
            underline.snp.makeConstraints { make in
                make.centerX.equalTo(button)
                make.bottom.equalTo(button)
                make.size.equalTo(CGSize(width: adaptView(adapt: 41), height: adaptView(adapt: 11)))
            }
        }

        tabStars.enumerated().forEach { index, star in
            let button = tabButtons[index]
            star.snp.makeConstraints { make in
                make.leading.equalTo(button.snp.trailing)
                make.top.equalTo(button)
                make.size.equalTo(CGSize(width: adaptView(adapt: 10), height: adaptView(adapt: 10)))
            }
        }

        crownButton.snp.makeConstraints { make in
            make.trailing.equalTo(scrollContentView).inset(adaptView(adapt: 16))
            make.centerY.equalTo(titleImageView)
            make.size.equalTo(CGSize(width: adaptView(adapt: 42), height: adaptView(adapt: 42)))
        }

        contentContainerView.snp.makeConstraints { make in
            make.top.equalTo(tabsContainerView.snp.bottom).offset(adaptView(adapt: 12))
            make.leading.trailing.equalTo(scrollContentView)
            // The active child page supplies its preferred height immediately
            // after installation; do not keep a page-specific fixed height here.
            contentContainerHeightConstraint = make.height.equalTo(0).constraint
        }

        profileManagerButton.snp.makeConstraints { make in
            make.top.equalTo(contentContainerView.snp.bottom).offset(adaptView(adapt: 12))
            make.leading.trailing.equalTo(scrollContentView).inset(adaptView(adapt: 16))
            make.bottom.equalTo(scrollContentView).inset(adaptView(adapt: 36))
        }

        profileManagerCardView.snp.makeConstraints { make in
            make.top.equalTo(profileManagerSectionLabel.snp.bottom).offset(adaptView(adapt: 8))
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 82))
        }

        profileManagerSectionLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 2))
            make.top.equalToSuperview()
        }

        profileManagerImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 15))
            make.centerY.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 75), height: adaptView(adapt: 49)))
        }

        profileManagerTitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(profileManagerImageView.snp.trailing).offset(adaptView(adapt: 12))
            make.top.equalToSuperview().offset(adaptView(adapt: 21))
        }

        profileManagerSubtitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(profileManagerTitleLabel)
            make.top.equalTo(profileManagerTitleLabel.snp.bottom).offset(adaptView(adapt: 7))
        }

        profileManagerArrowImageView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.centerY.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 12), height: adaptView(adapt: 14)))
        }
    }

    private func updateTabSelection(animated: Bool) {
        tabButtons.enumerated().forEach { index, button in
            let isSelected = index == currentIndex
            button.setTitleColor(UIColor(hex: isSelected ? /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt() : /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt()), for: .normal)
            button.titleLabel?.font = .systemFont(
                ofSize: adaptView(adapt: 18),
                weight: isSelected ? .semibold : .medium
            )

            if isSelected {
                tabUnderlines[index].isHidden = false
                tabStars[index].isHidden = false
            }
        }

        let updates = {
            self.tabUnderlines.enumerated().forEach { index, underline in
                underline.alpha = index == self.currentIndex ? 1 : 0
            }
            self.tabStars.enumerated().forEach { index, star in
                star.alpha = index == self.currentIndex ? 1 : 0
            }
        }

        let completion: (Bool) -> Void = { _ in
            self.tabUnderlines.enumerated().forEach { index, underline in
                underline.isHidden = index != self.currentIndex
            }
            self.tabStars.enumerated().forEach { index, star in
                star.isHidden = index != self.currentIndex
            }
        }

        if animated {
            UIView.animate(withDuration: 0.2, animations: updates, completion: completion)
        } else {
            updates()
            completion(true)
        }
    }

    private func displayPage(at index: Int, animated: Bool) {
        let updates = {
            self.installPage(at: index)
        }

        if animated {
            UIView.transition(with: contentContainerView, duration: 0.2, options: .transitionCrossDissolve, animations: updates)
        } else {
            updates()
        }
    }

    private func installPage(at index: Int) {
        children.forEach { child in
            child.willMove(toParent: nil)
            child.view.removeFromSuperview()
            child.removeFromParent()
        }

        let viewController = pageViewControllers[index]
        configureContentHeightUpdates(for: viewController)
        scrollContentView.bringSubviewToFront(profileManagerButton)
        addChild(viewController)
        contentContainerView.addSubview(viewController.view)
        viewController.view.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 0, left: adaptView(adapt: 16), bottom: 0, right: adaptView(adapt: 16)))
        }
        viewController.didMove(toParent: self)
    }

    private func configureContentHeightUpdates(for viewController: UIViewController) {
        let update: (CGFloat) -> Void = { [weak self, weak viewController] height in
            guard let self, let viewController,
                  self.pageViewControllers[self.currentIndex] === viewController else { return }
            self.updateContentContainerHeight(height, animated: true)
        }

        if let replyPage = viewController as? replyViewController {
            replyPage.onContentHeightChange = update
            updateContentContainerHeight(replyPage.preferredContentHeight, animated: false)
        } else if let expressPage = viewController as? expressViewController {
            expressPage.onContentHeightChange = update
            updateContentContainerHeight(expressPage.preferredContentHeight, animated: false)
        }
    }

    private func updateContentContainerHeight(_ height: CGFloat, animated: Bool) {
        contentContainerHeightConstraint?.update(offset: height)
        guard animated else { return }
        UIView.animate(withDuration: 0.2) {
            self.view.layoutIfNeeded()
        }
    }

    @objc
    private func tabTapped(_ sender: UIButton) {
        guard sender.tag != currentIndex else { return }
        currentIndex = sender.tag
        updateTabSelection(animated: true)
        displayPage(at: sender.tag, animated: true)
    }

    @objc
    private func handleCrownTap() {
        let payViewController = FBPayViewController(openEntrance: "vip icon")
        payViewController.modalPresentationStyle = .fullScreen
        present(payViewController, animated: false)
    }

    @objc
    private func showProfileManager() {
        tapfeedback()
        BuryUploadUtil.aiReplyTabActivity(activityState: "管理我的人设")
        let profileViewController = ProfileViewController()
        profileViewController.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(profileViewController, animated: true)
    }

    private func startAddPersonaFlow() {
        tapfeedback()
        BuryUploadUtil.aiReplyTabActivity(activityState: "添加人设")

        let addPlace = addPlaceViewController()
        addPlace.managedPresentation = true
        addPlace.onCompletion = { [weak self] places in
            guard let self else { return }

            let chatStyle = chatStyleViewController()
            chatStyle.managedPresentation = true
            chatStyle.onCompletion = { [weak self] styles in
                guard let self else { return }

                let addMessage = addMessageViewController()
                addMessage.managedPresentation = true
                addMessage.onCompletion = { [weak self] profile in
                    guard let self else { return }

                    var completedProfile = profile
                    completedProfile.places = places
                    completedProfile.chatStyles = styles
                    PersonaProfileStore.shared.save(completedProfile)

                    let success = addSuccessViewController()
                    success.managedPresentation = true
                    success.onCompletion = { [weak self] in
                        guard let self else { return }
                        self.navigationController?.popToViewController(self, animated: true)
                    }
                    self.navigationController?.pushViewController(success, animated: true)
                }
                self.navigationController?.pushViewController(addMessage, animated: true)
            }
            self.navigationController?.pushViewController(chatStyle, animated: true)
        }
        navigationController?.pushViewController(addPlace, animated: true)
    }

    private func updateProfileManagerSummary() {
        let count = PersonaProfileStore.shared.profiles.count
        profileManagerTitleLabel.text = "共\(count)个人设"
        profileManagerSubtitleLabel.text = "点击新建与管理"
    }
}

extension AIReplyViewController: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var touchedView = touch.view
        while let currentView = touchedView {
            // 输入框、长按粘贴和按钮点击保留原有响应，只处理非控件区域。
            if currentView is UIControl || currentView is UITextView {
                return false
            }
            touchedView = currentView.superview
        }
        return true
    }
}

extension AIReplyViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        PersonaProfileStore.shared.profiles.count + 1
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.item == 0 {
            return collectionView.dequeueReusableCell(withReuseIdentifier: AddPersonaPreviewCell.reuseIdentifier, for: indexPath)
        }
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PersonaPreviewCell.reuseIdentifier, for: indexPath) as! PersonaPreviewCell
        let profile = PersonaProfileStore.shared.profiles[indexPath.item - 1]
        cell.configure(profile: profile, isCurrent: PersonaProfileStore.shared.currentProfile?.id == profile.id)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        indexPath.item == 0
            ? CGSize(width: adaptView(adapt: 112), height: adaptView(adapt: 74))
            : CGSize(width: adaptView(adapt: 157), height: adaptView(adapt: 77))
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        UIEdgeInsets(top: 0, left: adaptView(adapt: 16), bottom: 0, right: adaptView(adapt: 16))
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.item == 0 {
            startAddPersonaFlow()
            return
        }

        let profile = PersonaProfileStore.shared.profiles[indexPath.item - 1]
        PersonaProfileStore.shared.setCurrentProfile(profile)
        BuryUploadUtil.aiReplyTabActivity(activityState: "切换人设")
        collectionView.reloadData()
    }
}

private final class AddPersonaPreviewCell: UICollectionViewCell {
    static let reuseIdentifier = "AddPersonaPreviewCell"

    private let cardView = UIView()
    private let iconView = UIImageView(image: UIImage(named: "add_icon"))
    private let titleLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        cardView.backgroundColor = UIColor.white.withAlphaComponent(0.77)
        cardView.layer.cornerRadius = adaptView(adapt: 12)
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.white.cgColor
        iconView.contentMode = .scaleAspectFit
        titleLabel.text = "添加人设"
        titleLabel.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        titleLabel.textColor = UIColor(hex: "666666")
        titleLabel.textAlignment = .center
        contentView.addSubview(cardView)
        cardView.addSubview(iconView)
        cardView.addSubview(titleLabel)
        cardView.snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
            make.width.equalTo(adaptView(adapt: 104))
        }
        iconView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 14))
            make.centerX.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 17), height: adaptView(adapt: 17)))
        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(iconView.snp.bottom).offset(adaptView(adapt: 7))
            make.leading.trailing.equalToSuperview()
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

private final class PersonaPreviewCell: UICollectionViewCell {
    static let reuseIdentifier = "PersonaPreviewCell"

    private let cardView = UIView()
    private let backgroundImageView = UIImageView(image: UIImage(named: "home_card_bg"))
    private let avatarImageView = UIImageView()
    private let nameLabel = UILabel()
    private let detailLabel = UILabel()
    private let currentBadgeImageView = UIImageView(image: UIImage(named: "current_icon"))

    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = false
        contentView.clipsToBounds = false
        backgroundImageView.contentMode = .scaleToFill
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = adaptView(adapt: 7)
        nameLabel.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .medium)
        nameLabel.textColor = UIColor(hex: "333333")
        detailLabel.font = .systemFont(ofSize: adaptView(adapt: 12), weight: .regular)
        detailLabel.textColor = UIColor(hex: "666666")
        currentBadgeImageView.contentMode = .scaleAspectFit
        currentBadgeImageView.layer.zPosition = 1
        contentView.addSubview(cardView)
        cardView.addSubview(backgroundImageView)
        cardView.addSubview(avatarImageView)
        cardView.addSubview(nameLabel)
        cardView.addSubview(detailLabel)
        contentView.addSubview(currentBadgeImageView)
        cardView.snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
            make.width.equalTo(adaptView(adapt: 149))
        }
        backgroundImageView.snp.makeConstraints { $0.edges.equalToSuperview() }
        avatarImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 10))
            make.centerY.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 50), height: adaptView(adapt: 62)))
        }
        nameLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView.snp.trailing).offset(adaptView(adapt: 8))
            make.top.equalToSuperview().offset(adaptView(adapt: 18))
            make.trailing.equalToSuperview().inset(adaptView(adapt: 8))
        }
        detailLabel.snp.makeConstraints { make in
            make.leading.equalTo(nameLabel)
            make.top.equalTo(nameLabel.snp.bottom).offset(adaptView(adapt: 7))
            make.trailing.equalTo(nameLabel)
        }
        currentBadgeImageView.snp.makeConstraints { make in
            make.trailing.equalTo(cardView.snp.trailing).offset(adaptView(adapt: 3))
            make.top.equalTo(cardView).offset(adaptView(adapt: -14))
            make.size.equalTo(CGSize(width: adaptView(adapt: 55), height: adaptView(adapt: 38)))
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(profile: PersonaProfile, isCurrent: Bool) {
        nameLabel.text = profile.nickname.isEmpty ? "未命名人设" : profile.nickname
        detailLabel.text = profile.chatStyles.first ?? "未设置聊天风格"
        avatarImageView.image = PersonaProfileStore.shared.displayImage(for: profile, tiltedDefault: true)
        currentBadgeImageView.isHidden = !isCurrent
    }
}
