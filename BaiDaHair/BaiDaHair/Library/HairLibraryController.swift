import SnapKit
import UIKit

final class HairLibraryController: HairFlowController {
  private let original: InputPhoto?
  private let favoritesOnly: Bool
  private let function: HairFunction
  private let remoteCategory: HairTemplateCategory?
  private var remoteCategories: [HairTemplateCategory] = []
  private var selectedCategory: HairTemplateCategory?
  private var loadingCategories = false
  private var loadingFavorites = false
  private var favoritesLoadFailed = false
  private var categoriesLoaded = false
  private var requestToken = UUID()
  private struct CachedCategory {
    let styles: [HairStyle]
    let page: Int
    let pages: Int
  }
  private var categoryCache: [Int: CachedCategory] = [:]
  private var remoteStyles: [HairStyle] = []
  private var loadingPage = false
  private var currentPage = 0
  private var pageCount = 0
  private var loadError: String?
  private var cards: [HairStyleCard] = []
  private weak var styleGrid: UIView?
  private var categoryRow: UIScrollView?
  init(original: InputPhoto? = nil, favoritesOnly: Bool = false, function: HairFunction = .style,
    remoteCategory: HairTemplateCategory? = nil) {
    self.original = original
    self.favoritesOnly = favoritesOnly
    self.function = function
    self.remoteCategory = remoteCategory
    selectedCategory = remoteCategory
    super.init(nibName: nil, bundle: nil)
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func viewDidLoad() {
    super.viewDidLoad()
    NotificationCenter.default.addObserver(self, selector: #selector(loadCatalogIfNeeded),
      name: .hairSDKReady, object: nil)
    loadCatalogIfNeeded()
  }

  @objc private func loadCatalogIfNeeded() {
    guard HairSDKService.shared.canRequestBusinessAPI else { return }
    if favoritesOnly {
      restoreFavoritesIfNeeded()
      return
    }
    if remoteCategory != nil {
      if currentPage == 0 { loadNextPage() }
    } else if !categoriesLoaded {
      loadCategories()
    }
  }

  private func restoreFavoritesIfNeeded() {
    let missing = HairFavoriteStore.shared.missingMainIDs
    guard !loadingFavorites, !missing.isEmpty else { return }
    loadingFavorites = true
    favoritesLoadFailed = false
    rebuild()
    Task { @MainActor [weak self] in
      guard let self else { return }
      for mainID in missing {
        do {
          let template = try await HairCraftAPI.shared.template(mainID: mainID)
          HairFavoriteStore.shared.remember(template, categoryName: "")
        } catch { self.favoritesLoadFailed = true }
      }
      self.favoritesLoadFailed = !HairFavoriteStore.shared.missingMainIDs.isEmpty
      self.loadingFavorites = false
      self.rebuild()
    }
  }

  private func loadCategories() {
    guard !loadingCategories, HairSDKService.shared.canRequestBusinessAPI else { return }
    loadingCategories = true
    loadError = nil
    rebuild()
    Task { @MainActor [weak self] in
      guard let self else { return }
      do {
        self.remoteCategories = try await HairCraftAPI.shared.categories(type: 6)
        self.categoriesLoaded = true
        self.loadingCategories = false
        if let first = self.remoteCategories.first {
          self.selectCategory(first)
        } else {
          self.loadError = "暂时没有发型分类，请稍后再试"
          self.rebuild()
        }
      } catch {
        self.loadingCategories = false
        self.loadError = "分类加载失败，请稍后重试"
        self.rebuild()
      }
    }
  }

  private func selectCategory(_ category: HairTemplateCategory) {
    if selectedCategory?.id == category.id, loadingPage || currentPage > 0 { return }
    requestToken = UUID()
    selectedCategory = category
    loadingPage = false
    loadError = nil
    if let cached = categoryCache[category.id] {
      remoteStyles = cached.styles
      currentPage = cached.page
      pageCount = cached.pages
      rebuild()
    } else {
      remoteStyles = []
      currentPage = 0
      pageCount = 0
      loadNextPage()
    }
  }

  private func loadNextPage() {
    guard let category = selectedCategory, !loadingPage,
      HairSDKService.shared.canRequestBusinessAPI,
      currentPage == 0 || currentPage < pageCount else { return }
    loadingPage = true
    loadError = nil
    rebuild()
    let token = requestToken
    let nextPage = currentPage + 1
    Task { @MainActor [weak self] in
      guard let self else { return }
      do {
        let page = try await HairCraftAPI.shared.templates(categoryID: category.id,
          pageNo: nextPage)
        guard self.requestToken == token else { return }
        self.remoteStyles += page.records.filter {
          $0.templateURL != nil && !$0.templateID.isEmpty
            && ($0.sourceType.isEmpty || $0.sourceType == "HS_IMAGE_CREATE")
        }.map { HairStyle.remote($0, categoryName: category.name) }
        self.currentPage = nextPage
        self.pageCount = page.pages
        self.categoryCache[category.id] = CachedCategory(styles: self.remoteStyles,
          page: self.currentPage, pages: self.pageCount)
      } catch {
        guard self.requestToken == token else { return }
        self.loadError = "模板加载失败，请稍后重试"
      }
      self.loadingPage = false
      self.rebuild()
    }
  }
  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    rebuild()
    if favoritesOnly { loadCatalogIfNeeded() }
  }
  override func rebuild() {
    let offset = categoryRow?.contentOffset ?? .zero
    super.rebuild()
    view.layoutIfNeeded()
    if let row = categoryRow {
      let maxX = max(0, row.contentSize.width - row.bounds.width)
      row.setContentOffset(CGPoint(x: min(max(0, offset.x), maxX), y: 0), animated: false)
    }
  }
  override func render() {
    cards = []
    styleGrid = nil
    pageTitle = remoteCategory?.name ?? (favoritesOnly ? "我的收藏" : function == .bangs ? "试刘海" : "挑选发型")
    if !favoritesOnly && remoteCategory == nil {
      let categories = remoteCategories.map { category in
        let button = hairButton(category.name) { [weak self] in
          self?.selectCategory(category)
        }
        button.configuration?.background.backgroundColor = selectedCategory?.id == category.id ? .hairMint : .white
        button.isSelected = selectedCategory?.id == category.id
        return button
      }
      if !categories.isEmpty {
        let row = hairScrollRow(categories)
        categoryRow = row
        row.snp.makeConstraints { $0.height.equalTo(46) }
        add(row)
      }
    }
    HairFavoriteStore.shared.remember(remoteStyles)
    let favorites = HairFavoriteStore.shared.ids
    let styles = favoritesOnly ? HairFavoriteStore.shared.styles : remoteStyles
    if styles.isEmpty {
      if !favoritesOnly {
        if loadError == nil && (loadingCategories || loadingPage || currentPage == 0) {
          let skeleton = HairTemplateSkeletonGrid()
          skeleton.snp.makeConstraints { $0.height.equalTo(skeleton.contentHeight(for: a.w(358))) }
          add(skeleton)
        } else {
          hint(loadError ?? "这个分类暂时没有模板")
          action("重新加载", primary: false) { [weak self] in
            guard let self else { return }
            if self.selectedCategory == nil { self.loadCategories() }
            else {
              self.currentPage = 0
              self.pageCount = 0
              self.loadNextPage()
            }
          }
        }
        return
      }
      if !favorites.isEmpty {
        if loadingFavorites || !favoritesLoadFailed {
          let skeleton = HairTemplateSkeletonGrid()
          skeleton.snp.makeConstraints { $0.height.equalTo(skeleton.contentHeight(for: a.w(358))) }
          add(skeleton)
        } else {
          let label = hairLabel("收藏暂时无法加载，请稍后再试", size: a.s(14), color: UIColor(hex: 0x7B8174))
          label.textAlignment = .center
          add(label)
        }
        return
      }
      empty("还没有收藏", detail: "找到喜欢的发型，点亮爱心", button: "去选发型") { [weak self] in
        self?.navigationController?.popToRootViewController(animated: true)
      }
      return
    }
    let grid = UIView()
    styleGrid = grid
    for style in styles {
      let card = HairStyleCard(style: style)
      card.onImageSizeChanged = { [weak self, weak card] in
        guard let self, let card, self.cards.contains(where: { $0 === card }) else { return }
        self.layoutCards()
      }
      card.favorite = favorites.contains(style.id)
      card.apply(a)
      card.onFavorite = { [weak self, weak card] _ in
        card?.favorite = HairFavoriteStore.shared.toggle(style)
        if self?.favoritesOnly == true { self?.rebuild() }
      }
      card.addAction(
        UIAction { [weak self] _ in
          guard let self else { return }
          self.push(HairPreviewController(
            style: style, function: self.function, original: self.original))
        }, for: .touchUpInside)
      grid.addSubview(card)
      cards.append(card)
    }
    add(grid)
    layoutCards()
    if !favoritesOnly {
      if !loadingPage && (loadError != nil || currentPage < pageCount) {
        action(loadError == nil ? "加载更多" : "重新加载", primary: false) { [weak self] in
          self?.loadNextPage()
        }
      }
    }
  }

  private func layoutCards() {
    guard let styleGrid else { return }
    let width = a.w(175)
    let spacing = a.w(8)
    let caption = max(a.h(50), a.font(16).lineHeight + 24)
    var heights: [CGFloat] = [0, 0]
    for card in cards {
      let column = heights[0] <= heights[1] ? 0 : 1
      let height = width * card.photoAspectRatio + caption
      card.snp.remakeConstraints {
        $0.leading.equalToSuperview().offset(CGFloat(column) * (width + spacing))
        $0.top.equalToSuperview().offset(heights[column])
        $0.width.equalTo(width)
        $0.height.equalTo(height)
      }
      heights[column] += height + spacing
    }
    styleGrid.snp.remakeConstraints { $0.height.equalTo(max(0, (heights.max() ?? 0) - spacing)) }
  }
}
