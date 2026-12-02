//
//  ProfileViewController.swift
//  VeryFriendBoard
//
//  Created by xmiles on 11/9/2026.
//

import UIKit
import SnapKit

final class ProfileViewController: UIViewController {

    private struct PersonaItem {
        let id: UUID
        let name: String
        let avatarName: String?
        let avatarImage: UIImage?
        let places: [String]
        let chatStyles: [String]
        let isCurrent: Bool
    }

    private var personaItems: [PersonaItem] = []

    private let headerBackgroundView = FBLinearFadeGradientView(
        colors: [
            UIColor(hex: "EBEFFF"),
            UIColor(hex: "EEF2FF"),
            UIColor(hex: "F2E6F5")
        ],
        bottomFadeColor: UIColor(hex: "DFE1F8")
    )
    private let backButton = UIButton(type: .custom)
    private let titleLabel = UILabel()
    private let manageButton = UIButton(type: .system)
    private let hintLabel = UILabel()
    private let emptyStateImageView = UIImageView(image: UIImage(named: "no_profile"))
    private let emptyStateLabel = UILabel()
    private let cardsCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = adaptView(adapt: 12)
        layout.minimumInteritemSpacing = 0
        return UICollectionView(frame: .zero, collectionViewLayout: layout)
    }()
   // private let currentMarker = UIImageView(image: UIImage(named: "current_profile"))
    private let addButton = UIButton(type: .system)
    private let deleteButton = UIButton(type: .system)
    private var currentMarkerTopConstraint: Constraint?
    private var isManagingPersonas = false
    private var selectedPersonaIDs = Set<UUID>()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        setupConstraints()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateCurrentMarkerPosition()
    }

    private func setupViews() {
        view.backgroundColor = UIColor(hex: "DFE1F8")

        titleLabel.text = "管理我的人设"
        titleLabel.font = .systemFont(ofSize: adaptView(adapt: 18), weight: .medium)
        titleLabel.textColor = UIColor(hex: "333333")
        titleLabel.textAlignment = .center

        manageButton.setTitle("管理", for: .normal)
        manageButton.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .regular)
        manageButton.setTitleColor(UIColor(hex: "666666"), for: .normal)
        manageButton.addTarget(self, action: #selector(manageTapped), for: .touchUpInside)

        hintLabel.text = "长按并拖动人设可调整排序"
        hintLabel.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        hintLabel.textColor = UIColor(hex: "666666")
        hintLabel.textAlignment = .center

        emptyStateLabel.text = "暂无人设"
        emptyStateLabel.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .regular)
        emptyStateLabel.textColor = UIColor(hex: "666666")
        emptyStateLabel.textAlignment = .center
        emptyStateImageView.contentMode = .scaleAspectFit

        cardsCollectionView.backgroundColor = .clear
        cardsCollectionView.showsVerticalScrollIndicator = false
        cardsCollectionView.isScrollEnabled = false
        cardsCollectionView.dataSource = self
        cardsCollectionView.delegate = self
        cardsCollectionView.register(PersonaCardCell.self, forCellWithReuseIdentifier: PersonaCardCell.reuseIdentifier)
        cardsCollectionView.addGestureRecognizer(UILongPressGestureRecognizer(target: self, action: #selector(handleCardLongPress(_:))))

       // currentMarker.contentMode = .scaleAspectFit

        addButton.setTitle("添加人设", for: .normal)
        addButton.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .semibold)
        addButton.setTitleColor(.white, for: .normal)
        addButton.backgroundColor = UIColor(hex: "5A7BFF")
        addButton.layer.cornerRadius = adaptView(adapt: 23)
        addButton.addTarget(self, action: #selector(addPersonaTapped), for: .touchUpInside)

        deleteButton.setTitle("删除人设", for: .normal)
        deleteButton.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .semibold)
        deleteButton.setTitleColor(.white, for: .normal)
        deleteButton.backgroundColor = UIColor(hex: "FF5A5A")
        deleteButton.layer.cornerRadius = adaptView(adapt: 23)
        deleteButton.isHidden = true
        deleteButton.addTarget(self, action: #selector(deleteSelectedPersonas), for: .touchUpInside)

        backButton.setImage(UIImage(named: "profile_back_btn"), for: .normal)
        backButton.imageView?.contentMode = .scaleAspectFit
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)

        view.addSubview(headerBackgroundView)
        view.addSubview(backButton)
        view.addSubview(titleLabel)
        view.addSubview(manageButton)
        view.addSubview(hintLabel)
        view.addSubview(cardsCollectionView)
        view.addSubview(emptyStateImageView)
        view.addSubview(emptyStateLabel)
        //view.addSubview(currentMarker)
        view.addSubview(addButton)
        view.addSubview(deleteButton)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        reloadPersonaItems()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        BuryUploadUtil.personaManagementActivity(activityState: "管理人设二级页-展示")
    }

    private func setupConstraints() {
        headerBackgroundView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 249))
        }

        backButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.centerY.equalTo(titleLabel)
            make.size.equalTo(CGSize(width: adaptView(adapt: 40), height: adaptView(adapt: 40)))
        }

        titleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalTo(view.safeAreaLayoutGuide.snp.top).offset(adaptView(adapt: 30))
        }

        manageButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.centerY.equalTo(titleLabel)
            make.size.equalTo(CGSize(width: adaptView(adapt: 48), height: adaptView(adapt: 40)))
        }

        hintLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(adaptView(adapt: 15))
            make.centerX.equalToSuperview()
        }

        cardsCollectionView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 133))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.bottom.equalTo(addButton.snp.top).offset(-10)
        }

        emptyStateImageView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 297))
            make.centerX.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 93), height: adaptView(adapt: 93)))
        }

        emptyStateLabel.snp.makeConstraints { make in
            make.top.equalTo(emptyStateImageView.snp.bottom).offset(adaptView(adapt: 18))
            make.centerX.equalToSuperview()
        }

     //   currentMarker.snp.makeConstraints { make in
    //        make.trailing.equalToSuperview().inset(adaptView(adapt: 7))
     //       currentMarkerTopConstraint = make.top.equalToSuperview().offset(adaptView(adapt: 120)).constraint
      //      make.width.equalTo(adaptView(adapt: 80))
    //        make.height.equalTo(adaptView(adapt: 36))
    //    }

        addButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.height.equalTo(adaptView(adapt: 46))
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).inset(adaptView(adapt: 16))
        }

        deleteButton.snp.makeConstraints { make in
            make.edges.equalTo(addButton)
        }
    }

    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func addPersonaTapped() {
        BuryUploadUtil.personaManagementActivity(activityState: "添加人设")
        let addPlace = addPlaceViewController()
        addPlace.managedPresentation = true
        addPlace.onCompletion = { [weak self] places in
            guard let self else { return }
            let chatStyle = chatStyleViewController()
            chatStyle.managedPresentation = true
            chatStyle.trackingPlaces = places.joined(separator: ",")
            chatStyle.onCompletion = { [weak self] styles in
                guard let self else { return }
                let addMessage = addMessageViewController()
                addMessage.managedPresentation = true
                addMessage.trackingPlaces = places.joined(separator: ",")
                addMessage.trackingChatStyles = styles.joined(separator: ",")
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

    @objc private func manageTapped() {
        isManagingPersonas.toggle()
        BuryUploadUtil.personaManagementActivity(activityState: isManagingPersonas ? "管理" : "完成")
        selectedPersonaIDs.removeAll()
        manageButton.setTitle(isManagingPersonas ? "完成" : "管理", for: .normal)
        addButton.isHidden = isManagingPersonas
        deleteButton.isHidden = !isManagingPersonas
       // currentMarker.isHidden = isManagingPersonas || personaItems.isEmpty
        cardsCollectionView.reloadData()
        updateDeleteButtonAppearance()
    }

    @objc private func deleteSelectedPersonas() {
        guard !selectedPersonaIDs.isEmpty else { return }
        BuryUploadUtil.personaManagementActivity(activityState: "删除")

        let confirmationViewController = ProfileDeletionConfirmationViewController()
        confirmationViewController.onConfirm = { [weak self] in
            BuryUploadUtil.personaManagementActivity(activityState: "确认删除")
            self?.performDeleteSelectedPersonas()
        }
        present(confirmationViewController, animated: true)
    }

    private func performDeleteSelectedPersonas() {
        let profiles = PersonaProfileStore.shared.profiles.filter { selectedPersonaIDs.contains($0.id) }
        profiles.forEach(PersonaProfileStore.shared.delete)
        selectedPersonaIDs.removeAll()
        isManagingPersonas = false
        manageButton.setTitle("管理", for: .normal)
        addButton.isHidden = false
        deleteButton.isHidden = true
        reloadPersonaItems()
    }

    private func updateDeleteButtonAppearance() {
        let enabled = !selectedPersonaIDs.isEmpty
        deleteButton.isEnabled = enabled
        deleteButton.alpha = enabled ? 1 : 0.45
    }

    private func reloadPersonaItems() {
        let profiles = PersonaProfileStore.shared.profiles
        personaItems = profiles.enumerated().map { index, profile in
            PersonaItem(
                id: profile.id,
                name: profile.nickname.isEmpty ? "未命名人设" : profile.nickname,
                avatarName: profile.avatarFilename,
                avatarImage: PersonaProfileStore.shared.displayImage(for: profile),
                places: profile.places,
                chatStyles: profile.chatStyles,
                isCurrent: index == 0
            )
        }
        cardsCollectionView.reloadData()
        cardsCollectionView.isScrollEnabled = personaItems.count > 3
    //    currentMarker.isHidden = personaItems.isEmpty || isManagingPersonas
        hintLabel.isHidden = false
        cardsCollectionView.isHidden = personaItems.isEmpty
        emptyStateImageView.isHidden = !personaItems.isEmpty
        emptyStateLabel.isHidden = !personaItems.isEmpty
        updateDeleteButtonAppearance()
    }

    @objc private func handleCardLongPress(_ gesture: UILongPressGestureRecognizer) {
        let location = gesture.location(in: cardsCollectionView)
        switch gesture.state {
        case .began:
            guard let indexPath = cardsCollectionView.indexPathForItem(at: location) else { return }
            cardsCollectionView.beginInteractiveMovementForItem(at: indexPath)
        case .changed:
            cardsCollectionView.updateInteractiveMovementTargetPosition(location)
        case .ended:
            cardsCollectionView.endInteractiveMovement()
        default:
            cardsCollectionView.cancelInteractiveMovement()
        }
    }

    private func updateCurrentMarkerPosition() {
        guard let currentIndex = personaItems.firstIndex(where: \.isCurrent),
              let attributes = cardsCollectionView.layoutAttributesForItem(at: IndexPath(item: currentIndex, section: 0)) else { return }
        let cardFrame = cardsCollectionView.convert(attributes.frame, to: view)
        currentMarkerTopConstraint?.update(offset: cardFrame.minY - adaptView(adapt: 13))
    }
}

private final class ProfileDeletionConfirmationViewController: UIViewController {

    var onConfirm: (() -> Void)?

    init() {
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private let dimmingView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        return view
    }()

    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = adaptView(adapt: 16)
        view.layer.masksToBounds = true
        return view
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "确认删除？"
        label.font = .systemFont(ofSize: adaptView(adapt: 18), weight: .semibold)
        label.textColor = UIColor(hex: "333333")
        label.textAlignment = .center
        return label
    }()

    private let messageLabel: UILabel = {
        let label = UILabel()
        label.text = "删除后人设不可恢复"
        label.font = .systemFont(ofSize: adaptView(adapt: 15), weight: .regular)
        label.textColor = UIColor(hex: "666666")
        label.textAlignment = .center
        return label
    }()

    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(systemName: "xmark"), for: .normal)
        button.tintColor = UIColor(hex: "999999")
        button.imageView?.contentMode = .scaleAspectFit
        button.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        return button
    }()

    private lazy var confirmButton = makeActionButton(
        title: "确定",
        titleColor: UIColor(hex: "666666"),
        backgroundColor: UIColor(hex: "F6F6F6"),
        font: .systemFont(ofSize: adaptView(adapt: 16), weight: .regular),
        action: #selector(confirmTapped)
    )

    private lazy var cancelButton = makeActionButton(
        title: "再想想",
        titleColor: .white,
        backgroundColor: UIColor(hex: "5A7BFF"),
        font: .systemFont(ofSize: adaptView(adapt: 15), weight: .regular),
        action: #selector(cancelTapped)
    )

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        view.addSubview(dimmingView)
        view.addSubview(containerView)
        [titleLabel, messageLabel, closeButton, confirmButton, cancelButton].forEach(containerView.addSubview)

        dimmingView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        containerView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 293), height: adaptView(adapt: 182)))
        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 28))
            make.centerX.equalToSuperview()
        }
        messageLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(adaptView(adapt: 10))
            make.centerX.equalToSuperview()
            make.width.equalTo(adaptView(adapt: 247))
        }
        closeButton.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 12))
            make.trailing.equalToSuperview().inset(adaptView(adapt: 14))
            make.size.equalTo(CGSize(width: adaptView(adapt: 20), height: adaptView(adapt: 20)))
        }
        confirmButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 17))
            make.bottom.equalToSuperview().inset(adaptView(adapt: 22))
            make.size.equalTo(CGSize(width: adaptView(adapt: 125), height: adaptView(adapt: 50)))
        }
        cancelButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 17))
            make.centerY.size.equalTo(confirmButton)
        }
    }

    private func makeActionButton(
        title: String,
        titleColor: UIColor,
        backgroundColor: UIColor,
        font: UIFont,
        action: Selector
    ) -> UIButton {
        let button = UIButton(type: .custom)
        button.setTitle(title, for: .normal)
        button.setTitleColor(titleColor, for: .normal)
        button.backgroundColor = backgroundColor
        button.titleLabel?.font = font
        button.layer.cornerRadius = adaptView(adapt: 25)
        button.layer.masksToBounds = true
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }

    @objc private func cancelTapped() {
        dismiss(animated: true)
    }

    @objc private func confirmTapped() {
        let confirmation = onConfirm
        dismiss(animated: true) {
            confirmation?()
        }
    }
}

