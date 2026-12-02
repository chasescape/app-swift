//
//  chatStyleViewController.swift
//  VeryFriendBoard
//
//  Created by xmiles on 11/9/2026.
//

import UIKit
import SnapKit

final class chatStyleViewController: UIViewController {
    /// `true` when this screen belongs to Profile's add-persona flow.
    var managedPresentation = false
    var onCompletion: (([String]) -> Void)?

    /// Existing selections supplied by the profile-edit flow.
    var initialChatStyles: [String] = []
    var trackingPlaces = ""
    var trackingGender = ""
    var trackingAge = ""
    var trackingHobbies = ""

    private let maximumSelectionCount = 5
    private let styles = FBPersonaArtwork.styles
    private let styleNames = FBPersonaArtwork.styles.map(\.name)
    private let customStyleIndex = 8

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
        label.text = "你希望TA的聊天风格是？"
        label.font = .systemFont(ofSize: adaptView(adapt: 24), weight: .semibold)
        label.textColor = UIColor(hex: "333333")
        label.textAlignment = .center
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "定义对话的语气与表达特点"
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

    private var styleButtons: [FBChatStyleCardButton] = []
    private var selectedStyleIndices = Set<Int>()
    private var customStyleName: String?

    override func viewDidLoad() {
        super.viewDidLoad()
        restoreInitialSelection()
        view.backgroundColor = UIColor(hex: "DFE1F8")
        setupViews()
        setupConstraints()
        updateStyleSelection()
    }

    private func restoreInitialSelection() {
        for style in initialChatStyles {
            if let index = styleNames.firstIndex(of: style), index != customStyleIndex {
                selectedStyleIndices.insert(index)
            } else if !style.isEmpty {
                selectedStyleIndices.insert(customStyleIndex)
                customStyleName = style
            }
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

        for index in styles.indices {
            let style = styles[index]
            let button = FBChatStyleCardButton(portraitImageName: style.portraitImageName, portraitRect: style.portraitRect)
            button.tag = index
            button.accessibilityLabel = styleNames[index]
            button.imageView?.contentMode = .scaleAspectFit
            button.adjustsImageWhenHighlighted = false
            button.addTarget(self, action: #selector(styleTapped(_:)), for: .touchUpInside)
            styleButtons.append(button)
            view.addSubview(button)
        }

        skipButton.addTarget(self, action: #selector(skip), for: .touchUpInside)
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
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
        }

        subtitleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 146))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
        }

        for (index, button) in styleButtons.enumerated() {
            let row = index / 3
            let column = index % 3
            button.snp.makeConstraints { make in
                make.leading.equalToSuperview().offset(adaptView(adapt: Double(16 + column * 118)))
                make.top.equalToSuperview().offset(adaptView(adapt: Double(189 + row * 166)))
                make.size.equalTo(CGSize(width: adaptView(adapt: 107), height: adaptView(adapt: 150)))
            }
        }

        nextButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-adaptView(adapt: 23))
            make.height.equalTo(adaptView(adapt: 45))
        }
    }

    @objc
    private func styleTapped(_ sender: UIButton) {
        let index = sender.tag
        if index == customStyleIndex {
            if selectedStyleIndices.contains(index) {
                selectedStyleIndices.remove(index)
                updateStyleSelection()
                return
            }
            guard selectedStyleIndices.count < maximumSelectionCount else {
                showToast(message: "最多选择5个聊天风格")
                return
            }
            selectedStyleIndices.insert(index)
            updateStyleSelection()
            presentCustomStyleAlert()
            return
        }

        if selectedStyleIndices.contains(index) {
            selectedStyleIndices.remove(index)
        } else if selectedStyleIndices.count < maximumSelectionCount {
            selectedStyleIndices.insert(index)
        } else {
            showToast(message: "最多选择5个聊天风格")
            return
        }
        updateStyleSelection()
    }

    private func updateStyleSelection() {
        for (index, button) in styleButtons.enumerated() {
            let style = styles[index]
            let imageName = selectedStyleIndices.contains(index) ? style.selectedImageName : style.normalImageName
            button.update(template: UIImage(named: imageName), selected: selectedStyleIndices.contains(index))
        }
    }

    private func presentCustomStyleAlert() {
        let alert = UIAlertController(title: "自定义聊天风格", message: nil, preferredStyle: .alert)
        alert.addTextField { [weak self] textField in
            textField.placeholder = "输入聊天风格"
            textField.text = self?.customStyleName
        }
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak self, weak alert] _ in
            guard let self else { return }
            let styleName = alert?.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !styleName.isEmpty else { return }
            self.customStyleName = styleName
        })
        present(alert, animated: true)
    }

    @objc
    private func skip() {
        complete(with: [])
    }

    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }

    @objc
    private func advance() {
        let selectedStyles = selectedStyleIndices.sorted().map { index in
            index == customStyleIndex ? (customStyleName ?? styleNames[index]) : styleNames[index]
        }
        complete(with: selectedStyles)
    }

    private func complete(with selectedStyles: [String]) {
        if managedPresentation {
            BuryUploadUtil.personaManagementActivity(
                activityState: "TA的聊天风格-下一步",
                objectString1: trackingPlaces,
                objectString2: selectedStyles.joined(separator: ","),
                objectString3: trackingGender,
                objectString4: trackingAge,
                objectString5: trackingHobbies
            )
        } else {
            BuryUploadUtil.personaGuideActivity(
                activityState: "TA的聊天风格-下一步",
                objectString1: trackingPlaces,
                objectString2: selectedStyles.joined(separator: ","),
                objectString3: trackingGender,
                objectString4: trackingAge,
                objectString5: trackingHobbies
            )
        }
        onCompletion?(selectedStyles)
    }

    private func showToast(message: String) {
        let toast = UILabel()
        toast.text = message
        toast.font = .systemFont(ofSize: adaptView(adapt: 15), weight: .regular)
        toast.textColor = .white
        toast.textAlignment = .center
        toast.backgroundColor = UIColor.black.withAlphaComponent(0.65)
        toast.layer.cornerRadius = adaptView(adapt: 18)
        toast.layer.masksToBounds = true
        toast.alpha = 0

        view.addSubview(toast)
        toast.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(adaptView(adapt: 40))
            make.height.equalTo(adaptView(adapt: 40))
            make.leading.greaterThanOrEqualToSuperview().inset(adaptView(adapt: 24))
            make.trailing.lessThanOrEqualToSuperview().inset(adaptView(adapt: 24))
            make.width.greaterThanOrEqualTo(adaptView(adapt: 176))
        }

        UIView.animate(withDuration: 0.2, animations: {
            toast.alpha = 1
        }) { _ in
            UIView.animate(withDuration: 0.2, delay: 1.2, options: .curveEaseIn, animations: {
                toast.alpha = 0
            }) { _ in
                toast.removeFromSuperview()
            }
        }
    }
}

