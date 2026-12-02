//
//  FBPayViewController.swift
//  Demo
//
//  Created by xmiles on 14/7/2026.
//

import UIKit
import AVFoundation
import CoreText
import SnapKit
import VeryFriendlyBoardBaseSDK

final class FBPayViewController: UIViewController {
    private static let personalizedTitleFont: UIFont = {
        let size = adaptView(adapt: 25)
        if let asset = NSDataAsset(name: "AlimamaShuHeiTi-Bold"),
           let provider = CGDataProvider(data: asset.data as CFData),
           let font = CGFont(provider),
           let name = font.postScriptName as String? {
            CTFontManagerRegisterGraphicsFont(font, nil)
            if let registeredFont = UIFont(name: name, size: size) { return registeredFont }
        }
        return .systemFont(ofSize: size, weight: .bold)
    }()
    private enum OpenEntrance {
        static let vipIcon = "vip icon"
        static let settingVipButton = "设置页会员按钮"
        static let switchKeyboardSkin = "切换键盘皮肤"
        static let candidateWordSize = "应用候选字大小"
        static let searchExpress = "搜索高情商表达"
        static let searchReply = "搜索高情商回复"
        static let pointReadUnlock = "屏幕点读-立即解锁"
        static let inputBroadcast = "开启输入播报"
        static let keyboardIcon = "键盘icon"
    }

    private enum PlanType {
        case first
        case second
    }

    var onCompletion: (() -> Void)?
    private let buryOpenEntrance: String
    private let paywallGroup = FBPaywallRemoteConfig.PaywallGroup.default
    private var remoteConfig = FBPaywallRemoteConfig(group: .default)
    private let copyType = FBSubscribeViewController.Presentation.resolve(
        isBVariant: FBOnboardingABExperiment.variant == .B,
        preference: FBFeaturePreference.saved
    ).copyType
    private let sdkShared = AngularveinGenusgalax.representMultiplicationKissoflife
    private var selectedPlan: PlanType = .first
    private var planDisplays: [FBPaywallRemoteConfig.PlanDisplay] = []
    private var isProcessing = false
    private var backgroundPlayer: AVQueuePlayer?
    private var backgroundPlayerLooper: AVPlayerLooper?
    private var backgroundPlayerLayer: AVPlayerLayer?
    private var currentBackgroundVideoURL: URL?
    private var hasTrackedPageShown = false

