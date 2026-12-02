import UIKit
import SnapKit

final class ProductCell: UICollectionViewCell {
    var open: (() -> Void)?
    var save: (() -> Void)?
    var choose: (() -> Void)?
    override init(frame: CGRect) { super.init(frame: frame) }
    required init?(coder: NSCoder) { fatalError() }
    func configure(_ product: WholesaleProduct, adapter a: UIAdapter, favorite: Bool) {
        contentView.subviews.forEach { $0.removeFromSuperview() }
        let image = photo(product, radius: a.s(20))
        let openButton = ActionButton(action: { [weak self] in self?.open?() }); openButton.accessibilityLabel = product.title
        openButton.addSubview(image); image.snp.makeConstraints { $0.edges.equalToSuperview() }
        image.isUserInteractionEnabled = false
        let heart = ActionButton(symbol: favorite ? "heart.fill" : "heart", action: { [weak self] in self?.save?() })
        heart.tintColor = favorite ? Palette.brand : Palette.secondary; heart.backgroundColor = .white; heart.layer.cornerRadius = a.s(15); heart.accessibilityLabel = favorite ? "取消收藏\(product.title)" : "收藏\(product.title)"
        let tag = label(" " + (product.tags.first ?? "精选") + " ", 9, a, color: Palette.secondary); tag.backgroundColor = UIColor.white.withAlphaComponent(0.94); tag.layer.cornerRadius = a.s(6); tag.clipsToBounds = true
        contentView.addSubview(openButton); contentView.addSubview(heart); openButton.addSubview(tag)
        openButton.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview(); $0.height.equalTo(openButton.snp.width).dividedBy(1.15) }
        heart.snp.makeConstraints { $0.top.trailing.equalTo(openButton).inset(a.s(8)); $0.size.equalTo(a.s(30)) }
        tag.snp.makeConstraints { $0.leading.bottom.equalToSuperview().inset(a.s(7)); $0.height.greaterThanOrEqualTo(a.s(20)) }
        let title = label(product.title, 13, a, weight: .semibold, lines: 2)
        let price = label("", 18, a, weight: .semibold)
        let amountText = NSMutableAttributedString(string: "¥", attributes: [.font: a.font(11, .medium), .foregroundColor: Palette.ink])
        amountText.append(NSAttributedString(string: money(product.tiers[0].price), attributes: [.font: a.font(18, .semibold), .foregroundColor: Palette.ink]))
        price.attributedText = amountText
        price.accessibilityLabel = "价格\(money(product.tiers[0].price))元"
        let unit = label(product.offer == nil ? "/\(product.unit)" : "到手价", 10, a, color: Palette.tertiary)
        let amount = row([price, unit], spacing: a.w(3)); amount.alignment = .firstBaseline
        #if REVIA_COMMERCE
        let add = ActionButton(symbol: "plus", action: { [weak self] in self?.choose?() })
        add.tintColor = .white; add.backgroundColor = Palette.brand; add.layer.cornerRadius = a.s(13)
        add.setPreferredSymbolConfiguration(UIImage.SymbolConfiguration(pointSize: a.s(13), weight: .medium), forImageIn: .normal)
        add.accessibilityLabel = "选购\(product.title)"; add.snp.makeConstraints { $0.size.equalTo(a.s(26)) }
        let prices = row([amount, UIView(), add], spacing: a.w(8))
        #else
        let prices = row([amount, UIView()], spacing: a.w(8))
        #endif
        let stack = column([title, prices], spacing: a.h(7)); contentView.addSubview(stack)
        stack.snp.makeConstraints { $0.leading.trailing.equalToSuperview(); $0.top.equalTo(openButton.snp.bottom).offset(a.h(8)); $0.bottom.lessThanOrEqualToSuperview() }
    }
}