/// Keeps the existing label, badge and selection artwork while displaying the
/// supplied portrait through a window in the original card template.
private final class FBChatStyleCardButton: UIButton {
    private let templateView = UIImageView()
    private let portraitContainer = UIView()
    private let portraitLayer = CALayer()
    private let portraitMask = CAShapeLayer()
    private let templateMask = CAShapeLayer()
    private let portraitBackground = CAGradientLayer()
    private let hasPortrait: Bool

    init(portraitImageName: String?, portraitRect: CGRect) {
        let portrait = portraitImageName.flatMap { UIImage(named: $0) }?.cgImage
        hasPortrait = portrait != nil
        super.init(frame: .zero)
        isAccessibilityElement = true
        portraitContainer.isUserInteractionEnabled = false
        portraitContainer.layer.addSublayer(portraitBackground)
        portraitContainer.layer.addSublayer(portraitLayer)
        portraitContainer.layer.mask = portraitMask
        addSubview(portraitContainer)
        templateView.isUserInteractionEnabled = false
        templateView.contentMode = .scaleToFill
        addSubview(templateView)
        if let portrait {
            portraitLayer.contents = portrait
            portraitLayer.contentsGravity = .resize
            portraitLayer.contentsRect = CGRect(
                x: portraitRect.minX / CGFloat(portrait.width),
                y: portraitRect.minY / CGFloat(portrait.height),
                width: portraitRect.width / CGFloat(portrait.width),
                height: portraitRect.height / CGFloat(portrait.height)
            )
            templateMask.fillRule = .evenOdd
            templateView.layer.mask = templateMask
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func update(template: UIImage?, selected: Bool) {
        templateView.image = template
        portraitBackground.colors = selected
            ? [UIColor(hex: "8575F2").cgColor, UIColor(hex: "B5AAFF").cgColor]
            : [UIColor(hex: "A196C8").cgColor, UIColor(hex: "B9B3DA").cgColor]
        accessibilityTraits = selected ? [.button, .selected] : [.button]
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        templateView.frame = bounds
        portraitContainer.frame = bounds
        guard hasPortrait else {
            CATransaction.commit()
            return
        }
        let scaleX = bounds.width / 321
        let scaleY = bounds.height / 450
        // Follow the original angled caption and the top edge of its badge.
        let window = UIBezierPath()
        window.move(to: CGPoint(x: 60, y: 21))
        window.addLine(to: CGPoint(x: 261, y: 21))
        window.addQuadCurve(to: CGPoint(x: 300, y: 60), controlPoint: CGPoint(x: 300, y: 21))
        window.addLine(to: CGPoint(x: 300, y: 337))
        window.addLine(to: CGPoint(x: 290, y: 337))
        window.addLine(to: CGPoint(x: 278, y: 333))
        window.addLine(to: CGPoint(x: 269, y: 328))
        window.addLine(to: CGPoint(x: 260, y: 324))
        window.addLine(to: CGPoint(x: 250, y: 324))
        window.addLine(to: CGPoint(x: 240, y: 328))
        window.addLine(to: CGPoint(x: 232, y: 326))
        window.addLine(to: CGPoint(x: 225, y: 331))
        window.addLine(to: CGPoint(x: 222, y: 339))
        window.addLine(to: CGPoint(x: 215, y: 346))
        window.addLine(to: CGPoint(x: 207, y: 359))
        window.addLine(to: CGPoint(x: 165, y: 306))
        window.addQuadCurve(to: CGPoint(x: 145, y: 296), controlPoint: CGPoint(x: 155, y: 296))
        window.addLine(to: CGPoint(x: 34, y: 296))
        window.addQuadCurve(to: CGPoint(x: 21, y: 283), controlPoint: CGPoint(x: 21, y: 296))
        window.addLine(to: CGPoint(x: 21, y: 60))
        window.addQuadCurve(to: CGPoint(x: 60, y: 21), controlPoint: CGPoint(x: 21, y: 21))
        window.close()
        window.apply(CGAffineTransform(scaleX: scaleX, y: scaleY))
        portraitMask.frame = bounds
        portraitMask.path = window.cgPath
        let foreground = UIBezierPath(rect: bounds)
        foreground.append(window)
        templateMask.frame = bounds
        templateMask.path = foreground.cgPath
        portraitBackground.frame = bounds
        portraitLayer.frame = CGRect(x: 21 * scaleX, y: 21 * scaleY, width: 279 * scaleX, height: 324 * scaleY)
        CATransaction.commit()
    }
}
