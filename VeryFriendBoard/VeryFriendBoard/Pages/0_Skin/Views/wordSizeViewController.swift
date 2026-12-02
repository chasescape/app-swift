//
//  wordSizeViewController.swift
//  Demo
//
//  Created by xmiles on 13/7/2026.
//

import UIKit
import SnapKit
import BoardCoreKit
import VeryFriendlyBoardBaseSDK

final class WordSizeViewController: UIViewController {

    private let candidateFontSizes = WordSizeMockData.candidateFontSizes
    private var setting = WordSizeMockData.setting
    private var currentSelectedIndex = 0
    private var hasTemporaryPremiumAccess = AccessPassportDepot.hub.hasLoungePass
    private let sizeTitles = WordSizeMockData.sizeTitles

    private let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hex: /* FEFEFE */ "enbddvNfjR+POehtvcLdXQ==".qr_decrypt())
        view.layer.cornerRadius = adaptView(adapt: 16)
        view.layer.borderWidth = 2
        view.layer.borderColor = UIColor.white.cgColor
        view.layer.masksToBounds = true
        return view
    }()

    private let cardBackgroundView = FBLinearFadeGradientView(
        colors: [
            UIColor(hex: /* F7F0FF */ "oXT4SWk0b8e4nsB93XOILA==".qr_decrypt()),
            UIColor(hex: /* EFF4FF */ "QD5lNT+qZhy2JJCizB1Afw==".qr_decrypt()),
            UIColor(hex: /* F0FFFD */ "6fPHNIWU7DPZX7XHc8mY9g==".qr_decrypt())
        ],
        bottomFadeColor: UIColor(hex: /* FEFEFE */ "enbddvNfjR+POehtvcLdXQ==".qr_decrypt())
    )

    private let previewTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 17), weight: .regular)
        label.textColor = UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt())
        label.textAlignment = .center
        return label
    }()

    private let previewTextLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 60), weight: .medium)
        label.textColor = UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
        label.textAlignment = .center
        return label
    }()

    private let settingTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .medium)
        label.textColor = UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
        return label
    }()

    private let helperLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 15), weight: .regular)
        label.textColor = UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt())
        label.textAlignment = .right
        return label
    }()

    private lazy var scaleSliderView: WordSizeScaleSliderView = {
        let view = WordSizeScaleSliderView()
        view.valueChanged = { [weak self] index in
            guard let self else { return }
            self.updatePreviewSize(at: index)
            BuryUploadUtil.skinTabActivity(
                activityState: "调整候选字大小",
                objectString2: self.selectedSizeTitle()
            )
        }
        return view
    }()

    private let minLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 13), weight: .regular)
        label.textColor = UIColor(hex: /* 999999 */ "NygNAhCXYBb5ghOfJv9v7w==".qr_decrypt())
        return label
    }()

    private let maxLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 13), weight: .regular)
        label.textColor = UIColor(hex: /* 999999 */ "NygNAhCXYBb5ghOfJv9v7w==".qr_decrypt())
        label.textAlignment = .right
        return label
    }()

    private lazy var enableButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt())
        button.layer.cornerRadius = adaptView(adapt: 23)
        button.layer.masksToBounds = true
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .semibold)
        button.setTitleColor(.white, for: .normal)
        button.addTarget(self, action: #selector(enableTapped), for: .touchUpInside)
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        setupViews()
        setupConstraints()
        configure(with: setting)
        syncSelectedSizeFromBoardManager(reload: false)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        syncSelectedSizeFromBoardManager(reload: true)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        BuryUploadUtil.skinTabActivity(
            activityState: "候选字大小-展示",
            objectString2: selectedSizeTitle()
        )
    }

    private func setupViews() {
        view.addSubview(cardView)
        cardView.addSubview(cardBackgroundView)

        [
            previewTitleLabel,
            previewTextLabel,
            settingTitleLabel,
            helperLabel,
            scaleSliderView,
            minLabel,
            maxLabel,
            enableButton
        ].forEach {
            cardView.addSubview($0)
        }
    }

    private func setupConstraints() {
        cardView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 383))
        }

        cardBackgroundView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 52))
        }

        previewTitleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(adaptView(adapt: 43))
        }

        previewTextLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(adaptView(adapt: 84))
        }

        settingTitleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.top.equalToSuperview().offset(adaptView(adapt: 198))
        }

        helperLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.centerY.equalTo(settingTitleLabel)
        }

        scaleSliderView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.top.equalToSuperview().offset(adaptView(adapt: 234))
            make.height.equalTo(adaptView(adapt: 20))
        }

        minLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.top.equalTo(scaleSliderView.snp.bottom).offset(adaptView(adapt: 13))
        }

        maxLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.centerY.equalTo(minLabel)
        }

        enableButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.top.equalToSuperview().offset(adaptView(adapt: 309))
            make.height.equalTo(adaptView(adapt: 46))
        }
    }

    private func configure(with setting: WordSizeSetting) {
        previewTitleLabel.text = setting.previewTitle
        previewTextLabel.text = setting.previewText
        settingTitleLabel.text = setting.settingTitle
        helperLabel.text = setting.helperText
        minLabel.text = setting.minTitle
        maxLabel.text = setting.maxTitle
        enableButton.setTitle(setting.buttonTitle, for: .normal)
        scaleSliderView.selectedIndex = setting.selectedIndex
        currentSelectedIndex = setting.selectedIndex
        updatePreviewSize(at: setting.selectedIndex)
    }

    private func syncSelectedSizeFromBoardManager(reload: Bool) {
        let savedSize = BoardManager.shared.getCandidateFontSize()
        let selectedIndex = nearestIndex(for: savedSize)
        currentSelectedIndex = selectedIndex
        scaleSliderView.selectedIndex = selectedIndex
        updatePreviewSize(at: selectedIndex)

        if reload {
            view.setNeedsLayout()
        }
    }

    private func updatePreviewSize(at index: Int) {
        let safeIndex = min(max(index, 0), candidateFontSizes.count - 1)
        currentSelectedIndex = safeIndex
        let previewSize = candidateFontSizes[safeIndex] * 3
        previewTextLabel.font = .systemFont(ofSize: adaptView(adapt: previewSize), weight: .medium)
    }

    @objc
    private func enableTapped() {
        hasTemporaryPremiumAccess = AccessPassportDepot.hub.hasLoungePass
        BuryUploadUtil.skinTabActivity(
            activityState: "点击启用",
            objectString2: selectedSizeTitle()
        )
        guard hasTemporaryPremiumAccess else {
            presentPayViewController()
            return
        }

        let alertController = WordSizeAlertViewController(sizeTitle: selectedSizeTitle())
        alertController.onCancel = { [weak self] in
            guard let self else { return }
            BuryUploadUtil.skinTabActivity(
                activityState: "确认弹窗-取消",
                objectString2: self.selectedSizeTitle()
            )
        }
        alertController.onConfirm = { [weak self] in
            guard let self else { return }
            BuryUploadUtil.skinTabActivity(
                activityState: "确认弹窗-确定",
                objectString2: self.selectedSizeTitle()
            )
            self.applySelectedWordSize()
        }
        present(alertController, animated: true)
    }

    private func selectedSizeTitle() -> String {
        let safeIndex = min(max(currentSelectedIndex, 0), sizeTitles.count - 1)
        return sizeTitles[safeIndex]
    }

    private func applySelectedWordSize() {
        BoardManager.shared.setCandidateFontSize(candidateFontSizes[currentSelectedIndex])
    }

    private func presentPayViewController() {
        let payViewController = FBPayViewController(openEntrance: "应用候选字大小")
        payViewController.modalPresentationStyle = .fullScreen
        present(payViewController, animated: false)
    }

    private func nearestIndex(for size: CGFloat) -> Int {
        guard let nearest = candidateFontSizes.enumerated().min(by: {
            abs($0.element - size) < abs($1.element - size)
        }) else {
            return setting.selectedIndex
        }
        return nearest.offset
    }
}

