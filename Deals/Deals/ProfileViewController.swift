import UIKit
import SnapKit

final class ProfileViewController: DarkViewController {
    private let scrollView = UIScrollView()
    private let content = UIView()
    private let favoriteValueLabel = UILabel()
    private let browseValueLabel = UILabel()
    private let todayNewValueLabel = UILabel()
    private let recentCountLabel = UILabel()
    private let historyCountLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        scrollView.contentInset.bottom = 110
        view.addSubview(scrollView); scrollView.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }
        scrollView.addSubview(content); content.snp.makeConstraints { $0.edges.equalTo(scrollView.contentLayoutGuide); $0.width.equalTo(scrollView.frameLayoutGuide) }

        let header = PageHeaderView(eyebrow: "JINGDUO MEMBER", title: "我的")
        content.addSubview(header); header.snp.makeConstraints { $0.top.equalToSuperview().offset(14); $0.leading.trailing.equalToSuperview().inset(20); $0.height.equalTo(66) }

        let mainCard = makeMainCard()
        content.addSubview(mainCard); mainCard.snp.makeConstraints { $0.top.equalTo(header.snp.bottom).offset(55); $0.leading.trailing.equalToSuperview().inset(20); $0.height.equalTo(164) }

        let avatar = UIView(); avatar.backgroundColor = AppTheme.surface2; avatar.clipsToBounds = true; avatar.layer.cornerRadius = 44; avatar.layer.borderWidth = 5; avatar.layer.borderColor = AppTheme.background.cgColor; avatar.accessibilityLabel = "头像暂未设置"
        content.addSubview(avatar); avatar.snp.makeConstraints { $0.centerX.equalToSuperview(); $0.centerY.equalTo(mainCard.snp.top); $0.size.equalTo(88) }
        let ring = UIView(); ring.layer.cornerRadius = 46; ring.layer.borderWidth = 2; ring.layer.borderColor = AppTheme.gold.cgColor; ring.isUserInteractionEnabled = false
        content.insertSubview(ring, belowSubview: avatar); ring.snp.makeConstraints { $0.center.equalTo(avatar); $0.size.equalTo(92) }

        let menu = makeMenuCard()
        content.addSubview(menu); menu.snp.makeConstraints { $0.top.equalTo(mainCard.snp.bottom).offset(12); $0.leading.trailing.equalToSuperview().inset(20); $0.height.equalTo(300); $0.bottom.equalToSuperview().inset(20) }

        NotificationCenter.default.addObserver(self, selector: #selector(reloadStats), name: DealStore.favoritesDidChange, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(reloadStats), name: DealStore.recentDidChange, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(reloadStats), name: DealStore.todayNewDidChange, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(reloadStats), name: DealStore.dataDidReset, object: nil)
        reloadStats()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        DealStore.shared.refreshTodayNewIfNeeded()
        reloadStats()
    }

    private func makeMainCard() -> UIView {
        let card = UIView(); card.applyCardStyle(radius: 28)
        let name = UILabel(); name.text = "Jing Duo"; name.textColor = AppTheme.cream; name.useAppFont(AppTheme.Typography.sectionTitle)
        name.textAlignment = .center
        card.addSubview(name)
        name.snp.makeConstraints { $0.top.equalToSuperview().offset(50); $0.centerX.equalToSuperview() }

        let stats = UIStackView(); stats.distribution = .fillEqually; stats.spacing = 7
        stats.addArrangedSubview(statButton(valueLabel: favoriteValueLabel, title: "收藏", action: #selector(openFavoritesTab)))
        stats.addArrangedSubview(statButton(valueLabel: browseValueLabel, title: "浏览", action: #selector(showRecent)))
        stats.addArrangedSubview(statButton(valueLabel: todayNewValueLabel, title: "今日上新", action: #selector(showTodayNew)))
        card.addSubview(stats); stats.snp.makeConstraints { $0.top.equalTo(name.snp.bottom).offset(14); $0.leading.trailing.equalToSuperview().inset(16); $0.height.equalTo(62); $0.bottom.equalToSuperview().inset(14) }
        return card
    }

    private func statButton(valueLabel: UILabel, title: String, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.backgroundColor = AppTheme.surface2
        button.layer.cornerRadius = 17
        button.addTarget(self, action: action, for: .touchUpInside)
        button.accessibilityLabel = title

        valueLabel.textColor = AppTheme.goldPale
        valueLabel.useAppFont(AppTheme.Typography.price)
        valueLabel.textAlignment = .center
        valueLabel.isUserInteractionEnabled = false

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.textColor = AppTheme.muted
        titleLabel.useAppFont(AppTheme.Typography.caption)
        titleLabel.textAlignment = .center
        titleLabel.isUserInteractionEnabled = false

        let stack = UIStackView(arrangedSubviews: [valueLabel, titleLabel])
        stack.axis = .vertical
        stack.spacing = 4
        stack.isUserInteractionEnabled = false
        button.addSubview(stack)
        stack.snp.makeConstraints { $0.center.equalToSuperview() }
        return button
    }

    private func makeMenuCard() -> UIView {
        let card = UIView(); card.applyCardStyle(radius: 27)
        let stack = UIStackView(); stack.axis = .vertical; stack.distribution = .fillEqually
        let rows: [(String, String, Selector, UILabel?)] = [
            ("clock", "最近浏览", #selector(showRecent), recentCountLabel),
            ("clock.arrow.circlepath", "优惠历史", #selector(showHistory), historyCountLabel),
            ("bubble.left", "意见反馈", #selector(openFeedback), nil),
            ("doc.text", "用户协议", #selector(openUserAgreement), nil),
            ("hand.raised", "隐私协议", #selector(openPrivacyAgreement), nil)
        ]
        rows.forEach { iconName, title, action, countLabel in
            let button = UIButton(type: .system); button.tintColor = AppTheme.cream; button.backgroundColor = .clear
            button.addTarget(self, action: action, for: .touchUpInside)
            button.accessibilityLabel = title
            let iconCircle = UIView(); iconCircle.backgroundColor = AppTheme.surface2; iconCircle.layer.cornerRadius = 15
            let icon = UIImageView(image: .symbol(iconName, size: 14)); icon.tintColor = AppTheme.gold; iconCircle.addSubview(icon); icon.snp.makeConstraints { $0.center.equalToSuperview(); $0.size.equalTo(15) }
            let titleLabel = UILabel(); titleLabel.text = title; titleLabel.textColor = AppTheme.cream; titleLabel.useAppFont(AppTheme.Typography.bodyStrong)
            let chevron = UIImageView(image: .symbol("chevron.right", size: 12)); chevron.tintColor = AppTheme.muted
            iconCircle.isUserInteractionEnabled = false
            titleLabel.isUserInteractionEnabled = false
            chevron.isUserInteractionEnabled = false
            button.addSubview(iconCircle); button.addSubview(titleLabel); button.addSubview(chevron)
            iconCircle.snp.makeConstraints { $0.leading.equalToSuperview().inset(14); $0.centerY.equalToSuperview(); $0.size.equalTo(30) }
            titleLabel.snp.makeConstraints { $0.leading.equalTo(iconCircle.snp.trailing).offset(11); $0.centerY.equalToSuperview() }
            chevron.snp.makeConstraints { $0.trailing.equalToSuperview().inset(14); $0.centerY.equalToSuperview(); $0.size.equalTo(14) }
            if let countLabel {
                countLabel.textColor = AppTheme.muted
                countLabel.useAppFont(AppTheme.Typography.caption)
                countLabel.isUserInteractionEnabled = false
                button.addSubview(countLabel)
                countLabel.snp.makeConstraints { $0.trailing.equalTo(chevron.snp.leading).offset(-8); $0.centerY.equalToSuperview() }
            }
            stack.addArrangedSubview(button)
        }
        card.addSubview(stack); stack.snp.makeConstraints { $0.edges.equalToSuperview() }; return card
    }

    @objc private func reloadStats() {
        DealStore.shared.refreshCatalogSnapshotIfNeeded()
        favoriteValueLabel.text = "\(DealStore.shared.favoriteIDs.count)"
        browseValueLabel.text = "\(DealStore.shared.recentDeals.count)"
        todayNewValueLabel.text = "\(DealStore.shared.todayNewDeals.count)"
        let recentCount = DealStore.shared.recentDeals.count
        let historyCount = DealStore.shared.historyDeals.count
        recentCountLabel.text = recentCount == 0 ? "暂无" : "\(recentCount) 条"
        historyCountLabel.text = historyCount == 0 ? "暂无" : "\(historyCount) 条"
    }

    @objc private func openFavoritesTab() {
        mainTabController?.selectTab(3)
    }

    @objc private func openFeedback() {
        navigationController?.pushViewController(
            WebPageViewController(title: "意见反馈", url: URL(string: "https://www.baidu.com/")!),
            animated: true
        )
    }

    @objc private func openUserAgreement() {
        navigationController?.pushViewController(
            WebPageViewController(title: "用户协议", url: URL(string: "https://www.baidu.com/")!),
            animated: true
        )
    }

    @objc private func openPrivacyAgreement() {
        navigationController?.pushViewController(
            WebPageViewController(title: "隐私协议", url: URL(string: "https://www.baidu.com/")!),
            animated: true
        )
    }

    @objc private func showRecent() {
        navigationController?.pushViewController(RecentBrowseViewController(), animated: true)
    }

    @objc private func showHistory() {
        navigationController?.pushViewController(DealHistoryViewController(), animated: true)
    }

    @objc private func showTodayNew() {
        navigationController?.pushViewController(TodayNewViewController(), animated: true)
    }

}
