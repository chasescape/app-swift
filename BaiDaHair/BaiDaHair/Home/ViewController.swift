import SnapKit
import UIKit
import SafariServices

final class ViewController: UIViewController {
  var showsFloatingTabs = true
  private let background = designImage("imgBg")
  private let header = UIView()
  private let logo = designImage("imgRectangle279335958")
  private let settings = UIButton(type: .custom)
  private let membership = UIButton(type: .custom)
  private let scroll = HairDirectionalScrollView(axis: .vertical)
  private let content = UIView()
  private let banners = UIScrollView()
  private let bannerSkeleton = HairSkeletonView()
  private var bannerButtons: [UIButton] = []
  private var loadingBanners = false
  private var bannersLoaded = false
  private var openingBanner = false
  private let features = UIStackView()
  private var featureButtons: [UIButton] = []
  private var featureCategories: [HairTemplateCategory] = []
  private var loadingFeatureCategories = false
  private let categoryScroll = UIScrollView()
  private let categories = UIStackView()
  private let categorySkeleton = UIStackView()
  private var categoriesResolved = false
  private var categoryButtons: [UIButton] = []
  private let templateStatus = UILabel()
  private let grid = UIView()
  private let templateSkeleton = HairTemplateSkeletonGrid()
  private var showingTemplateSkeleton = true
  private var cards: [HairStyleCard] = []
  private let tabBar = UIVisualEffectView(
    effect: UIBlurEffect(style: .systemUltraThinMaterialLight))
  private let tabStack = UIStackView()
  private let homeTab = UIButton(type: .custom)
  private let worksTab = UIButton(type: .custom)
  private var lastSize = CGSize.zero
  private var lastInsets = UIEdgeInsets.zero
  private var selectedCategory = ""
  private var remoteCategories: [HairTemplateCategory] = []
  private var remoteStyles: [HairStyle] = []
  private var selectedCategoryID: Int?
  private var loadingCategories = false
  private var loadingPage = false
  private var remotePage = 0
  private var remotePageCount = 0
  private struct CachedCategory {
    let styles: [HairStyle]
    let page: Int
    let pages: Int
  }
  private var categoryCache: [Int: CachedCategory] = [:]
  private var requestToken = UUID()
  private var favorites: Set<Int> = []
  private var applyingLayout = false

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .hairBackground
    [background, header, scroll, tabBar].forEach(view.addSubview)
    tabBar.isHidden = !showsFloatingTabs
    logo.image = logo.image?.withRenderingMode(.alwaysTemplate)
    logo.tintColor = .black
    [logo, settings, membership].forEach(header.addSubview)
    settings.setImage(UIImage(named: "imgIconlyLightSetting"), for: .normal)
    membership.setImage(UIImage(named: "imgFrame2147228787"), for: .normal)
    settings.accessibilityLabel = "设置"
    membership.accessibilityLabel = "VIP 会员"
    settings.addAction(
      UIAction { [weak self] _ in
        self?.navigationController?.pushViewController(HairSettingsController(), animated: true)
      }, for: .touchUpInside)
    membership.addAction(
      UIAction { [weak self] _ in self?.showMembershipUnavailable() },
      for: .touchUpInside)
    scroll.contentInsetAdjustmentBehavior = .never
    scroll.showsVerticalScrollIndicator = false
    scroll.delegate = self
    scroll.addSubview(content)
    [banners, features, categoryScroll, categorySkeleton, templateStatus, grid].forEach(content.addSubview)
    banners.addSubview(bannerSkeleton)
    grid.addSubview(templateSkeleton)
    categorySkeleton.axis = .horizontal
    categorySkeleton.distribution = .fillEqually
    categorySkeleton.isUserInteractionEnabled = false
    categorySkeleton.accessibilityElementsHidden = true
    for _ in 0..<4 { categorySkeleton.addArrangedSubview(HairSkeletonView()) }
    templateStatus.textColor = UIColor(hex: 0x888888)
    templateStatus.textAlignment = .center
    templateStatus.font = .systemFont(ofSize: 13)
    templateStatus.isHidden = true
    banners.showsHorizontalScrollIndicator = false
    banners.decelerationRate = .fast
    banners.isHidden = false
    features.axis = .horizontal
    features.distribution = .fillEqually
    for (title, iconName) in [
      ("试刘海", "homeQuickBangs"),
      ("换发色", "homeQuickColor"),
      ("长头发", "homeQuickLength"),
      ("发型对比", "homeQuickComparison"),
    ] {
      let button = UIButton(type: .custom)
      button.backgroundColor = .white
      button.setTitle(title, for: .normal)
      button.setTitleColor(.hairInk, for: .normal)
      button.titleLabel?.adjustsFontForContentSizeCategory = true
      let icon = UIImageView(image: UIImage(named: iconName))
      icon.contentMode = .scaleAspectFit
      icon.tag = 101
      icon.isUserInteractionEnabled = false
      button.addSubview(icon)
      button.addAction(
        UIAction { [weak self] _ in
          guard let self else { return }
          let controller: UIViewController
          if title == "发型对比" {
            guard let category = self.featureCategories.first(where: { $0.hasTag("hair_compare") }) else {
              self.loadFeatureCategories()
              self.showInfo(title: "暂时无法打开", message: "发型对比暂不可用，请稍后再试。")
              return
            }
            #if DEBUG
              NSLog("[HairFeatures] open hair_compare categoryId=%d", category.id)
            #endif
            controller = HairWorksController(selection: true)
          } else {
            guard let category = self.featureCategories.first(where: { $0.name == title }) else {
              self.loadFeatureCategories()
              self.showInfo(title: "暂时无法打开", message: "正在读取功能分类，请稍后再试。")
              return
            }
            let function: HairFunction = title == "试刘海" ? .bangs
              : title == "换发色" ? .color : .volume
            // Only bangs uses a template library. Color and length keep their
            // dedicated editors and submit the selected effect to the create API.
            if function == .bangs {
              controller = HairLibraryController(function: function, remoteCategory: category)
            } else {
              controller = HairOptionsController(mode: function)
            }
          }
          self.navigationController?.pushViewController(controller, animated: true)
        }, for: .touchUpInside)
      features.addArrangedSubview(button)
      featureButtons.append(button)
    }
    categoryScroll.showsHorizontalScrollIndicator = false
    categoryScroll.isHidden = true
    categoryScroll.addSubview(categories)
    categories.axis = .horizontal
    tabBar.clipsToBounds = true
    tabBar.contentView.addSubview(tabStack)
    tabStack.axis = .horizontal
    tabStack.distribution = .fillEqually
    for (button, title, image) in [
      (homeTab, "发型", "imgFrame2147228781"), (worksTab, "作品", "imgFrame2147228785"),
    ] {
      button.setTitle("  " + title, for: .normal)
      button.setImage(UIImage(named: image), for: .normal)
      tabStack.addArrangedSubview(button)
    }
    homeTab.backgroundColor = .hairMint
    worksTab.backgroundColor = UIColor(hex: 0xF5F5F5)
    homeTab.setTitleColor(.hairInk, for: .normal)
    worksTab.setTitleColor(UIColor(hex: 0xBBBBBB), for: .normal)
    worksTab.addAction(
      UIAction { [weak self] _ in
        if let root = self?.navigationController?.viewControllers.first as? HairRootController {
          root.showPage(1, animated: true)
        } else {
          self?.navigationController?.pushViewController(HairWorksController(), animated: true)
        }
      }, for: .touchUpInside)
    favorites = HairFavoriteStore.shared.ids
    rebuildCards()
    NotificationCenter.default.addObserver(
      self, selector: #selector(favoritesChanged), name: .hairFavoritesChanged, object: nil)
    NotificationCenter.default.addObserver(
      self, selector: #selector(contentSizeChanged),
      name: UIContentSizeCategory.didChangeNotification, object: nil)
    NotificationCenter.default.addObserver(
      self, selector: #selector(sdkReady), name: .hairSDKReady, object: nil)
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    if HairSDKService.shared.canRequestBusinessAPI {
      loadCategories()
      loadBanners()
      loadFeatureCategories()
    } else if remoteCategories.isEmpty {
      setTemplateLoading()
    }
  }

  @objc private func sdkReady() {
    loadCategories()
    loadBanners()
    loadFeatureCategories()
  }

  private func loadFeatureCategories() {
    guard !loadingFeatureCategories, featureCategories.isEmpty,
      HairSDKService.shared.canRequestBusinessAPI else { return }
    loadingFeatureCategories = true
    Task { @MainActor [weak self] in
      guard let self else { return }
      defer { self.loadingFeatureCategories = false }
      do {
        self.featureCategories = try await HairCraftAPI.shared.categories(type: 24)
        if let category = self.featureCategories.first(where: { $0.hasTag("hair_compare") }),
          let button = self.featureButtons.last {
          button.setTitle(category.name, for: .normal)
          if let url = category.beforeIconURL, let icon = button.viewWithTag(101) as? UIImageView {
            HairRemoteImageLoader.load(url) { [weak icon] image in
              if let image { icon?.image = image }
            }
          }
        }
        #if DEBUG
          NSLog("[HairFeatures] type=24 categories=%@",
            self.featureCategories.map { "\($0.id):\($0.name)" }.joined(separator: ","))
        #endif
      } catch {
        #if DEBUG
          NSLog("[HairFeatures] load failed: %@", String(reflecting: error))
        #endif
      }
    }
  }

  private func loadBanners() {
    guard !loadingBanners, !bannersLoaded,
      HairSDKService.shared.canRequestBusinessAPI else { return }
    loadingBanners = true
    bannerSkeleton.isHidden = false
    banners.isHidden = false
    applyLayout()
    Task { @MainActor [weak self] in
      guard let self else { return }
      defer { self.loadingBanners = false }
      do {
        let items = try await HairCraftAPI.shared.banners()
        self.bannersLoaded = true
        self.bannerSkeleton.isHidden = true
        self.bannerButtons.forEach { $0.removeFromSuperview() }
        self.bannerButtons = items.map { item in
          let button = UIButton(type: .custom)
          button.clipsToBounds = true
          button.backgroundColor = .hairMint
          button.accessibilityLabel = item.title.isEmpty ? "活动推荐" : item.title
          let image = UIImageView()
          image.contentMode = .scaleAspectFill
          image.isUserInteractionEnabled = false
          button.addSubview(image)
          image.snp.makeConstraints { $0.edges.equalToSuperview() }
          let skeleton = HairSkeletonView()
          button.addSubview(skeleton)
          skeleton.snp.makeConstraints { $0.edges.equalToSuperview() }
          HairRemoteImageLoader.load(item.imageURL) { [weak image, weak skeleton] loaded in
            skeleton?.isAnimating = false
            guard let image, let loaded else { return }
            UIView.transition(with: image, duration: UIAccessibility.isReduceMotionEnabled ? 0 : 0.25,
              options: .transitionCrossDissolve) { image.image = loaded }
            skeleton?.removeFromSuperview()
          }
          button.addAction(UIAction { [weak self] _ in self?.openBanner(item) }, for: .touchUpInside)
          self.banners.addSubview(button)
          return button
        }
        self.banners.isHidden = items.isEmpty
        self.applyLayout()
      } catch {
        self.bannerSkeleton.isHidden = true
        self.banners.isHidden = self.bannerButtons.isEmpty
        self.applyLayout()
        #if DEBUG
          NSLog("[HairBanner] load failed: %@", String(reflecting: error))
        #endif
      }
    }
  }

  private func selectCategory(_ item: HairTemplateCategory) {
    // Re-tapping the current category must not clear its images or restart loading.
    if selectedCategoryID == item.id, loadingPage || remotePage > 0 { return }
    let categoryOffset = categoryScroll.contentOffset
    let feedOffset = scroll.contentOffset
    UIView.performWithoutAnimation {
      updateCategory(item)
      view.layoutIfNeeded()
      restoreCategoryOffset(categoryOffset)
      scroll.setContentOffset(feedOffset, animated: false)
    }
  }

  private func updateCategory(_ item: HairTemplateCategory) {
    selectedCategory = item.name
    selectedCategoryID = item.id
    remoteStyles = []
    remotePage = 0
    remotePageCount = 0
    loadingPage = false
    requestToken = UUID()
    if let cached = categoryCache[item.id] {
      remoteStyles = cached.styles
      remotePage = cached.page
      remotePageCount = cached.pages
      rebuildCards()
      setTemplateStatus(cached.styles.isEmpty ? "这个分类暂时没有图片" : nil, animated: false)
      return
    }
    rebuildCards()
    setTemplateLoading()
    loadNextPage()
    applyLayout()
  }

  private func openBanner(_ item: HairBannerItem) {
    guard !openingBanner else { return }
    switch item.jumpType {
    case 1, 7:
      guard let id = Int(item.jumpID) else {
        showInfo(title: "暂时无法打开", message: "该活动的分类信息暂不可用。")
        return
      }
      let category: HairTemplateCategory
      if let existing = remoteCategories.first(where: { $0.id == id }) {
        category = existing
      } else {
        category = HairTemplateCategory(id: id, name: item.title.isEmpty ? "活动发型" : item.title,
          beforeIconURL: nil, afterIconURL: nil, backgroundURL: nil, tags: "")
        remoteCategories.append(category)
        setCategoryButtons(remoteCategories)
      }
      selectCategory(category)
      view.layoutIfNeeded()
      if let index = remoteCategories.firstIndex(where: { $0.id == id }) {
        categoryScroll.scrollRectToVisible(categoryButtons[index].frame.insetBy(dx: -16, dy: 0), animated: true)
      }
      scroll.setContentOffset(CGPoint(x: 0, y: max(0, categoryScroll.frame.minY - 12)), animated: true)
    case 5:
      guard let id = Int(item.jumpID) else {
        showInfo(title: "暂时无法打开", message: "该活动的模板信息暂不可用。")
        return
      }
      openingBanner = true
      Task { @MainActor [weak self] in
        guard let self else { return }
        defer { self.openingBanner = false }
        do {
          let template = try await HairCraftAPI.shared.template(mainID: id)
          guard template.templateURL != nil, !template.templateID.isEmpty else {
            throw HairCraftAPIError.invalidResponse
          }
          guard let top = self.navigationController?.topViewController,
            top === self || top === self.parent,
            !self.view.accessibilityElementsHidden else { return }
          self.openStyle(.remote(template, categoryName: item.title))
        } catch {
          self.showInfo(title: "暂时无法打开", message: "活动模板加载失败，请稍后重试。")
        }
      }
    case 2:
      guard let url = URL(string: item.jumpID),
        ["https", "http"].contains(url.scheme?.lowercased() ?? ""), url.host != nil else {
        showInfo(title: "暂时无法打开", message: "该活动暂不支持此跳转方式。")
        return
      }
      present(SFSafariViewController(url: url), animated: true)
    default:
      showInfo(title: "活动即将上线", message: "该活动暂未开放，敬请期待。")
    }
  }

  private func setCategoryButtons(_ items: [HairTemplateCategory]) {
    categoryButtons.forEach { categories.removeArrangedSubview($0); $0.removeFromSuperview() }
    categoryButtons.removeAll()
    categoryScroll.isHidden = items.isEmpty
    for item in items {
      let button = UIButton(type: .custom)
      button.setTitle(item.name, for: .normal)
      button.addAction(
        UIAction { [weak self] _ in
          guard let self else { return }
          self.selectCategory(item)
        }, for: .touchUpInside)
      categories.addArrangedSubview(button)
      categoryButtons.append(button)
    }
  }

  private func setTemplateStatus(_ message: String?, animated: Bool = true) {
    showingTemplateSkeleton = false
    UIView.transition(with: grid, duration: !animated || UIAccessibility.isReduceMotionEnabled ? 0 : 0.2,
      options: [.transitionCrossDissolve, .allowAnimatedContent]) {
      self.templateSkeleton.isHidden = true
    }
    templateStatus.text = message
    templateStatus.isHidden = message == nil
    applyLayout()
  }

  private func setTemplateLoading() {
    showingTemplateSkeleton = true
    templateStatus.text = nil
    templateStatus.isHidden = true
    templateSkeleton.isHidden = false
    applyLayout()
  }

  private func loadCategories() {
    guard !loadingCategories, remoteCategories.isEmpty,
      HairSDKService.shared.canRequestBusinessAPI else { return }
    loadingCategories = true
    categoriesResolved = false
    rebuildCards()
    setTemplateLoading()
    Task { @MainActor [weak self] in
      guard let self else { return }
      do {
        let categories = try await HairCraftAPI.shared.categories()
        self.categoriesResolved = true
        guard !categories.isEmpty else {
          self.setTemplateStatus("暂无发型分类，请稍后重试")
          self.loadingCategories = false
          return
        }
        self.remoteCategories = categories
        self.selectedCategoryID = categories[0].id
        self.selectedCategory = categories[0].name
        self.setCategoryButtons(categories)
        self.rebuildCards()
        self.setTemplateLoading()
        self.loadNextPage()
      } catch {
        self.categoriesResolved = true
        #if DEBUG
          NSLog("[HairCatalog] 分类接口失败：%@", String(reflecting: error))
        #endif
        self.setTemplateStatus("暂时无法加载，稍后再来看看")
      }
      self.loadingCategories = false
    }
  }

  private func loadNextPage() {
    guard !loadingPage, let categoryID = selectedCategoryID,
      remotePage == 0 || remotePage < remotePageCount else { return }
    loadingPage = true
    let token = requestToken
    let nextPage = remotePage + 1
    Task { @MainActor [weak self] in
      guard let self else { return }
      do {
        let page = try await HairCraftAPI.shared.templates(categoryID: categoryID, pageNo: nextPage)
        guard self.requestToken == token else { return }
        let categoryName = self.selectedCategory
        self.remoteStyles += page.records.filter {
          $0.templateURL != nil && !$0.templateID.isEmpty
            && ($0.sourceType.isEmpty || $0.sourceType == "HS_IMAGE_CREATE")
        }.map {
          HairStyle.remote($0, categoryName: categoryName)
        }
        self.remotePage = nextPage
        self.remotePageCount = page.pages
        self.categoryCache[categoryID] = CachedCategory(styles: self.remoteStyles,
          page: self.remotePage, pages: self.remotePageCount)
        self.rebuildCards()
        self.setTemplateStatus(self.remoteStyles.isEmpty ? "这个分类暂时没有图片" : nil)
      } catch {
        guard self.requestToken == token else { return }
        self.setTemplateStatus("暂时无法加载，稍后再来看看")
      }
      if self.requestToken == token { self.loadingPage = false }
    }
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    guard view.bounds.size != lastSize || view.safeAreaInsets != lastInsets else { return }
    lastSize = view.bounds.size
    lastInsets = view.safeAreaInsets
    applyLayout()
  }
  @objc private func favoritesChanged() {
    favorites = HairFavoriteStore.shared.ids
    cards.forEach { $0.favorite = favorites.contains($0.style.id) }
  }
  @objc private func contentSizeChanged() { applyLayout() }

  private func rebuildCards() {
    HairFavoriteStore.shared.remember(remoteStyles)
    cards.forEach { $0.removeFromSuperview() }
    cards = remoteStyles.map { style in
      let card = HairStyleCard(style: style)
      card.onImageSizeChanged = { [weak self, weak card] in
        guard let self, let card, self.cards.contains(where: { $0 === card }) else { return }
        self.applyLayout()
      }
      card.favorite = favorites.contains(style.id)
      card.onFavorite = { [weak self, weak card] _ in
        guard let self else { return }
        card?.favorite = HairFavoriteStore.shared.toggle(style)
        self.favorites = HairFavoriteStore.shared.ids
      }
      card.addAction(UIAction { [weak self] _ in self?.openStyle(style) }, for: .touchUpInside)
      grid.addSubview(card)
      return card
    }
  }

  private func applyLayout() {
    guard !applyingLayout, view.bounds.width > 0 else { return }
    applyingLayout = true
    defer { applyingLayout = false }
    let categoryOffset = categoryScroll.contentOffset
    let feedOffset = scroll.contentOffset
    UIView.performWithoutAnimation {
      layoutContent()
      view.layoutIfNeeded()
      restoreCategoryOffset(categoryOffset)
      scroll.setContentOffset(feedOffset, animated: false)
    }
  }

  private func restoreCategoryOffset(_ offset: CGPoint) {
    let maxX = max(0, categoryScroll.contentSize.width - categoryScroll.bounds.width)
    categoryScroll.setContentOffset(CGPoint(x: min(max(0, offset.x), maxX), y: 0), animated: false)
  }

  private func layoutContent() {
    let a = UIAdapter(size: view.bounds.size, safeArea: view.safeAreaInsets)
    background.snp.remakeConstraints { make in
      make.top.leading.trailing.equalToSuperview()
      make.height.equalTo(a.w(339))
    }
    header.snp.remakeConstraints { make in
      make.top.equalTo(view.safeAreaLayoutGuide)
      make.leading.trailing.equalToSuperview()
      make.height.equalTo(a.h(54))
    }
    logo.snp.remakeConstraints { make in
      make.leading.equalToSuperview().offset(a.w(16))
      make.centerY.equalToSuperview()
      make.width.equalTo(a.s(100))
      make.height.equalTo(a.s(36))
    }
    settings.snp.remakeConstraints { make in
      make.trailing.equalToSuperview().inset(a.w(10))
      make.centerY.equalToSuperview()
      make.size.equalTo(max(44, a.s(44)))
    }
    settings.imageEdgeInsets = UIEdgeInsets(top: 6, left: 6, bottom: 6, right: 6)
    membership.snp.remakeConstraints { make in
      make.trailing.equalTo(settings.snp.leading)
      make.centerY.equalToSuperview()
      make.size.equalTo(max(44, a.s(44)))
    }
    scroll.snp.remakeConstraints { make in
      make.top.equalTo(header.snp.bottom).offset(a.h(3))
      make.leading.trailing.bottom.equalToSuperview()
    }
    scroll.contentInset.bottom = a.h(90) + view.safeAreaInsets.bottom
    content.snp.remakeConstraints { make in
      make.edges.equalTo(scroll.contentLayoutGuide)
      make.width.equalTo(scroll.frameLayoutGuide)
    }
    banners.snp.remakeConstraints { make in
      make.top.leading.trailing.equalToSuperview()
      make.height.equalTo(bannerButtons.isEmpty && bannerSkeleton.isHidden ? 0 : a.w(210))
    }
    bannerSkeleton.layer.cornerRadius = a.s(32)
    bannerSkeleton.snp.remakeConstraints {
      $0.leading.equalTo(banners.frameLayoutGuide).offset(a.w(16))
      $0.top.bottom.equalTo(banners.frameLayoutGuide)
      $0.width.equalTo(a.w(320))
    }
    for (index, button) in bannerButtons.enumerated() {
      button.layer.cornerRadius = a.s(32)
      button.snp.remakeConstraints { make in
        make.leading.equalTo(banners.contentLayoutGuide).offset(a.w(16 + CGFloat(index) * 332))
        make.top.bottom.equalTo(banners.contentLayoutGuide)
        make.height.equalTo(banners.frameLayoutGuide)
        make.width.equalTo(a.w(320))
        if index == bannerButtons.count - 1 {
          make.trailing.equalTo(banners.contentLayoutGuide).inset(a.w(16))
        }
      }
    }
    features.spacing = a.w(10)
    features.snp.remakeConstraints { make in
      make.top.equalTo(banners.snp.bottom).offset(a.h(16))
      make.leading.trailing.equalToSuperview().inset(a.w(16))
      make.height.equalTo(max(a.h(98), a.s(98)))
    }
    for button in featureButtons {
      button.layer.cornerRadius = a.s(16)
      button.titleLabel?.font = a.font(15, weight: .semibold)
      button.contentVerticalAlignment = .bottom
      button.contentEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: a.h(15), right: 0)
      if let icon = button.viewWithTag(101) {
        icon.snp.remakeConstraints { make in
          make.top.equalToSuperview().offset(a.h(14))
          make.centerX.equalToSuperview()
          make.size.equalTo(a.s(42))
        }
      }
    }
    categoryScroll.snp.remakeConstraints { make in
      make.top.equalTo(features.snp.bottom).offset(a.h(12))
      make.leading.trailing.equalToSuperview()
      make.height.equalTo(categoryButtons.isEmpty && categoriesResolved ? 0 : max(a.h(46), a.s(46)))
    }
    categorySkeleton.isHidden = categoriesResolved
    categorySkeleton.spacing = a.w(8)
    categorySkeleton.snp.remakeConstraints {
      $0.top.bottom.equalTo(categoryScroll)
      $0.leading.trailing.equalToSuperview().inset(a.w(16))
    }
    for placeholder in categorySkeleton.arrangedSubviews {
      placeholder.layer.cornerRadius = max(a.h(46), a.s(46)) / 2
      (placeholder as? HairSkeletonView)?.isAnimating = !categoriesResolved
    }
    categories.spacing = a.w(8)
    categories.snp.remakeConstraints { make in
      make.top.bottom.equalTo(categoryScroll.contentLayoutGuide)
      make.leading.trailing.equalTo(categoryScroll.contentLayoutGuide).inset(a.w(16))
      make.height.equalTo(categoryScroll.frameLayoutGuide)
    }
    for (index, button) in categoryButtons.enumerated() {
      let selected = remoteCategories[index].id == selectedCategoryID
      button.backgroundColor = selected ? .hairMint : .white
      button.setTitleColor(selected ? .hairInk : UIColor(hex: 0x646368), for: .normal)
      button.titleLabel?.font = a.font(16, weight: selected ? .semibold : .medium)
      button.contentEdgeInsets = UIEdgeInsets(top: 0, left: a.w(23), bottom: 0, right: a.w(23))
      // Selection must not change the carousel's content width at its trailing edge.
      let titleWidth = ((button.title(for: .normal) ?? "") as NSString).size(
        withAttributes: [.font: a.font(16, weight: .semibold)]).width
      button.snp.remakeConstraints { $0.width.equalTo(ceil(titleWidth) + a.w(46)) }
      button.layer.cornerRadius = max(a.h(46), a.s(46)) / 2
      button.accessibilityTraits = selected ? [.button, .selected] : .button
    }
    let cardWidth = a.w(175)
    var columnBottoms: [CGFloat] = [0, 0]
    for card in cards {
      let column = columnBottoms[0] <= columnBottoms[1] ? 0 : 1
      let top = columnBottoms[column]
      let photoHeight = cardWidth * card.photoAspectRatio
      let captionHeight = max(a.h(50), a.font(16, weight: .semibold).lineHeight + a.h(24))
      card.snp.remakeConstraints { make in
        make.leading.equalToSuperview().offset(CGFloat(column) * (cardWidth + a.w(8)))
        make.top.equalToSuperview().offset(top)
        make.width.equalTo(cardWidth)
        make.height.equalTo(photoHeight + captionHeight)
      }
      card.apply(a)
      columnBottoms[column] = top + photoHeight + captionHeight + a.h(8)
    }
    let skeletonHeight = templateSkeleton.contentHeight(for: view.bounds.width - a.w(32))
    grid.snp.remakeConstraints { make in
      make.top.equalTo(templateStatus.snp.bottom).offset(a.h(8))
      make.leading.trailing.equalToSuperview().inset(a.w(16))
      make.height.equalTo(showingTemplateSkeleton ? skeletonHeight
        : max(a.h(80), (columnBottoms.max() ?? 0) - a.h(8))).priority(750)
      // An empty category still fills the viewport below its tabs. Collapsing
      // this space would clamp the feed offset and visibly jump back upward.
      make.height.greaterThanOrEqualTo(scroll.frameLayoutGuide).offset(
        -max(a.h(46), a.s(46)) - a.h(56) - scroll.adjustedContentInset.bottom)
      make.bottom.equalToSuperview().inset(a.h(16))
    }
    templateSkeleton.snp.remakeConstraints { $0.edges.equalToSuperview() }
    templateStatus.snp.remakeConstraints { make in
      make.top.equalTo(categoryScroll.snp.bottom).offset(a.h(8))
      make.leading.trailing.equalToSuperview().inset(a.w(16))
      make.height.equalTo(templateStatus.isHidden ? 0 : a.h(24))
    }
    tabBar.layer.cornerRadius = a.s(31)
    tabBar.layer.borderColor = UIColor.white.withAlphaComponent(0.7).cgColor
    tabBar.layer.borderWidth = 1
    tabBar.snp.remakeConstraints { make in
      make.centerX.equalToSuperview()
      make.width.equalTo(a.w(350))
      make.height.equalTo(a.s(62))
      make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-a.h(4))
    }
    tabStack.spacing = a.w(5)
    tabStack.snp.remakeConstraints { $0.edges.equalToSuperview().inset(a.s(5)) }
    for button in [homeTab, worksTab] {
      button.layer.cornerRadius = a.s(26)
      button.titleLabel?.font = a.font(14, weight: .semibold)
    }
  }

  private func showInfo(title: String, message: String) {
    let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: "知道了", style: .default))
    present(alert, animated: true)
  }
  private func showMembershipUnavailable() {
    presentMembershipUnavailable()
  }
  private func openStyle(_ style: HairStyle) {
    let detail = HairPreviewController(style: style)
    navigationController?.pushViewController(detail, animated: true)
  }
}

extension ViewController: UIScrollViewDelegate {
  func scrollViewDidScroll(_ scrollView: UIScrollView) {
    guard scrollView === scroll, remotePage > 0,
      scrollView.contentOffset.y + scrollView.bounds.height
        > scrollView.contentSize.height - 300 else { return }
    loadNextPage()
  }
}
