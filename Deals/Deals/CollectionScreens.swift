import UIKit
import SnapKit

final class CategoryViewController: DarkViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    private let categories = ["全部", "美食", "数码", "服饰", "美妆", "家居", "生活服务"]
    private var selectedCategory = "全部"
    private var maxPrice: Int?
    private var endingSoonOnly = false
    private var deepDiscountOnly = false
    private var visibleDeals: [Deal] {
        var deals = Deal.active
        if selectedCategory != "全部" { deals = deals.filter { $0.category == selectedCategory } }
        if let maxPrice { deals = deals.filter { $0.price <= maxPrice } }
        if endingSoonOnly { deals = deals.filter { $0.endsAt.timeIntervalSinceNow <= 36 * 3600 } }
        if deepDiscountOnly { deals = deals.filter { Double($0.price) / Double(max($0.originalPrice, 1)) <= 0.6 } }
        return deals
    }
    private let chips = UIStackView()
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout(); layout.minimumLineSpacing = 12; layout.minimumInteritemSpacing = 12
        let view = UICollectionView(frame: .zero, collectionViewLayout: layout); view.backgroundColor = .clear; view.contentInset.bottom = 110
        view.dataSource = self; view.delegate = self; view.register(DealCardCell.self, forCellWithReuseIdentifier: DealCardCell.reuseIdentifier)
        return view
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        let header = PageHeaderView(eyebrow: "DISCOVER", title: "分类精选", actionSymbol: "slider.horizontal.3")
        header.actionButton.addTarget(self, action: #selector(showFilters), for: .touchUpInside)
        header.actionButton.accessibilityLabel = "筛选优惠"
        view.addSubview(header); header.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide).offset(14); $0.leading.trailing.equalToSuperview().inset(20); $0.height.equalTo(66) }

        let chipScroll = UIScrollView(); chipScroll.showsHorizontalScrollIndicator = false
        view.addSubview(chipScroll); chipScroll.snp.makeConstraints { $0.top.equalTo(header.snp.bottom).offset(22); $0.leading.trailing.equalToSuperview(); $0.height.equalTo(40) }
        chips.spacing = 9; chipScroll.addSubview(chips); chips.snp.makeConstraints { $0.edges.equalTo(chipScroll.contentLayoutGuide); $0.height.equalTo(chipScroll.frameLayoutGuide); $0.leading.equalToSuperview().offset(20); $0.trailing.equalToSuperview().offset(-20) }
        categories.enumerated().forEach { index, category in
            var configuration = UIButton.Configuration.plain(); configuration.title = category; configuration.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16)
            let button = UIButton(configuration: configuration); button.tag = index; button.titleLabel?.font = AppTheme.Typography.supportingStrong; button.layer.cornerRadius = 20; button.addTarget(self, action: #selector(selectCategory(_:)), for: .touchUpInside); button.snp.makeConstraints { $0.height.equalTo(40) }; chips.addArrangedSubview(button)
        }
        updateChips()

        view.addSubview(collectionView); collectionView.snp.makeConstraints { $0.top.equalTo(chipScroll.snp.bottom).offset(18); $0.leading.trailing.equalToSuperview().inset(20); $0.bottom.equalToSuperview() }
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(reloadAfterExpirationChange),
            name: DealCountdownTicker.expirationDidChange,
            object: nil
        )
    }

    @objc private func reloadAfterExpirationChange() {
        collectionView.reloadData()
    }

    private func updateChips() {
        for (index, view) in chips.arrangedSubviews.enumerated() {
            guard let button = view as? UIButton else { continue }
            let selected = categories[index] == selectedCategory
            button.backgroundColor = selected ? AppTheme.gold : AppTheme.surface
            var configuration = button.configuration
            configuration?.baseForegroundColor = selected ? AppTheme.ink : AppTheme.cream
            button.configuration = configuration
            button.layer.borderWidth = 1; button.layer.borderColor = (selected ? AppTheme.gold : AppTheme.line).cgColor
        }
    }

    func applyCategory(_ category: String) {
        guard categories.contains(category) else { return }
        selectedCategory = category
        guard isViewLoaded else { return }
        updateChips()
        collectionView.reloadData()
        collectionView.setContentOffset(.zero, animated: false)
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { visibleDeals.count }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: DealCardCell.reuseIdentifier, for: indexPath) as! DealCardCell
        cell.configure(with: visibleDeals[indexPath.item]); cell.favoriteAction = { DealStore.shared.toggle($0) }; return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) { open(visibleDeals[indexPath.item]) }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize { let width = (collectionView.bounds.width - 12) / 2; return CGSize(width: width, height: 304) }
    @objc private func selectCategory(_ sender: UIButton) { selectedCategory = categories[sender.tag]; updateChips(); collectionView.reloadData() }
    @objc private func showFilters() {
        let sheet = UIAlertController(title: "筛选优惠", message: "按预算、折扣与期限缩小范围", preferredStyle: .actionSheet)
        sheet.addAction(UIAlertAction(title: "¥0–500", style: .default) { [weak self] _ in
            self?.maxPrice = 500; self?.endingSoonOnly = false; self?.deepDiscountOnly = false; self?.collectionView.reloadData()
        })
        sheet.addAction(UIAlertAction(title: "¥500–1500", style: .default) { [weak self] _ in
            self?.maxPrice = 1500; self?.endingSoonOnly = false; self?.deepDiscountOnly = false; self?.collectionView.reloadData()
        })
        sheet.addAction(UIAlertAction(title: "6 折及以下", style: .default) { [weak self] _ in
            self?.maxPrice = nil; self?.endingSoonOnly = false; self?.deepDiscountOnly = true; self?.collectionView.reloadData()
        })
        sheet.addAction(UIAlertAction(title: "即将结束", style: .default) { [weak self] _ in
            self?.maxPrice = nil; self?.endingSoonOnly = true; self?.deepDiscountOnly = false; self?.collectionView.reloadData()
        })
        sheet.addAction(UIAlertAction(title: "清除筛选", style: .destructive) { [weak self] _ in
            self?.maxPrice = nil; self?.endingSoonOnly = false; self?.deepDiscountOnly = false; self?.collectionView.reloadData()
        })
        sheet.addAction(UIAlertAction(title: "取消", style: .cancel))
        present(sheet, animated: true)
    }
}

