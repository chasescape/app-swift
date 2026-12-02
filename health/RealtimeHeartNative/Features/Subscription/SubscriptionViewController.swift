import SnapKit
import UIKit

/// 订阅页（无档位，Figma `1732:46282`）
/// 卡面背景复用引导页 `onboarding_p1_illust`；标题/副标题单独叠在卡底。
final class SubscriptionViewController: UIViewController {
    var onStartupFlowFinished: (() -> Void)?

    private let styleVariant = HGCommerceSDK.subscriptionStyleVariant
    private var usesBStyle: Bool { styleVariant == .B }
    private var didTrackAnalyticsShow = false
    private(set) var analyticsOpenEntrance = HGAnalyticsState.Subscription.entranceSecondLaunch

    private let pageGradientLayer = CAGradientLayer()
    private let continueButton = ShineContinueButton()
    private let agreeButton = UIButton(type: .custom)
    private let agreementLabel = UILabel()
    private var agreed = true
    private var userTouchedAgreement = false
    private var commerceObservers: [NSObjectProtocol] = []
    private var isPurchasing = false

    private let cardView = UIView()
    private let bHeroVideoView = HGSubscriptionPageVideoView()
    /// 订阅页bg（无标题插画）
    private let cardBgView = UIImageView()
    private let cardCopyView = UIView()
    private let cardSubtitleLabel = UILabel()
    private weak var bBenefitsStack: UIStackView?
    private let scanRegion = UIView()
    private let scanLineView = UIImageView()
    private var scanLineTopConstraint: Constraint?
    private var isScanAnimating = false

    private enum AgreementURL {
        static let service = "https://docs.qq.com/doc/DY3VkRUdmZm9HR2Zr"
        static let autoRenew = "https://docs.qq.com/doc/DY0RJVFZ0ZndFUFBq"
    }

    /// 扫光相对白卡（Figma 四角框换算；宽度略加宽并保持居中）
    private enum FaceFrame {
        static let leading: CGFloat = 63.68 / 331.0
        static let width: CGFloat = 206.26 / 331.0
        static let top: CGFloat = (183.89 - 138.49) / 569.0 // ≈ 0.080
        static let height: CGFloat = 169.88 / 569.0
        static let lineHeight: CGFloat = 40
        static let amplitudeExtra: CGFloat = 20
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        buildBackground()
        buildNav()
        buildCard()
        buildFooter()
        bindCommerceNotifications()
        refreshAgreeUI()
        // 订阅 AB 已在创建本页之前完成；这里只等待商品策略，不再运行时切换 A/B 页面。
        Task { @MainActor in
            await HGLaunchCommerce.awaitPaywallStrategyReady()
            applyProductStrategy()
            if !userTouchedAgreement {
                refreshAgreeUI()
            }
        }
    }

    deinit {
        commerceObservers.forEach { NotificationCenter.default.removeObserver($0) }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        SubscriptionFlowPresenter.guardSubscriptionFunnelForVip(from: self, onStartupFlowFinished: onStartupFlowFinished)
        trackSubscriptionShowIfNeeded()
        if usesBStyle {
            bHeroVideoView.play()
        }
        startScanIfNeeded()
    }

    private func trackSubscriptionShowIfNeeded() {
        guard !didTrackAnalyticsShow else { return }
        didTrackAnalyticsShow = true
        analyticsOpenEntrance = StartupStore.shared.markSubscriptionPageTrackedEntrance()
        HGAnalytics.SubscriptionPage.track(HGAnalyticsState.Subscription.show, openEntrance: analyticsOpenEntrance)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        bHeroVideoView.pause()
        stopScan()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        pageGradientLayer.frame = view.bounds
        let textWidth = max(cardView.bounds.width - 40, 200)
        cardSubtitleLabel.preferredMaxLayoutWidth = textWidth
        if !isScanAnimating, scanRegion.bounds.height > 40 {
            startScanIfNeeded()
        }
    }

    // MARK: - UI

