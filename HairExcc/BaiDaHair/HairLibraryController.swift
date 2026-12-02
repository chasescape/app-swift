import SnapKit
import UIKit

final class HairLibraryController: HairFlowController {
  private let original: InputPhoto?
  private var category = "✨ 精选"
  private let favoritesOnly: Bool
  private let function: HairFunction
  init(original: InputPhoto? = nil, favoritesOnly: Bool = false, function: HairFunction = .style) {
    self.original = original
    self.favoritesOnly = favoritesOnly
    self.function = function
    super.init(nibName: nil, bundle: nil)
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    rebuild()
  }
  override func render() {
    pageTitle = favoritesOnly ? "我的收藏" : function == .bangs ? "试刘海" : "挑选发型"
    if !favoritesOnly {
      let categories = ["✨ 精选", "短发", "中长发", "长发", "卷发"].map { text in
        let button = hairButton(text) { [weak self] in
          self?.category = text
          self?.rebuild()
        }
        button.configuration?.background.backgroundColor = category == text ? .hairMint : .white
        button.isSelected = category == text
        return button
      }
      let row = hairScrollRow(categories)
      row.snp.makeConstraints { $0.height.equalTo(46) }
      add(row)
    }
    let favorites = Set(UserDefaults.standard.array(forKey: "favoriteStyleIDs") as? [Int] ?? [0])
    let source =
      function == .bangs
      ? HairStyle.bangsStyles : favoritesOnly ? HairStyle.catalog : HairStyle.samples
    let styles = source.filter { style in
      (favoritesOnly
        ? favorites.contains(style.id)
        : category == "✨ 精选" || style.category == category
          || category == "卷发" && style.title == "自然微卷")
    }
    if styles.isEmpty {
      empty("还没有收藏", detail: "找到喜欢的发型，点亮爱心", button: "去选发型") { [weak self] in
        self?.navigationController?.popToRootViewController(animated: true)
      }
      return
    }
    let columns = [hairVertical([], spacing: 8), hairVertical([], spacing: 8)]
    var heights: [CGFloat] = [0, 0]
    for style in styles {
      let card = HairStyleCard(style: style)
      card.favorite = favorites.contains(style.id)
      card.apply(a)
      let column = heights[0] <= heights[1] ? 0 : 1
      let height = a.w(175) * (style.tall ? 1.4 : 1) + max(a.h(50), a.font(16).lineHeight + 24)
      card.snp.makeConstraints { $0.height.equalTo(height) }
      card.onFavorite = { [weak self, weak card] id in
        var ids = Set(UserDefaults.standard.array(forKey: "favoriteStyleIDs") as? [Int] ?? [0])
        if ids.contains(id) { ids.remove(id) } else { ids.insert(id) }
        UserDefaults.standard.set(Array(ids), forKey: "favoriteStyleIDs")
        card?.favorite = ids.contains(id)
        NotificationCenter.default.post(name: .hairFavoritesChanged, object: nil)
        if self?.favoritesOnly == true { self?.rebuild() }
      }
      card.addAction(
        UIAction { [weak self] _ in
          guard let self else { return }
          self.push(HairPreviewController(
            style: style, function: self.function, original: self.original))
        }, for: .touchUpInside)
      columns[column].addArrangedSubview(card)
      heights[column] += height + 8
    }
    let row = hairHorizontal(columns, spacing: a.w(8))
    row.alignment = .top
    add(row)
  }
}

