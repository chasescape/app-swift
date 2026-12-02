import SnapKit
import UIKit

/// 挽留免费试用方案页（Figma `1682:20884` + Downloads 全屏背景）
final class SubscriptionTrialOfferViewController: UIViewController {
    var onStartupFlowFinished: (() -> Void)?

    private let styleVariant = HGCommerceSDK.subscriptionStyleVariant
    private var usesBStyle: Bool { styleVariant == .B }
    private var agreed = true
    private var userTouchedAgreement = false
    private let agreeButton = UIButton(type: .custom)
    private let agreementLabel = UILabel()

    private enum AgreementURL {
        static let service = "https://docs.qq.com/doc/DY3VkRUdmZm9HR2Zr"
        static let autoRenew = "https://docs.qq.com/doc/DY0RJVFZ0ZndFUFBq"
    }
    private let cardGradient = CAGradientLayer()
    private weak var benefitsCard: UIView?
    private weak var benefitsStack: UIStackView?
    private let continueButton = UIButton(type: .system)
    private var commerceObservers: [NSObjectProtocol] = []
    private var isPurchasing = false

    private static let accent = UIColor(red: 61 / 255, green: 179 / 255, blue: 176 / 255, alpha: 1)

    /// A 版沿用随机图标；B 版按权益语义固定，确保“用药闹钟”使用指定闹钟图标。
    private static let benefitIconAssets = [
        "retention_offer_ic_trial",
        "retention_offer_ic_scan",
        "retention_offer_ic_patent",
        "retention_offer_ic_eye",
        "retention_offer_ic_heart",
        "retention_offer_ic_alarm",
        "retention_offer_ic_check"
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 232 / 255, green: 238 / 255, blue: 238 / 255, alpha: 1)
        build()
        bindCommerceNotifications()
        applyProductStrategy()
        refreshAgree()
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
        HGAnalytics.SubscriptionRetention.track(HGAnalyticsState.Retention.offerShow)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let card = benefitsCard {
            cardGradient.frame = card.bounds
        }
    }

    private func build() {
        let bg = UIImageView(image: UIImage(named: "retention_offer_bg"))
        bg.contentMode = .scaleAspectFill
        bg.clipsToBounds = true
        view.addSubview(bg)
        bg.snp.makeConstraints { $0.edges.equalToSuperview() }

        let close = UIButton(type: .system)
        close.backgroundColor = .white
        close.layer.cornerRadius = 15
        close.clipsToBounds = true
        let xConfig = UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold)
        close.setImage(UIImage(systemName: "xmark", withConfiguration: xConfig), for: .normal)
        close.tintColor = UIColor(white: 0.35, alpha: 1)
        close.addTarget(self, action: #selector(closeToHome), for: .touchUpInside)
        view.addSubview(close)
        close.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(7)
            $0.leading.equalToSuperview().offset(16)
            $0.size.equalTo(30)
        }

        // 背景图上半为主视觉，文案从该区域下方起排
        let graphicSpacer = UIView()
        graphicSpacer.isUserInteractionEnabled = false
        view.addSubview(graphicSpacer)
        graphicSpacer.snp.makeConstraints {
            $0.top.equalToSuperview().offset(60)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(view.snp.width).multipliedBy(272.0 / 375.0)
        }

        let title = UILabel()
        title.text = "为您推荐一份更合适的方案"
        title.font = usesBStyle ? offerTitleFont() : .systemFont(ofSize: 24, weight: .bold)
        title.textColor = UIColor(red: 51 / 255, green: 51 / 255, blue: 51 / 255, alpha: 1)
        title.textAlignment = .center
        if usesBStyle {
            title.attributedText = offerLine(
                "为您推荐一份更合适的方案",
                font: offerTitleFont(),
                color: title.textColor,
                lineHeight: 24,
                kern: -0.5
            )
        } else {
            title.adjustsFontSizeToFitWidth = true
            title.minimumScaleFactor = 0.85
        }
        view.addSubview(title)
        title.snp.makeConstraints {
            if usesBStyle {
                $0.top.equalToSuperview().offset(349)
                $0.leading.trailing.equalToSuperview().inset(20)
                $0.height.equalTo(24)
            } else {
                $0.top.equalTo(graphicSpacer.snp.bottom).offset(8)
                $0.leading.trailing.equalToSuperview().inset(28)
            }
        }

        let subtitle = UILabel()
        subtitle.text = "反馈已收悉，持续为您护航"
        subtitle.font = usesBStyle
            ? (UIFont(name: "PingFangSC-Regular", size: 18) ?? .systemFont(ofSize: 18))
            : .systemFont(ofSize: 18)
        subtitle.textColor = UIColor(red: 93 / 255, green: 93 / 255, blue: 93 / 255, alpha: 1)
        subtitle.textAlignment = .center
        if usesBStyle {
            subtitle.attributedText = offerLine(
                "反馈已收悉，持续为您护航",
                font: subtitle.font,
                color: subtitle.textColor,
                lineHeight: 18
            )
        }
        view.addSubview(subtitle)
        subtitle.snp.makeConstraints {
            if usesBStyle {
                $0.top.equalToSuperview().offset(387)
                $0.centerX.equalToSuperview()
                $0.width.equalTo(216)
                $0.height.equalTo(18)
            } else {
                $0.top.equalTo(title.snp.bottom).offset(12)
                $0.centerX.equalToSuperview()
            }
        }

        let usageBadge = UIView()
        if usesBStyle {
            usageBadge.backgroundColor = .white
            usageBadge.layer.cornerRadius = 20
            usageBadge.clipsToBounds = true
            view.addSubview(usageBadge)
            usageBadge.snp.makeConstraints {
                $0.top.equalTo(subtitle.snp.bottom).offset(20)
                $0.centerX.equalToSuperview()
                $0.width.equalTo(215)
                $0.height.equalTo(40)
            }

            let usageBadgeContent = UIImageView(image: UIImage(named: "subscription_b_live_users"))
            usageBadgeContent.contentMode = .scaleAspectFit
            usageBadge.addSubview(usageBadgeContent)
            usageBadgeContent.snp.makeConstraints {
                $0.center.equalToSuperview()
                $0.width.equalTo(215)
                $0.height.equalTo(34)
            }
        }

        let agreeRow = makeAgreeRow()
        view.addSubview(agreeRow)
        agreeRow.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.bottom.equalTo(view.safeAreaLayoutGuide).offset(usesBStyle ? 4 : -16)
        }

        continueButton.setTitle("继续", for: .normal)
        continueButton.setTitleColor(.white, for: .normal)
        continueButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        continueButton.backgroundColor = Self.accent
        continueButton.layer.cornerRadius = 24
        continueButton.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
        view.addSubview(continueButton)
        continueButton.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(48)
            $0.bottom.equalTo(agreeRow.snp.top).offset(-12)
        }

        let card = makeBenefitsCard()
        benefitsCard = card
        view.addSubview(card)
        card.snp.makeConstraints {
            if usesBStyle {
                $0.top.equalTo(usageBadge.snp.bottom).offset(18)
            } else {
                $0.top.equalTo(subtitle.snp.bottom).offset(20)
            }
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.bottom.lessThanOrEqualTo(continueButton.snp.top).offset(-24)
        }

        view.bringSubviewToFront(continueButton)
        view.bringSubviewToFront(agreeRow)
    }

    private func offerTitleFont() -> UIFont {
        let names = ["AlibabaPuHuiTi_3_85_Bold", "AlibabaPuHuiTi-3-85-Bold", "AlibabaPuHuiTi-Bold"]
        for name in names {
            if let font = UIFont(name: name, size: 24) { return font }
        }
        return .systemFont(ofSize: 24, weight: .bold)
    }

    private func offerLine(_ text: String, font: UIFont, color: UIColor, lineHeight: CGFloat, kern: CGFloat = 0) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        paragraph.minimumLineHeight = lineHeight
        paragraph.maximumLineHeight = lineHeight
        paragraph.lineBreakMode = .byClipping
        return NSAttributedString(
            string: text,
            attributes: [
                .font: font,
                .foregroundColor: color,
                .paragraphStyle: paragraph,
                .baselineOffset: (lineHeight - font.lineHeight) / 2,
                .kern: kern
            ]
        )
    }

    private func makeBenefitsCard() -> UIView {
        let card = UIView()
        card.layer.cornerRadius = 20
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor.white.cgColor
        card.clipsToBounds = true
        cardGradient.colors = [
            UIColor.white.withAlphaComponent(0.43).cgColor,
            UIColor.white.withAlphaComponent(0.8).cgColor
        ]
        card.layer.insertSublayer(cardGradient, at: 0)

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = usesBStyle ? 14 : 16
        stack.distribution = .fill
        benefitsStack = stack
        card.addSubview(stack)
        stack.snp.makeConstraints {
            if usesBStyle {
                // B 版让每一行占满卡片；行内内容统一使用第一条的居中起点。
                $0.leading.equalToSuperview()
                $0.trailing.equalToSuperview()
            } else {
                $0.leading.equalToSuperview().offset(35)
                $0.trailing.equalToSuperview().offset(-24)
            }
            $0.top.equalToSuperview().offset(23)
            $0.bottom.equalToSuperview().offset(usesBStyle ? -24 : -23)
        }
        return card
    }

    private func reloadBenefitRows() {
        guard let stack = benefitsStack else { return }
        stack.arrangedSubviews.forEach {
            stack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        let lines = HGProductStrategyCatalog.retentionRightsLines()
        let icons = usesBStyle ? bStyleIconAssets(for: lines) : randomIconAssets(count: lines.count)
        let alignmentText = lines.first ?? ""
        for (index, line) in lines.enumerated() {
            let asset = icons[index]
            stack.addArrangedSubview(makeBenefitRow(iconAsset: asset, text: line, alignmentText: alignmentText))
        }
    }

    private func randomIconAssets(count: Int) -> [String] {
        guard count > 0 else { return [] }
        let pool = Self.benefitIconAssets
        return (0..<count).map { _ in pool.randomElement() ?? pool[0] }
    }

    private func bStyleIconAssets(for lines: [String]) -> [String] {
        lines.enumerated().map { index, line in
            if line.contains("用药") || line.contains("闹钟") || line.contains("提醒") {
                return "retention_offer_ic_alarm"
            }
            if line.contains("试用") || line.contains("续费") {
                return "retention_offer_ic_trial"
            }
            if line.contains("专利") || line.contains("技术") || line.contains("成像") {
                return "retention_offer_ic_patent"
            }
            if line.contains("心率") || line.contains("心脏") {
                return "retention_offer_ic_heart"
            }
            if line.contains("查看") || line.contains("结果") || line.contains("报告") {
                return "retention_offer_ic_eye"
            }
            if line.contains("扫脸") || line.contains("检测") || line.contains("健康") {
                return "retention_offer_ic_scan"
            }
            let fallback = [
                "retention_offer_ic_trial",
                "retention_offer_ic_scan",
                "retention_offer_ic_patent",
                "retention_offer_ic_eye",
                "retention_offer_ic_heart",
                "retention_offer_ic_check"
            ]
            return fallback[index % fallback.count]
        }
    }

    private func makeBenefitRow(iconAsset: String, text: String, alignmentText: String) -> UIView {
        let row = UIView()
        let icon = UIImageView(image: UIImage(named: iconAsset))
        icon.contentMode = .scaleAspectFit

        let label = UILabel()
        let labelColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        if usesBStyle {
            let font = UIFont(name: "PingFangSC-Regular", size: 13) ?? .systemFont(ofSize: 13)
            label.text = text
            label.font = font
            label.textColor = labelColor
            label.numberOfLines = 1
            label.lineBreakMode = .byClipping
        } else {
            label.text = text
            label.font = .systemFont(ofSize: 15)
            label.textColor = labelColor
            label.numberOfLines = 0
        }

        row.addSubview(icon)
        row.addSubview(label)
        icon.snp.makeConstraints {
            if usesBStyle {
                let font = UIFont(name: "PingFangSC-Regular", size: 13) ?? .systemFont(ofSize: 13)
                let firstText = alignmentText as NSString
                let firstTextWidth = ceil(firstText.size(withAttributes: [.font: font]).width)
                let firstGroupWidth = 16 + 16 + firstTextWidth
                // 第一条“图标 + 文案”整体居中；其余五条复用同一个起点。
                $0.leading.equalTo(row.snp.centerX).offset(-firstGroupWidth / 2)
                $0.centerY.equalToSuperview()
            } else {
                $0.leading.equalToSuperview()
                $0.top.equalToSuperview().offset(2)
            }
            $0.size.equalTo(16)
        }
        label.snp.makeConstraints {
            if usesBStyle {
                $0.leading.equalTo(icon.snp.trailing).offset(16)
                $0.centerY.equalToSuperview()
                $0.trailing.lessThanOrEqualToSuperview().offset(-24)
            } else {
                $0.leading.equalToSuperview().offset(32)
                $0.trailing.equalToSuperview()
                $0.top.bottom.equalToSuperview()
            }
        }
        if usesBStyle {
            // 13pt 是字号，不再把 UILabel 强压到 13pt 高，避免字形上半部被裁切。
            row.snp.makeConstraints { $0.height.equalTo(18) }
        }
        return row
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
        let group = HGProductStrategyCatalog.retentionGroup()
        if !userTouchedAgreement {
            agreed = HGProductStrategyCatalog.protocolDefaultAgreed(for: group)
            refreshAgree()
        }
        if usesBStyle {
            continueButton.setTitle("继续", for: .normal)
        } else {
            if let title = HGProductStrategyCatalog.continueButtonTitle(for: group) {
                continueButton.setTitle(title, for: .normal)
            }
        }
        HGProductStrategyCatalog.prefetchStorePrices(for: [HGProductStrategyCatalog.retentionCommodity()])
        reloadBenefitRows()
    }

    private func makeAgreeRow() -> UIView {
        let row = UIView()
        agreeButton.addTarget(self, action: #selector(toggleAgree), for: .touchUpInside)
        row.addSubview(agreeButton)

        agreementLabel.numberOfLines = 1
        agreementLabel.isUserInteractionEnabled = true
        let muted = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        let dark = UIColor(red: 51 / 255, green: 51 / 255, blue: 51 / 255, alpha: 1)
        let font = UIFont.systemFont(ofSize: 11)
        let prefix = usesBStyle ? "同意" : "阅读并同意"
        let serviceTitle = usesBStyle ? "《会员服务协议》" : "《服务协议》"
        let conjunction = usesBStyle ? "及" : "和"
        let text = NSMutableAttributedString(string: prefix, attributes: [.font: font, .foregroundColor: muted])
        text.append(NSAttributedString(string: serviceTitle, attributes: [.font: font, .foregroundColor: dark]))
        text.append(NSAttributedString(string: conjunction, attributes: [.font: font, .foregroundColor: muted]))
        text.append(NSAttributedString(string: "《自动续期服务协议》", attributes: [.font: font, .foregroundColor: dark]))
        agreementLabel.attributedText = text
        agreementLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(agreementTapped(_:))))
        row.addSubview(agreementLabel)

        agreeButton.snp.makeConstraints {
            $0.leading.centerY.equalToSuperview()
            $0.size.equalTo(20)
        }
        agreementLabel.snp.makeConstraints {
            $0.leading.equalTo(agreeButton.snp.trailing).offset(6)
            $0.trailing.top.bottom.equalToSuperview()
            $0.height.greaterThanOrEqualTo(20)
        }
        return row
    }

    @objc private func agreementTapped(_ gesture: UITapGestureRecognizer) {
        guard let label = gesture.view as? UILabel,
              let full = label.attributedText?.string else { return }
        let point = gesture.location(in: label)
        guard let index = label.agreementLinkCharacterIndex(at: point), index < full.count else { return }
        let ns = full as NSString
        let service = ns.range(of: usesBStyle ? "《会员服务协议》" : "《服务协议》")
        let renew = ns.range(of: "《自动续期服务协议》")
        if service.location != NSNotFound, NSLocationInRange(index, service) {
            openAgreement(title: "服务协议", url: AgreementURL.service)
        } else if renew.location != NSNotFound, NSLocationInRange(index, renew) {
            openAgreement(title: "自动续期服务协议", url: AgreementURL.autoRenew)
        }
    }

    private func openAgreement(title: String, url: String) {
        let web = WebViewController(title: title, url: url)
        let nav = HealthNavigationController(rootViewController: web)
        nav.modalPresentationStyle = .fullScreen
        HealthNavigationController.installPlainBackButton(on: web, target: self, action: #selector(popAgreementWeb))
        present(nav, animated: true)
    }

    @objc private func popAgreementWeb() {
        presentedViewController?.dismiss(animated: true)
    }

    private func refreshAgree() {
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .regular)
        if agreed {
            agreeButton.setImage(UIImage(systemName: "checkmark.circle.fill", withConfiguration: config), for: .normal)
            agreeButton.tintColor = Self.accent
        } else {
            agreeButton.setImage(UIImage(systemName: "circle", withConfiguration: config), for: .normal)
            agreeButton.tintColor = UIColor(white: 0.7, alpha: 1)
        }
    }

    @objc private func toggleAgree() {
        userTouchedAgreement = true
        agreed.toggle()
        refreshAgree()
    }

    @objc private func continueTapped() {
        guard agreed else {
            let sheet = SubscriptionAgreementSheet(configuration: .standard) { [weak self] outcome in
                guard let self, outcome == .agreed else { return }
                self.userTouchedAgreement = true
                self.agreed = true
                self.refreshAgree()
                HGAnalytics.SubscriptionRetention.track(HGAnalyticsState.Retention.continueClick)
                self.performPurchase()
            }
            present(sheet, animated: true)
            return
        }
        HGAnalytics.SubscriptionRetention.track(HGAnalyticsState.Retention.continueClick)
        performPurchase()
    }

    private func performPurchase() {
        guard !isPurchasing else { return }
        let commodity = HGProductStrategyCatalog.retentionCommodity()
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

    @objc private func closeToHome() {
        HGAnalytics.SubscriptionRetention.track(HGAnalyticsState.Retention.offerClose)
        finishFlow()
    }

    private func finishFlow() {
        if let onStartupFlowFinished {
            onStartupFlowFinished()
            return
        }
        dismiss(animated: true)
    }

}