    private func buildBackground() {
        if usesBStyle {
            view.backgroundColor = UIColor(red: 220 / 255, green: 240 / 255, blue: 241 / 255, alpha: 1)

            // 后台 `pageMaterialUrl` 视频作为全屏背景，等比填满不同尺寸的屏幕。
            bHeroVideoView.backgroundColor = .clear
            bHeroVideoView.videoGravity = .resizeAspectFill
            bHeroVideoView.isUserInteractionEnabled = false
            view.addSubview(bHeroVideoView)
            bHeroVideoView.snp.makeConstraints {
                $0.edges.equalToSuperview()
            }
            return
        }
        pageGradientLayer.colors = [
            UIColor(red: 61 / 255, green: 179 / 255, blue: 176 / 255, alpha: 1).cgColor,
            UIColor(red: 220 / 255, green: 241 / 255, blue: 243 / 255, alpha: 1).cgColor
        ]
        pageGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        pageGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(pageGradientLayer, at: 0)
        view.backgroundColor = UIColor(red: 232 / 255, green: 238 / 255, blue: 238 / 255, alpha: 1)
    }

    private func buildNav() {
        let close = UIButton(type: .system)
        close.backgroundColor = usesBStyle ? UIColor(white: 0.94, alpha: 1) : UIColor.white.withAlphaComponent(0.33)
        close.layer.cornerRadius = 15
        close.clipsToBounds = true
        close.setImage(
            UIImage(systemName: "xmark", withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold)),
            for: .normal
        )
        close.tintColor = usesBStyle ? UIColor(white: 0.45, alpha: 1) : .white
        close.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        view.addSubview(close)
        close.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(7)
            $0.leading.equalToSuperview().offset(16)
            $0.size.equalTo(30)
        }

        let restore = UIButton(type: .system)
        restore.setTitle("恢复购买", for: .normal)
        restore.setTitleColor(
            usesBStyle ? UIColor(white: 0.45, alpha: 1) : UIColor.white.withAlphaComponent(0.8),
            for: .normal
        )
        restore.titleLabel?.font = .systemFont(ofSize: 14)
        restore.addTarget(self, action: #selector(restoreTapped), for: .touchUpInside)
        view.addSubview(restore)
        restore.snp.makeConstraints {
            $0.centerY.equalTo(close)
            $0.trailing.equalToSuperview().inset(16)
        }
    }

    private func buildCard() {
        if usesBStyle {
            buildBContent()
            return
        }
        // Figma: card x=21 y=96 w=331 h=569
        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 24
        cardView.clipsToBounds = true
        view.addSubview(cardView)
        cardView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(52)
            $0.leading.trailing.equalToSuperview().inset(22)
            $0.height.equalTo(cardView.snp.width).multipliedBy(569.0 / 331.0)
        }

        cardBgView.image = UIImage(named: "onboarding_p1_illust")
        cardBgView.contentMode = .scaleAspectFill
        cardBgView.clipsToBounds = true
        cardView.addSubview(cardBgView)
        cardBgView.snp.makeConstraints { $0.edges.equalToSuperview() }

        buildScanOverlay(in: cardView)

        // 卡底标题区（Figma `1775:46846`）：透明底，叠在引导插画底上
        cardCopyView.backgroundColor = .clear
        cardCopyView.isUserInteractionEnabled = false
        cardView.addSubview(cardCopyView)
        cardCopyView.snp.makeConstraints {
            $0.leading.trailing.bottom.equalToSuperview()
        }

        let titleImage = UIImage(named: "subscribe_title")
        let title = UIImageView(image: titleImage)
        title.contentMode = .scaleAspectFit
        title.backgroundColor = .clear
        cardCopyView.addSubview(title)

        cardSubtitleLabel.numberOfLines = 0
        cardSubtitleLabel.lineBreakMode = .byWordWrapping
        cardSubtitleLabel.textAlignment = .center
        cardSubtitleLabel.alpha = 0
        cardSubtitleLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        cardCopyView.addSubview(cardSubtitleLabel)

        let titleH: CGFloat = 28
        let titleW: CGFloat = {
            guard let img = titleImage, img.size.height > 0 else { return 280 }
            return titleH * img.size.width / img.size.height
        }()
        title.snp.makeConstraints {
            $0.top.equalToSuperview().offset(4)
            $0.centerX.equalToSuperview()
            $0.height.equalTo(titleH)
            $0.width.equalTo(titleW).priority(.high)
            $0.leading.greaterThanOrEqualToSuperview().offset(14)
            $0.trailing.lessThanOrEqualToSuperview().offset(-14)
        }
        cardSubtitleLabel.snp.makeConstraints {
            $0.top.equalTo(title.snp.bottom).offset(10)
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalToSuperview().offset(-10)
        }
    }

    private func buildBContent() {
        let content = UIStackView()
        content.axis = .vertical
        content.alignment = .fill
        content.spacing = 8
        view.addSubview(content)
        // 整个文案区必须位于人物、人数及其他所有切图之上。
        content.layer.zPosition = 1_000
        content.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(126)
        }

        let titleContainer = UIView()
        let titleImageView = UIImageView(image: UIImage(named: "subscription_b_title"))
        titleImageView.contentMode = .scaleAspectFit
        titleContainer.addSubview(titleImageView)
        titleImageView.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.centerY.equalToSuperview().offset(-8)
            $0.width.equalTo(280)
            $0.height.equalTo(64.0 / 3.0)
        }
        titleContainer.snp.makeConstraints { $0.height.equalTo(22) }

        content.addArrangedSubview(titleContainer)
        // Figma：首行灰字 top=26；标题容器高 22，因此间距为 4。
        content.setCustomSpacing(4, after: titleContainer)

        let benefitsContainer = UIView()
        benefitsContainer.layer.zPosition = 100
        let benefitsStack = UIStackView()
        benefitsStack.axis = .vertical
        benefitsStack.alignment = .leading
        // 每行至少 18pt，给中文字体完整的 ascender / descender 空间；仍保持约 32pt 的行节奏。
        benefitsStack.spacing = 14
        benefitsContainer.addSubview(benefitsStack)
        benefitsStack.snp.makeConstraints {
            // 第一行（最长行）整组居中；其余行共用同一个左起点。
            $0.centerX.equalToSuperview()
            $0.top.bottom.equalToSuperview()
            $0.leading.greaterThanOrEqualToSuperview()
            $0.trailing.lessThanOrEqualToSuperview()
        }
        content.addArrangedSubview(benefitsContainer)
        bBenefitsStack = benefitsStack
        reloadBStyleBenefits()

        content.bringSubviewToFront(benefitsContainer)
        view.bringSubviewToFront(content)
    }

    private func reloadBStyleBenefits() {
        guard let benefitsStack = bBenefitsStack else { return }
        benefitsStack.arrangedSubviews.forEach {
            benefitsStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        let group = HGProductStrategyCatalog.startFlowStrategyGroup()
        let lines = HGProductStrategyCatalog.rightsDescLines(for: group)
        let iconAssets = [
            "subscription_benefit_weekly_offer_icon",
            "subscription_benefit_face_scan_icon",
            "subscription_benefit_technology_icon",
            "subscription_benefit_report_icon",
            "subscription_benefit_heart_rate_icon"
        ]

        for (index, text) in lines.enumerated() {
            let row = UIStackView()
            row.axis = .horizontal
            row.alignment = .center
            row.spacing = 8

            let icon = UIImageView(image: UIImage(named: iconAssets[index % iconAssets.count]))
            icon.contentMode = .scaleAspectFit
            icon.snp.makeConstraints { $0.size.equalTo(16) }

            let label = UILabel()
            let benefitFont = UIFont(name: "PingFangSC-Regular", size: 13)
                ?? .systemFont(ofSize: 13, weight: .regular)
            label.font = benefitFont
            label.textColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)
            label.textAlignment = .left
            label.numberOfLines = 1
            label.adjustsFontSizeToFitWidth = true
            label.minimumScaleFactor = 0.9
            label.alpha = 1
            label.layer.zPosition = 10
            label.text = text
            label.setContentHuggingPriority(.required, for: .horizontal)

            row.addArrangedSubview(icon)
            row.addArrangedSubview(label)
            benefitsStack.addArrangedSubview(row)
            row.snp.makeConstraints { $0.height.greaterThanOrEqualTo(18) }
        }
    }

    private func buildFooter() {
        // Figma: agree y=757；continue y=701
        let agreeRow = UIView()
        view.addSubview(agreeRow)

        agreeButton.addTarget(self, action: #selector(agreeToggled), for: .touchUpInside)
        agreeRow.addSubview(agreeButton)

        agreementLabel.numberOfLines = 1
        agreementLabel.isUserInteractionEnabled = true
        let gray = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        let dark = UIColor(red: 51 / 255, green: 51 / 255, blue: 51 / 255, alpha: 1)
        let font = UIFont.systemFont(ofSize: 11)
        let text = NSMutableAttributedString(string: "阅读并同意", attributes: [.font: font, .foregroundColor: gray])
        text.append(NSAttributedString(string: "《服务协议》", attributes: [.font: font, .foregroundColor: dark]))
        text.append(NSAttributedString(string: "和", attributes: [.font: font, .foregroundColor: gray]))
        text.append(NSAttributedString(string: "《自动续期服务协议》", attributes: [.font: font, .foregroundColor: dark]))
        agreementLabel.attributedText = text
        agreementLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(agreementTapped(_:))))
        agreeRow.addSubview(agreementLabel)

        agreeButton.snp.makeConstraints {
            $0.leading.centerY.equalToSuperview()
            $0.size.equalTo(20)
        }
        agreementLabel.snp.makeConstraints {
            $0.leading.equalTo(agreeButton.snp.trailing).offset(6)
            $0.trailing.top.bottom.equalToSuperview()
            $0.height.greaterThanOrEqualTo(20)
        }
        agreeRow.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.leading.greaterThanOrEqualToSuperview().offset(16)
            $0.trailing.lessThanOrEqualToSuperview().inset(16)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(12)
        }

        continueButton.title = "继续"
        continueButton.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
        view.addSubview(continueButton)
        continueButton.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(ShineContinueButtonLayout.height)
            $0.bottom.equalTo(agreeRow.snp.top).offset(-12)
        }
    }

    // MARK: - Scan

    private func buildScanOverlay(in container: UIView) {
        scanRegion.removeFromSuperview()
        scanRegion.isUserInteractionEnabled = false
        scanRegion.clipsToBounds = true
        container.addSubview(scanRegion)

        let topGuide = UILayoutGuide()
        let leadGuide = UILayoutGuide()
        container.addLayoutGuide(topGuide)
        container.addLayoutGuide(leadGuide)
        topGuide.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(container.snp.height).multipliedBy(FaceFrame.top)
        }
        leadGuide.snp.makeConstraints {
            $0.top.leading.bottom.equalToSuperview()
            $0.width.equalTo(container.snp.width).multipliedBy(FaceFrame.leading)
        }
        scanRegion.snp.makeConstraints {
            $0.top.equalTo(topGuide.snp.bottom)
            $0.leading.equalTo(leadGuide.snp.trailing)
            $0.width.equalTo(container.snp.width).multipliedBy(FaceFrame.width)
            $0.height.equalTo(container.snp.height).multipliedBy(FaceFrame.height)
        }

        scanLineView.image = UIImage(named: "health_module_scan_line")
        scanLineView.contentMode = .scaleToFill
        scanLineView.alpha = 0
        scanRegion.addSubview(scanLineView)
        scanLineView.snp.remakeConstraints {
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(FaceFrame.lineHeight)
            scanLineTopConstraint = $0.top.equalToSuperview().constraint
        }
    }

    private func startScanIfNeeded() {
        guard !usesBStyle else { return }
        view.layoutIfNeeded()
        let h = scanRegion.bounds.height
        guard h > 40, !isScanAnimating else { return }
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        isScanAnimating = true
        animateScan(regionHeight: h, goingDown: true)
    }

    private func stopScan() {
        isScanAnimating = false
        scanLineView.layer.removeAllAnimations()
        scanRegion.layer.removeAllAnimations()
        scanLineView.alpha = 0
        scanLineTopConstraint?.update(offset: 0)
        view.layoutIfNeeded()
    }

    private func animateScan(regionHeight: CGFloat, goingDown: Bool) {
        guard isScanAnimating else { return }
        let baseMaxY = max(regionHeight - FaceFrame.lineHeight, 20)
        let pad = FaceFrame.amplitudeExtra / 2
        let minY = -pad
        let maxY = baseMaxY + pad
        let midY = (minY + maxY) * 0.5
        let startY = goingDown ? minY : maxY
        let endY = goingDown ? maxY : minY

        scanLineTopConstraint?.update(offset: startY)
        scanLineView.alpha = 0.12
        view.layoutIfNeeded()

        UIView.animateKeyframes(
            withDuration: 1.6,
            delay: 0,
            options: [.calculationModeLinear, .allowUserInteraction]
        ) {
            UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.5) {
                self.scanLineTopConstraint?.update(offset: midY)
                self.scanLineView.alpha = 1
                self.view.layoutIfNeeded()
            }
            UIView.addKeyframe(withRelativeStartTime: 0.5, relativeDuration: 0.5) {
                self.scanLineTopConstraint?.update(offset: endY)
                self.scanLineView.alpha = 0.12
                self.view.layoutIfNeeded()
            }
        } completion: { [weak self] finished in
            guard let self, finished, self.isScanAnimating else { return }
            self.animateScan(regionHeight: regionHeight, goingDown: !goingDown)
        }
    }

    // MARK: - Actions

    private func refreshAgreeUI() {
        let name = agreed ? "health_home_checkbox_selected" : "health_home_checkbox_unselected"
        agreeButton.setImage(UIImage(named: name), for: .normal)
    }

    @objc private func agreeToggled() {
        userTouchedAgreement = true
        let wasAgreed = agreed
        agreed.toggle()
        refreshAgreeUI()
        if !wasAgreed, agreed {
            HGAnalytics.SubscriptionPage.track(HGAnalyticsState.Subscription.agreement, openEntrance: analyticsOpenEntrance)
        }
    }

    @objc private func agreementTapped(_ gesture: UITapGestureRecognizer) {
        guard let label = gesture.view as? UILabel,
              let full = label.attributedText?.string else { return }
        let point = gesture.location(in: label)
        guard let index = label.agreementLinkCharacterIndex(at: point), index < full.count else { return }
        let ns = full as NSString
        let service = ns.range(of: "《服务协议》")
        let renew = ns.range(of: "《自动续期服务协议》")
        if service.location != NSNotFound, NSLocationInRange(index, service) {
            openAgreement(title: "服务协议", url: AgreementURL.service)
        } else if renew.location != NSNotFound, NSLocationInRange(index, renew) {
            openAgreement(title: "自动续期服务协议", url: AgreementURL.autoRenew)
        }
    }

    private func openAgreement(title: String, url: String) {
        let web = WebViewController(title: title, url: url)
        guard let nav = navigationController else {
            present(UINavigationController(rootViewController: web), animated: true)
            return
        }
        nav.setNavigationBarHidden(false, animated: false)
        HealthNavigationController.installPlainBackButton(on: web, target: self, action: #selector(popAgreementWeb))
        nav.pushViewController(web, animated: true)
    }

    @objc private func popAgreementWeb() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func closeTapped() {
        HGAnalytics.SubscriptionPage.track(HGAnalyticsState.Subscription.back, openEntrance: analyticsOpenEntrance)
        if SubscriptionRetentionPreferences.shouldAskOnReject {
            let reason = SubscriptionRejectReasonViewController()
            reason.onStartupFlowFinished = onStartupFlowFinished
            navigationController?.setViewControllers([reason], animated: true)
        } else {
            finishFlow()
        }
    }

    @objc private func restoreTapped() {
        guard !isPurchasing else { return }
        HGSubscriptionCommerce.restorePurchases(
            from: self,
            onSuccess: { [weak self] in
                self?.finishFlow()
            },
            onLoadingChanged: { [weak self] loading in
                self?.isPurchasing = loading
            }
        )
    }

    @objc private func continueTapped() {
        guard agreed else {
            presentAgreementSheet()
            return
        }
        HGAnalytics.SubscriptionPage.track(HGAnalyticsState.Subscription.continueClick, openEntrance: analyticsOpenEntrance)
        performPurchase()
    }

    private func presentAgreementSheet() {
        let sheet = SubscriptionAgreementSheet { [weak self] outcome in
            guard let self, outcome == .agreed else { return }
            self.userTouchedAgreement = true
            self.agreed = true
            self.refreshAgreeUI()
            HGAnalytics.SubscriptionPage.track(HGAnalyticsState.Subscription.agreement, openEntrance: self.analyticsOpenEntrance)
            HGAnalytics.SubscriptionPage.track(HGAnalyticsState.Subscription.continueClick, openEntrance: self.analyticsOpenEntrance)
            self.performPurchase()
        }
        present(sheet, animated: true)
    }

    private func performPurchase() {
        guard !isPurchasing else { return }
        let commodity = HGProductStrategyCatalog.startFlowCommodity()
        guard let commodityId = HGProductStrategyCatalog.commodityId(commodity) else {
            HGProductStrategyCatalog.prefetchStorePrices(for: [commodity])
            let alert = UIAlertController(title: nil, message: "商品信息加载中，请稍后再试", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "知道了", style: .default))
            present(alert, animated: true)
            return
        }
        isPurchasing = true
        HGSubscriptionCommerce.purchase(
            commodityId: commodityId,
            from: self,
            onSuccess: { [weak self] in
                self?.isPurchasing = false
                self?.finishFlow()
            },
            onFailure: { [weak self] in
                self?.isPurchasing = false
            }
        )
    }

    private func bindCommerceNotifications() {
        let center = NotificationCenter.default
        let names: [Notification.Name] = [.hgCommerceSDKDidBecomeReady, .hgProductStrategyDidUpdate]
        commerceObservers = names.map { name in
            center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                self?.applyProductStrategy()
            }
        }
    }

    private func applyProductStrategy() {
        let group = HGProductStrategyCatalog.startFlowStrategyGroup()
        if !userTouchedAgreement {
            agreed = HGProductStrategyCatalog.protocolDefaultAgreed(for: group)
            refreshAgreeUI()
        }
        if let title = HGProductStrategyCatalog.continueButtonTitle(for: group) {
            continueButton.title = title
        }
        if let footer = HGProductStrategyCatalog.subscriptionCardDescription(for: group) {
            setCardSubtitle(footer)
        }
        if usesBStyle {
            reloadBStyleBenefits()
            bHeroVideoView.loadRemoteURL(HGProductStrategyCatalog.pageMaterialURL(for: group))
            if view.window != nil {
                bHeroVideoView.play()
            }
        }
        let commodity = HGProductStrategyCatalog.startFlowCommodity()
        HGProductStrategyCatalog.prefetchStorePrices(for: [commodity])
    }

    private func setCardSubtitle(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            cardSubtitleLabel.attributedText = nil
            cardSubtitleLabel.alpha = 0
            return
        }
        let para = NSMutableParagraphStyle()
        para.alignment = .center
        para.lineBreakMode = .byWordWrapping
        para.lineHeightMultiple = 1.3
        cardSubtitleLabel.attributedText = NSAttributedString(
            string: trimmed,
            attributes: [
                .font: UIFont.systemFont(ofSize: 13),
                .foregroundColor: UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 0.8),
                .paragraphStyle: para
            ]
        )
        if cardSubtitleLabel.alpha < 1 {
            UIView.animate(withDuration: 0.2) { self.cardSubtitleLabel.alpha = 1 }
        } else {
            cardSubtitleLabel.alpha = 1
        }
    }

    private func finishFlow() {
        if let onStartupFlowFinished {
            onStartupFlowFinished()
            return
        }
        dismiss(animated: true)
    }
}
