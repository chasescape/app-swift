//
//  PsychHomeViewController.swift
//  MindLab
//
//  Psychological-test Home — Figma-inspired banner, icon categories and hot tests.
//

import UIKit
import Combine
import BUAdSDK
import SnapKit

final class PsychHomeViewController: BaseViewController, HomeProfileDockProviding {
    var transitionDock: UIView { dock }
    var onBannerTap: ((BannerDestination, FileOpenSource?) -> Void)?
    var onOpenCategory: ((String?) -> Void)?
    var onOpenTestDetail: ((String, FileOpenSource?) -> Void)?
    var onOpenAllTests: (() -> Void)?
    var onOpenProfile: (() -> Void)?
    var onOpenGames: (() -> Void)?

    private let viewModel: PsychHomeViewModel
    private var cancellables = Set<AnyCancellable>()

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let bannerView = BannerCarouselView()
    private let sectionTitle = UILabel()
    private var sectionTitleContainer: UIView?
    private var recommendationsContainer: UIView?
    private final class FeedAdSlot {
        let placement: PAConfiguration.GMAdCode
        var pending: PAGMLoader?
        var active: PAGMLoader?
        var container: UIView?

        init(_ placement: PAConfiguration.GMAdCode) {
            self.placement = placement
        }
    }
    private let middleAd = FeedAdSlot(.infoflow_middle_main)
    private let bottomAd = FeedAdSlot(.infoflow_bottom_main)
    private var shouldRefreshFeedAds = true
    private var isHomeVisible = false
    private lazy var categoryCollection = makeCategoryCollection()
    private lazy var recommendCollection = makeRecommendCollection()
    private var recommendHeight: NSLayoutConstraint?
    private let skeletonView = HomeSkeletonView()
    private let dock = UIView()
    private let dockGlass = DockGlassEffect.makeView()
    private let tabBar = SlidingDockTabBar()
    private var bannerHeightConstraint: NSLayoutConstraint?
    private var categoryHeightConstraint: NSLayoutConstraint?
    private var scrollTopConstraint: NSLayoutConstraint?
    private var dockWidthConstraint: NSLayoutConstraint?
    private var dockHeightConstraint: NSLayoutConstraint?
    private var lastLayoutSize = CGSize.zero

    private var categories: [HomeCategoryItem] = []
    private var tests: [TestItem] = []
    private var selectedCategoryId = "all"
    private var animatedCardIds = Set<String>()
    private var hasRevealedContent = false

    private let coverTints: [UIColor] = [
        UIColor(hex: 0x58A7FF), UIColor(hex: 0x7863FF),
        UIColor(hex: 0x37D980), UIColor(hex: 0xFF9A3E)
    ]
    private let coverIcons = ["heart.fill", "checklist.checked", "heart.fill", "checklist.checked"]

