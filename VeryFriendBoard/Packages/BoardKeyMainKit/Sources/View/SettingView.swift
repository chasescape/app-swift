//
//  SettingView.swift
//  HamsterKeyboardKit
//
//  Created by morse on 2026/05/26.
//

import UIKit
import SnapKit
import BoardUIKit
import BoardCoreKit

public struct KeyboardSortItem: Equatable {
  public let id: String
  public let title: String
  public let iconName: String

  public init(id: String, title: String, iconName: String) {
    self.id = id
    self.title = title
    self.iconName = iconName
  }
}

/**
 键盘类型选择视图 (SettingView)
 提供手写、拼音9键、拼音26键、英文26键、笔画的布局切换与拖动排序
 */
public class SettingView: BoardNibOpenedLessView {
  /// 是否显示手写与笔画选项（默认隐藏，后续可设为 true 显示）
  public var showHandwriteAndStroke: Bool = false {
    didSet {
      guard oldValue != showHandwriteAndStroke else { return }
      sortGridView.items = sortedItemsFromBoardManager()
    }
  }

  private let defaultSortItems: [KeyboardSortItem] = [
    KeyboardSortItem(id: /* pinyin9 */ "7/4apis5V/mMoLLI65PZQg==".qr_decrypt(), title: /* 拼音9键 */ "0BXW+4E0/px4n1mz0otciQ==".qr_decrypt(), iconName: /* keyboard_ic_pinyin9 */ "295Q3rZBA17frinGmqum7L0t3g98iK1DAkdou38seL4=".qr_decrypt()),
    KeyboardSortItem(id: /* pinyin26 */ "YGlmc83X5/y5rlfoK6Ozpw==".qr_decrypt(), title: /* 拼音26键 */ "pjIYSCsMj3uu3aZV7xrf8Q==".qr_decrypt(), iconName: /* keyboard_ic_pinyin26 */ "295Q3rZBA17frinGmqum7HKe4+tyV58zxv5MJP7TupI=".qr_decrypt()),
    KeyboardSortItem(id: /* english26 */ "AngSTbntJClGASckVaR+Rw==".qr_decrypt(), title: /* 英文26键 */ "L2Dvh6xJaybszgkSniAeRA==".qr_decrypt(), iconName: /* keyboard_ic_english26 */ "nyT4SWK9RJYODhbzKRSpSplV6+/dDcHfPxQO05GF9X8=".qr_decrypt())
  ]

  private let keyboardContext: KeyboardContext
  private lazy var sortGridView = KeyboardSortGridView(isDark: keyboardContext.colorScheme == .dark)

  public init(keyboardContext: KeyboardContext) {
    self.keyboardContext = keyboardContext
    super.init(frame: .zero)
    setupView()
  }

  public override func didMoveToWindow() {
    super.didMoveToWindow()
    if window != nil {
      sortGridView.items = sortedItemsFromBoardManager()
    }
  }