final class SearchViewController: DarkViewController, UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate, UIGestureRecognizerDelegate {
    private let textField = UITextField()
    private let tableView = UITableView()
    private let historyStack = UIStackView()
    private let historyCard = UIStackView()
    private let recommendHeader = UILabel()
    private var results = Deal.active
    private var showingHistory = true
    private var recommendedDeals: [Deal] {
        let hot = Array(Deal.hotPicks.prefix(6))
        return hot.isEmpty ? Array(Deal.active.prefix(6)) : hot
    }
    private var displayDeals: [Deal] { showingHistory ? recommendedDeals : results }

    override func viewDidLoad() {
        super.viewDidLoad()
        let header = PageHeaderView(eyebrow: "FIND YOUR DEAL", title: "搜索好价")
        view.addSubview(header); header.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide).offset(14); $0.leading.trailing.equalToSuperview().inset(20); $0.height.equalTo(66) }

        let searchBox = UIView(); searchBox.applyCardStyle(radius: 18)
        let icon = UIImageView(image: .symbol("magnifyingglass", size: 17)); icon.tintColor = AppTheme.gold
        textField.placeholder = "搜索商品、品牌或优惠"; textField.attributedPlaceholder = NSAttributedString(string: "搜索商品、品牌或优惠", attributes: [.foregroundColor: UIColor(hex: 0x6D6A64), .font: AppTheme.Typography.body]); textField.textColor = AppTheme.cream; textField.font = AppTheme.Typography.body; textField.adjustsFontForContentSizeCategory = true; textField.clearButtonMode = .whileEditing; textField.returnKeyType = .search; textField.delegate = self; textField.addTarget(self, action: #selector(searchChanged), for: .editingChanged)
        searchBox.addSubview(icon); searchBox.addSubview(textField); view.addSubview(searchBox)
        searchBox.snp.makeConstraints { $0.top.equalTo(header.snp.bottom).offset(18); $0.leading.trailing.equalToSuperview().inset(20); $0.height.equalTo(54) }
        icon.snp.makeConstraints { $0.leading.equalToSuperview().inset(15); $0.centerY.equalToSuperview(); $0.size.equalTo(18) }
        textField.snp.makeConstraints { $0.leading.equalTo(icon.snp.trailing).offset(10); $0.trailing.equalToSuperview().inset(12); $0.top.bottom.equalToSuperview() }

        let hotHeader = UILabel(); hotHeader.text = "热门搜索"; hotHeader.textColor = AppTheme.muted; hotHeader.useAppFont(AppTheme.Typography.caption)
        let hotWrap = UIStackView(); hotWrap.axis = .horizontal; hotWrap.spacing = 8; hotWrap.alignment = .center
        Deal.hotSearchKeywords.forEach { keyword in
            let chip = UIButton(type: .system)
            chip.setTitle(keyword, for: .normal)
            chip.setTitleColor(AppTheme.cream, for: .normal)
            chip.titleLabel?.font = AppTheme.Typography.captionStrong
            chip.backgroundColor = AppTheme.surface
            chip.layer.cornerRadius = 14
            chip.contentEdgeInsets = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)
            chip.addAction(UIAction { [weak self] _ in
                self?.textField.text = keyword
                self?.searchChanged()
                DealStore.shared.addSearchHistory(keyword)
                self?.reloadHistory()
            }, for: .touchUpInside)
            hotWrap.addArrangedSubview(chip)
        }
        let hotScroll = UIScrollView(); hotScroll.showsHorizontalScrollIndicator = false
        hotScroll.addSubview(hotWrap)
        hotWrap.snp.makeConstraints { $0.edges.equalToSuperview(); $0.height.equalToSuperview() }

        let historyHeader = UILabel(); historyHeader.text = "最近搜索"; historyHeader.textColor = AppTheme.muted; historyHeader.useAppFont(AppTheme.Typography.caption)
        let clearHistoryButton = UIButton(type: .system); clearHistoryButton.setTitle("清空", for: .normal); clearHistoryButton.setTitleColor(AppTheme.gold, for: .normal); clearHistoryButton.titleLabel?.font = AppTheme.Typography.captionStrong; clearHistoryButton.addTarget(self, action: #selector(clearHistory), for: .touchUpInside)
        let historyTop = UIStackView(arrangedSubviews: [historyHeader, UIView(), clearHistoryButton]); historyTop.axis = .horizontal
        historyStack.axis = .vertical; historyStack.spacing = 8
        historyCard.axis = .vertical; historyCard.spacing = 10
        [hotHeader, hotScroll, historyTop, historyStack].forEach(historyCard.addArrangedSubview)
        view.addSubview(historyCard)
        historyCard.snp.makeConstraints { $0.top.equalTo(searchBox.snp.bottom).offset(16); $0.leading.trailing.equalToSuperview().inset(20) }
        hotScroll.snp.makeConstraints { $0.height.equalTo(32) }

        recommendHeader.text = "为你推荐"
        recommendHeader.textColor = AppTheme.cream
        recommendHeader.useAppFont(AppTheme.Typography.bodyStrong)
        view.addSubview(recommendHeader)

        tableView.backgroundColor = .clear; tableView.separatorStyle = .none; tableView.keyboardDismissMode = .onDrag; tableView.contentInset.bottom = 110; tableView.dataSource = self; tableView.delegate = self; tableView.register(DealListCell.self, forCellReuseIdentifier: DealListCell.reuseIdentifier)
        view.addSubview(tableView)
        recommendHeader.snp.makeConstraints { $0.top.equalTo(historyCard.snp.bottom).offset(22); $0.leading.trailing.equalToSuperview().inset(20) }
        tableView.snp.makeConstraints { $0.top.equalTo(recommendHeader.snp.bottom).offset(10); $0.leading.trailing.equalToSuperview().inset(20); $0.bottom.equalToSuperview() }

        let searchEmpty = EmptyStateView(symbol: "magnifyingglass", title: "没有找到相关优惠", message: "换个关键词试试，或去分类里逛逛。", actionTitle: "去分类")
        searchEmpty.tag = 89
        searchEmpty.isHidden = true
        searchEmpty.actionButton.addTarget(self, action: #selector(goCategory), for: .touchUpInside)
        view.addSubview(searchEmpty)
        searchEmpty.snp.makeConstraints { $0.centerX.equalToSuperview(); $0.top.equalTo(searchBox.snp.bottom).offset(80); $0.leading.trailing.equalToSuperview().inset(40) }

        let dismissTap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        dismissTap.cancelsTouchesInView = false
        dismissTap.delegate = self
        view.addGestureRecognizer(dismissTap)
        reloadHistory()
        updateMode()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(refreshActiveDeals),
            name: DealCountdownTicker.expirationDidChange,
            object: nil
        )
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadHistory()
        updateMode()
    }

    private func reloadHistory() {
        historyStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let history = DealStore.shared.searchHistory
        if history.isEmpty {
            let empty = UILabel(); empty.text = "还没有搜索记录"; empty.textColor = AppTheme.muted; empty.useAppFont(AppTheme.Typography.supporting)
            historyStack.addArrangedSubview(empty)
            return
        }
        history.prefix(6).forEach { query in
            let button = UIButton(type: .system)
            button.setTitle(query, for: .normal)
            button.setTitleColor(AppTheme.cream, for: .normal)
            button.titleLabel?.font = AppTheme.Typography.supportingStrong
            button.contentHorizontalAlignment = .leading
            button.backgroundColor = AppTheme.surface
            button.layer.cornerRadius = 14
            button.contentEdgeInsets = UIEdgeInsets(top: 10, left: 12, bottom: 10, right: 12)
            button.addAction(UIAction { [weak self] _ in
                self?.textField.text = query
                self?.searchChanged()
            }, for: .touchUpInside)
            historyStack.addArrangedSubview(button)
        }
    }

    private func updateMode() {
        let query = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        showingHistory = query.isEmpty
        historyCard.isHidden = !showingHistory
        recommendHeader.isHidden = !showingHistory
        let noResults = !showingHistory && results.isEmpty
        tableView.isHidden = noResults
        view.viewWithTag(89)?.isHidden = !noResults

        tableView.snp.remakeConstraints {
            if showingHistory {
                $0.top.equalTo(recommendHeader.snp.bottom).offset(10)
            } else {
                $0.top.equalTo(textField.superview!.snp.bottom).offset(16)
            }
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalToSuperview()
        }
        tableView.reloadData()
    }

    @objc private func clearHistory() {
        DealStore.shared.clearSearchHistory()
        reloadHistory()
    }

    @objc private func goCategory() { mainTabController?.selectTab(1) }

    @objc private func searchChanged() {
        let query = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        results = query.isEmpty
            ? Deal.active
            : Deal.active.filter { "\($0.title)\($0.brand)\($0.category)\($0.tag)\($0.discount)".localizedCaseInsensitiveContains(query) }
        updateMode()
    }

    @objc private func refreshActiveDeals() {
        searchChanged()
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        let query = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        DealStore.shared.addSearchHistory(query)
        reloadHistory()
        textField.resignFirstResponder()
        return true
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        guard let touchedView = touch.view else { return true }
        return touchedView !== textField && !touchedView.isDescendant(of: textField)
    }
    @objc private func dismissKeyboard() { view.endEditing(true) }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { displayDeals.count }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 148 }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: DealListCell.reuseIdentifier, for: indexPath) as! DealListCell
        cell.configure(with: displayDeals[indexPath.row])
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        textField.resignFirstResponder()
        if !showingHistory, let query = textField.text {
            DealStore.shared.addSearchHistory(query)
        }
        open(displayDeals[indexPath.row])
    }
}

