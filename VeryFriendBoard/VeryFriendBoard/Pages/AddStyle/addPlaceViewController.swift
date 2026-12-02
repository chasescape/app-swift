//
//  addPlaceViewController.swift
//  VeryFriendBoard
//
//  Created by xmiles on 11/9/2026.
//

import UIKit
import SnapKit

final class addPlaceViewController: UIViewController {
    /// `true` when this screen is opened from Profile's add button, rather than onboarding.
    var managedPresentation = false
    private struct Bubble {
        let normalImageName: String
        let selectedImageName: String
        let origin: CGPoint
        let size: CGFloat
    }

    /// The semantic names are persisted; image asset names stay a presentation detail.
    var onCompletion: (([String]) -> Void)?

    /// Existing selections supplied by the profile-edit flow.
    var initialPlaces: [String] = []
    var trackingChatStyles = ""
    var trackingGender = ""
    var trackingAge = ""
    var trackingHobbies = ""

    private let bubbles: [Bubble] = [
        Bubble(normalImageName: "life_bubble", selectedImageName: "life_bubble_selected", origin: CGPoint(x: 54, y: 197), size: 146),
        Bubble(normalImageName: "work_bubble", selectedImageName: "work_bubble_selected", origin: CGPoint(x: 201, y: 253), size: 109),
        Bubble(normalImageName: "love_bubble", selectedImageName: "love_bubble_selected", origin: CGPoint(x: 35, y: 356), size: 125),
        Bubble(normalImageName: "family_bubble", selectedImageName: "family_bubble_selected", origin: CGPoint(x: 181, y: 369), size: 172),
        Bubble(normalImageName: "custom_bubble", selectedImageName: "custom_bubble_selected", origin: CGPoint(x: 81, y: 494), size: 125)
    ]