  private func setupView() {
    backgroundColor = .clear

    let items = sortedItemsFromBoardManager()
    sortGridView.items = items
    setupDarwinObserver()

    sortGridView.onItemTap = { [weak self] item in
      guard let self = self else { return }
      switch item.id {
      case "handwrite":
        print("🐹 [SettingView] 手写键盘选中事件触发 (暂未实现具体输入)")
      case "stroke":
        print("🐹 [SettingView] 笔画键盘选中事件触发 (暂未实现具体输入)")
      case "pinyin9":
        self.keyboardContext.setKeyboardType(.chineseNineGrid)
      case "pinyin26":
        self.keyboardContext.setKeyboardType(.chinese(.lowercased))
      case "english26":
        self.keyboardContext.setKeyboardType(.alphabetic(.lowercased))
      default:
        break
      }
    }

    sortGridView.onOrderChanged = { items in
      BoardManager.shared.setKeyboardSortOrder(items.map(\.id))
      #if DEBUG
      print("[键盘排序] 当前顺序: \(items.map(\.title).joined(separator: " → "))")
        let itemstwo = BoardManager.shared.getKeyboardSortOrder()
        print("[键盘排序] 获取到的值: \(itemstwo)")

      #endif
    }

    addSubview(sortGridView)

    let isDark = keyboardContext.colorScheme == .dark
    let hintLabel = UILabel()
    hintLabel.text = /* 长按或拖动卡片可调整排序 */ "Ple2RhNkEV32hQILPimyjLsW3NebG/11M0DZ3xQV5mgvxoD4Nsl/uYKljf3/9o3L".qr_decrypt()
    hintLabel.font = .systemFont(ofSize: 12)
    hintLabel.textColor = isDark ? .lightGray : .gray
    hintLabel.textAlignment = .center

    addSubview(hintLabel)

    snp.makeConstraints { make in
      make.height.equalTo(216).priority(.high)
    }

    sortGridView.snp.makeConstraints { make in
      make.top.equalToSuperview().offset(10)
      make.leading.trailing.equalToSuperview().inset(16)
      make.height.equalTo(160)
    }

    hintLabel.snp.makeConstraints { make in
      make.top.equalTo(sortGridView.snp.bottom).offset(6)
      make.centerX.equalToSuperview()
    }
  }

  private static let cDarwinCallback: CFNotificationCallback = { _, observer, _, _, _ in
    guard let observer = observer else { return }
    let view = Unmanaged<SettingView>.fromOpaque(observer).takeUnretainedValue()
    DispatchQueue.main.async {
      view.handleSortOrderChange()
    }
  }

  private func setupDarwinObserver() {
    NotificationCenter.default.addObserver(self, selector: #selector(handleSortOrderChange), name: NSNotification.Name("KeyboardSortOrderDidChange"), object: nil)
    
    let center = CFNotificationCenterGetDarwinNotifyCenter()
    let observer = Unmanaged.passUnretained(self).toOpaque()
    CFNotificationCenterAddObserver(
      center,
      observer,
      Self.cDarwinCallback,
      BoardManager.sortOrderChangedDarwinNotificationName,
      nil,
      .deliverImmediately
    )
  }

  deinit {
    NotificationCenter.default.removeObserver(self)
    let center = CFNotificationCenterGetDarwinNotifyCenter()
    let observer = Unmanaged.passUnretained(self).toOpaque()
    CFNotificationCenterRemoveObserver(center, observer, CFNotificationName(rawValue: BoardManager.sortOrderChangedDarwinNotificationName), nil)
  }

  @objc private func handleSortOrderChange() {
    sortGridView.items = sortedItemsFromBoardManager()
  }

  private func sortedItemsFromBoardManager() -> [KeyboardSortItem] {
    let itemMap = Dictionary(uniqueKeysWithValues: defaultSortItems.map { ($0.id, $0) })
    let items = BoardManager.shared.getKeyboardSortOrder().compactMap { itemMap[$0] }
    if showHandwriteAndStroke {
      return items
    } else {
      return items.filter { $0.id != "handwrite" && $0.id != "stroke" }
    }
  }
}

// MARK: - Sort Item View

private final class KeyboardSortItemView: UIView {
  let item: KeyboardSortItem
  private let iconView = UIImageView()
  private let titleLabel = UILabel()