final class FavoritesViewController: DarkViewController, UITableViewDataSource, UITableViewDelegate {
    private enum Filter: Int { case all, endingSoon, viewed }
    private let countLabel = UILabel()
    private let expiryLabel = UILabel()
    private let tableView = UITableView()
    private let emptyView = EmptyStateView(
        symbol: "bookmark",
        title: "暂无收藏",
        message: "逛到心仪好价时点一下收藏，方便回来再看。",
        actionTitle: "去首页看看"
    )
    private var filter: Filter = .all
    private var favorites: [Deal] { DealStore.shared.favoriteDeals }
    private var visibleFavorites: [Deal] {
        switch filter {
        case .all: return favorites
        case .endingSoon: return DealStore.shared.endingSoonFavorites
        case .viewed: return DealStore.shared.viewedFavoriteDeals
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        let header = PageHeaderView(eyebrow: "YOUR COLLECTION", title: "我的收藏")
        view.addSubview(header); header.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide).offset(14); $0.leading.trailing.equalToSuperview().inset(20); $0.height.equalTo(66) }

        let summary = UIStackView(); summary.spacing = 11; summary.distribution = .fillEqually
        summary.addArrangedSubview(summaryCard(title: "全部收藏", valueLabel: countLabel, highlighted: true)); summary.addArrangedSubview(summaryCard(title: "即将过期", valueLabel: expiryLabel, highlighted: false))
        view.addSubview(summary); summary.snp.makeConstraints { $0.top.equalTo(header.snp.bottom).offset(20); $0.leading.trailing.equalToSuperview().inset(20); $0.height.equalTo(105) }

