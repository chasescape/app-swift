import UIKit
import Combine
import Kingfisher
import BUAdSDK
import SnapKit

final class GamesHomeViewController: BaseViewController, HomeProfileDockProviding {
    var transitionDock: UIView { dock }
    var onBannerTap: ((BannerDestination, FileOpenSource?) -> Void)?
    var onOpenCategory: ((String?) -> Void)?
    var onOpenGameDetail: ((String, FileOpenSource?) -> Void)?
    var onOpenAllGames: (() -> Void)?
    var onOpenDailyChallenge: ((FileOpenSource) -> Void)?
    var onOpenHistory: (() -> Void)?
    var onOpenProfile: (() -> Void)?
    var onOpenPsych: (() -> Void)?

    private let viewModel: GamesHomeViewModel
    private var cancellables = Set<AnyCancellable>()
    private let scrollView = UIScrollView()
    private let content = UIStackView()
    private lazy var gameCollection = makeGameCollection()
    private let dock = UIView()
    private let dockGlass = DockGlassEffect.makeView()
    private let tabBar = SlidingDockTabBar()
    private let headingBar = ThinkHomeHeadingBarView()
    private let heroBanner = BannerCarouselView()
    private var contentWidthConstraint: NSLayoutConstraint?
    private var heroHeightConstraint: NSLayoutConstraint?
    private var contentBottomConstraint: NSLayoutConstraint?
    private var gameCollectionHeightConstraint: NSLayoutConstraint?
    private var dockWidthConstraint: NSLayoutConstraint?
    private var dockHeightConstraint: NSLayoutConstraint?
    private var tabBarLeadingConstraint: NSLayoutConstraint?
    private var tabBarTrailingConstraint: NSLayoutConstraint?
    private var lastLayoutSize = CGSize.zero
    private var lastSafeAreaInsets = UIEdgeInsets.zero
    private var pendingFeedAd: PAGMLoader?
    private var activeFeedAd: PAGMLoader?
    private var feedAdContainer: UIView?
    private var shouldRefreshFeedAd = true
    private var isHomeVisible = false

    private var entries: [GameItem] = []

    private let cardStyles: [GameCardStyle] = [
        GameCardStyle(color: UIColor(hex: 0x15C891), glows: GameCardStyle.tallGlows),
        GameCardStyle(color: UIColor(hex: 0x8C6AEF), glows: GameCardStyle.standardGlows),
        GameCardStyle(color: UIColor(hex: 0xEFAF6A), glows: GameCardStyle.standardGlows),
        GameCardStyle(color: UIColor(hex: 0x10A3DD), glows: GameCardStyle.tallGlows),
        GameCardStyle(color: UIColor(hex: 0xF05D8D), glows: GameCardStyle.standardGlows),
        GameCardStyle(color: UIColor(hex: 0xF7755E), glows: GameCardStyle.standardGlows)
    ]

    private let cardSymbols = [
        "ThinkTracking", "ThinkMemory", "ThinkSchulte",
        "ThinkStroop", "ThinkDifference", "ThinkPath"
    ]

