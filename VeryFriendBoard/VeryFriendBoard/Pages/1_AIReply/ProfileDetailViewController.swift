//
//  ProfileDetailViewController.swift
//  VeryFriendBoard
//
//  Created by xmiles on 14/9/2026.
//

import UIKit
import SnapKit

/// Shows the selections that belong to one persona. The controller receives a
/// complete record so a card always opens the detail for the persona it represents.
final class ProfileDetailViewController: UIViewController {

    private var profile: PersonaProfile

    private let backgroundImageView = UIImageView(image: UIImage(named: "profile_detail_bg"))
    private let cardBackgroundImageView = UIImageView(image: UIImage(named: "profile_card_bg"))
    private let clipImageView = UIImageView(image: UIImage(named: "detail_img"))
    private let backButton = UIButton(type: .custom)
    private let avatarContainerView = UIView()
    private let avatarImageView = UIImageView()
    private let nameLabel = UILabel()
    private let ageLabel = UILabel()
    private let currentPersonaBadge = UIImageView(image: UIImage(named: "logo_icon"))
    private let editButton = UIButton(type: .custom)
    private let tagScrollView = UIScrollView()
    private let tagContentView = UIView()
    private let detailSectionsStackView = UIStackView()

    init(profile: PersonaProfile) {
        self.profile = profile
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        setupConstraints()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        if let savedProfile = PersonaProfileStore.shared.profiles.first(where: { $0.id == profile.id }) {
            profile = savedProfile
        }
        refreshProfileContent()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        BuryUploadUtil.personaManagementActivity(activityState: "人设详情页-展示")
    }

    private func setupViews() {
        view.backgroundColor = UIColor(hex: "DFE1F8")

        backgroundImageView.contentMode = .scaleToFill
        cardBackgroundImageView.contentMode = .scaleToFill
        clipImageView.contentMode = .scaleAspectFit

        backButton.setImage(UIImage(named: "profile_back_btn"), for: .normal)
        backButton.imageView?.contentMode = .scaleAspectFit
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)

        avatarContainerView.backgroundColor = .white
        avatarContainerView.layer.cornerRadius = adapt(16)
        avatarContainerView.layer.borderWidth = adapt(2)
        avatarContainerView.layer.borderColor = UIColor.white.cgColor
        avatarContainerView.layer.masksToBounds = true

        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true

        nameLabel.font = .systemFont(ofSize: adapt(19), weight: .semibold)
        nameLabel.textColor = UIColor(hex: "333333")
        nameLabel.textAlignment = .center

        ageLabel.font = .systemFont(ofSize: adapt(14), weight: .regular)
        ageLabel.textColor = UIColor(hex: "666666")
        ageLabel.textAlignment = .center

        editButton.setTitle("修改人设", for: .normal)
        editButton.setTitleColor(.white, for: .normal)
        editButton.titleLabel?.font = .systemFont(ofSize: adapt(14), weight: .semibold)
        editButton.backgroundColor = UIColor(hex: "5A7BFF")
        editButton.layer.cornerRadius = adapt(23)
        editButton.addTarget(self, action: #selector(editTapped), for: .touchUpInside)

        currentPersonaBadge.contentMode = .scaleAspectFit
        refreshProfileContent()

        view.addSubview(backgroundImageView)
        view.addSubview(cardBackgroundImageView)
        view.addSubview(clipImageView)
        view.addSubview(backButton)
        view.addSubview(avatarContainerView)
        avatarContainerView.addSubview(avatarImageView)
        view.addSubview(currentPersonaBadge)
        view.addSubview(nameLabel)
        view.addSubview(ageLabel)
        view.addSubview(editButton)

        tagScrollView.showsVerticalScrollIndicator = false
        tagScrollView.showsHorizontalScrollIndicator = false
        tagScrollView.bounces = false
        tagScrollView.alwaysBounceHorizontal = false
        tagScrollView.isDirectionalLockEnabled = true
        tagScrollView.contentInsetAdjustmentBehavior = .never

        detailSectionsStackView.axis = .vertical
        detailSectionsStackView.alignment = .fill
        detailSectionsStackView.distribution = .fill
        detailSectionsStackView.spacing = adapt(14)
        [
            makeTagSection(title: "爱好", tags: profile.hobbies, wrapsTags: false),
            makeTagSection(title: "聊天风格", tags: profile.chatStyles, wrapsTags: true),
            makeTagSection(title: "应用场景", tags: profile.places, wrapsTags: false)
        ].forEach(detailSectionsStackView.addArrangedSubview)
        view.addSubview(tagScrollView)
        tagScrollView.addSubview(tagContentView)
        tagContentView.addSubview(detailSectionsStackView)
    }