        let segmented = UISegmentedControl(items: ["全部", "即将过期", "已查看"]); segmented.selectedSegmentIndex = 0; segmented.selectedSegmentTintColor = AppTheme.gold; segmented.backgroundColor = AppTheme.surface; segmented.setTitleTextAttributes([.foregroundColor: AppTheme.muted, .font: AppTheme.Typography.supporting], for: .normal); segmented.setTitleTextAttributes([.foregroundColor: UIColor.white, .font: AppTheme.Typography.supportingStrong], for: .selected)
        segmented.addTarget(self, action: #selector(segmentChanged(_:)), for: .valueChanged)
        view.addSubview(segmented); segmented.snp.makeConstraints { $0.top.equalTo(summary.snp.bottom).offset(16); $0.leading.trailing.equalToSuperview().inset(20); $0.height.equalTo(42) }

        tableView.backgroundColor = .clear; tableView.separatorStyle = .none; tableView.contentInset.bottom = 110; tableView.dataSource = self; tableView.delegate = self; tableView.register(DealListCell.self, forCellReuseIdentifier: DealListCell.reuseIdentifier)
        view.addSubview(tableView); tableView.snp.makeConstraints { $0.top.equalTo(segmented.snp.bottom).offset(10); $0.leading.trailing.equalToSuperview().inset(20); $0.bottom.equalToSuperview() }

        emptyView.actionButton.addTarget(self, action: #selector(goHome), for: .touchUpInside)
        view.addSubview(emptyView)
        emptyView.snp.makeConstraints { $0.centerX.equalToSuperview(); $0.centerY.equalToSuperview().offset(20); $0.leading.trailing.equalToSuperview().inset(40) }

        NotificationCenter.default.addObserver(self, selector: #selector(reload), name: DealStore.favoritesDidChange, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(reload), name: DealStore.viewedDidChange, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(reload), name: DealCountdownTicker.expirationDidChange, object: nil)
        reload()
    }

    private func summaryCard(title: String, valueLabel: UILabel, highlighted: Bool) -> UIView {
        let card = UIView(); card.applyCardStyle(radius: 22); card.backgroundColor = highlighted ? AppTheme.gold : AppTheme.surface
        let titleLabel = UILabel(); titleLabel.text = title; titleLabel.textColor = highlighted ? UIColor.white.withAlphaComponent(0.85) : AppTheme.muted; titleLabel.useAppFont(AppTheme.Typography.caption)
        valueLabel.textColor = highlighted ? .white : AppTheme.goldPale; valueLabel.useAppFont(AppTheme.Typography.statistic)
        card.addSubview(titleLabel); card.addSubview(valueLabel); titleLabel.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(17) }; valueLabel.snp.makeConstraints { $0.leading.bottom.equalToSuperview().inset(17) }
        return card
    }
    @objc private func reload() {
        countLabel.text = "\(favorites.count)"
        expiryLabel.text = "\(DealStore.shared.endingSoonFavorites.count)"
        tableView.reloadData()
        let empty = visibleFavorites.isEmpty
        emptyView.isHidden = !empty
        tableView.isHidden = empty
        if empty {
            switch filter {
            case .all:
                emptyView.actionButton.setTitle("去首页看看", for: .normal)
            case .endingSoon:
                emptyView.actionButton.setTitle("查看全部收藏", for: .normal)
            case .viewed:
                emptyView.actionButton.setTitle("去逛逛优惠", for: .normal)
            }
        }
    }
    @objc private func segmentChanged(_ sender: UISegmentedControl) {
        filter = Filter(rawValue: sender.selectedSegmentIndex) ?? .all
        reload()
    }
    @objc private func goHome() { mainTabController?.selectTab(0) }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { visibleFavorites.count }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 148 }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { let cell = tableView.dequeueReusableCell(withIdentifier: DealListCell.reuseIdentifier, for: indexPath) as! DealListCell; cell.configure(with: visibleFavorites[indexPath.row]); return cell }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) { open(visibleFavorites[indexPath.row]) }
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? { let deal = visibleFavorites[indexPath.row]; let remove = UIContextualAction(style: .destructive, title: "取消收藏") { _, _, done in _ = DealStore.shared.toggle(deal); done(true) }; return UISwipeActionsConfiguration(actions: [remove]) }
}

