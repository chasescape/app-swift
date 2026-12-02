import HelaGuadSDK
import SnapKit
import UIKit

/// 付费页（有档位：周/年，Figma `1742:46508`）
/// 全屏视频背景 + 滚动内容，标题/权益上压原英雄区底部。
final class SubscriptionPaywallViewController: UIViewController {
    var onStartupFlowFinished: (() -> Void)?
    var analyticsOpenEntrance: HGAnalyticsPaywallEntrance = .vipIcon

    private var didTrackAnalyticsShow = false

    private enum Plan {
        case week
        case year
    }

    private enum AgreementURL {
        static let service = "https://docs.qq.com/doc/DY3VkRUdmZm9HR2Zr"
        static let autoRenew = "https://docs.qq.com/doc/DY0RJVFZ0ZndFUFBq"
    }

    private static let accent = UIColor(red: 61 / 255, green: 179 / 255, blue: 176 / 255, alpha: 1)
    private static let pageBottom = UIColor(red: 232 / 255, green: 238 / 255, blue: 238 / 255, alpha: 1)

    private let scrollView = UIScrollView()
    private let contentView = UIView()

    /// 视频加载前或加载失败时显示静态插画。
    private let heroFallbackView = UIImageView(image: UIImage(named: "paywall_hero"))

    /// 顶区占位（375×484），用于维持标题和权益的位置
    private let heroContainer = UIView()
    private let heroVideoView = HGSubscriptionPageVideoView()

    private let continueButton = ShineContinueButton()
    private let agreeButton = UIButton(type: .custom)
    private let agreementLabel = UILabel()
    private var agreed = false
    private var userTouchedAgreement = false
    private var selectedPlan: Plan = .week
    private var commerceObservers: [NSObjectProtocol] = []
    private var weekCommodity: HystricidaeAutomobileBarbettecarriage?
    private var isPurchasing = false
    private var yearCommodity: HystricidaeAutomobileBarbettecarriage?