    private let backgroundImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: /* subscribe_bg */ "tII2B2mjfUtolvv9bhAVBA==".qr_decrypt()))
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        return imageView
    }()

    private let topFadeView: UIView = {
        let view = UIView()
        return view
    }()

    private let closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.82)
        button.layer.cornerRadius = adaptView(adapt: 8)
        button.setImage(UIImage(systemName: /* xmark */ "NVP7CGcDjoSNZB4jM9p4fg==".qr_decrypt()), for: .normal)
        button.tintColor = UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt())
        button.hitFWWWEdgeInsets = UIEdgeInsets(top: -10, left: -10, bottom: -10, right: -10)
        return button
    }()

    private let restoreButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(/* 恢复购买 */ "hVCo4QGIORs2EPdfyQxSDw==".qr_decrypt(), for: .normal)
        button.setTitleColor(UIColor(hex: /* 8C8174 */ "jwsu20vuLYGfaI2p5IhHug==".qr_decrypt()), for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        return button
    }()

    private let sheetImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: /* pay_sheet */ "Cgy93jeTpAZSCPUAMVt+oA==".qr_decrypt()))
        imageView.contentMode = .scaleToFill
        imageView.isUserInteractionEnabled = true
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = /* 会员专享老人键盘 */ "BwlUj4NJS7Fl7PIfLAM227gApsbyiKaMGA0nHwr5q3U=".qr_decrypt()
        label.textColor = UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
        label.font = UIFont(name: /* Alibaba_PuHuiTi_2.0_55_Regular_85_Bold */ "6zFAuJLw5bpNiT0MMgae4RSEYyQscd2igxZZlzxccYcJWLvaMCifsGw2WEzEpTIx".qr_decrypt(), size: adapt(32)) ?? .systemFont(ofSize: adaptView(adapt: 25), weight: .bold)
        label.textAlignment = .center
        return label
    }()

    private lazy var benefitViews: [FBPayBenefitItemView] = [
        FBPayBenefitItemView(text: /* 超大字键盘 */ "EILNnqzo0gAoEVgRJbK0IQ==".qr_decrypt()),
        FBPayBenefitItemView(text: /* 高情商AI回复 */ "wXpPJr6GApNq1aD0XdmpWP2jpHXAqs7+CcbzNRrN4Z8=".qr_decrypt()),
        FBPayBenefitItemView(text: /* 输入智能语音播报 */ "W3DgAyuiiGD+iTlZLAWeSAjotjyN2lK/wCv81QRhgm4=".qr_decrypt()),
        FBPayBenefitItemView(text: /* 智能屏幕点读功能 */ "Ke5VkhHcMXRnn2G4yEZW012Pp+7w9itHz/6TaqXeQDA=".qr_decrypt())
    ]

    private lazy var firstBenefitRowStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [benefitViews[0], benefitViews[1]])
        stackView.axis = .horizontal
        stackView.alignment = .fill
        stackView.distribution = .fillEqually
        stackView.spacing = adaptView(adapt: copyType != nil ? 15 : 14)
        return stackView
    }()

    private lazy var secondBenefitRowStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [benefitViews[2], benefitViews[3]])
        stackView.axis = .horizontal
        stackView.alignment = .fill
        stackView.distribution = .fillEqually
        stackView.spacing = adaptView(adapt: copyType != nil ? 15 : 14)
        return stackView
    }()

    private lazy var benefitsStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [firstBenefitRowStackView, secondBenefitRowStackView])
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.distribution = .fillEqually
        stackView.spacing = adaptView(adapt: 12)
        return stackView
    }()

    private lazy var weeklyPlanView = FBPayPlanOptionView(
        title: /* 周会员 */ "mrxghP0PTunBh49KSiUh/w==".qr_decrypt(),
        subtitle: /* 新人特惠，后续￥48/周 */ "oO/od/ZC/GL6Awg+qUGIqgYBhvzfpp0h9vnmgiJ7b78=".qr_decrypt(),
        price: /* ¥48/周 */ "H7uWXVfI1RkMr1XR9sxQNg==".qr_decrypt(),
        isSelected: true
    )

    private lazy var yearlyPlanView = FBPayPlanOptionView(
        title: /* 年会员 */ "rAKbh3OK6xNW1aoSTRnRMw==".qr_decrypt(),
        subtitle: nil,
        price: /* ¥168/年 */ "E0U4iI5LHBZLhAzpFG9erA==".qr_decrypt(),
        isSelected: false
    )

    private let actionButton: UIButton = {
        let button = UIButton(type: .custom)
        button.layer.cornerRadius = adaptView(adapt: 26)
        button.layer.masksToBounds = true
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor(hex: /* A5B7FF */ "3Nk144NPnLarw6qzVOsRCw==".qr_decrypt()).cgColor
        button.setTitle(/* 继续 */ "CDT4G1liqYmpLqwCqqvT4g==".qr_decrypt(), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 18), weight: .semibold)
        return button
    }()

    private let actionGradientLayer = CAGradientLayer()
    
    private let badgeView: UIImageView = {
        let view = UIImageView()
        view.image = UIImage(named:/* pay_badge */ "ycCoPrCxIClUp2tjhv8ocQ==".qr_decrypt())
        view.contentMode = .scaleAspectFit
        view.isUserInteractionEnabled = true
        return view
    }()

    private let actionBadgeLabel: UILabel = {
        let label = UILabel()
        label.text = /* 新人优惠 */ "T7N7I0IqrqSJSIAUErHCAg==".qr_decrypt()
        label.textColor = UIColor(hex: /* #FFFFFF */ "3/0oL9kopHxSdwnzFb8r9w==".qr_decrypt())
        label.font = .systemFont(ofSize: adaptView(adapt: 11), weight: .bold)
        label.textAlignment = .center
        return label
    }()

    private let agreementButton: UIButton = {
        let button = UIButton(type: .custom)
        button.imageView?.contentMode = .scaleAspectFit
        button.adjustsImageWhenHighlighted = false
        return button
    }()

    private let agreementProtocolView = FBProtocolView()

    private let tipsLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.textAlignment = .left
        return label
    }()

    private let sheetContentView = UIView()
    private var isAgreementChecked = true

    private lazy var plansStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [weeklyPlanView, yearlyPlanView])
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.distribution = .fillEqually
        stackView.spacing = adaptView(adapt: 12)
        return stackView
    }()

    init(openEntrance: String = OpenEntrance.vipIcon) {
        self.buryOpenEntrance = openEntrance
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupViews()
        setupConstraints()
        setupContent()
        applyRemoteConfig()
        loadSubscriptionDataIfNeeded()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        actionGradientLayer.frame = actionButton.bounds
        actionGradientLayer.cornerRadius = actionButton.bounds.height / 2
        backgroundPlayerLayer?.frame = backgroundImageView.bounds
        if copyType == nil { updateTopFade() }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        actionButton.startFWWWPulseScale()

        guard !hasTrackedPageShown else { return }
        hasTrackedPageShown = true
        BuryUploadUtil.payPageActivity(activityState: "付费页-展示", openEntrance: buryOpenEntrance)
    }

    private func setupViews() {
        view.addSubview(backgroundImageView)
        if copyType == nil {
            view.addSubview(topFadeView)
        } else {
            // B's video artwork supplies the background behind the paywall UI.
            sheetImageView.image = nil
            sheetImageView.backgroundColor = .clear
            sheetContentView.backgroundColor = .clear
        }
        view.addSubview(closeButton)
        view.addSubview(restoreButton)
        view.addSubview(sheetImageView)

        sheetImageView.addSubview(sheetContentView)
        sheetContentView.addSubview(titleLabel)
        sheetContentView.addSubview(benefitsStackView)
        sheetContentView.addSubview(plansStackView)
        sheetContentView.addSubview(tipsLabel)
        sheetContentView.addSubview(actionButton)
        sheetContentView.addSubview(badgeView)
        badgeView.addSubview(actionBadgeLabel)
        sheetContentView.addSubview(agreementButton)
        sheetContentView.addSubview(agreementProtocolView)

        actionGradientLayer.colors = [
            UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt()).cgColor,
            UIColor(hex: /* 4C68F1 */ "4GNqRmWmJcbPPQ6TeQJrzw==".qr_decrypt()).cgColor
        ]
        actionGradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        actionGradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        actionButton.layer.insertSublayer(actionGradientLayer, at: 0)

        actionButton.addFBShimmer()

        closeButton.addTarget(self, action: #selector(handleCloseTap), for: .touchUpInside)
        restoreButton.addTarget(self, action: #selector(handleRestoreTap), for: .touchUpInside)
        actionButton.addTarget(self, action: #selector(handleContinueTap), for: .touchUpInside)
        weeklyPlanView.addTarget(self, action: #selector(handleWeeklyPlanTap), for: .touchUpInside)
        yearlyPlanView.addTarget(self, action: #selector(handleYearlyPlanTap), for: .touchUpInside)
        agreementButton.addTarget(self, action: #selector(handleAgreementTap), for: .touchUpInside)
    }

    private func setupConstraints() {
        backgroundImageView.snp.makeConstraints { make in
            if copyType != nil {
                make.edges.equalToSuperview()
            } else {
                make.top.leading.trailing.equalToSuperview()
                make.height.equalTo(adaptView(adapt: 650))
            }
        }

        if copyType == nil {
            topFadeView.snp.makeConstraints { make in
                make.leading.trailing.equalToSuperview()
                make.top.equalToSuperview().offset(adaptView(adapt: 340))
                make.height.equalTo(adaptView(adapt: 90))
            }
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

        sheetImageView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 444))
        }

        sheetContentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        titleLabel.snp.makeConstraints { make in
            if copyType != nil {
                make.top.equalToSuperview().offset(adaptView(adapt: 70))
                make.leading.equalToSuperview().offset(adaptView(adapt: 21))
                make.width.equalTo(adaptView(adapt: 333))
                make.height.equalTo(adaptView(adapt: 33))
            } else {
                make.top.equalToSuperview().offset(adaptView(adapt: 60))
                make.centerX.equalToSuperview()
                make.leading.greaterThanOrEqualToSuperview().offset(adaptView(adapt: 16))
                make.trailing.lessThanOrEqualToSuperview().inset(adaptView(adapt: 16))
            }
        }

        benefitsStackView.snp.makeConstraints { make in
            if copyType != nil {
                make.top.equalToSuperview().offset(adaptView(adapt: copyType == "恋爱" ? 114.92 : 115))
                make.leading.trailing.equalToSuperview().inset(adaptView(adapt: copyType == "恋爱" ? 50 : 37))
            } else {
                make.top.equalTo(titleLabel.snp.bottom).offset(adaptView(adapt: 22))
                make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            }
            make.height.equalTo(adaptView(adapt: 46))
        }

        plansStackView.snp.makeConstraints { make in
            make.top.equalTo(benefitsStackView.snp.bottom).offset(adaptView(adapt: 28))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.height.equalTo(adaptView(adapt: 122))
        }

        tipsLabel.snp.makeConstraints { make in
            make.top.equalTo(plansStackView.snp.bottom).offset(adaptView(adapt: 12))
            make.centerX.equalToSuperview()
        }

        actionButton.snp.makeConstraints { make in
            make.top.equalTo(tipsLabel.snp.bottom).offset(adaptView(adapt: 12))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.height.equalTo(adaptView(adapt: 52))
        }

        badgeView.snp.makeConstraints { make in
            make.trailing.equalTo(actionButton).offset(adaptView(adapt: 8))
            make.top.equalTo(actionButton).offset(adaptView(adapt: -10))
            make.size.equalTo(CGSize(width: adaptView(adapt: 62), height: adaptView(adapt: 23)))
        }
        
        
        actionBadgeLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(
                top: 0,
                left: adaptView(adapt: 3),
                bottom: 0,
                right: adaptView(adapt: 3)
            ))
        }

        agreementButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 57))
            make.top.equalTo(actionButton.snp.bottom).offset(adaptView(adapt: 10))
            make.size.equalTo(CGSize(width: adaptView(adapt: 20), height: adaptView(adapt: 20)))
        }

        agreementProtocolView.snp.makeConstraints { make in
            make.leading.equalTo(agreementButton.snp.trailing).offset(adaptView(adapt: 4))
            make.top.equalTo(actionButton.snp.bottom).offset(adaptView(adapt: 12))
            make.trailing.equalToSuperview().inset(adaptView(adapt: 30))
            make.height.equalTo(adaptView(adapt: 20))
        }
    }

    private func setupContent() {
        titleLabel.text = /* 会员专享老人键盘 */ "BwlUj4NJS7Fl7PIfLAM227gApsbyiKaMGA0nHwr5q3U=".qr_decrypt()
        restoreButton.setTitle(/* 恢复购买 */ "hVCo4QGIORs2EPdfyQxSDw==".qr_decrypt(), for: .normal)
        actionBadgeLabel.text = /* 新人优惠 */ "T7N7I0IqrqSJSIAUErHCAg==".qr_decrypt()
        applyBenefitTexts([
            /* 超大字键盘 */ "EILNnqzo0gAoEVgRJbK0IQ==".qr_decrypt(),
            /* 高情商AI回复 */ "wXpPJr6GApNq1aD0XdmpWP2jpHXAqs7+CcbzNRrN4Z8=".qr_decrypt(),
            /* 输入智能语音播报 */ "W3DgAyuiiGD+iTlZLAWeSAjotjyN2lK/wCv81QRhgm4=".qr_decrypt(),
            /* 智能屏幕点读功能 */ "Ke5VkhHcMXRnn2G4yEZW012Pp+7w9itHz/6TaqXeQDA=".qr_decrypt()
        ])
        if copyType != nil {
            titleLabel.text = ""
            titleLabel.adjustsFontSizeToFitWidth = true
            titleLabel.minimumScaleFactor = 0.5
            applyBenefitTexts([])
        }
        configureAgreementProtocolView()
        tipsLabel.attributedText = makeAgreementTipsAttributedText(tips: nil)
        updateAgreementSelection()
        updatePlanSelection()
    }

    private func applyRemoteConfig() {
        let videoURL = remoteConfig.backgroundVideoURL(for: copyType)
        configureBackgroundVideo(with: videoURL)
        FFPrinter("[PaywallVideo] page=pay group=\(remoteConfig.paywallGroup.rawValue) type=\(copyType ?? "A") source=\(copyType == nil ? "pageMaterialUrl" : "extraConfigJson.Interest") url=\(videoURL?.absoluteString ?? "nil")")
        isAgreementChecked = remoteConfig.isAgreementChecked
        updateAgreementSelection()

        if let type = copyType {
            let copy = FBSubscriptionCopy.resolve(from: remoteConfig.rightsDescription, type: type)
            applyPersonalizedTitle(copy?.displayTitle ?? "", type: type)
            applyBenefitTexts(copy?.benefits ?? [])
            FFPrinter("[PaywallCopy] page=pay type=\(type) matched=\(copy != nil) benefitCount=\(copy?.benefits.count ?? 0)")
        } else {
            if let title = remoteConfig.pageTitle { titleLabel.text = title }
            let legacyDescription = FBSubscriptionCopy.legacyDescription(from: remoteConfig.rightsDescription)
            let configuredBenefits = benefitTexts(from: legacyDescription)
            if !configuredBenefits.isEmpty { applyBenefitTexts(configuredBenefits) }
        }

        if let title = remoteConfig.continueButtonTitle {
            actionButton.setTitle(title, for: .normal)
        }

        let plans = remoteConfig.planDisplays
        planDisplays = plans
        if let firstPlan = plans[safe: 0] {
            weeklyPlanView.updateContent(title: firstPlan.title, subtitle: firstPlan.subtitle, price: firstPlan.price)
        }
        if let secondPlan = plans[safe: 1] {
            yearlyPlanView.updateContent(title: secondPlan.title, subtitle: secondPlan.subtitle, price: secondPlan.price)
        }
        selectedPlan = remoteConfig.defaultPlanIndex == 1 ? .second : .first
        updatePlanSelection()

        configureAgreementProtocolView()

        closeButton.alpha = remoteConfig.closeButtonAlpha

        applyCloseButtonDelay(remoteConfig.closeButtonDelay)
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

    private func updatePlanSelection() {
        weeklyPlanView.applySelectionState(selectedPlan == .first)
        yearlyPlanView.applySelectionState(selectedPlan == .second)

        let selectedIndex = selectedPlan == .first ? 0 : 1
        let selectedDescription = planDisplays[safe: selectedIndex]?.extraDescription
            ?? planDisplays[safe: selectedIndex]?.subtitle
            ?? remoteConfig.groupTips
        tipsLabel.attributedText = makeAgreementTipsAttributedText(tips: selectedDescription)
    }

    private func updateAgreementSelection() {
        let imageName = isAgreementChecked ? /* pay_check */ "ucxAHLBdfHBLtovoQj56sg==".qr_decrypt() : /* a_uncheck */ "TMSEzu8sGz4sREnamdO35A==".qr_decrypt()
        agreementButton.setImage(UIImage(named: imageName), for: .normal)
    }

    private func reloadPaywallData() {
        remoteConfig = FBPaywallRemoteConfig(group: paywallGroup)
        applyRemoteConfig()
    }

    private func applyPersonalizedTitle(_ text: String, type: String) {
        let attributed = NSMutableAttributedString(string: text, attributes: [
            .font: Self.personalizedTitleFont,
            .foregroundColor: UIColor(hex: "333333"),
            .kern: 0
        ])
        let highlightedWords = type == "点读" ? ["屏幕", "老人专用"] : ["恋爱神器"]
        for word in highlightedWords {
            if let range = text.range(of: word) {
                attributed.addAttribute(.foregroundColor, value: UIColor(hex: "5A7BFF"), range: NSRange(range, in: text))
            }
        }
        titleLabel.font = Self.personalizedTitleFont
        titleLabel.adjustsFontSizeToFitWidth = false
        titleLabel.attributedText = attributed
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

    private func selectedPayId() -> String? {
        let index = selectedPlan == .first ? 0 : 1
        return remoteConfig.planDisplays[safe: index]?.payId
    }

    private func purchaseItem() {
        guard isAgreementChecked else {
            LoadingFWWWWView.showFWWWWInfo(/* 请先同意相关协议 */ "l5lr4WulP7Yt2ffy04Hh5PBNxQAnl7dYiT673UpJcEY=".qr_decrypt())
            return
        }

        guard !isProcessing else { return }

        guard let commodityId = selectedPayId(), !commodityId.isEmpty else {
            LoadingFWWWWView.dismissFWWWW()
            LoadingFWWWWView.showFWWWWError(/* 暂未获取到可购买商品 */ "i8mp15DlWgTN80LqDmT9mxcDYoNwTc3vkYl42Ucgc+Q=".qr_decrypt())
            return
        }

        BuryUploadUtil.payPageActivity(activityState: "拉起支付", openEntrance: buryOpenEntrance)
        LoadingFWWWWView.showFWWWWLoading()
        isProcessing = true
        sdkShared.restDelayNorthwestwardCastilleja(birchCycas: commodityId) { [weak self] success, state in
            guard let self else { return }

            DispatchQueue.main.async {
                self.isProcessing = false
                LoadingFWWWWView.dismissFWWWW()

                if success {
                    BuryUploadUtil.payPageActivity(activityState: "支付成功", openEntrance: self.buryOpenEntrance)
                    AccessPassportDepot.hub.primeLocalUnlock(true)
                    AccessPassportDepot.hub.fetchCloudEntitlement { _ in
                        LoadingFWWWWView.showFWWWWSuccess(/* 购买成功 */ "30kJtCDytsemz8wfcTMxyw==".qr_decrypt())
                        self.finishPurchaseFlow()
                    }
                    return
                }

                switch state {
                case .approachInteractSearcherbeetle:
                    BuryUploadUtil.payPageActivity(activityState: "放弃支付", openEntrance: self.buryOpenEntrance)
                    LoadingFWWWWView.showFWWWWInfo(/* 已取消购买 */ "RvQwhr7KYKn77Y6TcsDF3g==".qr_decrypt())
                case .eschewCausewayWastrelEthnicjoke:
                    BuryUploadUtil.payPageActivity(activityState: "支付失败", openEntrance: self.buryOpenEntrance)
                    LoadingFWWWWView.showFWWWWError(/* 购买失败，请稍后重试 */ "837E6WgPG8xmLxv+hHQvLQkSesTLrSXuYVyNK+Tj+Ak=".qr_decrypt())
                default:
                    BuryUploadUtil.payPageActivity(activityState: "支付失败", openEntrance: self.buryOpenEntrance)
                    LoadingFWWWWView.showFWWWWError(/* 购买失败，请稍后重试 */ "837E6WgPG8xmLxv+hHQvLQkSesTLrSXuYVyNK+Tj+Ak=".qr_decrypt())
                }
            }
        }
    }

    private func restorePurchase() {
        guard !isProcessing else { return }

        BuryUploadUtil.payPageActivity(activityState: "恢复订阅", openEntrance: buryOpenEntrance)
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

    private func finishPurchaseFlow() {
        if presentingViewController != nil {
            dismiss(animated: true) { [weak self] in
                self?.onCompletion?()
            }
            return
        }

        if let navigationController, navigationController.viewControllers.first != self {
            navigationController.popViewController(animated: true)
            onCompletion?()
            return
        }

        onCompletion?()
    }

    private func updateTopFade() {
        topFadeView.layer.sublayers?.removeAll()
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = topFadeView.bounds
        gradientLayer.colors = [
            UIColor.white.withAlphaComponent(0).cgColor,
            UIColor.white.cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        topFadeView.layer.addSublayer(gradientLayer)
    }

    @objc
    private func handleContinueTap() {
        BuryUploadUtil.payPageActivity(activityState: "点击继续", openEntrance: buryOpenEntrance)
        purchaseItem()
    }

    @objc
    private func handleWeeklyPlanTap() {
        selectedPlan = .first
        updatePlanSelection()
    }

    @objc
    private func handleYearlyPlanTap() {
        selectedPlan = .second
        updatePlanSelection()
    }

    @objc
    private func handleAgreementTap() {
        isAgreementChecked.toggle()
        updateAgreementSelection()

        if isAgreementChecked {
            BuryUploadUtil.payPageActivity(activityState: "协议勾选", openEntrance: buryOpenEntrance)
        }
    }

    @objc
    private func handleRestoreTap() {
        LoadingFWWWWView.showFWWWWLoading()
        restorePurchase()
    }

    @objc
    private func handleCloseTap() {
        BuryUploadUtil.payPageActivity(activityState: "返回", openEntrance: buryOpenEntrance)
        dismiss(animated: false)
    }

    private func applyBenefitTexts(_ texts: [String]) {
        for (index, view) in benefitViews.enumerated() {
            // Personalized copy is ordered down the left column, then the right.
            let sourceIndex = copyType != nil ? [0, 2, 1, 3][index] : index
            view.isHidden = sourceIndex >= texts.count
            if let text = texts[safe: sourceIndex] {
                view.updateText(text)
            }
        }
    }

    private func benefitTexts(from content: String?) -> [String] {
        guard let content, !content.isEmpty else { return [] }

        let separators = CharacterSet(charactersIn: /* \n|,，、;； */ "AtMCMSN/DNB0sziIJDdHag==".qr_decrypt())
        return content
            .components(separatedBy: separators)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .prefix(4)
            .map { $0 }
    }

    private func configureAgreementProtocolView() {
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
            linkTextColor: UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt()),
            bodyFont: .systemFont(ofSize: adaptView(adapt: 12), weight: .regular),
            textAlignment: .left
        )
    }

    private func makeAgreementTipsAttributedText(tips: String?) -> NSAttributedString? {
        guard let tips, !tips.isEmpty else { return nil }

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 0

        return NSAttributedString(
            string: tips,
            attributes: [
                .font: UIFont.systemFont(ofSize: adaptView(adapt: 12), weight: .regular),
                .foregroundColor: UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt()),
                .paragraphStyle: paragraphStyle
            ]
        )
    }
}