final class CatalogController: WholesalePage, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UITextFieldDelegate {
    let isHome: Bool
    let model = CatalogViewModel()
    private var collection: UICollectionView!
    private var emptyState: UIView?
    private var homeBrowsingViews: [UIView] = []
    private var feedViews: [UIView] = []
    private let search = UISearchTextField()
    private let searchHistory = UIStackView()
    private var feedObserver: NSObjectProtocol?
    private let refreshControl = UIRefreshControl()
    private var renderedWithProducts = false
    override func viewDidLoad() {
        super.viewDidLoad()
        scroll.delegate = self
        refreshControl.tintColor = Palette.brand
        refreshControl.addTarget(self, action: #selector(refreshFeed), for: .valueChanged)
        scroll.refreshControl = refreshControl
        feedObserver = NotificationCenter.default.addObserver(forName: CouponCatalog.changed, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor [weak self] in self?.refreshFeedUI() }
        }
        CouponCatalog.shared.loadIfNeeded()
    }
    deinit { if let feedObserver = feedObserver { NotificationCenter.default.removeObserver(feedObserver) } }
    @objc private func refreshFeed() { CouponCatalog.shared.load(refresh: true) }
    private func refreshFeedUI() {
        if !search.isFirstResponder && ((!renderedWithProducts && !store.products.isEmpty) || refreshControl.isRefreshing) {
            render()
        } else {
            updateResults(); addFeedFooter()
        }
        if !CouponCatalog.shared.loading { refreshControl.endRefreshing() }
        scheduleNextPageIfNeeded()
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        scheduleNextPageIfNeeded()
    }
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard scrollView === scroll else { return }
        loadNextPageIfNeeded()
    }
    private func scheduleNextPageIfNeeded() {
        DispatchQueue.main.async { [weak self] in
            self?.view.layoutIfNeeded()
            self?.loadNextPageIfNeeded()
        }
    }
    private func loadNextPageIfNeeded() {
        let feed = CouponCatalog.shared
        guard isViewLoaded, view.window != nil, navigationController?.topViewController === self,
              presentedViewController == nil, scroll.bounds.height > 0,
              feed.page > 0, !feed.loading, feed.haveMore, feed.lastError == nil,
              !refreshControl.isRefreshing, scroll.contentOffset.y >= -scroll.adjustedContentInset.top else { return }
        let visibleBottom = scroll.contentOffset.y + scroll.bounds.height - scroll.adjustedContentInset.bottom
        if visibleBottom >= scroll.contentSize.height - 300 { feed.load() }
    }
    override func storeDidChange() { refreshFeedUI() }
    init(isHome: Bool) { self.isHome = isHome; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { fatalError() }
    override func render() {
        super.render()
        renderedWithProducts = !store.products.isEmpty
        homeBrowsingViews = []; feedViews = []
        let a = adapter
        let brand = row([icon(isHome ? "sparkles.rectangle.stack.fill" : "magnifyingglass", adapter: a, size: 28, color: Palette.brand), column([label(isHome ? "义乌省钱" : "找货", 26, a, weight: .bold)], spacing: 4), UIView(), textAction("♡", a, action: { [weak self] in
            guard let self = self else { return }
            self.view.endEditing(true)
            if let tabs = self.tabBarController as? WholesaleTabController,
               let index = tabs.viewControllers?.firstIndex(where: { ($0 as? UINavigationController)?.viewControllers.first is FavoritesController }) {
                tabs.select(index)
            }
        })], spacing: a.w(10))
        // System symbol keeps the brand action distinct from category and supplier icons.
        if let button = brand.arrangedSubviews.last as? ActionButton { button.setTitle(nil, for: .normal); button.setImage(UIImage(systemName: "heart"), for: .normal); button.tintColor = Palette.ink; button.accessibilityLabel = "收藏货源"; button.snp.makeConstraints { $0.width.equalTo(36) } }
        add(brand)
        search.removeFromSuperview(); search.placeholder = "搜索已加载商品"; search.text = model.keyword; search.font = a.font(12); search.backgroundColor = UIColor(hex: 0xF6F4FA); search.layer.cornerRadius = a.s(22); search.clipsToBounds = true; search.borderStyle = .none; search.delegate = self; search.returnKeyType = .search; search.clearButtonMode = .whileEditing; search.autocorrectionType = .no; search.spellCheckingType = .no; search.autocapitalizationType = .none
        search.removeTarget(self, action: #selector(searchChanged), for: .editingChanged); search.addTarget(self, action: #selector(searchChanged), for: .editingChanged)
        let filter = ActionButton(symbol: "slider.horizontal.3", action: { [weak self] in self?.showFilters() }); filter.accessibilityLabel = "筛选商品"; filter.tintColor = Palette.secondary; filter.snp.makeConstraints { $0.width.equalTo(40); $0.height.equalTo(44) }
        search.rightView = filter; search.rightViewMode = .always; search.snp.makeConstraints { $0.height.equalTo(max(44, a.h(45))) }; add(search)
        renderSearchHistory()
        add(searchHistory)
        if !isHome {
            let compare = textAction("商品比价", a, color: Palette.pressed) { [weak self] in self?.push(ProductComparisonController()) }
            let random = textAction("摇一摇", a, color: Palette.pressed) { [weak self] in self?.push(RandomProductController()) }
            compare.setImage(UIImage(systemName: "arrow.left.arrow.right"), for: .normal)
            random.setImage(UIImage(systemName: "iphone.radiowaves.left.and.right"), for: .normal)
            for button in [compare, random] { button.tintColor = Palette.pressed; button.backgroundColor = Palette.soft; button.layer.cornerRadius = a.s(14); button.snp.makeConstraints { $0.height.greaterThanOrEqualTo(44) } }
            add(row([compare, random], spacing: a.w(12), distribution: .fillEqually))
        }
        if isHome { let banner = hero(); add(banner); homeBrowsingViews.append(banner) }
        if isHome {
            let section = row([label("热销好货", 18, a, weight: .bold), UIView(), textAction("全部 ›", a, action: { [weak self] in self?.findGoods() })])
            add(section); homeBrowsingViews.append(section)
        } else {
            model.quick = "全部"
            model.sort = "精选"
        }
        let layout = UICollectionViewFlowLayout(); layout.minimumInteritemSpacing = a.w(12); layout.minimumLineSpacing = a.h(22)
        collection = UICollectionView(frame: .zero, collectionViewLayout: layout); collection.backgroundColor = .clear; collection.isScrollEnabled = false; collection.dataSource = self; collection.delegate = self; collection.register(ProductCell.self, forCellWithReuseIdentifier: "product"); add(collection)
        collection.snp.makeConstraints { $0.height.equalTo(gridHeight()) }
        let blank = empty(store.products.isEmpty ? "暂无商品" : "已加载商品中暂无匹配", subtitle: "", symbol: "magnifyingglass", actionTitle: "重新找货") { [weak self] in
            guard let self = self else { return }
            self.view.endEditing(true)
            self.model.keyword = ""; self.model.category = "全部"; self.model.quick = "全部"
            self.model.maxMOQ = nil; self.model.maxPrice = nil; self.model.source = "全部"
            self.render()
        }
        emptyState = blank; add(blank)
        updateResults()
        addFeedFooter()
        scheduleNextPageIfNeeded()
    }
    func hero() -> UIView {
        let a = adapter
        let hero = surface(a, color: UIColor(hex: 0xEEE7FF), radius: 23)
        hero.clipsToBounds = true
        hero.snp.makeConstraints { $0.height.equalTo(a.h(142)) }
        let decoration = UIView(); decoration.isUserInteractionEnabled = false; decoration.accessibilityElementsHidden = true
        hero.addSubview(decoration)
        decoration.snp.makeConstraints { $0.trailing.top.bottom.equalToSuperview(); $0.width.equalToSuperview().multipliedBy(0.45) }
        let largeCircle = UIView(); largeCircle.backgroundColor = UIColor(hex: 0xC8C5F5); largeCircle.layer.cornerRadius = a.s(142) / 2
        let smallCircle = UIView(); smallCircle.backgroundColor = UIColor(hex: 0xB29BE9); smallCircle.layer.cornerRadius = a.s(84) / 2
        decoration.addSubview(largeCircle); decoration.addSubview(smallCircle)
        largeCircle.snp.makeConstraints { $0.size.equalTo(a.s(142)); $0.trailing.equalToSuperview().offset(a.s(14)); $0.centerY.equalToSuperview().offset(-a.h(10)) }
        smallCircle.snp.makeConstraints { $0.size.equalTo(a.s(84)); $0.trailing.equalToSuperview().offset(-a.s(62)); $0.centerY.equalToSuperview().offset(a.h(45)) }
        let title = label("好物低价，\n省钱有方。", 28, a, weight: .bold, lines: 2)
        let action = primary("去挑好货  →", a) { [weak self] in self?.findGoods() }; action.backgroundColor = Palette.ink; action.titleLabel?.font = a.font(10); action.snp.remakeConstraints { $0.height.greaterThanOrEqualTo(a.h(30)) }
        let stack = column([title, action], spacing: a.h(8)); stack.alignment = .leading
        hero.addSubview(stack); stack.snp.makeConstraints { $0.leading.equalToSuperview().offset(a.w(18)); $0.centerY.equalToSuperview(); $0.width.lessThanOrEqualToSuperview().multipliedBy(0.6) }
        return hero
    }
    func gridHeight() -> CGFloat { CGFloat((model.products.count + 1) / 2) * (cellHeight() + adapter.h(22)) }
    func cellHeight() -> CGFloat {
        let a = adapter
        let width = (view.bounds.width - a.w(52)) / 2
        let textHeight = a.font(13, .semibold).lineHeight * 2 + max(a.font(18, .semibold).lineHeight, a.s(26)) + a.h(15)
        return width / 1.15 + max(a.h(72), textHeight)
    }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { model.products.count }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "product", for: indexPath) as! ProductCell
        let product = model.products[indexPath.item]
        cell.configure(product, adapter: adapter, favorite: store.state.favorites.contains(product.id))
        cell.open = { [weak self] in self?.saveSearch(); self?.push(ProductDetailController(product: product)) }
        cell.save = { [weak self] in self?.store.toggleFavorite(product) }
        #if REVIA_COMMERCE
        cell.choose = { [weak self] in self?.showSheet(SKUController(product: product)) }
        #endif
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize { CGSize(width: floor((collectionView.bounds.width - (collectionViewLayout as! UICollectionViewFlowLayout).minimumInteritemSpacing) / 2), height: cellHeight()) }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: false)
        saveSearch()
        push(ProductDetailController(product: model.products[indexPath.item]))
    }
    private func updateResults() {
        let hasResults = !model.products.isEmpty
        collection.reloadData()
        collection.snp.updateConstraints { $0.height.equalTo(gridHeight()) }
        collection.isHidden = !hasResults
        let feed = CouponCatalog.shared
        emptyState?.isHidden = hasResults || (feed.haveMore && feed.lastError == nil) || (store.products.isEmpty && feed.lastError != nil)
        let searching = !model.keyword.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        searchHistory.isHidden = searching || PersonalToolsStore.shared.searches.isEmpty
        homeBrowsingViews.forEach { $0.isHidden = searching || !hasResults }
    }
    @objc func searchChanged() {
        model.keyword = search.text ?? ""
        updateResults()
        scheduleNextPageIfNeeded()
    }
    private func saveSearch() {
        do { try PersonalToolsStore.shared.recordSearch(model.keyword) } catch { toast(error.localizedDescription) }
    }
    private func renderSearchHistory() {
        searchHistory.arrangedSubviews.forEach { $0.removeFromSuperview() }
        searchHistory.axis = .vertical; searchHistory.spacing = adapter.h(6)
        let heading = row([label("搜索历史", 12, adapter, color: Palette.secondary), UIView(), textAction("清空", adapter) { [weak self] in
            guard let self = self else { return }
            let alert = UIAlertController(title: "清空搜索历史？", message: nil, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "取消", style: .cancel))
            alert.addAction(UIAlertAction(title: "清空", style: .destructive) { [weak self] _ in
                do { try PersonalToolsStore.shared.clearSearches(); self?.renderSearchHistory(); self?.updateResults() }
                catch { self?.toast(error.localizedDescription) }
            })
            self.present(alert, animated: true)
        }])
        searchHistory.addArrangedSubview(heading)
        searchHistory.addArrangedSubview(chipRail(PersonalToolsStore.shared.searches, selected: "") { [weak self] keyword in
            guard let self = self else { return }; self.model.keyword = keyword; self.search.text = keyword
            self.saveSearch(); self.view.endEditing(true); self.render()
        })
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool { saveSearch(); textField.resignFirstResponder(); render(); return true }
    private func addFeedFooter() {
        feedViews.forEach { $0.removeFromSuperview() }; feedViews = []
        func append(_ views: UIView...) { for view in views { content.addArrangedSubview(view); feedViews.append(view) } }
        let feed = CouponCatalog.shared
        if feed.loading || (feed.haveMore && feed.lastError == nil) {
            let spinner = UIActivityIndicatorView(style: .medium); spinner.color = Palette.brand; spinner.startAnimating()
            let loading = row([UIView(), spinner, label("正在加载商品…", 12, adapter, color: Palette.secondary), UIView()])
            append(loading)
        } else if let error = feed.lastError {
            append(label(error, 12, adapter, color: Palette.secondary, lines: 2), textAction("点击重试", adapter) { CouponCatalog.shared.load(refresh: feed.page == 0) })
        } else if !store.products.isEmpty {
            let end = label("已加载全部商品", 11, adapter, color: Palette.tertiary); end.textAlignment = .center; append(end)
        }
    }
    func showFilters() { showSheet(CatalogFilterController(model: model) { [weak self] in self?.render() }) }
}

extension WholesalePage {
    func chipRail(_ values: [String], selected: String, action: @escaping (String) -> Void) -> UIView {
        let a = adapter; let scroll = UIScrollView(); scroll.showsHorizontalScrollIndicator = false
        let stack = row(spacing: a.w(8)); scroll.addSubview(stack)
        stack.snp.makeConstraints { $0.edges.equalTo(scroll.contentLayoutGuide); $0.height.equalTo(scroll.frameLayoutGuide) }
        for value in values {
            let button = textAction(value, a, color: selected == value ? Palette.pressed : Palette.secondary) { action(value) }
            button.backgroundColor = selected == value ? Palette.soft : UIColor(hex: 0xF7F6FA); button.layer.cornerRadius = a.s(17); button.contentEdgeInsets = UIEdgeInsets(top: 7, left: a.w(14), bottom: 7, right: a.w(14)); stack.addArrangedSubview(button)
        }
        scroll.snp.makeConstraints { $0.height.equalTo(max(36, a.h(36))) }; return scroll
    }
}