    private let placeNames = ["生活社交", "职场", "恋爱", "亲友家人往来", "自定义"]
    private let customBubbleIndex = 4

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

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "你会什么场合用到这个人设？"
        label.font = .systemFont(ofSize: adaptView(adapt: 24), weight: .semibold)
        label.textColor = UIColor(hex: "333333")
        label.textAlignment = .center
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "记录人设的使用时机"
        label.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .regular)
        label.textColor = UIColor(hex: "666666")
        label.textAlignment = .center
        return label
    }()

    private let skipButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("跳过", for: .normal)
        button.setTitleColor(UIColor(hex: "666666"), for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .regular)
        return button
    }()

    private let nextButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor(hex: "5A7BFF")
        button.layer.cornerRadius = adaptView(adapt: 22.5)
        button.setTitle("下一步", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .semibold)
        return button
    }()

    private var bubbleButtons: [UIButton] = []
    private var bubbleTextLabels: [UILabel] = []
    private var selectedBubbleIndex: Int?
    private var customPlaceName: String?

    override func viewDidLoad() {
        super.viewDidLoad()
        restoreInitialSelection()
        view.backgroundColor = UIColor(hex: "DFE1F8")
        setupViews()
        setupConstraints()
        updateBubbleSelection()
    }

    private func restoreInitialSelection() {
        guard let place = initialPlaces.first else { return }
        if let index = placeNames.firstIndex(of: place) {
            selectedBubbleIndex = index
        } else {
            selectedBubbleIndex = customBubbleIndex
            customPlaceName = place
        }
    }

    private func setupViews() {
        view.addSubview(backgroundImageView)
        view.addSubview(managedHeaderBackgroundView)
        view.addSubview(backButton)
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        view.addSubview(skipButton)
        view.addSubview(nextButton)

        for (index, bubble) in bubbles.enumerated() {
            let button = UIButton(type: .custom)
            button.imageView?.contentMode = .scaleAspectFit
            button.adjustsImageWhenHighlighted = false
            button.tag = index
            button.addTarget(self, action: #selector(bubbleTapped(_:)), for: .touchUpInside)
            bubbleButtons.append(button)
            view.addSubview(button)

            let textLabel = UILabel()
            textLabel.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .semibold)
            textLabel.textColor = UIColor(hex: "304782")
            textLabel.textAlignment = .center
            textLabel.numberOfLines = 2
            textLabel.lineBreakMode = .byTruncatingTail
            textLabel.isUserInteractionEnabled = false
            textLabel.text = index == customBubbleIndex ? "+自定义" : nil
            textLabel.isHidden = index != customBubbleIndex
            bubbleTextLabels.append(textLabel)
            button.addSubview(textLabel)
            textLabel.snp.makeConstraints { make in
                make.center.equalToSuperview()
                make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 12))
            }
        }

        skipButton.addTarget(self, action: #selector(advance), for: .touchUpInside)
        nextButton.addTarget(self, action: #selector(advance), for: .touchUpInside)
        backButton.setImage(UIImage(named: "profile_back_btn"), for: .normal)
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        backgroundImageView.isHidden = managedPresentation
        managedHeaderBackgroundView.isHidden = !managedPresentation
        backButton.isHidden = !managedPresentation
        skipButton.isHidden = managedPresentation
    }

    private func setupConstraints() {
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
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

        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 106))
            make.leading.equalToSuperview().inset(adaptView(adapt: 21))
        }

        subtitleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 146))
            make.leading.equalTo(titleLabel.snp.leading)
        }

        for (index, bubble) in bubbles.enumerated() {
            bubbleButtons[index].snp.makeConstraints { make in
                make.leading.equalToSuperview().offset(adaptView(adapt: bubble.origin.x))
                make.top.equalToSuperview().offset(adaptView(adapt: bubble.origin.y))
                make.size.equalTo(adaptView(adapt: bubble.size))
            }
        }

        nextButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-adaptView(adapt: 33))
            make.height.equalTo(adaptView(adapt: 45))
        }
    }

    @objc
    private func bubbleTapped(_ sender: UIButton) {
        selectedBubbleIndex = sender.tag
        updateBubbleSelection()
        if sender.tag == customBubbleIndex {
            presentCustomPlaceAlert()
        }
    }

    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }

    private func updateBubbleSelection() {
        for (index, button) in bubbleButtons.enumerated() {
            let bubble = bubbles[index]
            let imageName = index == selectedBubbleIndex ? bubble.selectedImageName : bubble.normalImageName
            button.setImage(UIImage(named: imageName), for: .normal)
        }

        let customTextLabel = bubbleTextLabels[customBubbleIndex]
        customTextLabel.text = customPlaceName ?? "+自定义"
        customTextLabel.textColor = selectedBubbleIndex == customBubbleIndex ? .white : UIColor(hex: "304782")
        customTextLabel.isHidden = false
    }

    private func presentCustomPlaceAlert() {
        let alert = UIAlertController(title: "自定义场景", message: nil, preferredStyle: .alert)
        alert.addTextField { [weak self] textField in
            textField.placeholder = "输入使用场景"
            textField.text = self?.customPlaceName
        }
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak self, weak alert] _ in
            guard let self else { return }
            let placeName = alert?.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !placeName.isEmpty else { return }
            self.customPlaceName = placeName
            self.updateBubbleSelection()
        })
        present(alert, animated: true)
    }

    @objc
    private func advance() {
        let places = selectedBubbleIndex.map { index in
            [index == customBubbleIndex ? (customPlaceName ?? placeNames[index]) : placeNames[index]]
        } ?? []
        if managedPresentation {
            BuryUploadUtil.personaManagementActivity(
                activityState: "人设场合-下一步",
                objectString1: places.joined(separator: ","),
                objectString2: trackingChatStyles,
                objectString3: trackingGender,
                objectString4: trackingAge,
                objectString5: trackingHobbies
            )
        } else {
            BuryUploadUtil.personaGuideActivity(
                activityState: "人设场合-下一步",
                objectString1: places.joined(separator: ","),
                objectString2: trackingChatStyles,
                objectString3: trackingGender,
                objectString4: trackingAge,
                objectString5: trackingHobbies
            )
        }
        onCompletion?(places)
    }
}
