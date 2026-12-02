//
//  KeyboardPointReadViewController.swift
//  VeryFriendBoard
//
//  Created by smk on 2026/7/10.
//

import CoreImage
import CoreText
import UIKit
import SnapKit
import Combine
import VeryFriendlyBoardBaseSDK

private struct PointReadStepItem {
    let stepTitle: String
    let hint: String
    let imageName: String
    let hintUsesPrimaryColor: Bool
}

final class KeyboardPointReadViewController: UIViewController {

    private static var isTitleFontRegistered = false
    private static var titleFontDescriptor: CTFontDescriptor?

    private var currentOverlayView: KeyboardPointReadLockOverlayView?

    private var isVipUnlocked = AccessPassportDepot.hub.hasLoungePass
    private var cancellables = Set<AnyCancellable>()

    private let steps: [PointReadStepItem] = [
        PointReadStepItem(stepTitle: /* 第一步 */ "2P5k7i6+bQDPtvIShiwS5A==".qr_decrypt(), hint: /* 打开设置搜索“朗读屏幕” */ "8dvMnZ89dYEEZ+X1z6R/3ita/X+Hgosz10rHFV5MAsGx5kavFkJ8bxUWqy74vcIo".qr_decrypt(), imageName: /* keyboard_step_1 */ "GQgGU3Jr5+UFseUwcbUhSw==".qr_decrypt(), hintUsesPrimaryColor: false),
        PointReadStepItem(stepTitle: /* 第二步 */ "TvVi77dEfQtXmh3BthkXPQ==".qr_decrypt(), hint: /* 开启“朗读屏幕”，同时开启“显示控制器” */ "kKWC6t7PH+7lNvgLrqNmXPrWWxI+ecGccHwtS1ZuSpKKuG6gOJ9Z2M5pdwBsf/TWnxQ76wyuNiBYez/AzLuXuA==".qr_decrypt(), imageName: /* keyboard_step_2 */ "QPmpi04t4pCyIKuUMz9sAQ==".qr_decrypt(), hintUsesPrimaryColor: false),
        PointReadStepItem(stepTitle: /* 第三步 */ "sRZgKdLjSagCnZUm5Eus/A==".qr_decrypt(), hint: /* 点击小手指后，再点击屏幕上的文字即可朗读屏幕文字 */ "sVu3lSET0cZ5toDtPit4G7J55Kuir4b5EZnYCA0Iba0jdiO3C0NauFAjWIYuSVRa0qmVHGtozMLW/r0RsV59NqHI9ZGJeyIVJFpgS8UiD+I=".qr_decrypt(), imageName: /* keyboard_step_3 */ "FXLiEG1H+XfxNU3K/tsx/A==".qr_decrypt(), hintUsesPrimaryColor: true)
    ]

    private lazy var fixedCardView = KeyboardContentCard.makeView()

    private lazy var scrollView = KeyboardContentCard.makeScrollView()

    private lazy var contentView = UIView()

    private lazy var bottomFadeMaskView = KeyboardContentCard.makeBottomFadeMaskView()

    private lazy var enableButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(/* 去开启 */ "ttsDK0/SscX8ZI0K1P+azw==".qr_decrypt(), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adapt(14), weight: .semibold)
        button.backgroundColor = UIColor.hex(/* #5B7CFF */ "Gr82vEMGbvLHt97ifGK2Gg==".qr_decrypt())
        button.layer.cornerRadius = adapt(23)
        button.addTarget(self, action: #selector(enableTapped), for: .touchUpInside)
        return button
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        return label
    }()


    override func viewDidLoad() {
        super.viewDidLoad()
        if !Self.isTitleFontRegistered,
           let dataAsset = NSDataAsset(name: /* TBMCYXT */ "PWmsxdaSV1Q26qBInjv0KA==".qr_decrypt()),
           let descriptors = CTFontManagerCreateFontDescriptorsFromData(dataAsset.data as CFData) as? [CTFontDescriptor],
           let descriptor = descriptors.first {
            Self.titleFontDescriptor = descriptor
            Self.isTitleFontRegistered = true
        }
        view.backgroundColor = .clear
        setupUI()
        configureTitleLabel()
        handleVipView()
        setupVipStatusListener()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        DispatchQueue.main.async { [weak self] in
            self?.refreshLockOverlayBlurIfNeeded()
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        DispatchQueue.main.asyncAfter(deadline: .now() ) { [weak self] in
            self?.refreshLockOverlayBlurIfNeeded()
        }
    }
}

// MARK: - Setup

private extension KeyboardPointReadViewController {