private final class FBPayBenefitItemView: UIView {

    private let iconView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: /* check_icon */ "r18jLQOUOTf+ZU8dtxEgGA==".qr_decrypt()))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt())
        label.font = .systemFont(ofSize: adaptView(adapt: 15), weight: .regular)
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

        iconView.snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 17), height: adaptView(adapt: 17)))
        }

        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(iconView.snp.trailing).offset(adaptView(adapt: 6))
            make.centerY.equalTo(iconView)
            make.trailing.equalToSuperview()
        }
    }

    func updateText(_ text: String) {
        titleLabel.text = text
    }
}

private final class FBPayPlanOptionView: UIControl {

    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let priceLabel = UILabel()
   // private let selectedIconName: String?

    init( title: String, subtitle: String?, price: String, isSelected: Bool) {
     //   self.selectedIconName = iconName
        super.init(frame: .zero)

        titleLabel.text = title
        titleLabel.textColor = isSelected ? UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt()) : UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
        titleLabel.font = .systemFont(ofSize: adaptView(adapt: 15), weight: .semibold)

        //subtitleLabel.text = subtitle
        //subtitleLabel.textColor = UIColor(hex: "999999")
        //subtitleLabel.font = .systemFont(ofSize: adaptView(adapt: 12), weight: .regular)
       // subtitleLabel.isHidden = subtitle == nil