    private func setupConstraints() {
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        cardBackgroundImageView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adapt(111))
            make.leading.trailing.equalToSuperview().inset(adapt(17))
            make.height.equalTo(cardBackgroundImageView.snp.width).multipliedBy(586.0 / 341.0)
        }
        backButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adapt(16))
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(adapt(4))
            make.size.equalTo(CGSize(width: adapt(40), height: adapt(40)))
        }
        clipImageView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adapt(57))
            make.trailing.equalToSuperview().inset(adapt(50))
            make.size.equalTo(CGSize(width: adapt(126), height: adapt(86)))
        }
        avatarContainerView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adapt(195))
            make.centerX.equalToSuperview()
            make.size.equalTo(CGSize(width: adapt(131), height: adapt(156)))
        }
        avatarImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        currentPersonaBadge.snp.makeConstraints { make in
            make.leading.equalTo(avatarContainerView.snp.leading).offset(-adapt(14))
            make.top.equalTo(avatarContainerView.snp.top).offset(-adapt(10))
            make.size.equalTo(CGSize(width: adapt(36), height: adapt(56)))
        }
        nameLabel.snp.makeConstraints { make in
            make.top.equalTo(avatarContainerView.snp.bottom).offset(adapt(12))
            make.leading.trailing.equalToSuperview().inset(adapt(40))
        }
        ageLabel.snp.makeConstraints { make in
            make.top.equalTo(nameLabel.snp.bottom).offset(adapt(16))
            make.leading.trailing.equalTo(nameLabel)
        }
        tagScrollView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adapt(423))
            make.leading.trailing.equalToSuperview().inset(adapt(46))
            make.bottom.equalTo(cardBackgroundImageView.snp.bottom).inset(adapt(26))
        }
        tagContentView.snp.makeConstraints { make in
            make.edges.equalTo(tagScrollView.contentLayoutGuide)
            make.width.equalTo(tagScrollView.frameLayoutGuide)
        }
        detailSectionsStackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        editButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(adapt(16))
            make.height.equalTo(adapt(46))
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).inset(adapt(20))
        }
    }

    private func refreshProfileContent() {
        avatarImageView.image = PersonaProfileStore.shared.displayImage(for: profile)
        nameLabel.text = profile.nickname.isEmpty ? "未命名人设" : profile.nickname
        ageLabel.text = profile.age.map { "年龄: \($0)岁" } ?? "年龄: 未设置"
        currentPersonaBadge.isHidden = false
    }

    private func makeTagSection(title: String, tags: [String], wrapsTags: Bool) -> UIView {
        let containerView = UIView()
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: adapt(15), weight: .medium)
        titleLabel.textColor = UIColor(hex: "333333")

        let values = tags.isEmpty ? ["未设置"] : (wrapsTags ? tags : Array(tags.prefix(3)))
        let rows = stride(from: 0, to: values.count, by: 3).map { start in
            Array(values[start..<min(start + 3, values.count)])
        }
        let tagsStackView = UIStackView()
        tagsStackView.axis = .vertical
        tagsStackView.alignment = .fill
        tagsStackView.distribution = .fill
        tagsStackView.spacing = adapt(8)
        rows.forEach { row in
            let rowStackView = UIStackView()
            rowStackView.axis = .horizontal
            rowStackView.alignment = .fill
            rowStackView.distribution = wrapsTags ? .fill : .fillEqually
            rowStackView.spacing = adapt(8)
            row.forEach { value in
                let tagLabel = makeTagLabel(value)
                rowStackView.addArrangedSubview(tagLabel)
                if wrapsTags {
                    tagLabel.setContentHuggingPriority(.required, for: .horizontal)
                    tagLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
                    tagLabel.snp.makeConstraints { make in
                        make.width.equalTo(adapt(89))
                    }
                }
            }
            if wrapsTags {
                // This flexible spacer consumes the remainder of an incomplete row,
                // keeping every visible tag at the design's fixed width.
                rowStackView.addArrangedSubview(UIView())
            }
            tagsStackView.addArrangedSubview(rowStackView)
            rowStackView.snp.makeConstraints { make in
                make.height.equalTo(adapt(38))
            }
        }

        containerView.addSubview(titleLabel)
        containerView.addSubview(tagsStackView)
        titleLabel.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        tagsStackView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(adapt(12))
            make.leading.trailing.bottom.equalToSuperview()
        }
        return containerView
    }

    private func makeTagLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: adapt(14), weight: .regular)
        label.textColor = UIColor(hex: "333333")
        label.textAlignment = .center
        label.backgroundColor = UIColor.white.withAlphaComponent(0.66)
        label.layer.cornerRadius = adapt(19)
        label.layer.masksToBounds = true
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.75
        return label
    }

    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func editTapped() {
        BuryUploadUtil.personaManagementActivity(activityState: "修改人设")
        let addPlace = addPlaceViewController()
        addPlace.managedPresentation = true
        addPlace.initialPlaces = profile.places
        addPlace.trackingChatStyles = profile.chatStyles.joined(separator: ",")
        addPlace.trackingGender = profile.gender == .male ? "男" : "女"
        addPlace.trackingAge = profile.age.map(String.init) ?? ""
        addPlace.trackingHobbies = profile.hobbies.joined(separator: ",")
        addPlace.onCompletion = { [weak self] places in
            guard let self else { return }
            let chatStyle = chatStyleViewController()
            chatStyle.managedPresentation = true
            chatStyle.initialChatStyles = self.profile.chatStyles
            chatStyle.trackingPlaces = places.joined(separator: ",")
            chatStyle.trackingGender = self.profile.gender == .male ? "男" : "女"
            chatStyle.trackingAge = self.profile.age.map(String.init) ?? ""
            chatStyle.trackingHobbies = self.profile.hobbies.joined(separator: ",")
            chatStyle.onCompletion = { [weak self] styles in
                guard let self else { return }
                let addMessage = addMessageViewController()
                addMessage.managedPresentation = true
                addMessage.initialProfile = self.profile
                addMessage.trackingPlaces = places.joined(separator: ",")
                addMessage.trackingChatStyles = styles.joined(separator: ",")
                addMessage.onCompletion = { [weak self] editedProfile in
                    guard let self else { return }
                    var savedProfile = editedProfile
                    savedProfile.places = places
                    savedProfile.chatStyles = styles
                    PersonaProfileStore.shared.save(savedProfile)
                    self.profile = savedProfile

                    let success = addSuccessViewController()
                    success.managedPresentation = true
                    success.onCompletion = { [weak self] in
                        guard let navigationController = self?.navigationController,
                              let profileViewController = navigationController.viewControllers.first(where: { $0 is ProfileViewController }) else {
                            return
                        }
                        navigationController.popToViewController(profileViewController, animated: true)
                    }
                    self.navigationController?.pushViewController(success, animated: true)
                }
                self.navigationController?.pushViewController(addMessage, animated: true)
            }
            self.navigationController?.pushViewController(chatStyle, animated: true)
        }
        navigationController?.pushViewController(addPlace, animated: true)
    }
}
