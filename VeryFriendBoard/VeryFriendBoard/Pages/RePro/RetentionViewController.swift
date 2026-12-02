//
//  RetentionViewController.swift
//  Demo
//
//  Created by xmiles on 14/7/2026.
//

import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

private func retentionKeyWindow() -> UIWindow? {
    UIApplication.shared.connectedScenes
        .compactMap { $0 as? UIWindowScene }
        .flatMap(\.windows)
        .first(where: \.isKeyWindow)
}

private func retentionTransitionRootViewController(_ viewController: UIViewController) {
    guard let window = retentionKeyWindow() else { return }

    window.rootViewController = viewController
    UIView.transition(
        with: window,
        duration: 0.25,
        options: .transitionCrossDissolve,
        animations: nil
    )
}

final class ReMainViewController: UIViewController, UIGestureRecognizerDelegate {
    private let paywallGroup = FBPaywallRemoteConfig.PaywallGroup.newUser
    private var remoteConfig = FBPaywallRemoteConfig(group: .newUser)
    private let copyType = FBSubscribeViewController.Presentation.resolve(
        isBVariant: FBOnboardingABExperiment.variant == .B,
        preference: FBFeaturePreference.saved
    ).copyType
    private var retentionPopupRemoteConfig = FBPaywallRemoteConfig(group: .start)
    private let sdkShared = AngularveinGenusgalax.representMultiplicationKissoflife
    private var isProcessing = false
    private var hasTrackedShown = false
    
    private lazy var viewModel = MonmouthcourthouseGastriculcerTupelotree.init(
        dimpleLugsailTieredseat: paywallGroup.rawValue
    )