extension ProfileViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        personaItems.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PersonaCardCell.reuseIdentifier, for: indexPath) as? PersonaCardCell else {
            return UICollectionViewCell()
        }
        let item = personaItems[indexPath.item]
        cell.configure(
            name: item.name,
            avatarName: item.avatarName,
            avatarImage: item.avatarImage,
            places: item.places,
            chatStyles: item.chatStyles,
            isManaging: isManagingPersonas,
            isSelectedForDeletion: selectedPersonaIDs.contains(item.id)
        )
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: collectionView.bounds.width, height: adaptView(adapt: 96))
    }

    func collectionView(_ collectionView: UICollectionView, canMoveItemAt indexPath: IndexPath) -> Bool { true }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard isManagingPersonas else {
            let profileID = personaItems[indexPath.item].id
            guard let profile = PersonaProfileStore.shared.profiles.first(where: { $0.id == profileID }) else { return }
            navigationController?.pushViewController(ProfileDetailViewController(profile: profile), animated: true)
            return
        }
        let id = personaItems[indexPath.item].id
        if selectedPersonaIDs.contains(id) {
            selectedPersonaIDs.remove(id)
        } else {
            selectedPersonaIDs.insert(id)
        }
        BuryUploadUtil.personaManagementActivity(activityState: "勾选人设")
        collectionView.reloadItems(at: [indexPath])
        updateDeleteButtonAppearance()
    }

    func collectionView(_ collectionView: UICollectionView, moveItemAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {
        let movedItem = personaItems.remove(at: sourceIndexPath.item)
        personaItems.insert(movedItem, at: destinationIndexPath.item)
        PersonaProfileStore.shared.reorderProfiles(by: personaItems.map(\.id))
        BuryUploadUtil.personaManagementActivity(activityState: "拖动修改排序")
        DispatchQueue.main.async { [weak self] in
            self?.updateCurrentMarkerPosition()
        }
    }

}