        priceLabel.text = price
        priceLabel.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .semibold)

        setupViews(isSelected: isSelected)
        applySelectionState(isSelected)
    }

    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    private func setupViews(isSelected: Bool) {
        layer.cornerRadius = adaptView(adapt: 16)
        layer.borderWidth = 1.5


        addSubview(titleLabel)
        //addSubview(subtitleLabel)
        addSubview(priceLabel)

        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.centerY.equalToSuperview()
        }

       // subtitleLabel.snp.makeConstraints { make in
       //     make.leading.equalToSuperview().offset(adaptView(adapt: 19))
       //     make.bottom.equalToSuperview().inset(adaptView(adapt: 11))
       // }

        priceLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 18))
            make.centerY.equalToSuperview()
        }
    }

    func applySelectionState(_ isSelected: Bool) {
        backgroundColor = isSelected ? UIColor(hex: /* E4E9FF */ "7/7OBcvVQhQC7QZPP5aYUA==".qr_decrypt()) : .white
        layer.borderColor = (isSelected ? UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt()) : UIColor(hex: /* E8E5E5 */ "y+uhx/fe07HMpoP37jtpbw==".qr_decrypt())).cgColor
        titleLabel.textColor = isSelected ? UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt()) : UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
        priceLabel.textColor = UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
    }

    func updateContent(title: String, subtitle: String?, price: String) {
        titleLabel.text = title
        //subtitleLabel.text = subtitle
        //subtitleLabel.isHidden = subtitle == nil
        priceLabel.text = price
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        guard indices.contains(index) else { return nil }
        return self[index]
    }
}
