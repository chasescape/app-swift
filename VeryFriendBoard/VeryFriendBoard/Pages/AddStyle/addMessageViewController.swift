//
//  addMessageViewController.swift
//  VeryFriendBoard
//

import PhotosUI
import UIKit
import SnapKit

final class addMessageViewController: UIViewController {
    /// `true` when this screen belongs to Profile's add-persona flow.
    var managedPresentation = false
    var onCompletion: ((PersonaProfile) -> Void)?

    /// When supplied, the page edits this record instead of creating a new one.
    var initialProfile: PersonaProfile?
    var trackingPlaces = ""
    var trackingChatStyles = ""

    /// The final slot is replaced with the user's custom hobby when provided.
    private var hobbyOptions = ["听歌", "观影", "阅读", "美食", "旅行", "+ 自定义"]
    private var selectedHobbies = Set<String>()
    private var selectedGender: PersonaProfile.Gender = .male
    private var selectedAvatar: UIImage?
    private weak var customHobbyButton: UIButton?

    private let backgroundImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "onboarding_style_bg"))
        imageView.contentMode = .scaleToFill
        return imageView
    }()
    private let managedHeaderBackgroundView = FBLinearFadeGradientView(
        colors: [UIColor(hex: "EBEFFF"), UIColor(hex: "EEF2FF"), UIColor(hex: "F2E6F5")],
        bottomFadeColor: UIColor(hex: "DFE1F8")
    )
    private let backButton = UIButton(type: .custom)

    private let scrollView = UIScrollView()
    private let contentView = UIView()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "为人设添加信息～"
        label.font = .systemFont(ofSize: adaptView(adapt: 24), weight: .semibold)
        label.textColor = UIColor(hex: "333333")
        return label
    }()

    private let avatarButton: UIButton = {
        let button = UIButton(type: .custom)
       // button.backgroundColor = UIColor.white.withAlphaComponent(0.66)
        button.layer.cornerRadius = adaptView(adapt: 39.5)
        button.clipsToBounds = true
        button.imageView?.contentMode = .scaleAspectFill
        button.setImage(UIImage(named: "user_icon"), for: .normal)
        return button
    }()

    private let cameraImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "camera_icon"))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let avatarHintLabel: UILabel = {
        let label = UILabel()
        label.text = "点击设置头像"
        label.font = .systemFont(ofSize: adaptView(adapt: 14))
        label.textColor = UIColor(hex: "666666")
        return label
    }()

    private let nicknameField = addMessageViewController.makeTextField(placeholder: "输入人设简称", keyboardType: .default)
    private let ageField = addMessageViewController.makeTextField(placeholder: "输入岁数", keyboardType: .numberPad)
    private lazy var maleButton = makeGenderButton(title: "男", normalIcon: "boy_icon", selectedIcon: "boy_icon_selected", gender: .male)
    private lazy var femaleButton = makeGenderButton(title: "女", normalIcon: "girl_icon", selectedIcon: "girl_icon_selected", gender: .female)
    private let hobbiesStack = UIStackView()

    private let skipButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("跳过", for: .normal)
        button.setTitleColor(UIColor(hex: "666666"), for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 16))
        return button
    }()

    private let nextButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle("下一步", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .semibold)
        button.backgroundColor = UIColor(hex: "5A7BFF")
        button.layer.cornerRadius = adaptView(adapt: 22.5)
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(hex: "DFE1F8")
        setupViews()
        setupConstraints()
        restoreInitialProfile()
        updateGenderButtons()
    }

    private func restoreInitialProfile() {
        guard let profile = initialProfile else { return }
        nicknameField.text = profile.nickname
        ageField.text = profile.age.map(String.init)
        selectedGender = profile.gender
        selectedHobbies = Set(profile.hobbies)
        if let customHobby = profile.hobbies.first(where: { !hobbyOptions.dropLast().contains($0) }) {
            let customIndex = hobbyOptions.index(before: hobbyOptions.endIndex)
            hobbyOptions[customIndex] = customHobby
            customHobbyButton?.setTitle(customHobby, for: .normal)
        }
        if let image = PersonaProfileStore.shared.image(for: profile) {
            selectedAvatar = image
            avatarButton.setImage(image, for: .normal)
        }

        for case let row as UIStackView in hobbiesStack.arrangedSubviews {
            for case let button as UIButton in row.arrangedSubviews {
                if selectedHobbies.contains(button.title(for: .normal) ?? "") {
                    updateHobbyButton(button, selected: true)
                }
            }
        }
    }

    private static func makeTextField(placeholder: String, keyboardType: UIKeyboardType) -> UITextField {
        let field = UITextField()
        field.placeholder = placeholder
        field.font = .systemFont(ofSize: adaptView(adapt: 16))
        field.textColor = UIColor(hex: "333333")
        field.keyboardType = keyboardType
        field.backgroundColor = UIColor.white.withAlphaComponent(0.66)
        field.layer.cornerRadius = adaptView(adapt: 16)
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: adaptView(adapt: 24), height: 1))
        field.leftViewMode = .always
        return field
    }

    private func setupViews() {
        view.addSubview(backgroundImageView)
        view.addSubview(managedHeaderBackgroundView)
        view.addSubview(backButton)
        view.addSubview(skipButton)
        view.addSubview(nextButton)
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        [titleLabel, avatarButton, cameraImageView, avatarHintLabel, nicknameField, maleButton, femaleButton, ageField, hobbiesStack].forEach(contentView.addSubview)

        hobbiesStack.axis = .vertical
        hobbiesStack.distribution = .fillEqually
        hobbiesStack.spacing = adaptView(adapt: 8)
        for row in [Array(hobbyOptions.prefix(3)), Array(hobbyOptions.suffix(3))] {
            let stack = UIStackView()
            stack.axis = .horizontal
            stack.distribution = .fillEqually
            stack.spacing = adaptView(adapt: 8)
            row.forEach { title in
                let button = makeHobbyButton(title: title)
                if title == "+ 自定义" {
                    customHobbyButton = button
                    button.setTitleColor(UIColor(hex: "4166F8"), for: .normal)
                }
                stack.addArrangedSubview(button)
            }
            hobbiesStack.addArrangedSubview(stack)
        }

        avatarButton.addTarget(self, action: #selector(selectAvatar), for: .touchUpInside)
        skipButton.addTarget(self, action: #selector(advance), for: .touchUpInside)
        nextButton.addTarget(self, action: #selector(advance), for: .touchUpInside)
        view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(endEditing)))
        backButton.setImage(UIImage(named: "profile_back_btn"), for: .normal)
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        backgroundImageView.isHidden = managedPresentation
        managedHeaderBackgroundView.isHidden = !managedPresentation
        backButton.isHidden = !managedPresentation
        skipButton.isHidden = managedPresentation
        // The managed flow's scroll view begins at the page top; keep navigation tappable above it.
        view.bringSubviewToFront(backButton)
    }

    private func setupConstraints() {
        backgroundImageView.snp.makeConstraints { $0.edges.equalToSuperview() }
        managedHeaderBackgroundView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 249))
        }
        backButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(adaptView(adapt: 4))
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.size.equalTo(CGSize(width: adaptView(adapt: 40), height: adaptView(adapt: 40)))
        }
        skipButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(adaptView(adapt: 4))
            make.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.height.equalTo(adaptView(adapt: 36))
        }
        nextButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-adaptView(adapt: 23))
            make.height.equalTo(adaptView(adapt: 45))
        }
        scrollView.snp.makeConstraints { make in
            if managedPresentation {
                make.top.equalToSuperview()
            } else {
                make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(adaptView(adapt: 26))
            }
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(nextButton.snp.top).offset(-adaptView(adapt: 12))
        }
        contentView.snp.makeConstraints { make in
            make.edges.equalTo(scrollView.contentLayoutGuide)
            make.width.equalTo(scrollView.frameLayoutGuide)
        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: managedPresentation ? 60 : 9))
            make.leading.equalToSuperview().inset(adaptView(adapt: 21))
        }
        avatarButton.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(adaptView(adapt: 56))
            make.centerX.equalToSuperview()
            make.size.equalTo(adaptView(adapt: 79))
        }
        cameraImageView.snp.makeConstraints { make in
            make.size.equalTo(adaptView(adapt: 23))
            make.trailing.equalTo(avatarButton.snp.trailing).offset(adaptView(adapt: -3))
            make.bottom.equalTo(avatarButton.snp.bottom).inset(adaptView(adapt: 3))
        }
        avatarHintLabel.snp.makeConstraints { make in
            make.top.equalTo(avatarButton.snp.bottom).offset(adaptView(adapt: 9))
            make.centerX.equalToSuperview()
        }
        nicknameField.snp.makeConstraints { make in
            make.top.equalTo(avatarHintLabel.snp.bottom).offset(adaptView(adapt: 58))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.height.equalTo(adaptView(adapt: 48))
        }
        let nicknameLabel = makeSectionLabel("人设简称")
        contentView.addSubview(nicknameLabel)
        nicknameLabel.snp.makeConstraints { make in
            make.leading.equalTo(nicknameField.snp.leading).offset(adaptView(adapt: 5))
            make.bottom.equalTo(nicknameField.snp.top).offset(-adaptView(adapt: 16))
        }
        maleButton.snp.makeConstraints { make in
            make.top.equalTo(nicknameField.snp.bottom).offset(adaptView(adapt: 54))
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.width.equalTo(adaptView(adapt: 128))
            make.height.equalTo(adaptView(adapt: 48))
        }
        femaleButton.snp.makeConstraints { make in
            make.leading.equalTo(maleButton.snp.trailing).offset(adaptView(adapt: 12))
            make.centerY.size.equalTo(maleButton)
        }
        let genderLabel = makeSectionLabel("设置TA的性别")
        contentView.addSubview(genderLabel)
        genderLabel.snp.makeConstraints { make in
            make.leading.equalTo(maleButton.snp.leading).offset(adaptView(adapt: 4))
            make.bottom.equalTo(maleButton.snp.top).offset(-adaptView(adapt: 16))
        }
        ageField.snp.makeConstraints { make in
            make.top.equalTo(maleButton.snp.bottom).offset(adaptView(adapt: 54))
            make.leading.trailing.height.equalTo(nicknameField)
        }
        let ageLabel = makeSectionLabel("设置TA的年龄")
        contentView.addSubview(ageLabel)
        ageLabel.snp.makeConstraints { make in
            make.leading.equalTo(ageField.snp.leading).offset(adaptView(adapt: 5))
            make.bottom.equalTo(ageField.snp.top).offset(-adaptView(adapt: 16))
        }
        hobbiesStack.snp.makeConstraints { make in
            make.top.equalTo(ageField.snp.bottom).offset(adaptView(adapt: 54))
            make.leading.trailing.equalTo(nicknameField)
            make.height.equalTo(adaptView(adapt: 104))
            make.bottom.equalToSuperview().inset(adaptView(adapt: 16))
        }
        let hobbiesLabel = makeSectionLabel("为他选择几个爱好")
        contentView.addSubview(hobbiesLabel)
        hobbiesLabel.snp.makeConstraints { make in
            make.leading.equalTo(hobbiesStack.snp.leading).offset(adaptView(adapt: 5))
            make.bottom.equalTo(hobbiesStack.snp.top).offset(-adaptView(adapt: 16))
        }
    }

    private func makeSectionLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .medium)
        label.textColor = UIColor(hex: "333333")
        return label
    }

    private func makeGenderButton(title: String, normalIcon: String, selectedIcon: String, gender: PersonaProfile.Gender) -> UIButton {
        var config = UIButton.Configuration.plain()
        config.title = title
        config.image = UIImage(named: normalIcon)
        config.imagePadding = adaptView(adapt: 4)
        config.imagePlacement = .leading
        config.baseForegroundColor = UIColor(hex: "999999")
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = .systemFont(ofSize: adaptView(adapt: 16))
            return attributes
        }
        let button = UIButton(configuration: config)
        button.tag = gender == .male ? 0 : 1
        button.layer.cornerRadius = adaptView(adapt: 16)
        button.addTarget(self, action: #selector(genderTapped(_:)), for: .touchUpInside)
        return button
    }

    private func makeHobbyButton(title: String) -> UIButton {
        let button = UIButton(type: .custom)
        button.setTitle(title, for: .normal)
        button.setTitleColor(UIColor(hex: "333333"), for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 16))
        button.backgroundColor = UIColor.white.withAlphaComponent(0.66)
        button.layer.cornerRadius = adaptView(adapt: 16)
        button.addTarget(self, action: #selector(hobbyTapped(_:)), for: .touchUpInside)
        return button
    }

    @objc private func endEditing() {
        tapfeedback()
        view.endEditing(true)
    }

    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func selectAvatar() {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.filter = .images
        configuration.selectionLimit = 1
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    @objc private func genderTapped(_ sender: UIButton) {
        selectedGender = sender.tag == 0 ? .male : .female
        updateGenderButtons()
    }

    private func updateGenderButtons() {
        [(maleButton, PersonaProfile.Gender.male, "boy_icon", "boy_icon_selected"), (femaleButton, .female, "girl_icon", "girl_icon_selected")].forEach { button, gender, normal, selected in
            let isSelected = gender == selectedGender
            button.backgroundColor = isSelected ? UIColor(hex: "5A7BFF") : UIColor.white.withAlphaComponent(0.66)
            button.configuration?.baseForegroundColor = isSelected ? .white : UIColor(hex: "999999")
            button.configuration?.image = UIImage(named: isSelected ? selected : normal)
        }
    }

    @objc private func hobbyTapped(_ sender: UIButton) {
        guard let title = sender.title(for: .normal) else { return }
        if sender === customHobbyButton {
            presentCustomHobbyAlert()
            return
        }
        if selectedHobbies.contains(title) {
            selectedHobbies.remove(title)
        } else {
            selectedHobbies.insert(title)
        }
        updateHobbyButton(sender, selected: selectedHobbies.contains(title))
    }

    private func presentCustomHobbyAlert() {
        let alert = UIAlertController(title: "自定义爱好", message: nil, preferredStyle: .alert)
        alert.addTextField { $0.placeholder = "输入爱好" }
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak self, weak alert] _ in
            guard let hobby = alert?.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines), !hobby.isEmpty else { return }
            guard let self else { return }
            let customIndex = self.hobbyOptions.index(before: self.hobbyOptions.endIndex)
            let previousCustomHobby = self.hobbyOptions[customIndex]
            self.selectedHobbies.remove(previousCustomHobby)
            self.hobbyOptions[customIndex] = hobby
            self.selectedHobbies.insert(hobby)
            self.customHobbyButton?.setTitle(hobby, for: .normal)
            if let customHobbyButton = self.customHobbyButton {
                self.updateHobbyButton(customHobbyButton, selected: true)
            }
        })
        present(alert, animated: true)
    }

    private func updateHobbyButton(_ button: UIButton, selected: Bool) {
        button.backgroundColor = selected ? UIColor(hex: "5A7BFF") : UIColor.white.withAlphaComponent(0.66)
        button.setTitleColor(selected ? .white : UIColor(hex: "333333"), for: .normal)
    }

    @objc private func advance() {
        view.endEditing(true)
        var profile = PersonaProfile(
            id: initialProfile?.id ?? UUID(),
            avatarFilename: initialProfile?.avatarFilename,
            nickname: nicknameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            gender: selectedGender,
            age: Int(ageField.text ?? ""),
            hobbies: selectedHobbies.sorted(),
            places: initialProfile?.places ?? [],
            chatStyles: initialProfile?.chatStyles ?? [],
            createdAt: initialProfile?.createdAt ?? Date()
        )
        if let selectedAvatar, let filename = PersonaProfileStore.shared.saveAvatar(selectedAvatar, for: profile.id) {
            profile.avatarFilename = filename
        }
        if managedPresentation {
            BuryUploadUtil.personaManagementActivity(
                activityState: "其他信息-下一步",
                objectString1: trackingPlaces,
                objectString2: trackingChatStyles,
                objectString3: profile.gender == .male ? "男" : "女",
                objectString4: profile.age.map(String.init) ?? "",
                objectString5: profile.hobbies.joined(separator: ",")
            )
        } else {
            BuryUploadUtil.personaGuideActivity(
                activityState: "其他信息-下一步",
                objectString1: trackingPlaces,
                objectString2: trackingChatStyles,
                objectString3: profile.gender == .male ? "男" : "女",
                objectString4: profile.age.map(String.init) ?? "",
                objectString5: profile.hobbies.joined(separator: ",")
            )
        }
        onCompletion?(profile)
    }
}

extension addMessageViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let provider = results.first?.itemProvider, provider.canLoadObject(ofClass: UIImage.self) else { return }
        provider.loadObject(ofClass: UIImage.self) { [weak self] image, _ in
            guard let image = image as? UIImage else { return }
            DispatchQueue.main.async {
                self?.selectedAvatar = image
                self?.avatarButton.setImage(image, for: .normal)
                self?.avatarButton.imageView?.contentMode = .scaleAspectFill
            }
        }
    }
}