    init(viewModel: GamesHomeViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        tabBar.select(index: 1, animated: false)
        heroBanner.startAutoPlay()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        isHomeVisible = false
        if isMovingFromParent || navigationController?.topViewController !== self {
            shouldRefreshFeedAd = true
        }
        PAPageEntry.default().pa_homeWillDisappear(self)
        heroBanner.stopAutoPlay()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        //每次进入重新加载广告
        isHomeVisible = true
        PAPageEntry.default().pa_homeDidAppear(self)
        if shouldRefreshFeedAd {
            shouldRefreshFeedAd = false
            loadFeedAd()
        }
        PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
            "activity_name": "思维游戏",
            "activity_state": "展示"
        ])
    }

    override func setupUI() {
        view.backgroundColor = .white

        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        content.axis = .vertical
        content.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(content)
        contentWidthConstraint = content.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        contentWidthConstraint?.priority = .defaultHigh
        contentBottomConstraint = content.bottomAnchor.constraint(
            equalTo: scrollView.contentLayoutGuide.bottomAnchor,
            constant: -100
        )
        NSLayoutConstraint.activate([
            // 参考图中整张轮播图延伸到状态栏背后。
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            content.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            content.centerXAnchor.constraint(equalTo: scrollView.frameLayoutGuide.centerXAnchor),
            // 与网格自身的底部间距共同为悬浮导航栏预留可滚动空间，
            // 小屏设备上最后一排游戏也能完整滑到导航栏上方。
            contentBottomConstraint!,
            contentWidthConstraint!,
            content.widthAnchor.constraint(lessThanOrEqualToConstant: UIAdapter.maximumHomeContentWidth)
        ])

        heroBanner.translatesAutoresizingMaskIntoConstraints = false
        heroBanner.delegate = self
        heroBanner.usesLeadingDarkPageControl = true
        heroBanner.clipsToBounds = true
        content.addArrangedSubview(heroBanner)
        heroHeightConstraint = heroBanner.heightAnchor.constraint(
            equalToConstant: UIAdapter.designWidth * (220.0 / 375.0)
        )
        heroHeightConstraint?.isActive = true

        content.addArrangedSubview(headingBar)
        content.addArrangedSubview(gameCollection)
        gameCollectionHeightConstraint = gameCollection.heightAnchor.constraint(equalToConstant: 400)
        gameCollectionHeightConstraint?.isActive = true
        buildDock()
    }
    
    //加载信息流广告
    private func loadFeedAd() {
        let metrics = UIAdapter.metrics(for: view.bounds.size)
        let width = max(1, metrics.contentWidth - metrics.homeSideInset * 2)
        let adView = PACustomInfoflowView(frame: CGRect(x: 0, y: 0, width: width, height: 200))
        let loader = PAGMLoader(placementID: PAConfiguration.GMAdCode.infoflow_middle.code,
                               adType: .feed, presentingController: self, feedContainer: adView)
        pendingFeedAd = loader
        loader.onLoadSuccess = { [weak self] loader in
            DispatchQueue.main.async {
                guard let self = self, let loader = loader, self.pendingFeedAd === loader else { return }
                guard self.isHomeVisible,
                      let mediation = loader.loadedFeedAds?.first?.mediation,
                      !mediation.isExpressAd else {
                    if !self.isHomeVisible { self.shouldRefreshFeedAd = true }
                    self.pendingFeedAd = nil
                    return
                }
                self.showFeedAd(loader, adView: adView)
            }
        }
        loader.onLoadError = { [weak self] loader, _ in
            DispatchQueue.main.async {
                guard let self = self, let loader = loader, self.pendingFeedAd === loader else { return }
                self.pendingFeedAd = nil
            }
        }
        loader.loadAd()
    }

    private func showFeedAd(_ loader: PAGMLoader, adView: PACustomInfoflowView) {
        guard let index = content.arrangedSubviews.firstIndex(of: gameCollection) else { return }
        let metrics = UIAdapter.metrics(for: view.bounds.size)
        let container = UIView()
        container.addSubview(adView)
        var height: Constraint?
        adView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(metrics.homeSideInset)
            make.bottom.equalToSuperview().inset(metrics.h(12))
            height = make.height.equalTo(200).constraint
        }
        loader.onFeedHeightChange = { [weak height] value in height?.update(offset: value) }
        loader.onComplete = { [weak self] loader in
            DispatchQueue.main.async {
                guard let self = self, let loader = loader, self.activeFeedAd === loader else { return }
                self.removeFeedAd()
            }
        }

        removeFeedAd()
        pendingFeedAd = nil
        activeFeedAd = loader
        feedAdContainer = container
        let insertionIndex = content.arrangedSubviews.firstIndex(of: gameCollection) ?? index
        content.insertArrangedSubview(container, at: insertionIndex)
        view.layoutIfNeeded()
        loader.showAd(from: self)
    }

    private func removeFeedAd() {
        if let container = feedAdContainer {
            content.removeArrangedSubview(container)
            container.removeFromSuperview()
        }
        feedAdContainer = nil
        activeFeedAd = nil
    }

    private func rebuildGrid(with items: [GameItem]) {
        // 同时展示 CMS 下发游戏和客户端内置玩法，不再限制为前六个。
        entries = items
        gameCollection.reloadData()
        updateGameCollectionHeight()
    }

    private func makeGameCollection() -> UICollectionView {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collection.translatesAutoresizingMaskIntoConstraints = false
        collection.backgroundColor = .clear
        collection.isScrollEnabled = false
        collection.showsVerticalScrollIndicator = false
        collection.dataSource = self
        collection.delegate = self
        collection.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "GameHomeCardCell")
        return collection
    }

    private func gameItemSize(for metrics: UIAdapter.Metrics) -> CGSize {
        let columns = metrics.gameColumns
        let spacing = metrics.w(13)
        let availableWidth = max(
            metrics.contentWidth - metrics.homeSideInset * 2 - CGFloat(columns - 1) * spacing,
            1
        )
        let width = floor(availableWidth / CGFloat(columns))
        // 高度跟随实际卡片宽度，并设置上下限；不会再由子视图固有尺寸撑破整行。
        let height = min(max(width * 1.62, metrics.s(170)), metrics.usesRegularWidth ? 250 : 220)
        return CGSize(width: width, height: height)
    }

    private func updateGameCollectionHeight() {
        let metrics = UIAdapter.metrics(for: view.bounds.size)
        let rows = Int(ceil(Double(entries.count) / Double(metrics.gameColumns)))
        let itemHeight = gameItemSize(for: metrics).height
        let lineSpacing = metrics.h(12)
        let rowsHeight = CGFloat(rows) * itemHeight + CGFloat(max(rows - 1, 0)) * lineSpacing
        let bottomPadding = metrics.h(100)
        gameCollectionHeightConstraint?.constant = max(rowsHeight + bottomPadding, bottomPadding)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if view.bounds.size != lastLayoutSize || view.safeAreaInsets != lastSafeAreaInsets {
            lastLayoutSize = view.bounds.size
            lastSafeAreaInsets = view.safeAreaInsets
            applyAdaptiveLayout()
        }
    }

    override func bindViewModel() {
        viewModel.$banners
            .receive(on: DispatchQueue.main)
            .filter { !$0.isEmpty }
            .sink { [weak self] items in self?.heroBanner.configure(items: items) }
            .store(in: &cancellables)

        viewModel.$recommended
            .receive(on: DispatchQueue.main)
            .filter { !$0.isEmpty }
            .sink { [weak self] items in self?.rebuildGrid(with: items) }
            .store(in: &cancellables)
        Task { await viewModel.load() }
    }

    private func makeCard(
        title: String,
        subtitle: String,
        symbol: String,
        coverURL: URL?,
        style: GameCardStyle,
        metrics: UIAdapter.Metrics
    ) -> UIButton {
        let card = UIButton(type: .custom)
        card.backgroundColor = .clear
        card.clipsToBounds = false
        let background = SlantedGameCardBackgroundView(style: style)
        background.isUserInteractionEnabled = false
        background.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(background)
        let icon = UIImageView(image: UIImage(named: symbol))
        icon.contentMode = .scaleAspectFit
        if symbol == "ThinkPath" {
            // 轨迹记忆原图四周透明留白较多，放大绘制区域以和其他游戏主体等大。
            icon.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        }
        let name = UILabel()
        name.text = title
        name.font = Self.cardSemiboldFont(size: metrics.s(18))
        name.textColor = .white
        name.textAlignment = .center
        name.adjustsFontSizeToFitWidth = true
        name.minimumScaleFactor = 0.78
        let detail = UILabel()
        detail.text = subtitle
        detail.font = Self.cardSemiboldFont(size: metrics.s(13))
        detail.textColor = .white.withAlphaComponent(0.9)
        detail.textAlignment = .center
        detail.adjustsFontSizeToFitWidth = true
        detail.minimumScaleFactor = 0.78
        [icon, name, detail].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview($0)
        }
        NSLayoutConstraint.activate([
            background.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            background.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            background.topAnchor.constraint(equalTo: card.topAnchor, constant: metrics.s(10)),
            background.bottomAnchor.constraint(equalTo: card.bottomAnchor),
            icon.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            icon.topAnchor.constraint(equalTo: card.topAnchor, constant: metrics.s(4)),
            icon.widthAnchor.constraint(equalTo: card.widthAnchor, multiplier: 0.88),
            icon.heightAnchor.constraint(equalToConstant: metrics.s(98)),
            name.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            name.leadingAnchor.constraint(greaterThanOrEqualTo: card.leadingAnchor, constant: metrics.w(6)),
            name.trailingAnchor.constraint(lessThanOrEqualTo: card.trailingAnchor, constant: -metrics.w(6)),
            name.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 0),
            detail.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            detail.leadingAnchor.constraint(greaterThanOrEqualTo: card.leadingAnchor, constant: metrics.w(6)),
            detail.trailingAnchor.constraint(lessThanOrEqualTo: card.trailingAnchor, constant: -metrics.w(6)),
            detail.topAnchor.constraint(equalTo: name.bottomAnchor, constant: metrics.h(4))
        ])
        card.accessibilityLabel = "\(title)，\(subtitle)"
        if let coverURL {
            icon.kf.setImage(with: coverURL, options: [.transition(.fade(0.2)), .cacheOriginalImage])
        }
        return card
    }

    private static func cardSubtitle(for game: GameItem) -> String {
        switch MindGameType.resolve(gameId: game.id, title: game.title) {
        case .schulteGrid: return "快速找到数字"
        case .pathMemory: return "记忆物品顺序"
        case .ballTracking: return "精准找到小球"
        default: return game.subtitle ?? "14102人在玩"
        }
    }

    private static func cardSemiboldFont(size: CGFloat) -> UIFont {
        UIFont(name: "PingFangHK-Semibold", size: size)
            ?? UIFont(name: "PingFangSC-Semibold", size: size)
            ?? .systemFont(ofSize: size, weight: .semibold)
    }

    private func applyAdaptiveLayout() {
        let metrics = UIAdapter.metrics(for: view.bounds.size)
        updateBannerHeight()
        contentBottomConstraint?.constant = -metrics.h(20)

        dockWidthConstraint?.constant = metrics.dockWidth
        dockHeightConstraint?.constant = metrics.dockHeight
        let dockRadius = metrics.dockHeight / 2
        dock.layer.cornerRadius = dockRadius
        dockGlass.layer.cornerRadius = dockRadius
        headingBar.updateLayout(
            horizontalInset: max(
                metrics.homeSideInset,
                (view.bounds.width - metrics.contentWidth) / 2 + metrics.homeSideInset
            ),
            scale: metrics.uniformScale
        )

        let dockContentInset = metrics.s(5)
        tabBarLeadingConstraint?.constant = dockContentInset
        tabBarTrailingConstraint?.constant = -dockContentInset

        gameCollection.collectionViewLayout.invalidateLayout()
        gameCollection.reloadData()
        updateGameCollectionHeight()
    }

    private func updateBannerHeight() {
        let metrics = UIAdapter.metrics(for: view.bounds.size)
        // 所有图片页共用参考图 375 × 220 的版式比例，滑动时高度不变。
        heroHeightConstraint?.constant = min(metrics.contentWidth * (220.0 / 375.0), 340)
    }

    @objc private func openCard(_ sender: UIButton) {
        let source = FileOpenSource.capture(sender, cornerRadius: 24)
        guard entries.indices.contains(sender.tag) else { return }
        if let entry = MindGameType.resolve(gameId: entries[sender.tag].id, title: entries[sender.tag].title)?.activityEntry {
            PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
                "activity_name": "思维游戏",
                "activity_state": "点击",
                "activity_entry": entry
            ])
        }
        onOpenGameDetail?(entries[sender.tag].id, source)
    }

    private func buildDock() {
        dock.backgroundColor = .clear
        dock.layer.cornerRadius = 32
        dock.layer.shadowColor = UIColor.black.cgColor
        dock.layer.shadowOpacity = 0.07
        dock.layer.shadowRadius = 12
        dock.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(dock)
        dockWidthConstraint = dock.widthAnchor.constraint(equalToConstant: 311)
        dockHeightConstraint = dock.heightAnchor.constraint(equalToConstant: 64)
        NSLayoutConstraint.activate([
            dock.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            dockWidthConstraint!,
            dock.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: 2),
            dockHeightConstraint!
        ])
        dockGlass.layer.cornerRadius = 32
        dockGlass.clipsToBounds = true
        dockGlass.translatesAutoresizingMaskIntoConstraints = false
        dock.addSubview(dockGlass)
        NSLayoutConstraint.activate([
            dockGlass.topAnchor.constraint(equalTo: dock.topAnchor),
            dockGlass.bottomAnchor.constraint(equalTo: dock.bottomAnchor),
            dockGlass.leadingAnchor.constraint(equalTo: dock.leadingAnchor),
            dockGlass.trailingAnchor.constraint(equalTo: dock.trailingAnchor)
        ])
        tabBar.translatesAutoresizingMaskIntoConstraints = false
        dockGlass.contentView.addSubview(tabBar)
        tabBarLeadingConstraint = tabBar.leadingAnchor.constraint(
            equalTo: dockGlass.contentView.leadingAnchor,
            constant: 5
        )
        tabBarTrailingConstraint = tabBar.trailingAnchor.constraint(
            equalTo: dockGlass.contentView.trailingAnchor,
            constant: -5
        )
        NSLayoutConstraint.activate([
            tabBar.topAnchor.constraint(equalTo: dockGlass.contentView.topAnchor),
            tabBar.bottomAnchor.constraint(equalTo: dockGlass.contentView.bottomAnchor),
            tabBarLeadingConstraint!,
            tabBarTrailingConstraint!
        ])
        tabBar.configure(
            items: [
                .init(title: "心理测试", normalIcon: "tab_ic_psych_nor", selectedIcon: "tab_ic_psych_pre", fallback: "heart.fill", action: #selector(openPsych)),
                .init(title: "思维游戏", normalIcon: "tab_ic_game_nor", selectedIcon: "tab_ic_game_pre", fallback: "puzzlepiece.fill", action: #selector(goHome)),
                .init(title: "我的", normalIcon: "tab_ic_me_nor", selectedIcon: "tab_ic_me_pre", fallback: "face.smiling", action: #selector(openProfile))
            ],
            target: self,
            selectedIndex: 1
        )
    }

    @objc private func goHome() { scrollView.setContentOffset(.zero, animated: true) }
    @objc private func openPsych() { onOpenPsych?() }
    @objc private func openProfile() { onOpenProfile?() }
}

extension GamesHomeViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        entries.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "GameHomeCardCell",
            for: indexPath
        )
        cell.contentView.subviews.forEach { $0.removeFromSuperview() }

        let entry = entries[indexPath.item]
        let gameIndex = GameStyle.cardIndex(for: entry)
        let metrics = UIAdapter.metrics(for: view.bounds.size)
        let card = makeCard(
            title: entry.title,
            subtitle: Self.cardSubtitle(for: entry),
            symbol: cardSymbols[gameIndex % cardSymbols.count],
            coverURL: entry.coverURL,
            style: cardStyles[gameIndex % cardStyles.count],
            metrics: metrics
        )
        card.tag = indexPath.item
        card.addTarget(self, action: #selector(openCard(_:)), for: .touchUpInside)
        card.translatesAutoresizingMaskIntoConstraints = false
        cell.contentView.addSubview(card)
        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: cell.contentView.topAnchor),
            card.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor),
            card.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor)
        ])
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        gameItemSize(for: UIAdapter.metrics(for: view.bounds.size))
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        let metrics = UIAdapter.metrics(for: view.bounds.size)
        return UIEdgeInsets(top: 0, left: metrics.homeSideInset, bottom: 0, right: metrics.homeSideInset)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat {
        UIAdapter.metrics(for: view.bounds.size).w(13)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumLineSpacingForSectionAt section: Int
    ) -> CGFloat {
        UIAdapter.metrics(for: view.bounds.size).h(12)
    }
}

extension GamesHomeViewController: BannerCarouselViewDelegate {
    func bannerCarousel(_ view: BannerCarouselView, didSelect item: BannerItem, source: FileOpenSource?) {
        PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
            "activity_name": "思维游戏",
            "activity_state": "点击",
            "activity_entry": "banner图"
        ])
        onBannerTap?(item.destination, source)
    }
}
