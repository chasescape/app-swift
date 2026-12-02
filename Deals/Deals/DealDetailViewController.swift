import UIKit
import SnapKit

final class DealDetailViewController: DarkViewController {
    private let deal: Deal
    private let scrollView = UIScrollView()
    private let content = UIView()
    private let favoriteButton = UIButton(type: .system)
    private let footerFavoriteButton = UIButton(type: .system)
    private let reminderButton = UIButton(type: .system)
    private let expiryLabel = UILabel()
    private let toast = UIView()
    private var toastHideWorkItem: DispatchWorkItem?

    init(deal: Deal) {
        self.deal = deal
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        buildLayout()
        updateFavorite()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(refreshCountdown),
            name: DealCountdownTicker.didTick,
            object: nil
        )
        refreshCountdown()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        mainTabController?.setBarHidden(true, animated: animated)
        setNeedsStatusBarAppearanceUpdate()
        refreshCountdown()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isMovingFromParent { mainTabController?.setBarHidden(false, animated: animated) }
    }

    private func buildLayout() {
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.contentInset.bottom = 115
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }
        scrollView.addSubview(content)
        content.snp.makeConstraints { $0.edges.equalTo(scrollView.contentLayoutGuide); $0.width.equalTo(scrollView.frameLayoutGuide) }

        let image = UIImageView(image: UIImage(named: deal.imageName))
        image.contentMode = .scaleAspectFill
        image.clipsToBounds = true
        content.addSubview(image)
        image.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview(); $0.height.equalTo(410) }

        let detailsSurface = UIView()
        detailsSurface.backgroundColor = AppTheme.background
        detailsSurface.layer.cornerRadius = 30
        detailsSurface.layer.cornerCurve = .continuous
        detailsSurface.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        content.addSubview(detailsSurface)
        detailsSurface.snp.makeConstraints { $0.top.equalTo(image.snp.bottom).offset(-26); $0.leading.trailing.equalToSuperview(); $0.bottom.equalToSuperview() }

        let information = makeInformation()
        detailsSurface.addSubview(information)
        information.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview() }

        let highlights = makeSection(title: "优惠亮点", body: "\(deal.highlight)\n\n库存、价格与参与范围可能变化，请以品牌官方渠道实时信息为准。")
        detailsSurface.addSubview(highlights)
        highlights.snp.makeConstraints { $0.top.equalTo(information.snp.bottom).offset(8); $0.leading.trailing.equalToSuperview().inset(20) }

        let rules = makeRules()
        detailsSurface.addSubview(rules)
        rules.snp.makeConstraints { $0.top.equalTo(highlights.snp.bottom).offset(20); $0.leading.trailing.equalToSuperview().inset(20); $0.bottom.equalToSuperview().inset(28) }

        makeTopBar()
        makeFooter()
        makeToast()
    }

    private func makeTopBar() {
        let back = UIButton(type: .system); back.setImage(.symbol("chevron.left", size: 17, weight: .semibold), for: .normal); back.tintColor = .white
        back.backgroundColor = AppTheme.ink.withAlphaComponent(0.68); back.layer.cornerRadius = 20; back.layer.borderWidth = 1; back.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        back.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        favoriteButton.backgroundColor = AppTheme.ink.withAlphaComponent(0.68); favoriteButton.layer.cornerRadius = 20; favoriteButton.layer.borderWidth = 1; favoriteButton.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        favoriteButton.addTarget(self, action: #selector(toggleFavorite), for: .touchUpInside)
        view.addSubview(back)
        view.addSubview(favoriteButton)
        back.snp.makeConstraints { $0.leading.equalToSuperview().inset(14); $0.top.equalTo(view.safeAreaLayoutGuide).offset(8); $0.size.equalTo(40) }
        favoriteButton.snp.makeConstraints { $0.trailing.equalToSuperview().inset(14); $0.centerY.equalTo(back); $0.size.equalTo(40) }
    }

    private func makeInformation() -> UIView {
        let container = UIView()
        let brand = UILabel(); brand.text = "\(deal.brand) · \(deal.channel)"; brand.textColor = AppTheme.gold; brand.useAppFont(AppTheme.Typography.eyebrow)
        brand.numberOfLines = 1
        let title = UILabel(); title.text = deal.title; title.textColor = AppTheme.cream; title.useAppFont(AppTheme.Typography.screenTitle, lines: 2)
        let price = UILabel(); price.text = "¥\(deal.price)"; price.textColor = AppTheme.goldPale; price.useAppFont(AppTheme.Typography.priceHero)
        let original = UILabel(); original.attributedText = NSAttributedString(string: "¥\(deal.originalPrice)", attributes: [.foregroundColor: AppTheme.muted, .font: AppTheme.Typography.caption, .strikethroughStyle: NSUnderlineStyle.single.rawValue])
        let discount = UIView()
        discount.backgroundColor = AppTheme.ink.withAlphaComponent(0.72)
        discount.layer.cornerRadius = 14
        discount.layer.cornerCurve = .continuous
        let discountLabel = UILabel()
        discountLabel.text = deal.discount
        discountLabel.textColor = AppTheme.goldLight
        discountLabel.useAppFont(AppTheme.Typography.captionStrong)
        discountLabel.textAlignment = .center
        discount.addSubview(discountLabel)
        discount.snp.makeConstraints { $0.height.equalTo(28) }
        discountLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        discountLabel.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(10)
            $0.centerY.equalToSuperview()
        }
        let priceRow = UIStackView(arrangedSubviews: [price, original, UIView(), discount]); priceRow.alignment = .center; priceRow.spacing = 9
        expiryLabel.useAppFont(AppTheme.Typography.captionStrong)
        expiryLabel.layer.cornerRadius = 14
        expiryLabel.clipsToBounds = true
        let expiryRow = UIStackView(arrangedSubviews: [expiryLabel, UIView()])
        var rows: [UIView] = [brand, title, priceRow, expiryRow]
        if deal.isExpired {
            let banner = UILabel()
            banner.text = "该优惠已结束，信息仅供回顾；请以品牌官方渠道最新活动为准。"
            banner.textColor = AppTheme.muted
            banner.useAppFont(AppTheme.Typography.supporting, lines: 0)
            rows.append(banner)
        }
        let stack = UIStackView(arrangedSubviews: rows); stack.axis = .vertical; stack.spacing = 10
        container.addSubview(stack)
        stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 24, left: 22, bottom: 18, right: 22)) }
        return container
    }

    private func makeSection(title: String, body: String) -> UIView {
        let container = UIView(); container.backgroundColor = AppTheme.gold.withAlphaComponent(0.10); container.layer.cornerRadius = 18; container.layer.cornerCurve = .continuous
        let heading = UILabel(); heading.text = title; heading.textColor = AppTheme.cream; heading.useAppFont(AppTheme.Typography.cardTitle)
        let bodyLabel = UILabel(); bodyLabel.text = body; bodyLabel.textColor = AppTheme.muted; bodyLabel.useAppFont(AppTheme.Typography.body, lines: 0)
        let stack = UIStackView(arrangedSubviews: [heading, bodyLabel]); stack.axis = .vertical; stack.spacing = AppTheme.Spacing.sm
        container.addSubview(stack); stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(AppTheme.Spacing.lg) }
        return container
    }

    private func makeRules() -> UIView {
        let container = UIView()
        let heading = UILabel(); heading.text = "使用说明"; heading.textColor = AppTheme.cream; heading.useAppFont(AppTheme.Typography.sectionTitle)
        let card = UIStackView(); card.axis = .vertical; card.spacing = 0; card.applyCardStyle(radius: 20)
        let rows = [
            ("01", "活动范围", deal.ruleSummary),
            ("02", "查看渠道", "记录渠道为“\(deal.channel)”，请在对应官方渠道自行搜索并核对。渠道名称仅供参考，应用内不可跳转。"),
            ("03", "服务边界", "京多优惠仅提供信息整理与本地管理，不提供购买、支付或第三方页面跳转服务。")
        ]
        rows.enumerated().forEach { index, item in
            let (number, title, body) = item
            let numberLabel = UILabel(); numberLabel.text = number; numberLabel.textColor = AppTheme.goldPale; numberLabel.useAppFont(AppTheme.Typography.eyebrow); numberLabel.textAlignment = .center; numberLabel.backgroundColor = AppTheme.gold.withAlphaComponent(0.14); numberLabel.layer.cornerRadius = 14; numberLabel.clipsToBounds = true
            let titleLabel = UILabel(); titleLabel.text = title; titleLabel.textColor = AppTheme.cream; titleLabel.useAppFont(AppTheme.Typography.bodyStrong)
            let bodyLabel = UILabel(); bodyLabel.text = body; bodyLabel.textColor = AppTheme.muted; bodyLabel.useAppFont(AppTheme.Typography.supporting, lines: 0)
            let copy = UIStackView(arrangedSubviews: [titleLabel, bodyLabel]); copy.axis = .vertical; copy.spacing = AppTheme.Spacing.xxs
            let row = UIView(); row.addSubview(numberLabel); row.addSubview(copy)
            numberLabel.snp.makeConstraints { $0.leading.equalToSuperview().inset(14); $0.top.equalToSuperview().inset(14); $0.size.equalTo(28) }
            copy.snp.makeConstraints { $0.leading.equalTo(numberLabel.snp.trailing).offset(12); $0.top.bottom.equalToSuperview().inset(14); $0.trailing.equalToSuperview().inset(16) }
            row.snp.makeConstraints { $0.height.greaterThanOrEqualTo(82) }
            if index < rows.count - 1 {
                let separator = UIView(); separator.backgroundColor = AppTheme.line
                row.addSubview(separator)
                separator.snp.makeConstraints {
                    $0.leading.equalTo(copy)
                    $0.trailing.bottom.equalToSuperview()
                    $0.height.equalTo(1 / UIScreen.main.scale)
                }
            }
            card.addArrangedSubview(row)
        }
        container.addSubview(heading); container.addSubview(card)
        heading.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview() }
        card.snp.makeConstraints { $0.top.equalTo(heading.snp.bottom).offset(10); $0.leading.trailing.bottom.equalToSuperview() }
        return container
    }

    private func makeFooter() {
        let footer = UIView(); footer.backgroundColor = AppTheme.surface.withAlphaComponent(0.96); footer.layer.cornerRadius = 23; footer.layer.borderWidth = 1; footer.layer.borderColor = AppTheme.line.cgColor
        view.addSubview(footer)
        footer.snp.makeConstraints { $0.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(16); $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(9); $0.height.equalTo(60) }
        footerFavoriteButton.layer.cornerRadius = 17
        footerFavoriteButton.addTarget(self, action: #selector(toggleFavorite), for: .touchUpInside)
        footerFavoriteButton.accessibilityLabel = "收藏"
        reminderButton.setImage(.symbol("bell", size: 16, weight: .semibold), for: .normal); reminderButton.tintColor = AppTheme.ink; reminderButton.setTitle("  到期前提醒我", for: .normal); reminderButton.setTitleColor(AppTheme.ink, for: .normal); reminderButton.titleLabel?.font = AppTheme.Typography.bodyStrong; reminderButton.backgroundColor = AppTheme.gold; reminderButton.layer.cornerRadius = 15; reminderButton.addTarget(self, action: #selector(setReminder), for: .touchUpInside)
        footer.addSubview(footerFavoriteButton); footer.addSubview(reminderButton)
        footerFavoriteButton.snp.makeConstraints { $0.leading.top.bottom.equalToSuperview().inset(7); $0.width.equalTo(52) }
        reminderButton.snp.makeConstraints { $0.leading.equalTo(footerFavoriteButton.snp.trailing).offset(9); $0.top.bottom.trailing.equalToSuperview().inset(7) }
    }

    private func makeToast() {
        toast.backgroundColor = AppTheme.surface
        toast.layer.cornerRadius = 16
        toast.layer.cornerCurve = .continuous
        toast.alpha = 0
        toast.isUserInteractionEnabled = false
        let icon = UIImageView(image: .symbol("checkmark.circle", size: 16, weight: .semibold)); icon.tintColor = AppTheme.ink
        let label = UILabel(); label.text = "已保存提醒，将在优惠结束前通知你"; label.textColor = AppTheme.ink; label.useAppFont(AppTheme.Typography.caption)
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        toast.addSubview(icon); toast.addSubview(label); view.addSubview(toast)
        toast.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(85)
            $0.height.equalTo(44)
            $0.leading.greaterThanOrEqualTo(view.safeAreaLayoutGuide).inset(24)
            $0.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).inset(24)
        }
        icon.snp.makeConstraints { $0.leading.equalToSuperview().inset(12); $0.centerY.equalToSuperview(); $0.size.equalTo(18) }
        label.snp.makeConstraints { $0.leading.equalTo(icon.snp.trailing).offset(8); $0.centerY.equalToSuperview(); $0.trailing.equalToSuperview().inset(14) }
    }

    private func showReminderToast() {
        toastHideWorkItem?.cancel()
        UIView.animate(withDuration: 0.2) { self.toast.alpha = 1 }
        UIAccessibility.post(notification: .announcement, argument: "已保存提醒，将在优惠结束前通知你")
        let work = DispatchWorkItem { [weak self] in
            UIView.animate(withDuration: 0.25) { self?.toast.alpha = 0 }
        }
        toastHideWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: work)
    }

    private func updateFavorite() {
        let selected = DealStore.shared.isFavorite(deal)
        favoriteButton.setImage(.symbol(selected ? "bookmark.fill" : "heart", size: 16), for: .normal)
        favoriteButton.tintColor = selected ? AppTheme.ink : .white
        favoriteButton.backgroundColor = selected ? AppTheme.gold : AppTheme.ink.withAlphaComponent(0.68)

        footerFavoriteButton.setImage(.symbol(selected ? "bookmark.fill" : "heart", size: 18, weight: .semibold), for: .normal)
        footerFavoriteButton.tintColor = selected ? AppTheme.ink : AppTheme.goldPale
        footerFavoriteButton.backgroundColor = selected ? AppTheme.gold : AppTheme.surface2
        footerFavoriteButton.accessibilityLabel = selected ? "取消收藏" : "收藏"
        footerFavoriteButton.accessibilityValue = selected ? "已收藏" : "未收藏"
    }

    private func updateReminderButton() {
        let enabled = DealStore.shared.hasReminder(deal) && !deal.isExpired
        if enabled {
            reminderButton.setImage(.symbol("checkmark", size: 15, weight: .bold), for: .normal)
            reminderButton.setTitle("  已设置到期提醒", for: .normal)
            reminderButton.setTitleColor(AppTheme.goldPale, for: .normal)
            reminderButton.backgroundColor = AppTheme.surface2
            reminderButton.layer.borderWidth = 1
            reminderButton.layer.borderColor = AppTheme.line.cgColor
            reminderButton.isEnabled = false
        } else if deal.isExpired {
            reminderButton.setImage(.symbol("bell.slash", size: 15, weight: .semibold), for: .normal)
            reminderButton.setTitle("  优惠已结束", for: .normal)
            reminderButton.setTitleColor(AppTheme.muted, for: .normal)
            reminderButton.backgroundColor = AppTheme.surface2
            reminderButton.layer.borderWidth = 1
            reminderButton.layer.borderColor = AppTheme.line.cgColor
            reminderButton.isEnabled = false
        } else {
            reminderButton.setImage(.symbol("bell", size: 16, weight: .semibold), for: .normal)
            reminderButton.setTitle("  到期前提醒我", for: .normal)
            reminderButton.setTitleColor(AppTheme.ink, for: .normal)
            reminderButton.backgroundColor = AppTheme.gold
            reminderButton.layer.borderWidth = 0
            reminderButton.isEnabled = true
        }
    }

    @objc private func refreshCountdown() {
        expiryLabel.text = deal.isExpired ? "  已结束  " : "  ◷  \(deal.deadline)  "
        expiryLabel.textColor = deal.isExpired ? AppTheme.muted : AppTheme.danger
        expiryLabel.backgroundColor = (deal.isExpired ? AppTheme.muted : AppTheme.danger).withAlphaComponent(0.10)
        updateReminderButton()
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }
    @objc private func toggleFavorite() {
        _ = DealStore.shared.toggle(deal)
        updateFavorite()
        UIView.animate(withDuration: 0.12, animations: {
            self.footerFavoriteButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.16) {
                self.footerFavoriteButton.transform = .identity
            }
        }
    }
    @objc private func setReminder() {
        reminderButton.isEnabled = false
        ReminderService.shared.schedule(for: deal) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                self.updateReminderButton()
                self.showReminderToast()
            case .failure(let error):
                self.reminderButton.isEnabled = true
                let alert = UIAlertController(title: "无法设置提醒", message: error.localizedDescription, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "知道了", style: .default))
                self.present(alert, animated: true)
            }
        }
    }
}