    func handleVipView() {
        currentOverlayView?.removeFromSuperview()
        currentOverlayView = nil

        let locked = !isVipUnlocked
        enableButton.isHidden = locked
        bottomFadeMaskView.isHidden = locked
        scrollView.isScrollEnabled = true

        if locked {
            scrollView.setContentOffset(.zero, animated: false)

            let overlayView = KeyboardPointReadLockOverlayView()
            overlayView.blurSourceScrollView = scrollView
            overlayView.tapAction = { [weak self] in
                self?.presentVipPaywall()
            }
            fixedCardView.addSubview(overlayView)
            overlayView.snp.makeConstraints { make in
                make.leading.trailing.equalToSuperview().inset(adapt(2))
                make.top.equalToSuperview().offset(adapt(56))
                make.bottom.equalToSuperview()
            }

            currentOverlayView = overlayView
            fixedCardView.bringSubviewToFront(overlayView)
        }
    }

    func presentVipPaywall() {
        let payViewController = FBPayViewController(openEntrance: "屏幕点读-立即解锁")
        payViewController.modalPresentationStyle = .fullScreen
        present(payViewController, animated: false)
    }

    func refreshLockOverlayBlurIfNeeded() {
        guard !isVipUnlocked else { return }
        currentOverlayView?.refreshBlurSnapshot()
    }

    func setupVipStatusListener() {
        AccessPassportDepot.hub.$hasLoungePass
            .receive(on: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] hasLoungePass in
                guard let self else { return }
                self.isVipUnlocked = hasLoungePass
                self.handleVipView()
                self.refreshLockOverlayBlurIfNeeded()
            }
            .store(in: &cancellables)
    }

    func configureTitleLabel() {
        let fontSize = adapt(22)
        let font: UIFont
        if let descriptor = Self.titleFontDescriptor {
            font = UIFont(descriptor: descriptor as UIFontDescriptor, size: fontSize)
        } else {
            font = .systemFont(ofSize: fontSize)
        }

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = fontSize
        paragraphStyle.maximumLineHeight = fontSize

        titleLabel.attributedText = NSAttributedString(
            string: /* 怎么开启点读功能？ */ "+2IJcxus0iddbJCleLRE7jwRygKb1wlk66sso6r9Z8A=".qr_decrypt(),
            attributes: [
                .font: font,
                .kern: adapt(0.22),
                .foregroundColor: UIColor.hex(/* #333333 */ "DvnCHMstzPPyXwh3LfjI6Q==".qr_decrypt()),
                .paragraphStyle: paragraphStyle
            ]
        )
    }

    func setupUI() {
        view.addSubview(fixedCardView)
        fixedCardView.addSubview(scrollView)
        scrollView.addSubview(contentView)
        KeyboardContentCard.installBackground(on: contentView)

        KeyboardContentCard.applyFixedConstraints(to: fixedCardView)
        KeyboardContentCard.applyScrollStyle(to: scrollView)
        scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)

        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        fixedCardView.addSubview(bottomFadeMaskView)
        fixedCardView.addSubview(enableButton)

