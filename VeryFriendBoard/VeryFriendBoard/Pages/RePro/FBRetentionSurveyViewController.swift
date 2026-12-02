//
//  FBRetentionSurveyViewController.swift
//  VeryFriendBoard
//
//  Created by xmiles on 23/7/2026.
//

import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

enum FBRetentionSurveyReason: CaseIterable {
    case priceTooHigh
    case wantToTryFirst
    case temporarilyNotNeeded

    var title: String {
        switch self {
        case .priceTooHigh:
            return /* 价格超出预算 */ "m0akbf6mSZI+t9ue9zFwzXfyXdK98AFGDW0dW9n4Lj4=".qr_decrypt()
        case .wantToTryFirst:
            return /* 想先体验再决定 */ "285alZZuv40Go9XJWAwSFz96s3RIrwEUMBLNsf4mmcQ=".qr_decrypt()
        case .temporarilyNotNeeded:
            return /* 暂时不需要 */ "yLZOZrDiJjXvzxNgbCBzuA==".qr_decrypt()
        }
    }
}

enum FBRetentionFlowPreference {
    private static let shouldAskOnSubscribeCloseKey = /* fb_retention_flow_should_ask_on_subscribe_close */ "3p7RfJsKRTIAInmYsZiYTjGTEuCW89Oi16a5sbNBX9bx27nBeXfplcJLFuYmargx".qr_decrypt()

    static var shouldAskOnSubscribeClose: Bool {
        get {
            if UserDefaults.standard.object(forKey: shouldAskOnSubscribeCloseKey) == nil {
                return true
            }
            return UserDefaults.standard.bool(forKey: shouldAskOnSubscribeCloseKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: shouldAskOnSubscribeCloseKey)
        }
    }
}

final class FBRetentionSurveyViewController: UIViewController {
    var onClose: ((Bool) -> Void)?
    var onSubmit: ((FBRetentionSurveyReason, Bool) -> Void)?

    private static var hasRegisteredTitleFont = false
    private var hasTrackedShown = false

