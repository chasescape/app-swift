import SnapKit
import UIKit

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
  private let banner = HairBannerView()
  private let nextBanner = UIView()
  private let nextGradient = CAGradientLayer()
  private let features = UIStackView()
  private var featureButtons: [UIButton] = []
  private let categoryScroll = UIScrollView()
  private let categories = UIStackView()
  private var categoryButtons: [UIButton] = []
  private let grid = UIView()
  private var cards: [HairStyleCard] = []
  private let tabBar = UIVisualEffectView(
    effect: UIBlurEffect(style: .systemUltraThinMaterialLight))
  private let tabStack = UIStackView()
  private let homeTab = UIButton(type: .custom)
  private let worksTab = UIButton(type: .custom)
  private var lastSize = CGSize.zero
  private var lastInsets = UIEdgeInsets.zero
  private var selectedCategory = "✨ 精选"
  private var favorites: Set<Int> = [0]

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
    scroll.addSubview(content)
    [banners, features, categoryScroll, grid].forEach(content.addSubview)
    banners.showsHorizontalScrollIndicator = false
    banners.decelerationRate = .fast
    banners.addSubview(banner)
    banners.addSubview(nextBanner)
    nextGradient.colors = [UIColor(hex: 0xF9D58E).cgColor, UIColor(hex: 0xFFF1D5).cgColor]
    nextBanner.layer.insertSublayer(nextGradient, at: 0)
    nextBanner.clipsToBounds = true
    banner.onTry = { [weak self] in self?.openStyle(HairStyle.samples[3]) }
    features.axis = .horizontal
    features.distribution = .fillEqually
    for title in ["试刘海", "换发色", "长头发", "发型对比"] {
      let button = UIButton(type: .custom)
      button.backgroundColor = .white
      button.setTitle(title, for: .normal)
      button.setTitleColor(.hairInk, for: .normal)
      button.titleLabel?.adjustsFontForContentSizeCategory = true
      let circle = UIView()
      circle.backgroundColor = .hairBackground
      circle.tag = 101
      circle.isUserInteractionEnabled = false
      button.addSubview(circle)
      button.addAction(
        UIAction { [weak self] _ in
          let controller: UIViewController
          switch title {
          case "试刘海": controller = HairLibraryController(function: .bangs)
          case "换发色": controller = HairOptionsController(mode: .color)
          case "长头发": controller = HairOptionsController(mode: .volume)
          default: controller = HairWorksController(selection: true)
          }
          self?.navigationController?.pushViewController(controller, animated: true)
        }, for: .touchUpInside)
      features.addArrangedSubview(button)
      featureButtons.append(button)
    }
    categoryScroll.showsHorizontalScrollIndicator = false
    categoryScroll.addSubview(categories)
    categories.axis = .horizontal
    for title in ["✨ 精选", "短发", "中长发", "长发", "卷发"] {
      let button = UIButton(type: .custom)
      button.setTitle(title, for: .normal)
      button.addAction(
        UIAction { [weak self] _ in
          guard let self else { return }
          self.selectedCategory = title
          self.rebuildCards()
          self.applyLayout()
        }, for: .touchUpInside)
      categories.addArrangedSubview(button)
      categoryButtons.append(button)
    }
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
    favorites = Set(UserDefaults.standard.array(forKey: "favoriteStyleIDs") as? [Int] ?? [0])
    rebuildCards()
    NotificationCenter.default.addObserver(
      self, selector: #selector(favoritesChanged), name: .hairFavoritesChanged, object: nil)
    NotificationCenter.default.addObserver(
      self, selector: #selector(contentSizeChanged),
      name: UIContentSizeCategory.didChangeNotification, object: nil)
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    nextGradient.frame = nextBanner.bounds
    guard view.bounds.size != lastSize || view.safeAreaInsets != lastInsets else { return }
    lastSize = view.bounds.size
    lastInsets = view.safeAreaInsets
    applyLayout()
  }
  @objc private func favoritesChanged() {
    favorites = Set(UserDefaults.standard.array(forKey: "favoriteStyleIDs") as? [Int] ?? [0])
    cards.forEach { $0.favorite = favorites.contains($0.style.id) }
  }
  @objc private func contentSizeChanged() { applyLayout() }

  private func rebuildCards() {
    cards.forEach { $0.removeFromSuperview() }
    let styles = HairStyle.samples.sorted {
      [0, 1, 3, 2].firstIndex(of: $0.id)! < [0, 1, 3, 2].firstIndex(of: $1.id)!
    }.filter {
      selectedCategory == "✨ 精选" || $0.category == selectedCategory
        || (selectedCategory == "卷发" && $0.title == "自然微卷")
    }
    cards = styles.map { style in
      let card = HairStyleCard(style: style)
      card.favorite = favorites.contains(style.id)
      card.onFavorite = { [weak self, weak card] id in
        guard let self else { return }
        if self.favorites.contains(id) {
          self.favorites.remove(id)
        } else {
          self.favorites.insert(id)
        }
        card?.favorite = self.favorites.contains(id)
        UserDefaults.standard.set(Array(self.favorites), forKey: "favoriteStyleIDs")
      }
      card.addAction(UIAction { [weak self] _ in self?.openStyle(style) }, for: .touchUpInside)
      grid.addSubview(card)
      return card
    }
  }

  private func applyLayout() {
    guard view.bounds.width > 0 else { return }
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
      make.height.equalTo(a.w(210))
    }
    banner.snp.remakeConstraints { make in
      make.leading.equalTo(banners.contentLayoutGuide).offset(a.w(16))
      make.top.bottom.equalTo(banners.contentLayoutGuide)
      make.height.equalTo(banners.frameLayoutGuide)
      make.width.equalTo(a.w(320))
    }
    nextBanner.snp.remakeConstraints { make in
      make.leading.equalTo(banner.snp.trailing).offset(a.w(12))
      make.top.bottom.equalTo(banner)
      make.width.equalTo(a.w(300))
      make.trailing.equalTo(banners.contentLayoutGuide).inset(a.w(16))
    }
    nextBanner.layer.cornerRadius = a.s(32)
    banner.apply(a)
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
      if let circle = button.viewWithTag(101) {
        circle.layer.cornerRadius = a.s(21)
        circle.snp.remakeConstraints { make in
          make.top.equalToSuperview().offset(a.h(14))
          make.centerX.equalToSuperview()
          make.size.equalTo(a.s(42))
        }
      }
    }
    categoryScroll.snp.remakeConstraints { make in
      make.top.equalTo(features.snp.bottom).offset(a.h(12))
      make.leading.trailing.equalToSuperview()
      make.height.equalTo(max(a.h(46), a.s(46)))
    }
    categories.spacing = a.w(8)
    categories.snp.remakeConstraints { make in
      make.top.bottom.equalTo(categoryScroll.contentLayoutGuide)
      make.leading.trailing.equalTo(categoryScroll.contentLayoutGuide).inset(a.w(16))
      make.height.equalTo(categoryScroll.frameLayoutGuide)
    }
    for button in categoryButtons {
      let selected = button.currentTitle == selectedCategory
      button.backgroundColor = selected ? .hairMint : .white
      button.setTitleColor(selected ? .hairInk : UIColor(hex: 0x646368), for: .normal)
      button.titleLabel?.font = a.font(16, weight: selected ? .semibold : .medium)
      button.contentEdgeInsets = UIEdgeInsets(top: 0, left: a.w(23), bottom: 0, right: a.w(23))
      button.layer.cornerRadius = max(a.h(46), a.s(46)) / 2
      button.accessibilityTraits = selected ? [.button, .selected] : .button
    }
    let cardWidth = a.w(175)
    var columnBottoms: [CGFloat] = [0, 0]
    for card in cards {
      let column = columnBottoms[0] <= columnBottoms[1] ? 0 : 1
      let top = columnBottoms[column]
      let photoHeight = cardWidth * (card.style.tall ? 1.4 : 1)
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
    grid.snp.remakeConstraints { make in
      make.top.equalTo(categoryScroll.snp.bottom).offset(a.h(16))
      make.leading.trailing.equalToSuperview().inset(a.w(16))
      make.height.equalTo(max(0, (columnBottoms.max() ?? 0) - a.h(8)))
      make.bottom.equalToSuperview().inset(a.h(16))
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
    view.setNeedsLayout()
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