        bottomFadeMaskView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(KeyboardContentCard.bottomFadeMaskHeight)
        }

        enableButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(adapt(14))
            make.bottom.equalToSuperview().offset(-adapt(14))
            make.height.equalTo(adapt(46))
        }

        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }

        contentView.backgroundColor = .clear

        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adapt(20))
            make.leading.trailing.equalToSuperview().inset(adapt(14))
        }

        var previousStep: UIView?
        for step in steps {
            let stepView = makeStepView(step: step)
            contentView.addSubview(stepView)
            stepView.snp.makeConstraints { make in
                make.leading.trailing.equalToSuperview().inset(adapt(14))
                if let previousStep {
                    make.top.equalTo(previousStep.snp.bottom).offset(adapt(6))
                } else {
                    make.top.equalTo(titleLabel.snp.bottom).offset(adapt(12))
                }
            }
            previousStep = stepView
        }

        previousStep!.snp.makeConstraints { make in
            make.bottom.equalToSuperview().offset(-adapt(56))
        }
    }

    func makeStepView(step: PointReadStepItem) -> UIView {
        let container = UIView()

        let bulletView = UIView()
        bulletView.backgroundColor = UIColor.hex(/* #5B7CFF */ "Gr82vEMGbvLHt97ifGK2Gg==".qr_decrypt())
        bulletView.layer.cornerRadius = adapt(1)

        let stepTitleLabel = UILabel()
        stepTitleLabel.text = step.stepTitle
        stepTitleLabel.font = .systemFont(ofSize: adapt(18), weight: .semibold)
        stepTitleLabel.textColor = UIColor.hex(/* #333333 */ "DvnCHMstzPPyXwh3LfjI6Q==".qr_decrypt())

        let titleRow = UIStackView(arrangedSubviews: [bulletView, stepTitleLabel])
        titleRow.axis = .horizontal
        titleRow.spacing = adapt(8)
        titleRow.alignment = .center

        bulletView.snp.makeConstraints { make in
            make.width.height.equalTo(adapt(8))
        }

        let hintLabel = UILabel()
        hintLabel.font = .systemFont(ofSize: adapt(16))
        hintLabel.textColor = step.hintUsesPrimaryColor ? UIColor.hex(/* #333333 */ "DvnCHMstzPPyXwh3LfjI6Q==".qr_decrypt()) : UIColor.hex(/* #666666 */ "+0mlEejlbLy4uWY1tB6PSg==".qr_decrypt())
        hintLabel.numberOfLines = 0
        if step.hintUsesPrimaryColor {
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.lineSpacing = adapt(8)
            hintLabel.attributedText = NSAttributedString(
                string: step.hint,
                attributes: [
                    .font: UIFont.systemFont(ofSize: adapt(16)),
                    .foregroundColor: UIColor.hex(/* #333333 */ "DvnCHMstzPPyXwh3LfjI6Q==".qr_decrypt()),
                    .paragraphStyle: paragraphStyle
                ]
            )
        } else {
            hintLabel.text = step.hint
        }

        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.backgroundColor = .clear
        imageView.image = UIImage(named: step.imageName)

        container.addSubview(titleRow)
        container.addSubview(hintLabel)
        container.addSubview(imageView)

        titleRow.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }

        hintLabel.snp.makeConstraints { make in
            make.top.equalTo(titleRow.snp.bottom).offset(adapt(4))
            make.leading.trailing.equalToSuperview()
        }

        imageView.snp.makeConstraints { make in
            make.top.equalTo(hintLabel.snp.bottom).offset(adapt(16))
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(adapt(172))
        }

        return container
    }

    @objc private func enableTapped() {
        BuryUploadUtil.keyboardTabActivity(activityState: "去开启")
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Lock Overlay

/// 锁定遮罩
final class KeyboardPointReadLockOverlayView: UIView {

    weak var blurSourceScrollView: UIScrollView?
    var tapAction: (() -> Void)?

    private lazy var blurredSnapshotImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleToFill
        imageView.clipsToBounds = true
        return imageView
    }()

    private lazy var frostedTintView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.5)
        view.isUserInteractionEnabled = false
        return view
    }()

    private lazy var snapshotPlaceholderView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.isUserInteractionEnabled = false
        return view
    }()

    private lazy var lockIconView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: /* keyboard_ic_lock */ "hrAbUtI4e9nVAd6eqbxjZ3hVWNai9T6YuDMTLx+dk34=".qr_decrypt())?.withRenderingMode(.alwaysOriginal))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = /* 解锁屏幕点读 */ "31XnZZWsr8rPW+eS9b4iffri7U1y8DDS3DZy1GXLL90=".qr_decrypt()
        label.font = .systemFont(ofSize: adapt(16))
        label.textColor = UIColor.hex(/* #333333 */ "DvnCHMstzPPyXwh3LfjI6Q==".qr_decrypt())
        label.textAlignment = .center
        return label
    }()

    private lazy var openVipButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(/* 开通会员 */ "eyiWbqSOCxEWbT/lo1Am5w==".qr_decrypt(), for: .normal)
        button.setTitleColor(UIColor(red: 95 / 255, green: 52 / 255, blue: 36 / 255, alpha: 1), for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adapt(15), weight: .medium)
        button.setBackgroundImage(UIImage(named: /* keyboard_open_vip_button_bg */ "NNo25ttCr29hTb1764fYiOQ3CdWfzhzR4GZ9FGPkW4k=".qr_decrypt()), for: .normal)
        button.adjustsImageWhenHighlighted = false
        button.contentEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: adapt(3.34), right: 0)
        button.addTarget(self, action: #selector(handleTap), for: .touchUpInside)
        return button
    }()

    private var lastSnapshotSize: CGSize = .zero
    private var snapshotWorkItem: DispatchWorkItem?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if bounds.size != lastSnapshotSize, bounds.width > 0 {
            scheduleBlurSnapshotRefresh()
        }
    }

    func refreshBlurSnapshot() {
        guard !isHidden,
              bounds.width > 0,
              bounds.height > 0,
              let scrollView = blurSourceScrollView else { return }

        snapshotWorkItem?.cancel()
        snapshotWorkItem = nil

        scrollView.layoutIfNeeded()

        let captureOrigin = CGPoint(
            x: frame.minX - scrollView.frame.minX,
            y: frame.minY - scrollView.frame.minY
        )
        let captureRect = CGRect(origin: captureOrigin, size: bounds.size)

        guard let snapshot = Self.captureRegion(from: scrollView, region: captureRect) else { return }
        blurredSnapshotImageView.image = snapshot.gaussianBlurred(radius: adapt(20))
        snapshotPlaceholderView.isHidden = true
        lastSnapshotSize = bounds.size
    }

    private func scheduleBlurSnapshotRefresh() {
        snapshotWorkItem?.cancel()
        let item = DispatchWorkItem { [weak self] in
            self?.refreshBlurSnapshot()
        }
        snapshotWorkItem = item
        DispatchQueue.main.async(execute: item)
    }

    private static func captureRegion(from scrollView: UIScrollView, region: CGRect) -> UIImage? {
        guard region.width > 0, region.height > 0 else { return nil }

        let format = UIGraphicsImageRendererFormat()
        format.scale = UIScreen.main.scale
        format.opaque = false

        let renderer = UIGraphicsImageRenderer(size: region.size, format: format)
        return renderer.image { _ in
            scrollView.drawHierarchy(
                in: CGRect(
                    x: -region.origin.x,
                    y: -region.origin.y,
                    width: scrollView.bounds.width,
                    height: scrollView.bounds.height
                ),
                afterScreenUpdates: true
            )
        }
    }

    private func setupUI() {
        backgroundColor = .clear
        isUserInteractionEnabled = true
        clipsToBounds = true

        addSubview(blurredSnapshotImageView)
        addSubview(frostedTintView)
        addSubview(snapshotPlaceholderView)

        let contentStack = UIStackView(arrangedSubviews: [lockIconView, titleLabel, openVipButton])
        contentStack.axis = .vertical
        contentStack.alignment = .center
        contentStack.spacing = adapt(8)
        contentStack.setCustomSpacing(adapt(18), after: titleLabel)
        addSubview(contentStack)

        blurredSnapshotImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        frostedTintView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        snapshotPlaceholderView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        contentStack.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(adapt(154))
        }

        lockIconView.snp.makeConstraints { make in
            make.width.height.equalTo(adapt(46))
        }

        openVipButton.snp.makeConstraints { make in
            make.width.equalTo(adapt(173))
            make.height.equalTo(adapt(44))
        }

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        tapGesture.cancelsTouchesInView = false
        addGestureRecognizer(tapGesture)
    }

    @objc
    private func handleTap() {
        tapfeedback()
        tapAction?()
    }
}

private extension UIImage {

    func gaussianBlurred(radius: CGFloat) -> UIImage? {
        guard let ciImage = CIImage(image: self) else { return nil }
        guard let filter = CIFilter(name: /* CIGaussianBlur */ "oOXc/mYaxTj6yTORSo/qnQ==".qr_decrypt()) else { return nil }

        filter.setValue(ciImage.clampedToExtent(), forKey: kCIInputImageKey)
        filter.setValue(radius, forKey: kCIInputRadiusKey)

        guard let output = filter.outputImage?.cropped(to: ciImage.extent) else { return nil }

        let context = CIContext(options: nil)
        guard let cgImage = context.createCGImage(output, from: ciImage.extent) else { return nil }
        return UIImage(cgImage: cgImage, scale: scale, orientation: imageOrientation)
    }
}