    private let weekCard = UIControl()
    private let yearCard = UIControl()
    private let weekRadio = UIImageView()
    private let yearRadio = UIImageView()
    private let weekTitleLabel = UILabel()
    private let yearTitleLabel = UILabel()
    private let weekSubtitleLabel = UILabel()
    private let weekPriceLabel = UILabel()
    private let yearSubtitleLabel = UILabel()
    private let yearPriceLabel = UILabel()
    private let weekBadgeBackground = UIImageView(image: UIImage(named: "paywall_badge_bg"))
    private let weekBadgeLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Self.pageBottom
        configureMediaBackground()
        configureScroll()
        configureHero()
        configureNav()
        configureCopyAndBenefits()
        configurePlans()
        configureFooter()
        bindCommerceNotifications()
        applyProductStrategy()
        refreshPlanUI()
        refreshAgreeUI()
    }

    deinit {
        commerceObservers.forEach { NotificationCenter.default.removeObserver($0) }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        applyProductStrategy()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        SubscriptionFlowPresenter.guardSubscriptionFunnelForVip(from: self, onStartupFlowFinished: onStartupFlowFinished)
        trackPaywallShowIfNeeded()
        heroVideoView.play()
    }

    private func trackPaywallShowIfNeeded() {
        guard !didTrackAnalyticsShow else { return }
        didTrackAnalyticsShow = true
        HGAnalytics.PaywallPage.track(HGAnalyticsState.Paywall.show, openEntrance: analyticsOpenEntrance.openEntranceValue)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        heroVideoView.pause()
    }

    // MARK: - Layout

    private func configureMediaBackground() {
        heroFallbackView.contentMode = .scaleAspectFill
        heroFallbackView.clipsToBounds = true
        heroFallbackView.isUserInteractionEnabled = false
        view.addSubview(heroFallbackView)
        heroFallbackView.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(heroFallbackView.snp.width).multipliedBy(484.0 / 375.0)
        }

        // 与无档位订阅页一致：视频固定在屏幕背后，滚动内容不改变背景尺寸。
        heroVideoView.backgroundColor = .clear
        heroVideoView.videoGravity = .resizeAspectFill
        heroVideoView.isUserInteractionEnabled = false
        view.addSubview(heroVideoView)
        heroVideoView.snp.makeConstraints { $0.edges.equalToSuperview() }
    }

    private func configureScroll() {
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.backgroundColor = .clear
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }

        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints {
            $0.edges.equalToSuperview()
            $0.width.equalTo(scrollView)
        }
    }

    private func configureHero() {
        contentView.addSubview(heroContainer)
        heroContainer.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(heroContainer.snp.width).multipliedBy(484.0 / 375.0)
        }
    }

    private func configureNav() {
        let close = UIButton(type: .system)
        close.backgroundColor = UIColor.white.withAlphaComponent(0.57)
        close.layer.cornerRadius = 15
        close.clipsToBounds = true
        close.setImage(
            UIImage(systemName: "xmark", withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold)),
            for: .normal
        )
        close.tintColor = UIColor(white: 0.2, alpha: 1)
        close.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        view.addSubview(close)
        close.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(7)
            $0.leading.equalToSuperview().offset(16)
            $0.size.equalTo(30)
        }

        let restore = UIButton(type: .system)
        restore.setTitle("恢复购买", for: .normal)
        restore.setTitleColor(UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1), for: .normal)
        restore.titleLabel?.font = .systemFont(ofSize: 14)
        restore.addTarget(self, action: #selector(restoreTapped), for: .touchUpInside)
        view.addSubview(restore)
        restore.snp.makeConstraints {
            $0.centerY.equalTo(close)
            $0.trailing.equalToSuperview().inset(16)
        }
    }

    private func configureCopyAndBenefits() {
        let title = UIImageView(image: UIImage(named: "paywall_title"))
        title.contentMode = .scaleAspectFit
        contentView.addSubview(title)
        // Figma：标题约在屏高 53%，上压英雄区底部 ~48pt
        title.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.top.equalTo(heroContainer.snp.bottom).offset(-48)
            $0.height.equalTo(22)
            $0.width.lessThanOrEqualToSuperview().inset(40)
            $0.width.equalTo(title.snp.height).multipliedBy(280.0 / 22.0).priority(.high)
        }

        let benefits: [(String, String)] = [
            ("paywall_benefit_detect", "30秒快速检测，查看完整健康报告"),
            ("paywall_benefit_visualize", "数据可视化，随时查看身体评估结果"),
            ("paywall_benefit_noninvasive", "扫脸分析，无创检测心率等数据")
        ]
        var previous: UIView = title
        for (index, item) in benefits.enumerated() {
            let row = makeBenefitRow(iconName: item.0, text: item.1)
            contentView.addSubview(row)
            row.snp.makeConstraints {
                $0.centerX.equalToSuperview()
                $0.top.equalTo(previous.snp.bottom).offset(index == 0 ? 18 : 8)
                $0.leading.greaterThanOrEqualToSuperview().offset(40)
                $0.trailing.lessThanOrEqualToSuperview().inset(40)
            }
            previous = row
        }
        previous.tag = 9100
    }

    private func makeBenefitRow(iconName: String, text: String) -> UIView {
        let row = UIView()
        let icon = UIImageView(image: UIImage(named: iconName))
        icon.contentMode = .scaleAspectFit
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 15)
        label.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        row.addSubview(icon)
        row.addSubview(label)
        icon.snp.makeConstraints {
            $0.leading.centerY.equalToSuperview()
            $0.size.equalTo(16)
        }
        label.snp.makeConstraints {
            $0.leading.equalTo(icon.snp.trailing).offset(8)
            $0.trailing.top.bottom.equalToSuperview()
            $0.height.greaterThanOrEqualTo(16)
        }
        return row
    }

    private func configurePlans() {
        guard let lastBenefit = contentView.viewWithTag(9100) else { return }

        configureWeekCard()
        configureYearCard()

        contentView.addSubview(weekCard)
        contentView.addSubview(yearCard)

        weekCard.snp.makeConstraints {
            $0.top.equalTo(lastBenefit.snp.bottom).offset(20)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(60)
        }
        yearCard.snp.makeConstraints {
            $0.top.equalTo(weekCard.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(60)
        }

        weekBadgeBackground.contentMode = .scaleToFill
        weekBadgeBackground.isHidden = true
        contentView.addSubview(weekBadgeBackground)
        weekBadgeLabel.font = .systemFont(ofSize: 12, weight: .medium)
        weekBadgeLabel.textColor = .white
        weekBadgeLabel.textAlignment = .center
        weekBadgeLabel.isHidden = true
        contentView.addSubview(weekBadgeLabel)
        weekBadgeBackground.snp.makeConstraints {
            $0.trailing.equalTo(weekCard).offset(4)
            $0.bottom.equalTo(weekCard.snp.top).offset(12)
            $0.height.equalTo(23)
            $0.width.greaterThanOrEqualTo(66)
        }
        weekBadgeLabel.snp.makeConstraints {
            $0.center.equalTo(weekBadgeBackground)
            $0.leading.greaterThanOrEqualTo(weekBadgeBackground).offset(8)
            $0.trailing.lessThanOrEqualTo(weekBadgeBackground).inset(8)
        }
    }

    private func configureWeekCard() {
        weekCard.layer.cornerRadius = 16
        weekCard.layer.borderWidth = 1
        weekCard.clipsToBounds = false
        weekCard.addTarget(self, action: #selector(selectWeek), for: .touchUpInside)

        weekRadio.contentMode = .scaleAspectFit
        weekCard.addSubview(weekRadio)

        let emoji = UILabel()
        emoji.text = "👍"
        emoji.font = .systemFont(ofSize: 16, weight: .semibold)
        weekCard.addSubview(emoji)

        weekTitleLabel.text = "周会员7天"
        weekTitleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        weekCard.addSubview(weekTitleLabel)

        weekSubtitleLabel.text = "新人首周¥8，后续¥48/周自动续费随时取消"
        weekSubtitleLabel.font = .systemFont(ofSize: 12)
        weekSubtitleLabel.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        weekSubtitleLabel.adjustsFontSizeToFitWidth = true
        weekSubtitleLabel.minimumScaleFactor = 0.85
        weekCard.addSubview(weekSubtitleLabel)

        weekPriceLabel.text = "¥48"
        weekPriceLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        weekPriceLabel.textColor = UIColor(red: 51 / 255, green: 51 / 255, blue: 51 / 255, alpha: 1)
        weekCard.addSubview(weekPriceLabel)

        weekRadio.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(16)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(16)
        }
        emoji.snp.makeConstraints {
            $0.leading.equalTo(weekRadio.snp.trailing).offset(10)
            $0.top.equalToSuperview().offset(12)
        }
        weekTitleLabel.snp.makeConstraints {
            $0.leading.equalTo(emoji.snp.trailing).offset(4)
            $0.centerY.equalTo(emoji)
        }
        weekSubtitleLabel.snp.makeConstraints {
            $0.leading.equalTo(emoji)
            $0.top.equalTo(weekTitleLabel.snp.bottom).offset(6)
            $0.trailing.lessThanOrEqualTo(weekPriceLabel.snp.leading).offset(-8)
        }
        weekPriceLabel.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(16)
            $0.centerY.equalToSuperview()
        }
    }

    private func configureYearCard() {
        yearCard.layer.cornerRadius = 16
        yearCard.clipsToBounds = true
        yearCard.addTarget(self, action: #selector(selectYear), for: .touchUpInside)

        yearRadio.contentMode = .scaleAspectFit
        yearCard.addSubview(yearRadio)

        yearTitleLabel.text = "年会员365天"
        yearTitleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        yearCard.addSubview(yearTitleLabel)

        yearSubtitleLabel.text = "¥198/年，自动续费可随时取消"
        yearSubtitleLabel.font = .systemFont(ofSize: 12)
        yearSubtitleLabel.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        yearCard.addSubview(yearSubtitleLabel)

        yearPriceLabel.text = "￥198"
        yearPriceLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        yearPriceLabel.textColor = UIColor(red: 51 / 255, green: 51 / 255, blue: 51 / 255, alpha: 1)
        yearCard.addSubview(yearPriceLabel)

        yearRadio.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(16)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(16)
        }
        yearTitleLabel.snp.makeConstraints {
            $0.leading.equalTo(yearRadio.snp.trailing).offset(10)
            $0.top.equalToSuperview().offset(12)
        }
        yearSubtitleLabel.snp.makeConstraints {
            $0.leading.equalTo(yearTitleLabel)
            $0.top.equalTo(yearTitleLabel.snp.bottom).offset(6)
            $0.trailing.lessThanOrEqualTo(yearPriceLabel.snp.leading).offset(-8)
        }
        yearPriceLabel.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(16)
            $0.centerY.equalToSuperview()
        }
    }

    private func configureFooter() {
        continueButton.title = "继续"
        continueButton.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
        contentView.addSubview(continueButton)
        continueButton.snp.makeConstraints {
            $0.top.equalTo(yearCard.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(48)
        }

        let agreeRow = UIView()
        contentView.addSubview(agreeRow)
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
            $0.top.equalTo(continueButton.snp.bottom).offset(12)
            $0.leading.greaterThanOrEqualToSuperview().offset(16)
            $0.trailing.lessThanOrEqualToSuperview().inset(16)
            $0.bottom.equalToSuperview().offset(-34)
        }
    }

    // MARK: - State

    private func refreshPlanUI() {
        let weekSelected = selectedPlan == .week
        weekCard.backgroundColor = weekSelected
            ? Self.accent.withAlphaComponent(0.16)
            : .white
        weekCard.layer.borderColor = (weekSelected ? Self.accent : UIColor.clear).cgColor
        weekCard.layer.borderWidth = weekSelected ? 1 : 0
        weekRadio.image = UIImage(named: weekSelected ? "paywall_radio_on" : "paywall_radio_off")
        weekTitleLabel.textColor = weekSelected
            ? UIColor(red: 42 / 255, green: 154 / 255, blue: 151 / 255, alpha: 1)
            : UIColor(red: 51 / 255, green: 51 / 255, blue: 51 / 255, alpha: 1)

        yearCard.backgroundColor = weekSelected ? .white : Self.accent.withAlphaComponent(0.16)
        yearCard.layer.borderColor = (weekSelected ? UIColor.clear : Self.accent).cgColor
        yearCard.layer.borderWidth = weekSelected ? 0 : 1
        yearRadio.image = UIImage(named: weekSelected ? "paywall_radio_off" : "paywall_radio_on")
        yearTitleLabel.textColor = weekSelected
            ? UIColor(red: 51 / 255, green: 51 / 255, blue: 51 / 255, alpha: 1)
            : UIColor(red: 42 / 255, green: 154 / 255, blue: 151 / 255, alpha: 1)
    }

    private func refreshAgreeUI() {
        let name = agreed ? "health_home_checkbox_selected" : "health_home_checkbox_unselected"
        agreeButton.setImage(UIImage(named: name), for: .normal)
    }

    // MARK: - Actions

    @objc private func selectWeek() {
        selectedPlan = .week
        refreshPlanUI()
    }

    @objc private func selectYear() {
        selectedPlan = .year
        refreshPlanUI()
    }

    @objc private func agreeToggled() {
        userTouchedAgreement = true
        let wasAgreed = agreed
        agreed.toggle()
        refreshAgreeUI()
        if !wasAgreed, agreed {
            trackPaywallState(HGAnalyticsState.Paywall.agreement)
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
            let wrapper = UINavigationController(rootViewController: web)
            wrapper.modalPresentationStyle = .fullScreen
            present(wrapper, animated: true)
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
        trackPaywallState(HGAnalyticsState.Paywall.back)
        finishFlow()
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
        trackPaywallState(HGAnalyticsState.Paywall.continueClick)
        performPurchase()
    }

    private func trackPaywallState(_ state: String) {
        HGAnalytics.PaywallPage.track(state, openEntrance: analyticsOpenEntrance.openEntranceValue)
    }

    private func presentAgreementSheet() {
        let sheet = SubscriptionAgreementSheet { [weak self] outcome in
            guard let self, outcome == .agreed else { return }
            self.userTouchedAgreement = true
            self.agreed = true
            self.refreshAgreeUI()
            self.trackPaywallState(HGAnalyticsState.Paywall.agreement)
            self.trackPaywallState(HGAnalyticsState.Paywall.continueClick)
            self.performPurchase()
        }
        present(sheet, animated: true)
    }

    private func performPurchase() {
        guard !isPurchasing else { return }
        let commodity = selectedPlan == .week ? weekCommodity : yearCommodity
        guard let commodityId = HGProductStrategyCatalog.commodityId(commodity) else {
            HGProductStrategyCatalog.prefetchStorePrices(for: [weekCommodity, yearCommodity])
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
        let names: [Notification.Name] = [
            .hgCommerceSDKDidBecomeReady,
            .hgProductStrategyDidUpdate,
            .hgStoreKitPricesDidUpdate
        ]
        commerceObservers = names.map { name in
            center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                self?.applyProductStrategy()
            }
        }
    }

    private func applyWeekCardCopy(_ week: HystricidaeAutomobileBarbettecarriage) {
        let title = HGProductStrategyCatalog.displayTitle(week)
        if !title.isEmpty { weekTitleLabel.text = title }
        if let sub = HGProductStrategyCatalog.displaySubtitle(week) {
            weekSubtitleLabel.text = sub
        }
        weekSubtitleLabel.alpha = CGFloat(week.soakPlungeWildmustardAbkhaz > 0 ? week.soakPlungeWildmustardAbkhaz : 1)
        weekPriceLabel.text = HGProductStrategyCatalog.purchaseAlignedPrice(for: week)

        if let top = HGProductStrategyCatalog.displayTopMark(week) {
            weekBadgeLabel.text = top
            weekBadgeLabel.isHidden = false
            weekBadgeBackground.isHidden = false
        } else {
            weekBadgeLabel.isHidden = true
            weekBadgeBackground.isHidden = true
        }
    }

    private func applyYearCardCopy(_ year: HystricidaeAutomobileBarbettecarriage) {
        let title = HGProductStrategyCatalog.displayTitle(year)
        if !title.isEmpty { yearTitleLabel.text = title }
        if let sub = HGProductStrategyCatalog.displaySubtitle(year) {
            yearSubtitleLabel.text = sub
        }
        yearSubtitleLabel.alpha = CGFloat(year.soakPlungeWildmustardAbkhaz > 0 ? year.soakPlungeWildmustardAbkhaz : 1)
        yearPriceLabel.text = HGProductStrategyCatalog.purchaseAlignedPrice(for: year)
    }

    private func applyProductStrategy() {
        let group = HGProductStrategyGroup.defaultGroup
        if !userTouchedAgreement {
            agreed = HGProductStrategyCatalog.protocolDefaultAgreed(for: group)
            refreshAgreeUI()
        }
        if let title = HGProductStrategyCatalog.continueButtonTitle(for: group) {
            continueButton.title = title
        }

        let pair = HGProductStrategyCatalog.weekAndYearCommodities(for: group)
        weekCommodity = pair.week
        yearCommodity = pair.year
        HGProductStrategyCatalog.prefetchStorePrices(for: [pair.week, pair.year])

        if let week = pair.week { applyWeekCardCopy(week) }
        if let year = pair.year { applyYearCardCopy(year) }

        heroVideoView.loadRemoteURL(HGProductStrategyCatalog.pageMaterialURL(for: group))
        if view.window != nil {
            heroVideoView.play()
        }

        if let defaultItem = HGProductStrategyCatalog.defaultCommodity(for: group) {
            if let year = pair.year, defaultItem === year {
                selectedPlan = .year
            } else {
                selectedPlan = .week
            }
        }
        refreshPlanUI()
    }

    private func finishFlow() {
        if let onStartupFlowFinished {
            onStartupFlowFinished()
            return
        }
        dismiss(animated: true)
    }
}
