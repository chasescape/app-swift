//
//  FBSubscribeViewController.swift
//  Demo
//
//  Created by xmiles on 13/7/2026.
//

import UIKit
import AVFoundation
import CoreText
import SnapKit
import Lottie
import VeryFriendlyBoardBaseSDK

private func fbKeyWindow() -> UIWindow? {
    UIApplication.shared.connectedScenes
        .compactMap { $0 as? UIWindowScene }
        .flatMap(\.windows)
        .first(where: \.isKeyWindow)
}

private func fbTransitionRootViewController(_ viewController: UIViewController) {
    guard let window = fbKeyWindow() else { return }

    window.rootViewController = viewController
    UIView.transition(
        with: window,
        duration: 0.25,
        options: .transitionCrossDissolve,
        animations: nil
    )
}

private func fbShouldPresentOpenAnimation() -> Bool {
    let status = BoardDebugVC.checkKeyboardStatus()
    return !status.isAdded
}

private func fbRouteAfterSubscribe(onCompletion: (() -> Void)?, screenReading: Bool = false, showReadingTrial: Bool = true) {
    if screenReading {
        if showReadingTrial, !FBReadingTrialViewController.hasShownTrial {
            let trial = FBReadingTrialViewController()
            trial.onCompletion = onCompletion
            fbTransitionRootViewController(trial)
        } else {
            onCompletion?()
        }
        return
    }
    let shouldPresentPersonaOnboarding = (UIApplication.shared.delegate as? AppDelegate)?
        .consumeInitialPersonaOnboardingEligibility() ?? false

    guard shouldPresentPersonaOnboarding else {
        if fbShouldPresentOpenAnimation() {
            fbTransitionRootViewController(openAnimationViewController())
        } else {
            onCompletion?()
        }
        return
    }

    fbTransitionRootViewController(fbMakeAddPlaceViewController(onCompletion: onCompletion))
}

private func fbMakeAddPlaceViewController(onCompletion: (() -> Void)?) -> UIViewController {
    let addPlaceViewController = addPlaceViewController()
    addPlaceViewController.onCompletion = { places in
        let chatStyleViewController = chatStyleViewController()
        chatStyleViewController.trackingPlaces = places.joined(separator: ",")
        chatStyleViewController.onCompletion = { styles in
            let addMessageViewController = addMessageViewController()
            addMessageViewController.trackingPlaces = places.joined(separator: ",")
            addMessageViewController.trackingChatStyles = styles.joined(separator: ",")
            addMessageViewController.onCompletion = { profile in
                var completeProfile = profile
                completeProfile.places = places
                completeProfile.chatStyles = styles
                PersonaProfileStore.shared.save(completeProfile)

                let successViewController = addSuccessViewController()
                successViewController.onCompletion = {
                    if fbShouldPresentOpenAnimation() {
                        fbTransitionRootViewController(openAnimationViewController())
                    } else {
                        onCompletion?()
                    }
                }
                fbTransitionRootViewController(successViewController)
            }
            fbTransitionRootViewController(addMessageViewController)
        }
        fbTransitionRootViewController(chatStyleViewController)
    }
    return addPlaceViewController
}

/// 是否添加了键盘
var vfIsOpenKeyBoard: Bool {
    let status = BoardDebugVC.checkKeyboardStatus()
    return !status.isAdded
}

final class FBSubscribeViewController: UIViewController {
    enum Presentation {
        case standard
        case screenReading
        case loveKeyboard

        var copyType: String? {
            switch self {
            case .standard: return nil
            case .screenReading: return "点读"
            case .loveKeyboard: return "恋爱"
            }
        }

        static func resolve(isBVariant: Bool, preference: FBFeaturePreference?) -> Presentation {
            guard isBVariant else { return .standard }
            switch preference {
            case .screenReading: return .screenReading
            case .loveKeyboard: return .loveKeyboard
            case nil: return .standard
            }
        }
    }

    private let presentation: Presentation
    private var isScreenReadingPresentation: Bool { presentation == .screenReading }
    private var isPersonalizedPresentation: Bool { presentation.copyType != nil }
    private static var isSubscribeTitleFontRegistered = false
    private static var subscribeTitleFontPostScriptName: String?

    private enum BuryOpenEntrance {
        static let onboardingCompleted = "引导流程结束后"
        static let secondLaunchPopup = "二次启动弹出"
    }

    private let paywallGroup = FBPaywallRemoteConfig.PaywallGroup.start