    private let dimmingView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        return view
    }()

    private let cardImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: /* survey_bg */ "/NoOuJOTVbN6Mf6OeSDI2g==".qr_decrypt()))
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = true
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = /* 反馈您拒绝原因 */ "z0c04Hcqcu7/gZNwfhWN29OtbKPjMuK+3IVuAMHlSuw=".qr_decrypt()
        label.textColor = UIColor(hex: /* 0A0845 */ "GYHRIkC0YrtO4d013SH1HA==".qr_decrypt())
        label.font = UIFont(name: /* AlimamaFangYuanTiVF-Thin */ "dNhRyt83xtqtVRJ9W0IWQ1CbTrvQk8dNyLpC/NR3J3w=".qr_decrypt(), size: adaptView(adapt: 23))
            ?? .systemFont(ofSize: adaptView(adapt: 23), weight: .bold)
        label.textAlignment = .center
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = /* 您的反馈帮助我们改进 */ "MKPlJxI0Wc6dJX00E/jCzqNpQ8dS8uPTJPY+WIaYTUQ=".qr_decrypt()
        label.textColor = UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt())
        label.font = .systemFont(ofSize: adaptView(adapt: 15), weight: .regular)
        label.textAlignment = .center
        return label
    }()

    private lazy var optionButtons = FBRetentionSurveyReason.allCases.map { FBRetentionSurveyOptionButton(reason: $0) }

    private let submitButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt())
        button.layer.cornerRadius = adaptView(adapt: 23)
        button.setTitle(/* 提交反馈 */ "Cgf0gJXJOv/aYXVYllTqjg==".qr_decrypt(), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .semibold)
        return button
    }()

    private let keepAskingButton: UIButton = {
        let button = UIButton(type: .custom)
        button.adjustsImageWhenHighlighted = false
        button.contentHorizontalAlignment = .fill
        button.contentVerticalAlignment = .fill
        return button
    }()

    private let keepAskingLabel: UILabel = {
        let label = UILabel()
        label.text = /* 下次拒绝时依旧询问我 */ "uThjnpY8gXHncy8MtuBMEbY79E1U9UUN7H0a0o9Wdi0=".qr_decrypt()
        label.textColor = UIColor(hex: /* 999999 */ "NygNAhCXYBb5ghOfJv9v7w==".qr_decrypt())
        label.font = .systemFont(ofSize: adaptView(adapt: 11), weight: .regular)
        return label
    }()

    private let closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.tintColor = UIColor(hex: /* B9BBC6 */ "lRAV25MokgUBxsPg8Juu4Q==".qr_decrypt())
        button.setPreferredSymbolConfiguration(
            UIImage.SymbolConfiguration(pointSize: adaptView(adapt: 28), weight: .regular),
            forImageIn: .normal
        )
        button.setImage(UIImage(systemName: /* xmark.circle */ "4Zf0gpyI6XXZ8EII5UDbAQ==".qr_decrypt()), for: .normal)
        return button
    }()

    private var selectedReason: FBRetentionSurveyReason = .wantToTryFirst {
        didSet {
            updateSelectionUI()
        }
    }

    private var shouldAskAgain = true {
        didSet {
            let imageName = shouldAskAgain ? /* check_icon */ "r18jLQOUOTf+ZU8dtxEgGA==".qr_decrypt() : /* survey_uncheck */ "HND0+5YH0sNOyshBYWlOvQ==".qr_decrypt()
            keepAskingButton.setImage(UIImage(named: imageName), for: .normal)
        }
    }

    init() {
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        Self.registerTitleFontIfNeeded()
        setupViews()
        setupConstraints()
        setupActions()
        updateSelectionUI()
        shouldAskAgain = true
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        guard !hasTrackedShown else { return }
        hasTrackedShown = true
        BuryUploadUtil.retentionActivity(activityState: "反馈弹窗-展示")
    }

    private func setupViews() {
        view.backgroundColor = .clear
        view.addSubview(dimmingView)
        view.addSubview(cardImageView)
        view.addSubview(closeButton)

        [
            titleLabel,
            subtitleLabel,
            submitButton,
            keepAskingButton,
            keepAskingLabel
        ].forEach(cardImageView.addSubview)

        optionButtons.forEach(cardImageView.addSubview)
    }

    private func setupConstraints() {
        dimmingView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        cardImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(adaptView(adapt: 277))
            make.height.equalTo(adaptView(adapt: 432))
        }

        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 85))
            make.centerX.equalToSuperview()
        }

        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(adaptView(adapt: 8))
            make.centerX.equalToSuperview()
        }

        var previousView: UIView = subtitleLabel
        for optionButton in optionButtons {
            optionButton.snp.makeConstraints { make in
                make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 24))
                make.height.equalTo(adaptView(adapt: 46))
                make.top.equalTo(previousView.snp.bottom).offset(previousView === subtitleLabel ? adaptView(adapt: 20) : adaptView(adapt: 12))
            }
            previousView = optionButton
        }

        submitButton.snp.makeConstraints { make in
            make.top.equalTo(previousView.snp.bottom).offset(adaptView(adapt: 20))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 24))
            make.height.equalTo(adaptView(adapt: 46))
        }

        keepAskingButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(adaptView(adapt: 66))
            //make.top.equalTo(submitButton.snp.bottom).offset(adaptView(adapt: 14))
            make.bottom.equalToSuperview().inset(adaptView(adapt: 18))
            make.size.equalTo(CGSize(width: adaptView(adapt: 16), height: adaptView(adapt: 16)))
        }

        keepAskingLabel.snp.makeConstraints { make in
            make.leading.equalTo(keepAskingButton.snp.trailing).offset(adaptView(adapt: 6))
            make.centerY.equalTo(keepAskingButton)
           // make.trailing.lessThanOrEqualToSuperview().inset(adaptView(adapt: 24))
        }

        closeButton.snp.makeConstraints { make in
            make.centerX.equalTo(cardImageView)
            make.top.equalTo(cardImageView.snp.bottom).offset(adaptView(adapt: 18))
            make.size.equalTo(CGSize(width: adaptView(adapt: 28), height: adaptView(adapt: 28)))
        }
    }

    private func setupActions() {
        optionButtons.forEach { optionButton in
            optionButton.addTarget(self, action: #selector(handleOptionTap(_:)), for: .touchUpInside)
        }
        keepAskingButton.addTarget(self, action: #selector(handleKeepAskingTap), for: .touchUpInside)
        submitButton.addTarget(self, action: #selector(handleSubmitTap), for: .touchUpInside)
        closeButton.addTarget(self, action: #selector(handleCloseTap), for: .touchUpInside)
    }

    private func updateSelectionUI() {
        optionButtons.forEach { optionButton in
            optionButton.isChosen = optionButton.reason == selectedReason
        }
    }

    private static func registerTitleFontIfNeeded() {
        guard !hasRegisteredTitleFont,
              let dataAsset = NSDataAsset(name: /* AlimamaFangYuanTiVF-BoldSquare */ "dNhRyt83xtqtVRJ9W0IWQ1nG53yoGDAv9PtKvAW7mFA=".qr_decrypt()),
              let provider = CGDataProvider(data: dataAsset.data as CFData),
              let cgFont = CGFont(provider) else {
            return
        }

        var error: Unmanaged<CFError>?
        CTFontManagerRegisterGraphicsFont(cgFont, &error)
        hasRegisteredTitleFont = true
    }

    @objc
    private func handleOptionTap(_ sender: FBRetentionSurveyOptionButton) {
        selectedReason = sender.reason
    }

    @objc
    private func handleKeepAskingTap() {
        shouldAskAgain.toggle()
        BuryUploadUtil.retentionActivity(
            activityState: shouldAskAgain ? "反馈弹窗-勾选下次询问我" : "反馈弹窗-取消勾选下次询问我"
        )
    }

    @objc
    private func handleSubmitTap() {
        BuryUploadUtil.retentionActivity(
            activityState: "反馈弹窗-提交反馈",
            objectString1: selectedReason.title
        )
        dismiss(animated: false) { [weak self] in
            guard let self else { return }
            self.onSubmit?(self.selectedReason, self.shouldAskAgain)
        }
    }

    @objc
    private func handleCloseTap() {
        BuryUploadUtil.retentionActivity(activityState: "反馈弹窗-关闭")
        dismiss(animated: false) { [weak self] in
            guard let self else { return }
            self.onClose?(self.shouldAskAgain)
        }
    }
}

private final class FBRetentionSurveyOptionButton: UIControl {
    let reason: FBRetentionSurveyReason

    private let titleLabel = UILabel()
    private let indicatorImageView = UIImageView()

    var isChosen: Bool = false {
        didSet {
            updateAppearance()
        }
    }

    init(reason: FBRetentionSurveyReason) {
        self.reason = reason
        super.init(frame: .zero)
        setupViews()
        updateAppearance()
    }

    required init?(coder: NSCoder) {
        return nil
    }

    private func setupViews() {
        layer.cornerRadius = adaptView(adapt: 12)
        layer.borderWidth = 1
        addSubview(indicatorImageView)
        addSubview(titleLabel)

        titleLabel.text = reason.title
        titleLabel.textColor = UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt())
        titleLabel.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)

        indicatorImageView.contentMode = .scaleAspectFit

        indicatorImageView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 12))
            make.centerY.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 16), height: adaptView(adapt: 16)))
        }

        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 18))
            make.trailing.lessThanOrEqualTo(indicatorImageView.snp.leading).offset(adaptView(adapt: -10))
            make.centerY.equalToSuperview()
        }
    }

    private func updateAppearance() {
        backgroundColor = isChosen ? UIColor(hex: /* E9EDFF */ "L83V7UdAVy67CjcPQfwuXQ==".qr_decrypt()) : UIColor(hex: /* F0F1F5 */ "AxFOXIA7NzQW1TLUKMM8Uw==".qr_decrypt())
        layer.borderColor = (isChosen ? UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt()) : UIColor.clear).cgColor
        titleLabel.textColor = isChosen ? UIColor(hex: /* 123EF0 */ "XkqwBjLqLKEsTAt/0/CjBg==".qr_decrypt()) : UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt())
        indicatorImageView.image = UIImage(named: isChosen ? /* survey_check */ "OKQseHmV8wliyuBng2bECQ==".qr_decrypt() : /* survey_uncheck */ "HND0+5YH0sNOyshBYWlOvQ==".qr_decrypt())
    }
}