    init(viewModel: PsychHomeViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        tabBar.select(index: 0, animated: false)
        bannerView.startAutoPlay()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        isHomeVisible = false
        if isMovingFromParent || navigationController?.topViewController !== self {
            shouldRefreshFeedAds = true
        }
        PAPageEntry.default().pa_homeWillDisappear(self)
        bannerView.stopAutoPlay()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        //每次进入重新加载广告
        isHomeVisible = true
        PAPageEntry.default().pa_homeDidAppear(self)
        if shouldRefreshFeedAds {
            shouldRefreshFeedAds = false
            refreshFeedAds()
        }
        PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
            "activity_name": "心理测试",
            "activity_state": "展示"
        ])
    }

    override func setupUI() {
        view.backgroundColor = .white
        navigationController?.setNavigationBarHidden(true, animated: false)

        scrollView.backgroundColor = .clear
        scrollView.isOpaque = false
        scrollView.contentInsetAdjustmentBehavior = .never
        contentStack.backgroundColor = .clear
        contentStack.isOpaque = false

        let backgroundView = AdaptiveHomeBackgroundView()
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundView)
        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        sectionTitle.font = UIFont(name: "PingFangSC-Semibold", size: 15) ?? .systemFont(ofSize: 15, weight: .semibold)
        sectionTitle.text = "热门测试"
        sectionTitle.textColor = .black

        bannerView.delegate = self
        bannerHeightConstraint = bannerView.heightAnchor.constraint(equalToConstant: 150)
        bannerHeightConstraint?.isActive = true
        categoryHeightConstraint = categoryCollection.heightAnchor.constraint(equalToConstant: 96)
        categoryHeightConstraint?.isActive = true

        let height = recommendCollection.heightAnchor.constraint(equalToConstant: 420)
        recommendHeight = height
        height.isActive = true

        contentStack.axis = .vertical
        contentStack.spacing = 18
        let sectionContainer = wrap(sectionTitle, insets: UIEdgeInsets(top: 2, left: 24, bottom: -2, right: 24))
        let listContainer = wrap(recommendCollection, insets: UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16))
        sectionTitleContainer = sectionContainer
        recommendationsContainer = listContainer
        [
            wrap(bannerView, insets: UIEdgeInsets(top: 20, left: 16, bottom: 0, right: 16)),
            categoryCollection,
            sectionContainer,
            listContainer
        ].forEach { contentStack.addArrangedSubview($0) }

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        scrollView.clipsToBounds = true
        let fillAvailableWidth = contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        fillAvailableWidth.priority = .defaultHigh
        scrollTopConstraint = scrollView.topAnchor.constraint(
            equalTo: view.safeAreaLayoutGuide.topAnchor,
            constant: 53
        )
        NSLayoutConstraint.activate([
            // 从安全区向下留出标题区域，避免把刘海/灵动岛高度算进设计间距。
            scrollTopConstraint!,
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentStack.centerXAnchor.constraint(equalTo: scrollView.frameLayoutGuide.centerXAnchor),
            // 给悬浮底栏预留额外的滚动空间，避免最后一排卡片被导航栏遮挡。
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -180),
            fillAvailableWidth,
            contentStack.widthAnchor.constraint(lessThanOrEqualToConstant: UIAdapter.maximumHomeContentWidth)
        ])

        skeletonView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(skeletonView)
        NSLayoutConstraint.activate([
            skeletonView.topAnchor.constraint(equalTo: view.topAnchor),
            skeletonView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            skeletonView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            skeletonView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        buildDock()
    }
    //刷新信息流广告
    private func refreshFeedAds() {
        loadFeedAd(in: middleAd)
        loadFeedAd(in: bottomAd)
    }
    //加载信息流广告
    private func loadFeedAd(in slot: FeedAdSlot) {
        let metrics = UIAdapter.metrics(for: view.bounds.size)
        let width = max(1, metrics.contentWidth - metrics.homeSideInset * 2)
        let adView = PACustomInfoflowView(frame: CGRect(x: 0, y: 0, width: width, height: 200))
        let loader = PAGMLoader(placementID: slot.placement.code, adType: .feed,
                               presentingController: self, feedContainer: adView)
        slot.pending = loader
        loader.onLoadSuccess = { [weak self, weak slot] loader in
            DispatchQueue.main.async {
                guard let self = self, let slot = slot, let loader = loader,
                      slot.pending === loader else { return }
                guard self.isHomeVisible,
                      let mediation = loader.loadedFeedAds?.first?.mediation,
                      !mediation.isExpressAd else {
                    if !self.isHomeVisible {
                        self.shouldRefreshFeedAds = true
                    }
                    slot.pending = nil
                    return
                }
                self.showFeedAd(loader, adView: adView, in: slot)
            }
        }
        loader.onLoadError = { [weak slot] loader, _ in
            DispatchQueue.main.async {
                guard let slot = slot, let loader = loader, slot.pending === loader else { return }
                slot.pending = nil
            }
        }
        loader.loadAd()
    }

    private func showFeedAd(_ loader: PAGMLoader, adView: PACustomInfoflowView, in slot: FeedAdSlot) {
        guard let sectionContainer = sectionTitleContainer,
              let listContainer = recommendationsContainer else { return }
        let metrics = UIAdapter.metrics(for: view.bounds.size)
        let wrapper = UIView()
        wrapper.backgroundColor = .clear
        wrapper.isOpaque = false
        wrapper.addSubview(adView)
        var height: Constraint?
        adView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(metrics.homeSideInset)
            height = make.height.equalTo(200).constraint
        }
        loader.onFeedHeightChange = { [weak height] value in
            height?.update(offset: value)
        }
        loader.onComplete = { [weak self, weak slot] loader in
            DispatchQueue.main.async {
                guard let self = self, let slot = slot, let loader = loader,
                      slot.active === loader else { return }
                self.removeFeedAd(in: slot)
            }
        }

        removeFeedAd(in: slot)
        slot.pending = nil
        slot.active = loader
        slot.container = wrapper
        let anchor = slot === middleAd ? sectionContainer : listContainer
        guard let anchorIndex = contentStack.arrangedSubviews.firstIndex(of: anchor) else { return }
        let index = slot === middleAd ? anchorIndex : anchorIndex + 1
        contentStack.insertArrangedSubview(wrapper, at: index)
        view.layoutIfNeeded()
        loader.showAd(from: self)
    }

    private func removeFeedAd(in slot: FeedAdSlot) {
        if let wrapper = slot.container {
            contentStack.removeArrangedSubview(wrapper)
            wrapper.removeFromSuperview()
        }
        slot.container = nil
        slot.active = nil
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard view.bounds.size != lastLayoutSize else { return }
        lastLayoutSize = view.bounds.size
        applyAdaptiveLayout()
    }

    override func bindViewModel() {
        viewModel.$viewState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self, !self.hasRevealedContent else { return }
                switch state {
                case .loaded, .empty, .failed:
                    self.hasRevealedContent = true
                    self.skeletonView.hideAnimated { [weak self] in self?.animateVisibleHomeCards() }
                default: break
                }
            }
            .store(in: &cancellables)

        viewModel.$banners
            .receive(on: DispatchQueue.main)
            .sink { [weak self] items in self?.bannerView.configure(items: items) }
            .store(in: &cancellables)

        viewModel.$categories
            .combineLatest(viewModel.$selectedCategoryId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] cats, selected in
                self?.categories = cats
                self?.selectedCategoryId = selected
                self?.categoryCollection.reloadData()
            }
            .store(in: &cancellables)

        viewModel.$recommended
            .receive(on: DispatchQueue.main)
            .sink { [weak self] list in
                self?.tests = list
                self?.recommendCollection.reloadData()
                self?.updateRecommendHeight()
            }
            .store(in: &cancellables)

        Task { await viewModel.load() }
    }

    private func updateRecommendHeight() {
        let metrics = UIAdapter.metrics(for: view.bounds.size)
        // 使用即将生效的窗口宽度计算，避免横竖屏切换时拿到上一帧的 collection bounds。
        let collectionWidth = metrics.contentWidth - metrics.homeSideInset * 2
        let columns = metrics.recommendationColumns
        let spacing = metrics.w(8)
        let itemWidth = floor(
            (collectionWidth - CGFloat(columns - 1) * spacing) / CGFloat(columns)
        )
        let itemHeight = min(max(itemWidth * (207.0 / 167.5), metrics.h(190)), 268)
        let rows = ceil(Double(max(tests.count, 1)) / Double(columns))
        let newHeight = CGFloat(rows) * itemHeight + CGFloat(max(rows - 1, 0)) * metrics.h(12)
        if abs((recommendHeight?.constant ?? 0) - newHeight) > 0.5 {
            recommendHeight?.constant = newHeight
        }
    }

    private func applyAdaptiveLayout() {
        let metrics = UIAdapter.metrics(for: view.bounds.size)
        contentStack.spacing = metrics.h(18)
        // iPad 的标题改为独立绘制，需要给标题和下划线留出完整呼吸空间。
        scrollTopConstraint?.constant = metrics.usesRegularWidth ? metrics.h(96) : metrics.h(53)

        let bannerWidth = max(metrics.contentWidth - metrics.homeSideInset * 2, 1)
        bannerHeightConstraint?.constant = min(max(bannerWidth * (150.0 / 343.0), metrics.h(150)), 280)
        categoryHeightConstraint?.constant = metrics.s(96)

        dockWidthConstraint?.constant = metrics.dockWidth
        dockHeightConstraint?.constant = metrics.dockHeight
        let dockRadius = metrics.dockHeight / 2
        dock.layer.cornerRadius = dockRadius
        dockGlass.layer.cornerRadius = dockRadius

        if let layout = categoryCollection.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.minimumLineSpacing = metrics.w(8)
        }
        if let layout = recommendCollection.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.minimumInteritemSpacing = metrics.w(8)
            layout.minimumLineSpacing = metrics.h(12)
        }
        categoryCollection.collectionViewLayout.invalidateLayout()
        recommendCollection.collectionViewLayout.invalidateLayout()
        updateRecommendHeight()
    }

    private func animateVisibleHomeCards() {
        view.layoutIfNeeded()
        let collections = [categoryCollection, recommendCollection]
        for collection in collections {
            for indexPath in collection.indexPathsForVisibleItems.sorted() {
                guard let cell = collection.cellForItem(at: indexPath) else { continue }
                let id = collection.tag == 1 ? "category-\(categories[indexPath.item].id)" : "test-\(tests[indexPath.item].id)"
                guard animatedCardIds.insert(id).inserted else { continue }
                AppInteractionFeedback.animateCardEntrance(cell, index: indexPath.item)
            }
        }
    }

    private func makeCategoryCollection() -> UICollectionView {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        // 一屏完整展示四项，并露出第五项的一部分作为横滑提示。
        layout.itemSize = CGSize(width: 76, height: 88)
        layout.minimumLineSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 8, left: 16, bottom: 0, right: 16)
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.showsHorizontalScrollIndicator = false
        cv.backgroundColor = .clear
        cv.dataSource = self
        cv.delegate = self
        cv.register(CategoryIconCell.self, forCellWithReuseIdentifier: CategoryIconCell.reuseId)
        cv.tag = 1
        return cv
    }

    private func makeRecommendCollection() -> UICollectionView {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 12
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.isScrollEnabled = false
        cv.backgroundColor = .clear
        cv.dataSource = self
        cv.delegate = self
        cv.register(RecommendCardCell.self, forCellWithReuseIdentifier: RecommendCardCell.reuseId)
        cv.tag = 2
        return cv
    }

    private func wrap(_ view: UIView, insets: UIEdgeInsets) -> UIView {
        let container = UIView()
        container.backgroundColor = .clear
        container.isOpaque = false
        let metrics = UIAdapter.metrics(for: self.view.bounds.size)
        let adaptiveInsets = UIEdgeInsets(
            top: metrics.h(insets.top),
            left: insets.left == 16 ? metrics.homeSideInset : metrics.w(insets.left),
            bottom: metrics.h(insets.bottom),
            right: insets.right == 16 ? metrics.homeSideInset : metrics.w(insets.right)
        )
        view.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(view)
        NSLayoutConstraint.activate([
            view.topAnchor.constraint(equalTo: container.topAnchor, constant: adaptiveInsets.top),
            view.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: adaptiveInsets.left),
            view.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -adaptiveInsets.right),
            view.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -adaptiveInsets.bottom)
        ])
        return container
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
        NSLayoutConstraint.activate([
            tabBar.topAnchor.constraint(equalTo: dockGlass.contentView.topAnchor),
            tabBar.bottomAnchor.constraint(equalTo: dockGlass.contentView.bottomAnchor),
            tabBar.leadingAnchor.constraint(equalTo: dockGlass.contentView.leadingAnchor, constant: 5),
            tabBar.trailingAnchor.constraint(equalTo: dockGlass.contentView.trailingAnchor, constant: -5)
        ])
        tabBar.configure(
            items: [
                .init(title: "心理测试", normalIcon: "tab_ic_psych_nor", selectedIcon: "tab_ic_psych_pre", fallback: "heart.fill", action: #selector(goHome)),
                .init(title: "思维游戏", normalIcon: "tab_ic_game_nor", selectedIcon: "tab_ic_game_pre", fallback: "puzzlepiece.fill", action: #selector(openGames)),
                .init(title: "我的", normalIcon: "tab_ic_me_nor", selectedIcon: "tab_ic_me_pre", fallback: "face.smiling", action: #selector(openProfile))
            ],
            target: self
        )
    }

    @objc private func goHome() { scrollView.setContentOffset(.zero, animated: true) }
    @objc private func openGames() { onOpenGames?() }
    @objc private func openProfile() { onOpenProfile?() }

}

extension PsychHomeViewController: BannerCarouselViewDelegate {
    func bannerCarousel(_ view: BannerCarouselView, didSelect item: BannerItem, source: FileOpenSource?) {
        PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
            "activity_name": "心理测试",
            "activity_state": "点击",
            "activity_entry": "banner图"
        ])
        onBannerTap?(item.destination, source)
    }
}