    var onCompletion: (() -> Void)?
    private var remoteConfig = FBPaywallRemoteConfig(group: .start)
    private var retentionRemoteConfig = FBPaywallRemoteConfig(group: .newUser)
    private let sdkShared = AngularveinGenusgalax.representMultiplicationKissoflife

    private var isAgreementChecked = true
    private var isProcessing = false
    private var backgroundPlayer: AVQueuePlayer?
    private var backgroundPlayerLooper: AVPlayerLooper?
    private var backgroundPlayerLayer: AVPlayerLayer?
    private var currentBackgroundVideoURL: URL?
    private var hasTrackedPageShown = false
    private var benefitItemViews: [FBSubscribeBenefitItemView] = []
    private var benefitViewportWidthConstraint: Constraint?
    private var lastAppliedBenefitTexts: [String] = []
    private var lastBenefitsViewportWidth: CGFloat = 0
    private var didConfigureStaticPaywallUI = false

    private lazy var viewModel = MonmouthcourthouseGastriculcerTupelotree.init(
        dimpleLugsailTieredseat: paywallGroup.rawValue
    )
    
    private let backgroundImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: /* subscribe_bg */ "tII2B2mjfUtolvv9bhAVBA==".qr_decrypt()))
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        return imageView
    }()

    private let blurOverlayView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        return view
    }()

    private let closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.82)
        button.layer.cornerRadius = adaptView(adapt: 8)
        button.tintColor = UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt())
        button.setImage(UIImage(systemName: /* xmark */ "NVP7CGcDjoSNZB4jM9p4fg==".qr_decrypt()), for: .normal)
        button.hitFWWWEdgeInsets = UIEdgeInsets(top: -10, left: -10, bottom: -10, right: -10)
        return button
    }()

    private let restoreButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(/* 恢复购买 */ "hVCo4QGIORs2EPdfyQxSDw==".qr_decrypt(), for: .normal)
        button.setTitleColor(UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt()), for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        return button
    }()

    private let floatAnimationView: LottieAnimationView = {
        let view = LottieAnimationView(name: "keyboard_float")
        view.contentMode = .scaleAspectFit
        view.loopMode = .loop
        view.backgroundBehavior = .pauseAndRestore
        view.isUserInteractionEnabled = false
        return view
    }()

    private let sheetBackgroundImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: /* pay_sheet */ "Cgy93jeTpAZSCPUAMVt+oA==".qr_decrypt()))
        imageView.contentMode = .scaleToFill
        return imageView
    }()

    private let sheetContentView = UIView()
    private let sheetScrollView = UIScrollView()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 1
        label.textAlignment = .center
        label.lineBreakMode = .byTruncatingTail
        label.adjustsFontSizeToFitWidth = false
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        label.setContentHuggingPriority(.required, for: .vertical)
        return label
    }()

    private let benefitsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .leading
        stackView.spacing = adaptView(adapt: 14)
        return stackView
    }()

    private let extraDescLabel: UILabel = {
        let label = UILabel()
        label.text = /* 首周仅需¥8，后续¥48自动续费 */ "CgCtaGk4QCORhZb6eIMQ7YfCjljwmVDQUfH+eVXbowky7JV3fva/8UiUzYcwws2K".qr_decrypt()
        label.textColor = UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
        label.font = .systemFont(ofSize: adaptView(adapt: 12), weight: .regular)
        label.textAlignment = .center
        label.numberOfLines = 2
        return label
    }()

    private let continueButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt())
        button.layer.cornerRadius = adaptView(adapt: 26)
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor(hex: /* A5B7FF */ "3Nk144NPnLarw6qzVOsRCw==".qr_decrypt()).cgColor
        button.setTitle(/* 继续 */ "CDT4G1liqYmpLqwCqqvT4g==".qr_decrypt(), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 18), weight: .medium)
        return button
    }()

    private let agreementButton: UIButton = {
        let button = UIButton(type: .custom)
        button.contentHorizontalAlignment = .fill
        button.contentVerticalAlignment = .fill
        button.imageView?.contentMode = .scaleAspectFit
        button.adjustsImageWhenHighlighted = false
        button.hitFWWWEdgeInsets = UIEdgeInsets(top: -10, left: -10, bottom: -10, right: -10)
        return button
    }()

    private let agreementProtocolView = FBProtocolView()

    private let defaultBenefitTexts = [
        "多种人设键盘，一键切换不同说话风格",
        "多场景回复，社交/工作日常一键生成回话",
        "丰富键盘皮肤，自定义键盘外观",
        "高情商AI键盘，轻松搞定生活社交"
    ]

    init(presentation: Presentation = .standard) {
        self.presentation = presentation
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        registerSubscribeTitleFontIfNeeded()
        view.backgroundColor = .white
        setupViews()
        setupConstraints()
        refreshPaywallUI()
        loadSubscriptionDataIfNeeded()
        continueButton.addFBShimmer()
        continueButton.startFWWWPulseScale()
        if !isPersonalizedPresentation { floatAnimationView.play() }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundPlayerLayer?.frame = backgroundImageView.bounds
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !isPersonalizedPresentation { floatAnimationView.play() }

        guard hasTrackedPageShown == false else { return }
        hasTrackedPageShown = true
        BuryUploadUtil.subscriptionActivity(activityState: "订阅页-展示", openEntrance: buryOpenEntrance)
    }

    private func setupViews() {
        view.addSubview(backgroundImageView)
        view.addSubview(blurOverlayView)
        view.addSubview(closeButton)
        view.addSubview(restoreButton)
        view.addSubview(floatAnimationView)
        if isPersonalizedPresentation {
            backgroundImageView.image = UIImage(named: "subscribe_screen_reading_bg")
            backgroundImageView.contentMode = .scaleToFill
            blurOverlayView.isHidden = true
            sheetBackgroundImageView.isHidden = true
            sheetBackgroundImageView.image = nil
            floatAnimationView.isHidden = true
            // The video artwork supplies the background behind the subscription copy.
            sheetScrollView.backgroundColor = .clear
            sheetContentView.backgroundColor = .clear
            sheetScrollView.contentInsetAdjustmentBehavior = .never
            sheetScrollView.showsVerticalScrollIndicator = false
            view.addSubview(sheetScrollView)
            sheetScrollView.addSubview(sheetContentView)
        } else {
            view.addSubview(sheetContentView)
        }

        sheetContentView.addSubview(sheetBackgroundImageView)
        sheetContentView.addSubview(titleLabel)
        sheetContentView.addSubview(benefitsStackView)
        sheetContentView.addSubview(extraDescLabel)
        sheetContentView.addSubview(continueButton)
        sheetContentView.addSubview(agreementButton)
        sheetContentView.addSubview(agreementProtocolView)

        closeButton.addTarget(self, action: #selector(handleCloseTap), for: .touchUpInside)
        restoreButton.addTarget(self, action: #selector(handleRestoreTap), for: .touchUpInside)
        continueButton.addTarget(self, action: #selector(handleContinue), for: .touchUpInside)
        agreementButton.addTarget(self, action: #selector(handleAgreementTap), for: .touchUpInside)
    }

    private func setupConstraints() {
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        blurOverlayView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        closeButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(adaptView(adapt: 4))
            make.size.equalTo(CGSize(width: adaptView(adapt: 35), height: adaptView(adapt: 35)))
        }

        restoreButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.centerY.equalTo(closeButton)
        }

        if isPersonalizedPresentation {
            sheetScrollView.snp.makeConstraints { make in
                make.top.equalTo(view.snp.top).offset(adaptView(adapt: 490))
                make.leading.trailing.equalToSuperview()
                make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
            }
            sheetContentView.snp.makeConstraints { make in
                make.edges.equalTo(sheetScrollView.contentLayoutGuide)
                make.width.equalTo(sheetScrollView.frameLayoutGuide)
                make.height.greaterThanOrEqualTo(sheetScrollView.frameLayoutGuide).priority(.low)
            }
        } else {
            sheetContentView.snp.makeConstraints { make in
                make.leading.trailing.bottom.equalToSuperview()
                // 设计稿约 383，内容区按子视图撑开，避免固定高度把标题/权益挤扁
                make.height.greaterThanOrEqualTo(adaptView(adapt: 383))
            }
            floatAnimationView.snp.makeConstraints { make in
                make.leading.trailing.equalToSuperview()
                make.bottom.equalTo(sheetContentView.snp.top).offset(adaptView(adapt: 20))
                make.height.equalTo(adaptView(adapt: 69))
            }
        }

        sheetBackgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        titleLabel.snp.makeConstraints { make in
            if isPersonalizedPresentation {
                make.top.equalToSuperview()
                make.leading.equalToSuperview().offset(adaptView(adapt: 21))
                make.width.equalTo(adaptView(adapt: 333))
                make.height.equalTo(adaptView(adapt: 33))
            } else {
                make.top.equalToSuperview().offset(adaptView(adapt: 62))
                make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 12))
            }
        }

        benefitsStackView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(adaptView(adapt: isPersonalizedPresentation ? 16 : 20))
            make.centerX.equalToSuperview()
            make.width.lessThanOrEqualToSuperview().inset(adaptView(adapt: 24))
            benefitViewportWidthConstraint = make.width.equalTo(adaptView(adapt: 280)).constraint
        }

        continueButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.height.equalTo(adaptView(adapt: 52))
            make.bottom.equalTo(agreementButton.snp.top).offset(adaptView(adapt: -17))
        }

        extraDescLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 24))
            make.top.equalTo(benefitsStackView.snp.bottom).offset(adaptView(adapt: 22))
            make.bottom.equalTo(continueButton.snp.top).offset(adaptView(adapt: -13))
        }

        agreementButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 65))
            if isPersonalizedPresentation {
                make.bottom.equalToSuperview().inset(adaptView(adapt: 3))
            } else {
                make.bottom.equalTo(sheetContentView.safeAreaLayoutGuide.snp.bottom).offset(adaptView(adapt: -19))
            }
            make.size.equalTo(CGSize(width: 12, height: 12))
        }

        agreementProtocolView.snp.makeConstraints { make in
            make.leading.equalTo(agreementButton.snp.trailing).offset(adaptView(adapt: 6))
            make.centerY.equalTo(agreementButton)
            make.trailing.equalToSuperview().inset(adaptView(adapt: 40))
            make.height.equalTo(adaptView(adapt: 16))
        }
    }

    private func configureStaticPaywallUIIfNeeded() {
        guard didConfigureStaticPaywallUI == false else { return }
        didConfigureStaticPaywallUI = true

        restoreButton.setTitle(/* 恢复购买 */ "hVCo4QGIORs2EPdfyQxSDw==".qr_decrypt(), for: .normal)
        agreementProtocolView.configure(
            contentText: /* 同意《会员服务协议》和《自动续费协议》 */ "JL4Ut78IgChhIB0h01lVEthuFxPLinXXdNme+iMciTzIAFQ3CzjOhFfMDE9izLe94uDo1lMamzBNFS10cDSHoA==".qr_decrypt(),
            linkItems: [
                .init(
                    text: /* 《会员服务协议》 */ "bA94PpU7OSIa1IErlWtlDqsVWuys5W2JNYDtuR1n9fw=".qr_decrypt(),
                    urlString: "https://docs.qq.com/doc/DY1VoZmt0YW5iT3d1"
                ),
                .init(
                    text: /* 《自动续费协议》 */ "h/euT8Qf01Ld4wwjibkQ4B/Bgyxr7pyE3G5a5HX2ltk=".qr_decrypt(),
                    urlString: "https://docs.qq.com/doc/DY29ienZnQURrS1Z0"
                )
            ],
            bodyTextColor: UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt()),
            linkTextColor: UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt()),
            bodyFont: .systemFont(ofSize: adaptView(adapt: 12), weight: .regular),
            textAlignment: .left
        )
    }

    private func refreshPaywallUI() {
        configureStaticPaywallUIIfNeeded()
        applyRemoteConfig()
        FFPrinter(remoteConfig)
        logRetentionDebug("refreshPaywallUI")
    }

    private func logRetentionDebug(_ event: String) {
        FFPrinter(
            "[RetentionDebug] \(event) | subscribeGroup=\(paywallGroup.rawValue) " +
            "subscribeEnabled=\(remoteConfig.isRetentionPopupEnabled) " +
            "retentionGroup=\(FBPaywallRemoteConfig.PaywallGroup.newUser.rawValue) " +
            "retentionEnabled=\(retentionRemoteConfig.isRetentionPopupEnabled) " +
            "localShouldAsk=\(FBRetentionFlowPreference.shouldAskOnSubscribeClose)"
        )
    }

    private func applyRemoteConfig() {
        let videoURL = remoteConfig.backgroundVideoURL(for: presentation.copyType)
        configureBackgroundVideo(with: videoURL)
        FFPrinter("[PaywallVideo] page=subscribe group=\(paywallGroup.rawValue) type=\(presentation.copyType ?? "A") source=\(presentation.copyType == nil ? "pageMaterialUrl" : "extraConfigJson.Interest") url=\(videoURL?.absoluteString ?? "nil")")
        isAgreementChecked = remoteConfig.isAgreementChecked
        updateAgreementSelection()

        if let type = presentation.copyType {
            let copy = FBSubscriptionCopy.resolve(from: remoteConfig.rightsDescription, type: type)
            // Intentionally leave missing B copy empty so remote configuration can be verified.
            applyTitle(copy?.displayTitle ?? "")
            applyBenefitTexts(copy?.benefits ?? [])
            FFPrinter("[SubscribeCopy] type=\(type) matched=\(copy != nil) titleEmpty=\(copy?.displayTitle.isEmpty ?? true) benefitCount=\(copy?.benefits.count ?? 0)")
        } else {
            applyTitle("好用键盘 全能高情商AI键盘")
            let legacyDescription = FBSubscriptionCopy.legacyDescription(from: remoteConfig.rightsDescription)
            let rightsList = benefitTexts(from: legacyDescription)
            applyBenefitTexts(rightsList.isEmpty ? defaultBenefitTexts : rightsList)
        }

        let selectedPlan = remoteConfig.planDisplays[safe: remoteConfig.defaultPlanIndex]
            ?? remoteConfig.planDisplays.first
        if let extraDescription = selectedPlan?.extraDescription, !extraDescription.isEmpty {
            extraDescLabel.text = extraDescription
            extraDescLabel.alpha = 1
        } else if let tips = remoteConfig.groupTips {
            extraDescLabel.text = tips
            extraDescLabel.alpha = 1
        } else {
            extraDescLabel.text = /* 首周仅需¥8，后续¥48自动续费 */ "CgCtaGk4QCORhZb6eIMQ7YfCjljwmVDQUfH+eVXbowky7JV3fva/8UiUzYcwws2K".qr_decrypt()
            extraDescLabel.alpha = 1
        }

        if let title = remoteConfig.continueButtonTitle {
            continueButton.setTitle(title, for: .normal)
        }

        closeButton.alpha = remoteConfig.closeButtonAlpha
        applyCloseButtonDelay(remoteConfig.closeButtonDelay)
    }

    private func registerSubscribeTitleFontIfNeeded() {
        guard !Self.isSubscribeTitleFontRegistered else { return }
        guard let dataAsset = NSDataAsset(name: "AlimamaShuHeiTi-Bold"),
              let provider = CGDataProvider(data: dataAsset.data as CFData),
              let cgFont = CGFont(provider) else {
            return
        }

        var error: Unmanaged<CFError>?
        CTFontManagerRegisterGraphicsFont(cgFont, &error)
        Self.subscribeTitleFontPostScriptName = cgFont.postScriptName as String?
        Self.isSubscribeTitleFontRegistered = true
    }

    private func subscribeTitleFont(size: CGFloat) -> UIFont {
        registerSubscribeTitleFontIfNeeded()
        let candidates = [
            Self.subscribeTitleFontPostScriptName,
            "AlimamaShuHeiTi-Bold",
            "Alimama ShuHeiTi Bold"
        ].compactMap { $0 }

        for name in candidates {
            if let font = UIFont(name: name, size: size) {
                return font
            }
        }
        return .systemFont(ofSize: size, weight: .bold)
    }

    private func applyTitle(_ fullText: String) {
        let font = subscribeTitleFont(size: adapt(25))
        let attributed = NSMutableAttributedString(
            string: fullText,
            attributes: [
                .font: font,
                .foregroundColor: UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
            ]
        )
        let highlightColor = UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt())
        let highlightedWords: [String]
        switch presentation {
        case .standard: highlightedWords = ["好用", "高情商AI键盘"]
        case .screenReading: highlightedWords = ["屏幕", "老人专用"]
        case .loveKeyboard: highlightedWords = ["恋爱神器"]
        }
        for word in highlightedWords {
            if let range = fullText.range(of: word) {
                attributed.addAttribute(.foregroundColor, value: highlightColor, range: NSRange(range, in: fullText))
            }
        }
        titleLabel.attributedText = attributed
        titleLabel.adjustsFontSizeToFitWidth = false
    }

    private func applyBenefitTexts(_ texts: [String]) {
        guard texts != lastAppliedBenefitTexts else { return }
        lastAppliedBenefitTexts = texts

        if benefitItemViews.count == texts.count {
            for (index, text) in texts.enumerated() {
                benefitItemViews[index].updateText(text)
            }
        } else {
            benefitItemViews.forEach { $0.removeFromSuperview() }
            benefitItemViews.removeAll()
            benefitsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

            benefitItemViews = texts.map { FBSubscribeBenefitItemView(text: $0) }
            benefitItemViews.forEach { benefitsStackView.addArrangedSubview($0) }
        }

        updateBenefitsViewportWidth(for: texts)
    }

    private func updateBenefitsViewportWidth(for texts: [String]) {
        let font = UIFont.systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        let iconAndSpacing = adaptView(adapt: 16) + adaptView(adapt: 8)
        let maxTextWidth = texts
            .map { ($0 as NSString).size(withAttributes: [.font: font]).width }
            .max() ?? 0
        let contentWidth = ceil(maxTextWidth + iconAndSpacing)
        let maxWidth = UIScreen.main.bounds.width - adaptView(adapt: 48)
        let targetWidth = min(contentWidth, maxWidth)
        guard abs(targetWidth - lastBenefitsViewportWidth) > 0.5 else { return }
        lastBenefitsViewportWidth = targetWidth
        benefitViewportWidthConstraint?.update(offset: targetWidth)
    }

    private func benefitTexts(from content: String?) -> [String] {
        guard let content, !content.isEmpty else { return [] }

        let newlineParts = content
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        if newlineParts.count > 1 {
            return newlineParts
        }

        let separators = CharacterSet(charactersIn: /* |,，、;； */ "|,,，、;；")
        return content
            .components(separatedBy: separators)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private func applyCloseButtonDelay(_ delay: TimeInterval) {
        guard delay > 0 else { return }

        closeButton.alpha = 0
        closeButton.isUserInteractionEnabled = false

        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self else { return }
            UIView.animate(withDuration: 0.2) {
                self.closeButton.alpha = self.remoteConfig.closeButtonAlpha
            } completion: { _ in
                self.closeButton.isUserInteractionEnabled = true
            }
        }
    }
    
    private func updateAgreementSelection() {
        let imageName = isAgreementChecked ? "subscribe_checkbox" : /* a_uncheck */ "TMSEzu8sGz4sREnamdO35A==".qr_decrypt()
        agreementButton.setImage(UIImage(named: imageName), for: .normal)
    }

    private func reloadPaywallData() {
        viewModel = MonmouthcourthouseGastriculcerTupelotree(
            dimpleLugsailTieredseat: paywallGroup.rawValue
        )
        remoteConfig = FBPaywallRemoteConfig(group: paywallGroup)
        retentionRemoteConfig = FBPaywallRemoteConfig(group: .newUser)
        refreshPaywallUI()
    }

    private func configureBackgroundVideo(with url: URL?) {
        guard currentBackgroundVideoURL != url else {
            backgroundPlayer?.play()
            return
        }

        currentBackgroundVideoURL = url
        backgroundPlayer?.pause()
        backgroundPlayerLooper = nil
        backgroundPlayerLayer?.removeFromSuperlayer()
        backgroundPlayerLayer = nil
        backgroundPlayer = nil

        guard let url else { return }

        let item = AVPlayerItem(url: url)
        let queuePlayer = AVQueuePlayer(playerItem: item)
        queuePlayer.isMuted = true
        queuePlayer.actionAtItemEnd = .none

        let layer = AVPlayerLayer(player: queuePlayer)
        layer.videoGravity = .resizeAspectFill
        layer.frame = backgroundImageView.bounds
        backgroundImageView.layer.addSublayer(layer)

        backgroundPlayer = queuePlayer
        backgroundPlayerLayer = layer
        backgroundPlayerLooper = AVPlayerLooper(player: queuePlayer, templateItem: item)
        queuePlayer.play()
    }

    private func loadSubscriptionDataIfNeeded() {
        IllwillRotatingmechanism
            .blazeawayReasonablecareTrojanhorse()
            .spelloutPresidingofficer { [weak self] in
                DispatchQueue.main.async {
                    self?.reloadPaywallData()
                }
            }
    }

    private var buryOpenEntrance: String {
        isFirst() ? BuryOpenEntrance.onboardingCompleted : BuryOpenEntrance.secondLaunchPopup
    }
    
    func purchaseItem() {
        guard isAgreementChecked else {
            LoadingFWWWWView.showFWWWWInfo(/* 请先同意相关协议 */ "l5lr4WulP7Yt2ffy04Hh5PBNxQAnl7dYiT673UpJcEY=".qr_decrypt())
            return
        }

        let commodityId = viewModel.drillSweetsultan?.catheteriseCardiopathyOenotheramacrocarpa

        guard let commodityId, !commodityId.isEmpty else {
            LoadingFWWWWView.dismissFWWWW()
            LoadingFWWWWView.showFWWWWError(/* 暂未获取到可购买商品 */ "i8mp15DlWgTN80LqDmT9mxcDYoNwTc3vkYl42Ucgc+Q=".qr_decrypt())
            return
        }
        BuryUploadUtil.subscriptionActivity(activityState: "拉起支付", openEntrance: buryOpenEntrance)
        LoadingFWWWWView.showFWWWWLoading()
        isProcessing = true
        sdkShared.restDelayNorthwestwardCastilleja(birchCycas: commodityId) { [weak self] success, state in
            guard let self else { return }

            DispatchQueue.main.async {
                self.isProcessing = false
                LoadingFWWWWView.dismissFWWWW()

                if success {
                    BuryUploadUtil.subscriptionActivity(activityState: "支付成功", openEntrance: self.buryOpenEntrance)
                    AccessPassportDepot.hub.primeLocalUnlock(true)
                    AccessPassportDepot.hub.fetchCloudEntitlement { _ in
                        LoadingFWWWWView.showFWWWWSuccess(/* 购买成功 */ "30kJtCDytsemz8wfcTMxyw==".qr_decrypt())
                        self.finishPurchaseFlow()
                    }
                    return
                }

                switch state {
                case .approachInteractSearcherbeetle:
                    BuryUploadUtil.subscriptionActivity(activityState: "放弃支付", openEntrance: self.buryOpenEntrance)
                    LoadingFWWWWView.showFWWWWInfo(/* 已取消购买 */ "RvQwhr7KYKn77Y6TcsDF3g==".qr_decrypt())
                case .eschewCausewayWastrelEthnicjoke:
                    BuryUploadUtil.subscriptionActivity(activityState: "支付失败", openEntrance: self.buryOpenEntrance)
                    LoadingFWWWWView.showFWWWWError(/* 购买失败，请稍后重试 */ "837E6WgPG8xmLxv+hHQvLQkSesTLrSXuYVyNK+Tj+Ak=".qr_decrypt())
                default:
                    BuryUploadUtil.subscriptionActivity(activityState: "支付失败", openEntrance: self.buryOpenEntrance)
                    LoadingFWWWWView.showFWWWWError(/* 购买失败，请稍后重试 */ "837E6WgPG8xmLxv+hHQvLQkSesTLrSXuYVyNK+Tj+Ak=".qr_decrypt())
                }
            }
        }
    }

    private func restorePurchase() {
        guard !isProcessing else { return }

        BuryUploadUtil.subscriptionActivity(activityState: "恢复订阅", openEntrance: buryOpenEntrance)
        isProcessing = true
        sdkShared.grubstakeTrillBreakerCinnamonbun { [weak self] success in
            guard let self else { return }

            DispatchQueue.main.async {
                self.isProcessing = false
                LoadingFWWWWView.dismissFWWWW()

                if success {
                    LoadingFWWWWView.showFWWWWSuccess(/* 恢复购买成功 */ "ioLdiQdj72x6Uw83ECGRKwc0NUmsnwNXW5zr/7AMptI=".qr_decrypt())
                    AccessPassportDepot.hub.fetchCloudEntitlement { _ in
                        self.finishPurchaseFlow()
                    }
                } else {
                    LoadingFWWWWView.showFWWWWError(/* 恢复购买失败 */ "rFznn0O2p+gGwc+KAUnmHMq3srHJ4B+ODRQj0yD5A3c=".qr_decrypt())
                }
            }
        }
    }

    private func shouldPresentRetentionFlow() -> Bool {
        let remoteEnabled = remoteConfig.isRetentionPopupEnabled
        let localShouldAsk = FBRetentionFlowPreference.shouldAskOnSubscribeClose
        let shouldPresent = remoteEnabled && localShouldAsk
        FFPrinter(
            "[RetentionDebug] shouldPresentRetentionFlow | retentionGroup=\(FBPaywallRemoteConfig.PaywallGroup.newUser.rawValue) " +
            "retentionEnabled=\(remoteEnabled) localShouldAsk=\(localShouldAsk) " +
            "result=\(shouldPresent)"
        )
        return shouldPresent
    }

    private func routeToNextStepAfterSubscribe(showReadingTrial: Bool = true) {
        fbRouteAfterSubscribe(onCompletion: onCompletion, screenReading: isScreenReadingPresentation, showReadingTrial: showReadingTrial)
    }

    private func routeToInputGuide() {
        routeToNextStepAfterSubscribe()
    }

    private func routeToRetentionFlow() {
        logRetentionDebug("routeToRetentionFlow")
        let completion = onCompletion
        let screenReading = isScreenReadingPresentation
        let animationViewController = FBRetentionFeedbackViewController()
        animationViewController.onAnimationFinished = {
            FFPrinter("[RetentionDebug] feedbackAnimationFinished -> present ReMain")
            let retentionViewController = ReMainViewController()
            retentionViewController.complete = {
                fbRouteAfterSubscribe(onCompletion: completion, screenReading: screenReading)
            }
            fbTransitionRootViewController(retentionViewController)
        }
        fbTransitionRootViewController(animationViewController)
    }

    private func presentRetentionSurvey() {
        let surveyViewController = FBRetentionSurveyViewController()
        surveyViewController.modalPresentationStyle = .overFullScreen
        surveyViewController.modalTransitionStyle = .crossDissolve
        surveyViewController.onClose = { [weak self] shouldAskAgain in
            FBRetentionFlowPreference.shouldAskOnSubscribeClose = shouldAskAgain
            self?.logRetentionDebug("surveyClosed saved localShouldAsk=\(shouldAskAgain)")
            self?.routeToInputGuide()
        }
        surveyViewController.onSubmit = { [weak self] reason, shouldAskAgain in
            FBRetentionFlowPreference.shouldAskOnSubscribeClose = shouldAskAgain
            guard let self else { return }
            self.logRetentionDebug("surveySubmitted reason=\(reason.title) saved localShouldAsk=\(shouldAskAgain)")

            switch reason {
            case .temporarilyNotNeeded:
                self.routeToInputGuide()
            case .priceTooHigh, .wantToTryFirst:
                self.routeToRetentionFlow()
            }
        }
        present(surveyViewController, animated: false)
    }

    private func finishPurchaseFlow() {
        if presentingViewController != nil {
            dismiss(animated: true) { [weak self] in
                self?.routeToNextStepAfterSubscribe(showReadingTrial: false)
            }
            return
        }

        if let navigationController, navigationController.viewControllers.first != self {
            navigationController.popViewController(animated: true)
            routeToNextStepAfterSubscribe(showReadingTrial: false)
            return
        }

        routeToNextStepAfterSubscribe(showReadingTrial: false)
    }
    
    @objc
    private func handleAgreementTap() {
        isAgreementChecked.toggle()
        updateAgreementSelection()

        if isAgreementChecked {
            BuryUploadUtil.subscriptionActivity(activityState: "协议勾选", openEntrance: buryOpenEntrance)
        }
    }
    
    @objc
    private func handleContinue() {
        BuryUploadUtil.subscriptionActivity(activityState: "点击继续", openEntrance: buryOpenEntrance)
        purchaseItem()
    }

    @objc
    private func handleRestoreTap() {
        LoadingFWWWWView.showFWWWWLoading()
        restorePurchase()
    }

    @objc
    private func handleCloseTap() {
        BuryUploadUtil.subscriptionActivity(activityState: "返回", openEntrance: buryOpenEntrance)
        logRetentionDebug("handleCloseTap")
        guard shouldPresentRetentionFlow() else {
            routeToInputGuide()
            return
        }

        presentRetentionSurvey()
    }
}

private final class FBSubscribeBenefitItemView: UIView {

    private let iconView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "subscribe_tick"))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt())
        label.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        label.numberOfLines = 1
        label.setContentHuggingPriority(.required, for: .horizontal)
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()

    init(text: String) {
        super.init(frame: .zero)
        titleLabel.text = text
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    private func setupViews() {
        addSubview(iconView)
        addSubview(titleLabel)

        snp.makeConstraints { make in
            make.height.equalTo(adaptView(adapt: 16))
        }

        iconView.snp.makeConstraints { make in
            make.leading.centerY.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 16), height: adaptView(adapt: 16)))
        }

        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(iconView.snp.trailing).offset(adaptView(adapt: 8))
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview()
        }
    }

    func updateText(_ text: String) {
        titleLabel.text = text
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        guard indices.contains(index) else { return nil }
        return self[index]
    }
}