final class HairWorksController: HairFlowController {
  var showsFloatingTabs = true
  var onManagementChanged: ((Bool) -> Void)?
  private var filter: HairFunction?
  private var managing = false
  private var selected: Set<UUID>
  private let selecting: Bool
  private var workChecks: [UUID: UIImageView] = [:]
  private var workButtons: [UUID: UIButton] = [:]
  private var visibleWorkIDs: Set<UUID> = []
  private weak var countLabel: UILabel?
  private weak var selectAllButton: UIButton?
  private weak var deleteButton: UIButton?
  private weak var compareButton: UIButton?
  private weak var comparisonCountLabel: UILabel?
  private let managementBackground = UIView()
  init(selection: Bool = false, initialSelection: Set<UUID> = []) {
    selecting = selection
    selected = initialSelection
    super.init(nibName: nil, bundle: nil)
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func viewDidLoad() {
    managementBackground.backgroundColor = .white
    managementBackground.isUserInteractionEnabled = false
    view.addSubview(managementBackground)
    super.viewDidLoad()
    NotificationCenter.default.addObserver(
      self, selector: #selector(dataChanged), name: .hairDataChanged, object: nil)
  }
  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    rebuild()
  }
  override func render() {
    workChecks.removeAll()
    workButtons.removeAll()
    selected.formIntersection(Set(HairStore.shared.works.map(\.id)))
    pageTitle = selecting ? "选择发型" : "我的作品"
    if !selecting {
      let options: [(HairFunction?, String)] =
        [(nil, "全部")] + HairFunction.allCases.map { (Optional($0), $0.title) }
      let buttons = options.map { value, title in
        let b = hairButton(title) { [weak self] in
          self?.filter = value
          self?.selected = []
          self?.rebuild()
        }
        b.configuration?.background.backgroundColor = filter == value ? .hairMint : .white
        return b
      }
      let row = hairScrollRow(buttons)
      row.snp.makeConstraints { $0.height.equalTo(46) }
      add(row)
      for task in HairStore.shared.tasks
      where task.workID == nil && (filter == nil || filter == task.draft.function) {
        add(
          hairRow(
            task.status == .failure ? "制作未完成" : task.status == .unknown ? "状态待确认" : "正在制作",
            value: task.draft.title
          ) { [weak self] in self?.push(HairProgressController(taskID: task.id)) })
      }
    }
    let works = HairStore.shared.works.filter {
      selecting ? $0.format == .image : filter == nil || $0.function == filter
    }
    visibleWorkIDs = Set(works.map(\.id))
    if works.isEmpty {
      managing = false
      let spacer = UIView()
      spacer.snp.makeConstraints { $0.height.equalTo(a.h(70)) }
      add(spacer)
      title("还没有这类作品")
      hint("试试喜欢的发型或局部调整")
      add(
        hairButton("去选发型") { [weak self] in
          self?.push(HairLibraryController())
        })
    } else {
      // Uneven two-column waterfall: fill the shorter column, tall/short covers like the style feed.
      let columns = [hairVertical([], spacing: 8), hairVertical([], spacing: 8)]
      var heights: [CGFloat] = [0, 0]
      let caption = max(a.h(50), a.font(16).lineHeight + 24)
      for work in works {
        let column = heights[0] <= heights[1] ? 0 : 1
        let tall = HairStyle.catalog.first(where: { $0.id == work.styleID })?.tall ?? true
        let photoHeight = a.w(175) * (tall ? 1.4 : 1)
        columns[column].addArrangedSubview(workTile(work, tall: tall))
        heights[column] += photoHeight + caption + 8
      }
      let row = hairHorizontal(columns, spacing: a.w(8))
      row.alignment = .top
      add(row)
    }
    if selecting {
      let insufficient = works.count < 2
      let count = hairLabel("", size: a.s(14), color: UIColor(hex: 0xBBBBBB))
      count.textAlignment = .center
      comparisonCountLabel = count
      let compare = hairButton(insufficient ? "再试一款发型" : "开始对比", primary: true,
        symbol: insufficient ? "wand.and.stars" : "rectangle.split.2x1") { [weak self] in
        guard let self else { return }
        if insufficient {
          let source = works.first(where: { self.selected.contains($0.id) }) ?? works.first
          self.push(HairLibraryController(original: source?.original))
          return
        }
        self.push(HairComparisonController(ids: works.filter { self.selected.contains($0.id) }.map(\.id)))
      }
      compare.configurationUpdateHandler = { button in
        button.configuration?.background.backgroundColor = button.isEnabled ? .hairInk : UIColor(hex: 0x929494)
        button.configuration?.baseForegroundColor = .hairMint
        button.configuration?.imageColorTransformer = UIConfigurationColorTransformer { _ in .hairMint }
        button.configuration?.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
          var attributes = incoming
          attributes.font = UIFontMetrics.default.scaledFont(for: .systemFont(ofSize: 16, weight: .semibold))
          attributes.foregroundColor = .hairMint
          return attributes
        }
      }
      let bar = hairVertical([count, compare], spacing: a.h(12))
      compare.snp.makeConstraints { $0.height.equalTo(max(56, a.h(56))) }
      footer.addArrangedSubview(bar)
      compareButton = compare
      updateWorkSelection()
    } else if managing {
      renderManagementFooter()
    } else if showsFloatingTabs {
      footer.addArrangedSubview(
        HairFloatingTabs { [weak self] in
          let navigation = self?.navigationController
          if let root = navigation?.viewControllers.first as? HairRootController {
            navigation?.popToRootViewController(animated: false)
            root.showPage(0, animated: true)
          } else {
            navigation?.popToRootViewController(animated: true)
          }
        })
    }
    onManagementChanged?(managing)
  }
  private func workTile(_ work: HairWork, tall: Bool = true) -> UIView {
    let slot = UIView()
    slot.backgroundColor = .white
    slot.layer.cornerRadius = a.s(20)
    slot.clipsToBounds = true
    slot.accessibilityIdentifier = work.id.uuidString
    if !selecting {
      let longPress = UILongPressGestureRecognizer(
        target: self, action: #selector(longPressedWork(_:)))
      longPress.minimumPressDuration = 0.45
      longPress.cancelsTouchesInView = true
      slot.addGestureRecognizer(longPress)
    }
    let button = UIButton(type: .custom)
    button.accessibilityLabel = work.title
    if !selecting {
      button.accessibilityHint = "轻点查看作品，长按选择并管理"
      button.accessibilityCustomActions = [
        UIAccessibilityCustomAction(name: "选择并管理作品") { [weak self] _ in
          self?.startManaging(workID: work.id)
          return true
        }
      ]
    }
    let image = hairImage(work.imageName)
    image.isUserInteractionEnabled = false
    button.addSubview(image)
    image.snp.makeConstraints { $0.edges.equalToSuperview() }
    // Tall ~1.4, short ~1.0 — same cover ratios as the style / bangs masonry cards.
    button.snp.makeConstraints { $0.height.equalTo(button.snp.width).multipliedBy(tall ? 1.4 : 1) }
    let caption = hairLabel(work.title, size: a.s(16), weight: .semibold)
    caption.snp.makeConstraints {
      $0.height.greaterThanOrEqualTo(max(a.h(28), a.font(16).lineHeight))
    }
    let stack = hairVertical([button, caption], spacing: 10)
    slot.addSubview(stack)
    stack.snp.makeConstraints {
      $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 0, left: 0, bottom: 12, right: 0))
    }
    caption.text =
      "   " + work.title
      + (work.format == .video
        ? " · 动态" : work.format == .card ? " · 沟通卡" : work.format == .comparison ? " · 对比" : "")
    if selecting || managing {
      let check = UIImageView(
        image: selected.contains(work.id) ? UIImage(systemName: "checkmark") : nil)
      check.tintColor = selected.contains(work.id) ? .white : .hairInk
      check.backgroundColor =
        selected.contains(work.id) ? .hairMint : UIColor(white: 0.7, alpha: 0.55)
      check.layer.borderWidth = 1.5
      check.layer.borderColor = UIColor.white.cgColor
      check.layer.cornerRadius = 13
      check.contentMode = .center
      check.preferredSymbolConfiguration = .init(pointSize: 12, weight: .bold)
      button.addSubview(check)
      check.snp.makeConstraints {
        $0.trailing.top.equalToSuperview().inset(10)
        $0.size.equalTo(26)
      }
      button.accessibilityValue = selected.contains(work.id) ? "已选中" : "未选中"
      workChecks[work.id] = check
      workButtons[work.id] = button
    }
    button.addAction(
      UIAction { [weak self] _ in
        guard let self else { return }
        if self.selecting || self.managing {
          if self.selected.contains(work.id) {
            self.selected.remove(work.id)
          } else if self.managing || self.selected.count < 3 {
            self.selected.insert(work.id)
          } else {
            self.message("最多选择 3 款")
            return
          }
          self.updateWorkSelection()
        } else {
          switch work.format {
          case .card: self.push(HairCardController(work: work))
          case .comparison: self.push(HairComparisonController(ids: work.comparisonIDs))
          default: self.push(HairResultController(work: work))
          }
        }
      }, for: .touchUpInside)
    return slot
  }
  @objc private func longPressedWork(_ gesture: UILongPressGestureRecognizer) {
    guard gesture.state == .began,
      let value = gesture.view?.accessibilityIdentifier, let id = UUID(uuidString: value)
    else { return }
    startManaging(workID: id)
  }
  private func startManaging(workID: UUID) {
    guard !selecting, HairStore.shared.work(workID) != nil else { return }
    UISelectionFeedbackGenerator().selectionChanged()
    if managing {
      selected.insert(workID)
      updateWorkSelection()
    } else {
      managing = true
      selected = [workID]
      rebuild()
    }
  }
  override func customizeHeader() {
    guard !selecting else { return }
    header.subviews.forEach { $0.removeFromSuperview() }
    let logo = HairWorksLogo()
    header.addSubview(logo)
    logo.snp.makeConstraints {
      $0.leading.equalToSuperview().offset(a.w(16))
      $0.centerY.equalToSuperview()
      $0.width.equalTo(a.w(90))
      $0.height.equalTo(a.w(35))
    }
    let manage: UIButton
    if managing {
      manage = hairIcon("rectangle.portrait.and.arrow.right", label: "退出管理") { [weak self] in
        self?.managing = false
        self?.selected = []
        self?.rebuild()
      }
    } else {
      manage = hairIcon("pencil", label: "管理作品") { [weak self] in
        self?.managing = true
        self?.selected = []
        self?.rebuild()
      }
      manage.configuration?.image = UIImage(named: "design_eccdc")
    }
    let favorite = hairIcon("star", label: "我的收藏") { [weak self] in
      self?.push(HairLibraryController(favoritesOnly: true))
    }
    favorite.configuration?.image = UIImage(named: "design_7968e")
    header.addSubview(manage)
    header.addSubview(favorite)
    manage.snp.makeConstraints {
      $0.trailing.equalToSuperview().inset(a.w(10))
      $0.centerY.equalToSuperview()
      $0.height.equalTo(44)
    }
    favorite.snp.makeConstraints {
      $0.trailing.equalTo(manage.snp.leading).offset(-4)
      $0.centerY.equalToSuperview()
    }
  }
  override func layoutPage() {
    super.layoutPage()
    managementBackground.isHidden = !(managing || selecting)
    managementBackground.snp.remakeConstraints {
      $0.top.equalTo(footer.snp.top)
      $0.leading.trailing.bottom.equalToSuperview()
    }
    if !selecting && !managing {
      footer.snp.remakeConstraints {
        $0.centerX.equalToSuperview()
        $0.width.equalTo(a.w(350))
        $0.height.equalTo(a.s(62))
        $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(a.h(4))
      }
      scroll.snp.remakeConstraints {
        $0.top.equalTo(header.snp.bottom).offset(a.h(12))
        $0.leading.trailing.bottom.equalToSuperview()
      }
      scroll.contentInset.bottom = a.h(96) + view.safeAreaInsets.bottom
    } else {
      scroll.contentInset.bottom = 0
      if selecting {
        footer.snp.remakeConstraints {
          $0.leading.trailing.equalToSuperview().inset(a.w(16))
          $0.height.equalTo(max(94, a.h(94)))
          $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(a.h(6))
        }
      } else if managing {
        footer.snp.remakeConstraints {
          $0.leading.trailing.equalToSuperview()
          $0.height.equalTo(max(56, a.h(56)))
          $0.bottom.equalTo(view.safeAreaLayoutGuide)
        }
      }
    }
  }

  private func renderManagementFooter() {
    let bar = UIView()
    bar.backgroundColor = .white
    let all = UIButton(type: .system)
    all.setTitle(" 全选", for: .normal)
    all.setTitleColor(.hairInk, for: .normal)
    all.titleLabel?.font = a.font(16)
    all.addAction(
      UIAction { [weak self] _ in
        guard let self else { return }
        if !self.visibleWorkIDs.isEmpty && self.visibleWorkIDs.isSubset(of: self.selected) {
          self.selected.subtract(self.visibleWorkIDs)
        } else {
          self.selected.formUnion(self.visibleWorkIDs)
        }
        self.updateWorkSelection()
      }, for: .touchUpInside)
    let count = hairLabel("", size: a.s(14), color: UIColor(hex: 0x888888))
    count.textAlignment = .center
    let delete = UIButton(type: .system)
    delete.setTitle(" 删除", for: .normal)
    delete.setImage(UIImage(systemName: "trash"), for: .normal)
    delete.tintColor = UIColor(hex: 0xFF6D75)
    delete.titleLabel?.font = a.font(16)
    delete.accessibilityLabel = "删除所选作品"
    delete.addAction(UIAction { [weak self] _ in self?.confirmDeleteWorks() }, for: .touchUpInside)
    [all, count, delete].forEach(bar.addSubview)
    all.snp.makeConstraints {
      $0.leading.equalToSuperview()
      $0.top.bottom.equalToSuperview()
      $0.width.equalTo(a.w(80))
    }
    delete.snp.makeConstraints {
      $0.trailing.equalToSuperview()
      $0.top.bottom.equalToSuperview()
      $0.width.equalTo(a.w(80))
    }
    count.snp.makeConstraints {
      $0.leading.equalTo(all.snp.trailing)
      $0.trailing.equalTo(delete.snp.leading)
      $0.centerY.equalToSuperview()
    }
    footer.addArrangedSubview(bar)
    selectAllButton = all
    countLabel = count
    deleteButton = delete
    updateWorkSelection()
  }

  private func updateWorkSelection() {
    for (id, check) in workChecks {
      let chosen = selected.contains(id)
      check.backgroundColor = chosen ? .hairMint : UIColor(white: 0.7, alpha: 0.55)
      check.tintColor = .hairInk
      check.image = chosen ? UIImage(systemName: "checkmark") : nil
      workButtons[id]?.accessibilityValue = chosen ? "已选中" : "未选中"
    }
    countLabel?.text = "已选择\(selected.count)条记录"
    let available = HairStore.shared.works.filter { $0.format == .image }.count
    comparisonCountLabel?.text = available < 2
      ? "当前仅有\(available)款可对比，请再试一款发型" : "已选\(selected.count)款·选择2~3款"
    let allSelected = !visibleWorkIDs.isEmpty && visibleWorkIDs.isSubset(of: selected)
    selectAllButton?.setImage(
      UIImage(systemName: allSelected ? "checkmark.circle.fill" : "circle"), for: .normal)
    selectAllButton?.tintColor = allSelected ? .hairMint : UIColor(hex: 0xBBBBBB)
    selectAllButton?.accessibilityValue = allSelected ? "已全选" : "未全选"
    deleteButton?.isEnabled = !selected.isEmpty
    compareButton?.isEnabled =
      available < 2 || selected.count >= 2 && selected.count <= 3
      && selected.allSatisfy { HairStore.shared.work($0)?.format == .image }
  }

  private func confirmDeleteWorks() {
    let ids = selected
    guard !ids.isEmpty else { return }
    let alert = HairConfirmationController(
      title: "确认删除这\(ids.count)项作品？",
      message: "将从作品中移除，已保存到系统相册的文件不受影响", style: .workDeletion
    ) { [weak self] in
      HairStore.shared.deleteWorks(ids)
      self?.selected = []
      self?.rebuild()
    }
    present(alert, animated: true)
  }
  @objc private func dataChanged() { rebuild() }
}

final class HairSettingsController: HairFlowController {
  override func render() {
    pageTitle = "设置"
    for title in ["使用权益", "恢复购买", "使用帮助", "联系我们", "隐私政策", "用户协议"] {
      add(
        hairRow(title) { [weak self] in
          guard let self else { return }
          switch title {
          case "恢复购买": HairSDKService.shared.restorePurchases(from: self)
          case "使用权益": self.presentMembershipUnavailable()
          case "使用帮助": self.message("使用帮助", "选择发型后选择照片和发色，确认开始制作。完成的演示作品会保存在作品中。按住结果可查看原图。")
          default: HairSDKService.shared.openInformation(title, from: self)
          }
        })
    }
  }
}