private final class PersonaCardCell: UICollectionViewCell {
    static let reuseIdentifier = "PersonaCardCell"
    private let cardContainer = UIView()
    private let selectionImageView = UIImageView()
    private var cardLeadingConstraint: Constraint?
    private let cardBackgroundView = FBLinearFadeGradientView(
        colors: [
            UIColor(hex: "F7F0FF"),
            UIColor(hex: "EFF4FF"),
            UIColor(hex: "F0FFFD")
        ],
        bottomFadeColor: UIColor(hex: "FEFEFE")
    )
    private let avatarBackgroundView = FBLinearFadeGradientView(
        colors: [UIColor(hex: "7B68F8"), UIColor(hex: "A89FFC")],
        bottomFadeColor: UIColor(hex: "A89FFC")
    )
    private let avatarImageView = UIImageView()
    private let nameLabel = UILabel()
    private let tagContainer = UIView()
    private let tagLabel = UILabel()
    private let traitsLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.backgroundColor = .clear
        cardContainer.backgroundColor = UIColor(hex: "FEFEFE")
        cardContainer.layer.cornerRadius = adaptView(adapt: 16)
        cardContainer.layer.borderWidth = 2
        cardContainer.layer.borderColor = UIColor.white.cgColor
        cardContainer.layer.masksToBounds = true