final class RecentBrowseViewController: SecondaryDarkViewController, UITableViewDataSource, UITableViewDelegate {
    private let tableView = UITableView()
    private let emptyView = EmptyStateView(
        symbol: "clock",
        title: "暂无浏览记录",
        message: "打开任意优惠详情后，会自动出现在这里。",
        actionTitle: "去分类逛逛"
    )
    private let clearButton = UIButton(type: .system)
    private var deals: [Deal] { DealStore.shared.recentDeals }

    override func viewDidLoad() {
        super.viewDidLoad()
        let back = makeBackButton()
        back.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        clearButton.setImage(.symbol("trash", size: 15, weight: .semibold), for: .normal)
        clearButton.tintColor = AppTheme.goldPale
        clearButton.backgroundColor = AppTheme.surface
        clearButton.layer.cornerRadius = 20
        clearButton.layer.borderWidth = 1
        clearButton.layer.borderColor = AppTheme.line.cgColor
        clearButton.accessibilityLabel = "清空最近浏览"
        clearButton.addTarget(self, action: #selector(confirmClear), for: .touchUpInside)

        let eyebrow = UILabel(); eyebrow.text = "RECENTLY VIEWED"; eyebrow.textColor = AppTheme.gold; eyebrow.useAppFont(AppTheme.Typography.eyebrow)
        let title = UILabel(); title.text = "最近浏览"; title.textColor = AppTheme.cream; title.useAppFont(AppTheme.Typography.screenTitle)
        let labels = UIStackView(arrangedSubviews: [eyebrow, title]); labels.axis = .vertical; labels.spacing = AppTheme.Spacing.xs
        view.addSubview(back); view.addSubview(labels); view.addSubview(clearButton)
        back.snp.makeConstraints { $0.leading.equalToSuperview().inset(20); $0.top.equalTo(view.safeAreaLayoutGuide).offset(14); $0.size.equalTo(40) }
        clearButton.snp.makeConstraints { $0.trailing.equalToSuperview().inset(20); $0.centerY.equalTo(back); $0.size.equalTo(40) }
        labels.snp.makeConstraints { $0.leading.equalTo(back.snp.trailing).offset(14); $0.centerY.equalTo(back); $0.trailing.lessThanOrEqualTo(clearButton.snp.leading).offset(-12) }

        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(DealListCell.self, forCellReuseIdentifier: DealListCell.reuseIdentifier)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { $0.top.equalTo(back.snp.bottom).offset(18); $0.leading.trailing.equalToSuperview().inset(20); $0.bottom.equalToSuperview() }

        emptyView.actionButton.addTarget(self, action: #selector(goCategory), for: .touchUpInside)
        view.addSubview(emptyView)
        emptyView.snp.makeConstraints { $0.centerX.equalToSuperview(); $0.centerY.equalToSuperview().offset(-20); $0.leading.trailing.equalToSuperview().inset(40) }

        NotificationCenter.default.addObserver(self, selector: #selector(reload), name: DealStore.recentDidChange, object: nil)
        reload()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reload()
    }

    @objc private func reload() {
        tableView.reloadData()
        let hasData = !deals.isEmpty
        emptyView.isHidden = hasData
        tableView.isHidden = !hasData
        if hasData { view.bringSubviewToFront(tableView) }
        clearButton.isEnabled = hasData
        clearButton.alpha = hasData ? 1 : 0.35
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }
    @objc private func goCategory() {
        navigationController?.popToRootViewController(animated: false)
        mainTabController?.selectTab(1)
    }

    @objc private func confirmClear() {
        guard !deals.isEmpty else { return }
        let alert = UIAlertController(title: "清空最近浏览？", message: "仅删除本机浏览记录，不影响收藏。", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "清空", style: .destructive) { _ in
            DealStore.shared.clearRecent()
        })
        present(alert, animated: true)
    }

    private func makeBackButton() -> UIButton {
        let back = UIButton(type: .system)
        back.setImage(.symbol("chevron.left", size: 16, weight: .semibold), for: .normal)
        back.tintColor = AppTheme.goldPale
        back.backgroundColor = AppTheme.surface
        back.layer.cornerRadius = 20
        back.layer.borderWidth = 1
        back.layer.borderColor = AppTheme.line.cgColor
        back.accessibilityLabel = "返回"
        return back
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { deals.count }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 148 }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: DealListCell.reuseIdentifier, for: indexPath) as! DealListCell
        cell.configure(with: deals[indexPath.row])
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) { open(deals[indexPath.row]) }
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deal = deals[indexPath.row]
        let remove = UIContextualAction(style: .destructive, title: "移除") { _, _, done in
            DealStore.shared.removeRecent(deal)
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [remove])
    }
}