    private let dimmingView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        return view
    }()

    private let containerView: UIImageView = {
        let view = UIImageView()
        view.image = UIImage(named:/* retention_bg */ "e01BmlY9izBC0jfvYAZntQ==".qr_decrypt())
        view.contentMode = .scaleAspectFill
        view.clipsToBounds = true
        view.isUserInteractionEnabled = true
        return view
    }()

    private let closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor(hex: /* #FFF0F2 */ "hU04xLSpUMsSCCO4D///Sg==".qr_decrypt())
        button.layer.cornerRadius = adaptView(adapt: 8)
        button.tintColor = UIColor(hex: /* #8F8F8F */ "gNUcCrB4Mvr/aC5eKG/d/w==".qr_decrypt())
        button.setImage(UIImage(systemName: /* xmark */ "NVP7CGcDjoSNZB4jM9p4fg==".qr_decrypt()), for: .normal)
        button.hitFWWWEdgeInsets = UIEdgeInsets(top: -10, left: -10, bottom: -10, right: -10)
        return button
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = /* 新人超值大礼包 */ "ocGaPJNCxH3KYRNM7UJaI0UDkwKYbUgDc+21uMWKX3M=".qr_decrypt()
        label.textColor = UIColor(hex: /* #FBE9DD */ "WLI/yfhlYCdeKS7mRNKwqw==".qr_decrypt())
        label.font = .systemFont(ofSize: adaptView(adapt: 36), weight: .bold)
        label.textAlignment = .center
        return label
    }()


    private let actionButtonBackgroundView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = adaptView(adapt: 30)
        view.layer.shadowColor = UIColor(hex: /* #FF4E84 */ "3GS4sozStIwbIHTvigllKQ==".qr_decrypt()).cgColor
        view.layer.shadowOpacity = 0.28
        view.layer.shadowRadius = adaptView(adapt: 10)
        view.layer.shadowOffset = CGSize(width: 0, height: adaptView(adapt: 6))
        return view
    }()

    private let actionButtonGradientLayer = CAGradientLayer()

    private lazy var continueButton: UIButton = {
        let button = UIButton(type: .custom)
        button.layer.cornerRadius = adaptView(adapt: 30)
        button.layer.masksToBounds = true
        button.layer.borderWidth = 1.5
        button.layer.borderColor = UIColor.white.cgColor
        button.setTitle(/* 立即领取 */ "SJDsSu/IC51QCIw70Of5uA==".qr_decrypt(), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 20), weight: .semibold)
        button.addTarget(self, action: #selector(handleContinueTap), for: .touchUpInside)
        button.addFBShimmer()
        return button
    }()

    private let badgeView: UIImageView = {
        let view = UIImageView()
        view.image = UIImage(named:/* retention_badge */ "k5xnIMNDnso3b2w4dWToEQ==".qr_decrypt())
        view.contentMode = .scaleAspectFill
        view.clipsToBounds = true
        view.isUserInteractionEnabled = true
        return view
    }()

    private let badgeLabel: UILabel = {
        let label = UILabel()
        label.text = /* 限时新人优惠 */ "g6HQyzefByK1bpiwJF1iYuCpat4p2qzIxcDN8VHAY0c=".qr_decrypt()
        label.textColor = UIColor(hex: /* #5A0500 */ "2BwrmSMeZlXlfUVBLuStlQ==".qr_decrypt())
        label.font = .systemFont(ofSize: adaptView(adapt: 12), weight: .regular)
        label.textAlignment = .center
        return label
    }()

    private lazy var countView = ReCountView()

    private let benefitsScrollView: UIScrollView = {
        let view = UIScrollView()
        view.contentInsetAdjustmentBehavior = .never
        view.showsVerticalScrollIndicator = false
        view.showsHorizontalScrollIndicator = false
        view.clipsToBounds = true
        return view
    }()

    private lazy var benView: ReBenView = {
        let view = ReBenView()
        view.usesBulletDot = true
        view.setSpacing(adaptView(adapt: 16))
        return view
    }()

    private lazy var protocolView: ReProtocolView = {
        let view = ReProtocolView()
        view.alpha = 0
        view.isHidden = true
        view.transform = CGAffineTransform(translationX: 0, y: -adaptView(adapt: 4))
        return view
    }()

    private let defaultBenefitTexts = [
        /* 超大字键盘老花眼也能轻松看清 */ "SFVKERJCpfO1898VSuj8pocEzcgClLnvvIeJuDkLvgS8uhj/aMtxp0I2PcVeAdR4".qr_decrypt(),
        /* 查看TA的实时位置，24小时在身边 */ "oQHQBzANX/5uCXZ6rgRzlEzQwmSsSW6t/Q3tca+Swytc2UYUtgCt10KQxdot4cBu".qr_decrypt(),
        /* 智能回复、语音播报和输入 */ "bfPIKKRvITcUsdUr8vnv4EfKiohyj+Iq+cwhP52aCQc1mJG9kvtm3zNUrvOCnwFi".qr_decrypt(),
        /* 语音输入方言转普通话，沟通无障碍 */ "H3Pz1CXt2vy0jZr+rdaSoazzMc0yLWqyGJ8uxAlFCtj45myymmUDEEzLlWDKceUSOtPCw5V/rUdRDAF+o+Phkg==".qr_decrypt()
    ]

    private var isProtocolVisible = false
    var complete: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        setupConstraints()
        setupContent()
        setupGestures()
        loadSubscriptionDataIfNeeded()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        actionButtonGradientLayer.frame = continueButton.bounds
        actionButtonGradientLayer.cornerRadius = continueButton.bounds.height / 2
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        continueButton.startFWWWPulseScale()

        guard !hasTrackedShown else { return }
        hasTrackedShown = true
        BuryUploadUtil.retentionActivity(activityState: "挽留页-展示")
    }

    private func setupViews() {
        view.backgroundColor = .clear
        view.addSubview(dimmingView)
       view.addSubview(containerView)

        [
            closeButton,
            titleLabel,
            countView,
            benefitsScrollView,
            actionButtonBackgroundView,
            continueButton,
            badgeView,
            protocolView
        ].forEach(containerView.addSubview)
        benefitsScrollView.addSubview(benView)

        badgeView.addSubview(badgeLabel)

        actionButtonGradientLayer.colors = [
            UIColor(hex: /* #FD0254 */ "8QpZChhep7Kjwz68FgubPA==".qr_decrypt()).cgColor,
            UIColor(hex: /* #FE24A0 */ "PHu7QvHjYeuNOAKBhcsfAw==".qr_decrypt()).cgColor
        ]
        actionButtonGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        actionButtonGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        continueButton.layer.insertSublayer(actionButtonGradientLayer, at: 0)

        closeButton.addTarget(self, action: #selector(handleCloseTap), for: .touchUpInside)
    }

    private func setupConstraints() {
        dimmingView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

       containerView.snp.makeConstraints { make in
           make.edges.equalToSuperview()
        }

        closeButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(adaptView(adapt: 4))
            make.size.equalTo(CGSize(width: adaptView(adapt: 35), height: adaptView(adapt: 35)))
        }

        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 97))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 36))
            make.height.equalTo(adaptView(adapt: 47))
        }

        countView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 168))
            make.centerX.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 28))
        }

   

        benefitsScrollView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 405))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 40))
            make.bottom.equalTo(badgeView.snp.top).offset(-adaptView(adapt: 12))
        }

        benView.snp.makeConstraints { make in
            make.top.leading.trailing.equalTo(benefitsScrollView.contentLayoutGuide)
            make.bottom.equalTo(benefitsScrollView.contentLayoutGuide).inset(adaptView(adapt: 8))
            make.width.equalTo(benefitsScrollView.frameLayoutGuide)
        }

        actionButtonBackgroundView.snp.makeConstraints { make in
            make.edges.equalTo(continueButton)
        }

        continueButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 64))
            make.trailing.equalToSuperview().inset(adaptView(adapt: 64))
            make.height.equalTo(adaptView(adapt: 60))
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).inset(adaptView(adapt: 19))
        }

        badgeView.snp.makeConstraints { make in
            make.trailing.equalTo(continueButton).offset(adaptView(adapt: 30))
            make.top.equalTo(continueButton).offset(adaptView(adapt: -10))
            make.height.equalTo(adaptView(adapt: 28))
        }

        badgeLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(
                top: 0,
                left: adaptView(adapt: 10),
                bottom: 0,
                right: adaptView(adapt: 10)
            ))
        }

        protocolView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(continueButton.snp.bottom).offset(adaptView(adapt: 10))
            make.height.equalTo(adaptView(adapt: 16))
        }
    }

    private func setupContent() {
        applyConfiguredCopy()
    }

    private func applyConfiguredCopy() {
        if let type = copyType {
            // The discount group may still return its original plain-text format.
            // Render that real backend copy instead of treating it as missing JSON.
            if let legacyDescription = FBSubscriptionCopy.legacyDescription(from: remoteConfig.rightsDescription) {
                titleLabel.text = remoteConfig.pageTitle
                    ?? /* 新人超值大礼包 */ "ocGaPJNCxH3KYRNM7UJaI0UDkwKYbUgDc+21uMWKX3M=".qr_decrypt()
                let rights = benefitTexts(from: legacyDescription)
                benView.setDatas(datas: rights)
                FFPrinter("[PaywallCopy] page=retention type=\(type) format=legacy benefitCount=\(rights.count)")
                return
            }
            let copy = FBSubscriptionCopy.resolve(from: remoteConfig.rightsDescription, type: type)
            titleLabel.text = copy?.displayTitle ?? ""
            titleLabel.adjustsFontSizeToFitWidth = true
            titleLabel.minimumScaleFactor = 0.5
            benView.setDatas(datas: copy?.benefits ?? [])
            FFPrinter("[PaywallCopy] page=retention type=\(type) matched=\(copy != nil) benefitCount=\(copy?.benefits.count ?? 0)")
        } else {
            let legacyDescription = FBSubscriptionCopy.legacyDescription(from: remoteConfig.rightsDescription)
            let rights = benefitTexts(from: legacyDescription)
            benView.setDatas(datas: rights.isEmpty ? defaultBenefitTexts : rights)
        }
    }

    private func applyRemoteConfig() {
        FFPrinter(
            "[RetentionDebug] ReMain applyRemoteConfig | retentionGroup=\(paywallGroup.rawValue) " +
            "retentionEnabled=\(retentionPopupRemoteConfig.isRetentionPopupEnabled)"
        )
        guard retentionPopupRemoteConfig.isRetentionPopupEnabled else {
            FFPrinter("[RetentionDebug] ReMain disabled -> finishPurchaseFlow")
            finishPurchaseFlow()
            return
        }

        protocolView.isChecked = remoteConfig.isAgreementChecked

        if let title = remoteConfig.continueButtonTitle {
            continueButton.setTitle(title, for: .normal)
        }

        closeButton.alpha = remoteConfig.closeButtonAlpha

        applyConfiguredCopy()

        applyCloseButtonDelay(remoteConfig.closeButtonDelay)
    }

    private func benefitTexts(from content: String?) -> [String] {
        guard let content, !content.isEmpty else { return [] }

        let separators = CharacterSet(charactersIn: /* \n|,，、;； */ "AtMCMSN/DNB0sziIJDdHag==".qr_decrypt())
        return content
            .components(separatedBy: separators)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private func reloadPaywallData() {
        viewModel = MonmouthcourthouseGastriculcerTupelotree(
            dimpleLugsailTieredseat: paywallGroup.rawValue
        )
        remoteConfig = FBPaywallRemoteConfig(group: paywallGroup)
        retentionPopupRemoteConfig = FBPaywallRemoteConfig(group: .start)
        applyRemoteConfig()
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

    private func purchaseItem() {
        guard protocolView.isChecked else {
            LoadingFWWWWView.showFWWWWInfo(/* 请先同意相关协议 */ "l5lr4WulP7Yt2ffy04Hh5PBNxQAnl7dYiT673UpJcEY=".qr_decrypt())
            return
        }

        guard !isProcessing else { return }

        let commodityId = viewModel.drillSweetsultan?.catheteriseCardiopathyOenotheramacrocarpa
        guard let commodityId, !commodityId.isEmpty else {
            LoadingFWWWWView.dismissFWWWW()
            LoadingFWWWWView.showFWWWWError(/* 暂未获取到可购买商品 */ "i8mp15DlWgTN80LqDmT9mxcDYoNwTc3vkYl42Ucgc+Q=".qr_decrypt())
            return
        }

        LoadingFWWWWView.showFWWWWLoading()
        isProcessing = true
        sdkShared.restDelayNorthwestwardCastilleja(birchCycas: commodityId) { [weak self] success, state in
            guard let self else { return }

            DispatchQueue.main.async {
                self.isProcessing = false
                LoadingFWWWWView.dismissFWWWW()

                if success {
                    BuryUploadUtil.retentionActivity(activityState: "挽留页-支付成功")
                    AccessPassportDepot.hub.primeLocalUnlock(true)
                    AccessPassportDepot.hub.fetchCloudEntitlement { _ in
                        LoadingFWWWWView.showFWWWWSuccess(/* 购买成功 */ "30kJtCDytsemz8wfcTMxyw==".qr_decrypt())
                        self.finishPurchaseFlow()
                    }
                    return
                }

                switch state {
                case .approachInteractSearcherbeetle:
                    LoadingFWWWWView.showFWWWWInfo(/* 已取消购买 */ "RvQwhr7KYKn77Y6TcsDF3g==".qr_decrypt())
                case .eschewCausewayWastrelEthnicjoke:
                    LoadingFWWWWView.showFWWWWError(/* 购买失败，请稍后重试 */ "837E6WgPG8xmLxv+hHQvLQkSesTLrSXuYVyNK+Tj+Ak=".qr_decrypt())
                default:
                    LoadingFWWWWView.showFWWWWError(/* 购买失败，请稍后重试 */ "837E6WgPG8xmLxv+hHQvLQkSesTLrSXuYVyNK+Tj+Ak=".qr_decrypt())
                }
            }
        }
    }

    private func finishPurchaseFlow() {
        if presentingViewController != nil {
            dismiss(animated: true) { [weak self] in
                self?.closeBtnClick()
            }
            return
        }

        if let navigationController, navigationController.viewControllers.first != self {
            navigationController.popViewController(animated: true)
            closeBtnClick()
            return
        }

        closeBtnClick()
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

    private func setupGestures() {
        let swipeDown = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        swipeDown.direction = .down
        swipeDown.delegate = self

        let swipeUp = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        swipeUp.direction = .up
        swipeUp.delegate = self

        containerView.addGestureRecognizer(swipeDown)
        containerView.addGestureRecognizer(swipeUp)
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        // Vertical drags inside the benefits belong to the scroll view, not
        // the page's existing swipe-to-show/hide-agreement gestures.
        if gestureRecognizer is UISwipeGestureRecognizer,
           let touchedView = touch.view,
           touchedView.isDescendant(of: benefitsScrollView) {
            return false
        }
        return true
    }
    
    @objc
    private func closeBtnClick() {
        if let complete {
            complete()
            return
        }

        let status = BoardDebugVC.checkKeyboardStatus()
        if status.isAdded {
            retentionTransitionRootViewController(TabBarViewController())
        } else {
            retentionTransitionRootViewController(openAnimationViewController())
        }
    }

    @objc
    private func handleContinueTap() {
        BuryUploadUtil.retentionActivity(activityState: "挽留页-点击继续")
        purchaseItem()
    }

    @objc
    private func handleCloseTap() {
        BuryUploadUtil.retentionActivity(activityState: "挽留页-关闭")
        closeBtnClick()
    }

    @objc
    private func handleSwipe(_ gesture: UISwipeGestureRecognizer) {
        if gesture.direction == .up {
            setProtocolVisible(true)
        } else if gesture.direction == .down {
            setProtocolVisible(false)
        }
    }

    private func setProtocolVisible(_ visible: Bool) {
        guard isProtocolVisible != visible else { return }
        isProtocolVisible = visible

        if visible {
            protocolView.isHidden = false
        }

        UIView.animate(withDuration: 0.22, delay: 0, options: [.curveEaseOut]) {
            self.protocolView.alpha = visible ? 1 : 0
            self.protocolView.transform = visible ? .identity : CGAffineTransform(translationX: 0, y: -adaptView(adapt: 4))
        } completion: { _ in
            self.protocolView.isHidden = !visible
        }
    }

    /*static func showMainReVc(complete: @escaping () -> Void) {
        let vc = ReMainViewController()
        let topVc = HobocampKill.topViewController()
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        vc.complete = complete
        topVc?.present(vc, animated: false)
    }*/
}