  init(item: KeyboardSortItem, isDark: Bool) {
    self.item = item
    super.init(frame: .zero)

    backgroundColor = isDark ? UIColor(white: 0.22, alpha: 1.0) : UIColor(red: 238/255, green: 241/255, blue: 254/255, alpha: 1.0)
    layer.cornerRadius = 12
    clipsToBounds = true

    iconView.contentMode = .scaleAspectFit
    titleLabel.font = .systemFont(ofSize: 14)
    titleLabel.textColor = isDark ? .white : UIColor(red: 102/255, green: 102/255, blue: 102/255, alpha: 1.0)
    titleLabel.textAlignment = .center

    addSubview(iconView)
    addSubview(titleLabel)

    iconView.snp.makeConstraints { make in
      make.top.equalToSuperview().offset(12)
      make.centerX.equalToSuperview()
      make.width.height.equalTo(28)
    }

    titleLabel.snp.makeConstraints { make in
      make.top.equalTo(iconView.snp.bottom).offset(4)
      make.leading.trailing.equalToSuperview().inset(4)
    }

    configure(with: item)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  func configure(with item: KeyboardSortItem) {
    titleLabel.text = item.title
    if let image = UIImage(named: item.iconName) {
      iconView.image = image.withRenderingMode(.alwaysOriginal)
    } else if let image = UIImage(named: item.iconName, in: .main, compatibleWith: nil) {
      iconView.image = image.withRenderingMode(.alwaysOriginal)
    } else {
      iconView.image = Self.fallbackIcon(for: item.id)
    }
  }

  private static func fallbackIcon(for id: String) -> UIImage? {
    let symbolName: String
    switch id {
    case "handwrite": symbolName = "hand.draw"
    case "pinyin9": symbolName = "square.grid.3x3"
    case "pinyin26": symbolName = "keyboard"
    case "english26": symbolName = "character"
    case "stroke": symbolName = "character.textbox"
    default: symbolName = /* square.grid.2x2 */ "6MCmEiZ3bVEqONGE8hOohQ==".qr_decrypt()
    }
    let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .regular)
    return UIImage(systemName: symbolName, withConfiguration: config)?
      .withTintColor(UIColor(red: 91/255, green: 124/255, blue: 255/255, alpha: 1.0), renderingMode: .alwaysOriginal)
  }
}

// MARK: - Sort Grid View

private final class KeyboardSortGridView: UIView {
  var items: [KeyboardSortItem] = [] {
    didSet {
      guard !isDragging else { return }
      rebuildItemViews()
    }
  }

  var onItemTap: ((KeyboardSortItem) -> Void)?
  var onOrderChanged: (([KeyboardSortItem]) -> Void)?

  private let columns = 3
  private let isDark: Bool
  private var itemViews: [KeyboardSortItemView] = []
  private var draggingView: KeyboardSortItemView?
  private var draggingIndex: Int?
  private var dragTouchOffset = CGPoint.zero
  private var isDragging = false

  init(isDark: Bool) {
    self.isDark = isDark
    super.init(frame: .zero)
    backgroundColor = .clear
    clipsToBounds = false
    isMultipleTouchEnabled = false
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    if itemViews.isEmpty, !items.isEmpty {
      rebuildItemViews()
      return
    }
    guard !isDragging else { return }
    layoutItemViews(animated: false)
  }

  private func rebuildItemViews() {
    itemViews.forEach { $0.removeFromSuperview() }
    itemViews = items.map { item in
      let view = KeyboardSortItemView(item: item, isDark: isDark)
      let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
      let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
      tap.require(toFail: pan)
      view.addGestureRecognizer(pan)
      view.addGestureRecognizer(tap)
      view.isUserInteractionEnabled = true
      addSubview(view)
      return view
    }
    layoutItemViews(animated: false)
  }

  private var itemSpacing: CGFloat { 12 }
  private var itemHeight: CGFloat { 70 }

  private func itemSize(for bounds: CGRect) -> CGSize {
    let totalSpacing = itemSpacing * CGFloat(columns - 1)
    let width = floor((bounds.width - totalSpacing) / CGFloat(columns))
    return CGSize(width: max(1, width), height: itemHeight)
  }

  private func slotFrame(for index: Int, in bounds: CGRect) -> CGRect {
    let size = itemSize(for: bounds)
    let row = index / columns
    let itemsInThisRow = min(columns, items.count - row * columns)
    let colInThisRow = index % columns
    let rowWidth = CGFloat(itemsInThisRow) * size.width + CGFloat(max(0, itemsInThisRow - 1)) * itemSpacing
    let startX = (bounds.width - rowWidth) / 2
    let x = startX + CGFloat(colInThisRow) * (size.width + itemSpacing)
    let y = CGFloat(row) * (size.height + itemSpacing)
    return CGRect(x: x, y: y, width: size.width, height: size.height)
  }