extension PsychHomeViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        collectionView.tag == 1 ? categories.count : tests.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView.tag == 1 {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CategoryIconCell.reuseId, for: indexPath) as! CategoryIconCell
            let item = categories[indexPath.item]
            cell.configure(imageName: Self.imageName(for: item), selected: item.id == selectedCategoryId)
            return cell
        }
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: RecommendCardCell.reuseId, for: indexPath) as! RecommendCardCell
        let test = tests[indexPath.item]
        let backgrounds = ["img_index_bg_test_blue", "img_index_bg_test_purple", "img_index_bg_test_green", "img_index_bg_test_orange"]
        let artworks = ["img_index_ic_test_01", "img_index_ic_test_02", "img_index_ic_test_01", "img_index_ic_test_02"]
        cell.configure(
            title: test.title,
            backgroundImageName: backgrounds[indexPath.item % 4],
            artworkImageName: artworks[indexPath.item % 4],
            remoteCoverURL: test.homePageImageURL,
            testedCount: test.testedCount,
            cropsRemoteCoverToRightHalf: false
        )
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let metrics = UIAdapter.metrics(for: view.bounds.size)
        if collectionView.tag == 1 {
            return CGSize(width: metrics.s(76), height: metrics.s(88))
        }
        let columns = metrics.recommendationColumns
        let spacing = metrics.w(8)
        let width = floor(
            (collectionView.bounds.width - CGFloat(columns - 1) * spacing) / CGFloat(columns)
        )
        let height = min(max(width * (207.0 / 167.5), metrics.h(190)), 268)
        return CGSize(width: width, height: height)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        guard collectionView.tag == 1 else { return .zero }
        let metrics = UIAdapter.metrics(for: view.bounds.size)
        return UIEdgeInsets(top: metrics.h(8), left: metrics.homeSideInset, bottom: 0, right: metrics.homeSideInset)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        AppInteractionFeedback.selection()
        if collectionView.tag == 1 {
            let category = categories[indexPath.item]
            if ["自我探索", "情感", "人际", "职业", "其他"].contains(category.name) {
                PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
                    "activity_name": "心理测试",
                    "activity_state": "点击",
                    "activity_entry": category.name
                ])
            }
            let id = category.id
            onOpenCategory?(id)
            return
        }
        PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
            "activity_name": "心理测试",
            "activity_state": "点击",
            "activity_entry": "热门测试"
        ])
        if let cell = collectionView.cellForItem(at: indexPath) {
            AppInteractionFeedback.setPressed(false, view: cell)
            cell.layer.removeAllAnimations()
            cell.transform = .identity
            cell.alpha = 1
            onOpenTestDetail?(tests[indexPath.item].id, FileOpenSource.capture(cell.contentView, hiddenView: cell))
        } else {
            onOpenTestDetail?(tests[indexPath.item].id, nil)
        }
    }

    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        guard hasRevealedContent else { return }
        let id = collectionView.tag == 1 ? "category-\(categories[indexPath.item].id)" : "test-\(tests[indexPath.item].id)"
        guard animatedCardIds.insert(id).inserted else { return }
        AppInteractionFeedback.animateCardEntrance(cell, index: indexPath.item)
    }

    func collectionView(_ collectionView: UICollectionView, didHighlightItemAt indexPath: IndexPath) {
        if let cell = collectionView.cellForItem(at: indexPath) {
            AppInteractionFeedback.setPressed(true, view: cell)
        }
    }

    func collectionView(_ collectionView: UICollectionView, didUnhighlightItemAt indexPath: IndexPath) {
        if let cell = collectionView.cellForItem(at: indexPath) {
            AppInteractionFeedback.setPressed(false, view: cell)
        }
    }

    private static func imageName(for category: HomeCategoryItem) -> String {
        let name = category.name.trimmingCharacters(in: .whitespacesAndNewlines)
        if name.contains("情感") { return "HomeCategoryEmotion" }
        if name.contains("人际") { return "HomeCategoryInterpersonal" }
        if name.contains("职业") { return "HomeCategoryWork" }
        if name.contains("其他") { return "HomeCategoryOther" }
        return "HomeCategorySelf"
    }
}