final class DealHistoryViewController: SecondaryDarkViewController, UITableViewDataSource, UITableViewDelegate {
    private let tableView = UITableView()
    private let emptyView = EmptyStateView(
        symbol: "clock.arrow.circlepath",
        title: "暂无优惠历史",
        message: "你看过的优惠结束后，会出现在这里。可左滑删除单条。",
        actionTitle: "去首页看看"
    )
    private let clearButton = UIButton(type: .system)
    private var deals: [Deal] { DealStore.shared.historyDeals }

    override func viewDidLoad() {
        super.viewDidLoad()
        let back = UIButton(type: .system)
        back.setImage(.symbol("chevron.left", size: 16, weight: .semibold), for: .normal)
        back.tintColor = AppTheme.goldPale
        back.backgroundColor = AppTheme.surface
        back.layer.cornerRadius = 20
        back.layer.borderWidth = 1
        back.layer.borderColor = AppTheme.line.cgColor
        back.accessibilityLabel = "返回"
        back.addTarget(self, action: #selector(goBack), for: .touchUpInside)

        clearButton.setImage(.symbol("trash", size: 15, weight: .semibold), for: .normal)
        clearButton.tintColor = AppTheme.goldPale
        clearButton.backgroundColor = AppTheme.surface
        clearButton.layer.cornerRadius = 20
        clearButton.layer.borderWidth = 1
        clearButton.layer.borderColor = AppTheme.line.cgColor
        clearButton.accessibilityLabel = "清空优惠历史"
        clearButton.addTarget(self, action: #selector(confirmClear), for: .touchUpInside)

        let eyebrow = UILabel(); eyebrow.text = "PAST DEALS"; eyebrow.textColor = AppTheme.gold; eyebrow.useAppFont(AppTheme.Typography.eyebrow)
        let title = UILabel(); title.text = "优惠历史"; title.textColor = AppTheme.cream; title.useAppFont(AppTheme.Typography.screenTitle)
        let labels = UIStackView(arrangedSubviews: [eyebrow, title]); labels.axis = .vertical; labels.spacing = AppTheme.Spacing.xs
        view.addSubview(back); view.addSubview(labels); view.addSubview(clearButton)
        back.snp.makeConstraints { $0.leading.equalToSuperview().inset(20); $0.top.equalTo(view.safeAreaLayoutGuide).offset(14); $0.size.equalTo(40) }
        clearButton.snp.makeConstraints { $0.trailing.equalToSuperview().inset(20); $0.centerY.equalTo(back); $0.size.equalTo(40) }
        labels.snp.makeConstraints { $0.leading.equalTo(back.snp.trailing).offset(14); $0.centerY.equalTo(back); $0.trailing.lessThanOrEqualTo(clearButton.snp.leading).offset(-12) }

        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(DealListCell.self, forCellReuseIdentifier: DealListCell.reuseIdentifier)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { $0.top.equalTo(back.snp.bottom).offset(18); $0.leading.trailing.equalToSuperview().inset(20); $0.bottom.equalToSuperview() }

        emptyView.actionButton.addTarget(self, action: #selector(goHome), for: .touchUpInside)
        view.addSubview(emptyView)
        emptyView.snp.makeConstraints { $0.centerX.equalToSuperview(); $0.centerY.equalToSuperview().offset(-20); $0.leading.trailing.equalToSuperview().inset(40) }

        NotificationCenter.default.addObserver(self, selector: #selector(reload), name: DealStore.viewedDidChange, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(reload), name: DealStore.recentDidChange, object: nil)
        reload()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reload()
    }

    @objc private func reload() {
        tableView.reloadData()
        let hasData = !deals.isEmpty
        emptyView.isHidden = hasData
        tableView.isHidden = !hasData
        if hasData { view.bringSubviewToFront(tableView) }
        clearButton.isEnabled = hasData
        clearButton.alpha = hasData ? 1 : 0.35
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }
    @objc private func goHome() {
        navigationController?.popToRootViewController(animated: false)
        mainTabController?.selectTab(0)
    }

    @objc private func confirmClear() {
        guard !deals.isEmpty else { return }
        let alert = UIAlertController(title: "清空优惠历史？", message: "将删除全部已结束的浏览记录，不可恢复。", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "清空", style: .destructive) { _ in
            DealStore.shared.clearHistory()
            self.reload()
        })
        present(alert, animated: true)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { deals.count }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 148 }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: DealListCell.reuseIdentifier, for: indexPath) as! DealListCell
        cell.configure(with: deals[indexPath.row])
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) { open(deals[indexPath.row]) }
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deal = deals[indexPath.row]
        let remove = UIContextualAction(style: .destructive, title: "删除") { _, _, done in
            DealStore.shared.removeHistory(deal)
            self.reload()
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [remove])
    }
}