  private func layoutItemViews(animated: Bool, excluding excludedView: UIView? = nil) {
    let updates = {
      for (index, view) in self.itemViews.enumerated() where view !== excludedView {
        view.frame = self.slotFrame(for: index, in: self.bounds)
        view.transform = .identity
        view.alpha = 1
      }
    }
    if animated {
      UIView.animate(
        withDuration: 0.28,
        delay: 0,
        usingSpringWithDamping: 0.78,
        initialSpringVelocity: 0.6,
        options: [.curveEaseOut, .allowUserInteraction, .beginFromCurrentState]
      ) {
        updates()
      }
    } else {
      updates()
    }
  }

  private func nearestSlotIndex(for point: CGPoint) -> Int {
    var nearest = 0
    var minDistance = CGFloat.greatestFiniteMagnitude
    for index in 0..<items.count {
      let frame = slotFrame(for: index, in: bounds)
      let center = CGPoint(x: frame.midX, y: frame.midY)
      let distance = hypot(point.x - center.x, point.y - center.y)
      if distance < minDistance {
        minDistance = distance
        nearest = index
      }
    }
    return nearest
  }

  @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
    guard let view = gesture.view as? KeyboardSortItemView else { return }
    UIView.animate(withDuration: 0.1, animations: {
      view.transform = CGAffineTransform(scaleX: 0.93, y: 0.93)
    }) { _ in
      UIView.animate(withDuration: 0.1) {
        view.transform = .identity
      }
    }
    onItemTap?(view.item)
  }

  @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
    guard let view = gesture.view as? KeyboardSortItemView,
          let sourceIndex = itemViews.firstIndex(where: { $0 === view }) else { return }

    let location = gesture.location(in: self)

    switch gesture.state {
    case .began:
      isDragging = true
      draggingView = view
      draggingIndex = sourceIndex
      dragTouchOffset = CGPoint(
        x: location.x - view.frame.midX,
        y: location.y - view.frame.midY
      )
      bringSubviewToFront(view)
      UIView.animate(withDuration: 0.2) {
        view.transform = CGAffineTransform(scaleX: 1.06, y: 1.06)
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.2
        view.layer.shadowRadius = 8
        view.layer.shadowOffset = CGSize(width: 0, height: 4)
        view.layer.masksToBounds = false
      }

    case .changed:
      guard let draggingIndex else { return }
      view.center = CGPoint(
        x: location.x - dragTouchOffset.x,
        y: location.y - dragTouchOffset.y
      )
      let targetIndex = nearestSlotIndex(for: view.center)
      guard targetIndex != draggingIndex else { return }

      let movedItem = items.remove(at: draggingIndex)
      items.insert(movedItem, at: targetIndex)
      itemViews.remove(at: draggingIndex)
      itemViews.insert(view, at: targetIndex)
      self.draggingIndex = targetIndex
      layoutItemViews(animated: true, excluding: view)

    case .ended, .cancelled:
      guard let draggingIndex else { return }
      let targetFrame = slotFrame(for: draggingIndex, in: bounds)
      UIView.animate(
        withDuration: 0.25,
        delay: 0,
        usingSpringWithDamping: 0.82,
        initialSpringVelocity: 0.5,
        options: [.curveEaseOut, .beginFromCurrentState]
      ) {
        view.transform = .identity
        view.frame = targetFrame
        view.layer.shadowOpacity = 0
        view.layer.masksToBounds = true
      } completion: { _ in
        self.isDragging = false
        self.draggingView = nil
        self.draggingIndex = nil
        self.onOrderChanged?(self.items)
      }

    default:
      break
    }
  }
}

/**
 支持闭包的 Tap 手势识别器，规避 UITapGestureRecognizer 没有 addAction 的局限性
 */
public class BlockTapGesture: UITapGestureRecognizer {
  private var tapAction: (() -> Void)?

  public init(tapAction: (() -> Void)?) {
    self.tapAction = tapAction
    super.init(target: nil, action: nil)
    self.addTarget(self, action: #selector(handleTap))
  }

  @objc private func handleTap() {
    tapAction?()
  }
}