private final class WordSizeScaleSliderView: UIControl {

    var valueChanged: ((Int) -> Void)?

    var selectedIndex: Int {
        get {
            currentIndex
        }
        set {
            setSelectedIndex(newValue)
        }
    }

    private let markerCount = 7
    private var currentIndex = 0
    private let trackView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hex: /* EFF0F5 */ "jVYYmUTz6PtXd2DQwBqNhQ==".qr_decrypt())
        view.layer.cornerRadius = adaptView(adapt: 4.5)
        return view
    }()
    private let progressView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hex: /* 819AFF */ "mZyC8i1aIoZjwntjnixZxw==".qr_decrypt())
        view.layer.cornerRadius = adaptView(adapt: 4.5)
        return view
    }()

    private var markerViews: [UIView] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap(_:))))
        addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:))))
    }

    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let trackHeight = adaptView(adapt: 20)
        let trackY = (bounds.height - trackHeight) / 2
        trackView.frame = CGRect(x: 0, y: trackY, width: bounds.width, height: trackHeight)
        trackView.layer.cornerRadius = trackHeight / 2

        guard markerViews.count == markerCount else { return }
        let selectedSize = adaptView(adapt: 18)
        let normalSize = adaptView(adapt: 8)
        let edgeInset = selectedSize / 2
        let step = (trackView.bounds.width - selectedSize) / CGFloat(markerCount - 1)
        let selectedCenterX = edgeInset + step * CGFloat(currentIndex)
        progressView.frame = CGRect(x: 0, y: 0, width: min(selectedCenterX + edgeInset, trackView.bounds.width), height: trackHeight)
        progressView.layer.cornerRadius = trackHeight / 2

        markerViews.enumerated().forEach { index, marker in
            let isSelected = index == currentIndex
            let size = isSelected ? selectedSize : normalSize
            let centerX = edgeInset + step * CGFloat(index)
            marker.frame = CGRect(
                x: centerX - size / 2,
                y: bounds.midY - size / 2,
                width: size,
                height: size
            )
            marker.layer.cornerRadius = size / 2
            if isSelected {
                marker.backgroundColor = .white
                marker.layer.borderWidth = adaptView(adapt: 3)
                marker.layer.borderColor = UIColor(hex: /* 819AFF */ "mZyC8i1aIoZjwntjnixZxw==".qr_decrypt()).cgColor
            } else if index < currentIndex {
                marker.backgroundColor = .white
                marker.layer.borderWidth = 0
                marker.layer.borderColor = UIColor.clear.cgColor
            } else {
                marker.backgroundColor = UIColor(hex: /* D8DAE2 */ "/NWEcdHBnQ138+OOhP+Rtw==".qr_decrypt())
                marker.layer.borderWidth = 0
                marker.layer.borderColor = UIColor.clear.cgColor
            }
        }
    }

    private func setupViews() {
        addSubview(trackView)
        trackView.addSubview(progressView)

        (0..<markerCount).forEach { _ in
            let marker = UIView()
            marker.isUserInteractionEnabled = false
            markerViews.append(marker)
            addSubview(marker)
        }
    }

    private func updateSelection(for location: CGPoint) {
        guard bounds.width > 0 else { return }
        let ratio = min(max(location.x / bounds.width, 0), 1)
        let index = Int(round(ratio * CGFloat(markerCount - 1)))

        guard index != currentIndex else { return }
        setSelectedIndex(index)
        valueChanged?(index)
        sendActions(for: .valueChanged)
    }

    private func setSelectedIndex(_ index: Int) {
        currentIndex = min(max(index, 0), markerCount - 1)
        setNeedsLayout()
    }

    @objc
    private func handleTap(_ gesture: UITapGestureRecognizer) {
        tapfeedback()
        updateSelection(for: gesture.location(in: self))
    }

    @objc
    private func handlePan(_ gesture: UIPanGestureRecognizer) {
        updateSelection(for: gesture.location(in: self))
    }
}