final class TodayNewViewController: SecondaryDarkViewController, UITableViewDataSource, UITableViewDelegate {
    private let tableView = UITableView()
    private var deals: [Deal] { DealStore.shared.todayNewDeals }

    override func viewDidLoad() {
        super.viewDidLoad()
        DealStore.shared.refreshTodayNewIfNeeded()
        let back = UIButton(type: .system)
        back.setImage(.symbol("chevron.left", size: 16, weight: .semibold), for: .normal)
        back.tintColor = AppTheme.goldPale
        back.backgroundColor = AppTheme.surface
        back.layer.cornerRadius = 20
        back.layer.borderWidth = 1
        back.layer.borderColor = AppTheme.line.cgColor
        back.accessibilityLabel = "返回"
        back.addTarget(self, action: #selector(goBack), for: .touchUpInside)

        let eyebrow = UILabel(); eyebrow.text = "TODAY'S PICKS"; eyebrow.textColor = AppTheme.gold; eyebrow.useAppFont(AppTheme.Typography.eyebrow)
        let title = UILabel(); title.text = "今日上新"; title.textColor = AppTheme.cream; title.useAppFont(AppTheme.Typography.screenTitle)
        let labels = UIStackView(arrangedSubviews: [eyebrow, title]); labels.axis = .vertical; labels.spacing = AppTheme.Spacing.xs
        view.addSubview(back); view.addSubview(labels)
        back.snp.makeConstraints { $0.leading.equalToSuperview().inset(20); $0.top.equalTo(view.safeAreaLayoutGuide).offset(14); $0.size.equalTo(40) }
        labels.snp.makeConstraints { $0.leading.equalTo(back.snp.trailing).offset(14); $0.centerY.equalTo(back); $0.trailing.lessThanOrEqualToSuperview().inset(20) }

        let tip = UILabel()
        tip.text = "每日本地刷新精选，仅保存在此设备。"
        tip.textColor = AppTheme.muted
        tip.useAppFont(AppTheme.Typography.caption)
        view.addSubview(tip)
        tip.snp.makeConstraints { $0.top.equalTo(back.snp.bottom).offset(18); $0.leading.trailing.equalToSuperview().inset(22) }

        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(DealListCell.self, forCellReuseIdentifier: DealListCell.reuseIdentifier)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { $0.top.equalTo(tip.snp.bottom).offset(12); $0.leading.trailing.equalToSuperview().inset(20); $0.bottom.equalToSuperview() }

        NotificationCenter.default.addObserver(self, selector: #selector(reload), name: DealStore.todayNewDidChange, object: nil)
        reload()
    }

    @objc private func reload() { tableView.reloadData() }
    @objc private func goBack() { navigationController?.popViewController(animated: true) }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { deals.count }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 148 }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: DealListCell.reuseIdentifier, for: indexPath) as! DealListCell
        cell.configure(with: deals[indexPath.row])
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) { open(deals[indexPath.row]) }
}