        avatarBackgroundView.layer.cornerRadius = adaptView(adapt: 27.5)
        avatarBackgroundView.layer.masksToBounds = true

        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true

        nameLabel.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .medium)
        nameLabel.textColor = UIColor(hex: "333333")

        tagLabel.font = .systemFont(ofSize: adaptView(adapt: 12), weight: .regular)
        tagLabel.textColor = UIColor(hex: "466BFF")
        tagLabel.textAlignment = .center

        tagContainer.backgroundColor = UIColor(hex: "E3E5FF")
        tagContainer.layer.cornerRadius = adaptView(adapt: 4)
        tagContainer.layer.masksToBounds = true

        traitsLabel.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        traitsLabel.textColor = UIColor(hex: "666666")
        traitsLabel.numberOfLines = 2
        traitsLabel.lineBreakMode = .byCharWrapping
        traitsLabel.setContentCompressionResistancePriority(.required, for: .vertical)

        nameLabel.setContentCompressionResistancePriority(.defaultHigh, for: .horizontal)
        nameLabel.setContentHuggingPriority(.required, for: .horizontal)

        tagLabel.setContentHuggingPriority(.required, for: .horizontal)
        tagLabel.setContentCompressionResistancePriority(.defaultHigh, for: .horizontal)
        tagLabel.numberOfLines = 1
        tagLabel.lineBreakMode = .byTruncatingTail

        contentView.addSubview(selectionImageView)
        contentView.addSubview(cardContainer)
        cardContainer.addSubview(cardBackgroundView)
        cardContainer.addSubview(avatarBackgroundView)
        avatarBackgroundView.addSubview(avatarImageView)
        cardContainer.addSubview(nameLabel)
        cardContainer.addSubview(tagContainer)
        tagContainer.addSubview(tagLabel)
        cardContainer.addSubview(traitsLabel)

        selectionImageView.contentMode = .scaleAspectFit
        selectionImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.centerY.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 20), height: adaptView(adapt: 20)))
        }
        cardContainer.snp.makeConstraints { make in
            cardLeadingConstraint = make.leading.equalToSuperview().constraint
            make.top.bottom.trailing.equalToSuperview()
        }

        cardBackgroundView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 52))
        }
        avatarBackgroundView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.centerY.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 55), height: adaptView(adapt: 55)))
        }
        avatarImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        tagContainer.snp.makeConstraints { make in
            make.width.lessThanOrEqualTo(adaptView(adapt: 120))
            make.height.equalTo(adaptView(adapt: 20))
            make.leading.equalTo(nameLabel.snp.trailing).offset(adaptView(adapt: 8))
            make.centerY.equalTo(nameLabel)
            make.trailing.lessThanOrEqualToSuperview().inset(adaptView(adapt: 12))
        }
        tagLabel.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(adaptView(adapt: 1))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 4))
        }
        nameLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarBackgroundView.snp.trailing).offset(adaptView(adapt: 16))
            make.top.greaterThanOrEqualToSuperview().inset(adapt(16))
            make.top.equalToSuperview().inset(adaptView(adapt: 18)).priority(.high)
        }
        traitsLabel.snp.makeConstraints { make in
            make.leading.equalTo(nameLabel)
            make.top.equalTo(nameLabel.snp.bottom).offset(adaptView(adapt: 7))
            make.trailing.equalToSuperview().inset(adaptView(adapt: 12))
            make.bottom.lessThanOrEqualToSuperview().inset(adaptView(adapt: 16))
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        traitsLabel.preferredMaxLayoutWidth = traitsLabel.bounds.width
    }

    func configure(
        name: String,
        avatarName: String?,
        avatarImage: UIImage?,
        places: [String],
        chatStyles: [String],
        isManaging: Bool,
        isSelectedForDeletion: Bool
    ) {
        nameLabel.text = name
        avatarImageView.image = avatarImage ?? avatarName.flatMap { UIImage(named: $0) } ?? UIImage(named: "user_icon")
        tagLabel.text = places.isEmpty ? "未设置场合" : places.joined(separator: " · ")
        traitsLabel.text = chatStyles.isEmpty ? "未设置聊天风格" : chatStyles.enumerated().map { index, style in
            switch index {
            case 0:
                return style
            case let index where index.isMultiple(of: 3):
                return "\n\(style)"
            default:
                return "  ·  \(style)"
            }
        }.joined()
        selectionImageView.isHidden = !isManaging
        selectionImageView.image = UIImage(named: isSelectedForDeletion ? "profile_selected" : "profile_unselected")
        cardLeadingConstraint?.update(offset: isManaging ? adaptView(adapt: 36) : 0)
    }
}
