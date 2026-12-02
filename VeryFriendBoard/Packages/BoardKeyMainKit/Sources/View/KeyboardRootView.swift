//
//  KeyboardRootView.swift
//
//
//  Created by morse on 2023/8/14.
//

import Combine
import BoardCoreKit
import BoardUIKit
import OSLog
import UIKit

/**
 键盘根视图
 */
class KeyboardRootView: BoardNibOpenedLessView {
  var onKeyboardHeightChange: ((CGFloat?) -> Void)?
  private var lastReportedKeyboardHeight: CGFloat?
  private var primaryMessageHeightConstraint: NSLayoutConstraint?
  public typealias KeyboardWidth = CGFloat
  public typealias KeyboardItemWidth = CGFloat

  // MARK: - Properties

  private let keyboardLayoutProvider: KeyboardLayoutProvider
  private let actionHandler: KeyboardActionHandler
  private let appearance: KeyboardAppearance
  private let layoutConfig: KeyboardLayoutConfiguration
  private var actionCalloutContext: ActionCalloutContext
  private var calloutContext: KeyboardCalloutContext
  private var inputCalloutContext: InputCalloutContext
  private var keyboardContext: KeyboardContext
  private var rimeContext: RimeContext

  private var subscriptions = Set<AnyCancellable>()

  /// 当前键盘类型
  private var currentKeyboardType: KeyboardType

  /// 当前屏幕方向
  private var interfaceOrientation: InterfaceOrientation

  /// 当前界面样式
  private var userInterfaceStyle: UIUserInterfaceStyle

  /// 键盘是否浮动
  private var isKeyboardFloating: Bool

  /// 工具栏收起时约束
  private var toolbarCollapseDynamicConstraints = [NSLayoutConstraint]()

  /// 工具栏展开时约束
  private var toolbarExpandDynamicConstraints = [NSLayoutConstraint]()

  /// 工具栏高度约束
  private var toolbarHeightConstraint: NSLayoutConstraint?

  /// 候选文字视图状态
  private var candidateViewState: CandidateBarView.State

  /// 非主键盘的临时键盘Cache
  // private var tempKeyboardViewCache: [KeyboardType: UIView] = [:]

  // MARK: - 计算属性

//  private var actionCalloutStyle: KeyboardActionCalloutStyle {
//    var style = appearance.actionCalloutStyle
//    let insets = layoutConfig.buttonInsets
//    style.callout.buttonInset = insets
//    return style
//  }

//  private var inputCalloutStyle: KeyboardInputCalloutStyle {
//    var style = appearance.inputCalloutStyle
//    let insets = layoutConfig.buttonInsets
//    style.callout.buttonInset = insets
//    return style
//  }

  // MARK: - subview

  /// 26键键盘，包含默认中文26键及英文26键
  /// 注意：计算属性， 在 primaryKeyboardView 闭包中按需创建
  private var standerSystemKeyboard: StanderSystemKeyboard {
    let view = StanderSystemKeyboard(
      keyboardLayoutProvider: keyboardLayoutProvider,
      appearance: appearance,
      actionHandler: actionHandler,
      keyboardContext: keyboardContext,
      rimeContext: rimeContext,
      calloutContext: calloutContext
    )
    view.translatesAutoresizingMaskIntoConstraints = false
    return view
  }

  /// 中文九宫格键盘
  /// 注意：计算属性， 在 primaryKeyboardView 闭包中按需创建
  private var chineseNineGridKeyboardView: ChineseNineGridKeyboard {
    let view = ChineseNineGridKeyboard(
      keyboardLayoutProvider: keyboardLayoutProvider,
      actionHandler: actionHandler,
      appearance: appearance,
      keyboardContext: keyboardContext,
      calloutContext: calloutContext,
      rimeContext: rimeContext
    )
    view.translatesAutoresizingMaskIntoConstraints = false
    return view
  }

  /// 数字九宫格键盘
  /// 注意：计算属性
  private var numericNineGridKeyboardView: UIView {
    let view = NumericNineGridKeyboard(
      actionHandler: actionHandler,
      appearance: appearance,
      keyboardContext: keyboardContext,
      calloutContext: calloutContext,
      rimeContext: rimeContext
    )
    view.translatesAutoresizingMaskIntoConstraints = false
    return view
  }

  /// 符号分类键盘
  /// 注意：计算属性
  private var classifySymbolicKeyboardView: ClassifySymbolicKeyboard {
    let view = ClassifySymbolicKeyboard(
      actionHandler: actionHandler,
      appearance: appearance,
      layoutProvider: keyboardLayoutProvider,
      keyboardContext: keyboardContext
    )
    view.translatesAutoresizingMaskIntoConstraints = false
    return view
  }

  /// emoji键盘
  /// 注意：计算属性
  private var emojisKeyboardView: UIView {
    // TODO:
    let view = UIView()
    view.backgroundColor = .red
    view.translatesAutoresizingMaskIntoConstraints = false
    return view
  }

  /// 背景图片
  private lazy var backgroundImageView: UIImageView = {
    let imageView = UIImageView()
    let backType = BoardManager.shared.getBackType()
    imageView.image = UIImage(named: "pan\(backType)", in: .hamsterKeyboard, compatibleWith: nil)
    imageView.contentMode = .scaleAspectFill
    imageView.clipsToBounds = true
    imageView.translatesAutoresizingMaskIntoConstraints = false
    return imageView
  }()

  /// 工具栏
  private lazy var toolbarView: UIView = {
    let view = KeyboardToolbarView(appearance: appearance, actionHandler: actionHandler, keyboardContext: keyboardContext, rimeContext: rimeContext)
    view.translatesAutoresizingMaskIntoConstraints = false
    return view
  }()

  /// 消息视图 (展开时放置在 Toolbar 顶端)
  private lazy var messageView: MessageView = {
    let view = MessageView(keyboardContext: keyboardContext)
    view.translatesAutoresizingMaskIntoConstraints = false
    view.isHidden = true
    view.onContentHeightChange = { [weak self] height in
      guard let self else { return }
      self.messageViewHeightConstraint?.constant = height
      self.setNeedsLayout()
      self.superview?.setNeedsLayout()
    }
    return view
  }()

  private var messageViewHeightConstraint: NSLayoutConstraint?
  private var toolbarTopToRootConstraint: NSLayoutConstraint?
  private var toolbarTopToMessageViewConstraint: NSLayoutConstraint?

  /// 主键盘
  private lazy var primaryKeyboardView: UIView = {
    let targetType: KeyboardType
    if SpeechToTextAppBridge.shared.isRecordingActive {
      targetType = .custom(named: "audioRecording", case: .lowercased)
    } else {
      let sortOrder = BoardManager.shared.getKeyboardSortOrder()
      if let first = sortOrder.first, let mappedType = KeyboardType.from(sortId: first) {
        targetType = mappedType
      } else {
        targetType = keyboardContext.keyboardType
      }
    }
    if let view = chooseKeyboard(keyboardType: targetType) {
      return view
    }
    return standerSystemKeyboard
  }()

  // MARK: - Initializations

  /**
   Create a system keyboard with custom button views.

   The provided `buttonView` builder will be used to build
   the full button view for every layout item.

   - Parameters:
     - keyboardLayoutProvider: The keyboard layout provider to use.
     - appearance: The keyboard appearance to use.
     - actionHandler: The action handler to use.
     - autocompleteContext: The autocomplete context to use.
     - autocompleteToolbar: The autocomplete toolbar mode to use.
     - autocompleteToolbarAction: The action to trigger when tapping an autocomplete suggestion.
     - keyboardContext: The keyboard context to use.
     - calloutContext: The callout context to use.
     - width: The keyboard width.
   */
  public init(
    keyboardLayoutProvider: KeyboardLayoutProvider,
    appearance: KeyboardAppearance,
    actionHandler: KeyboardActionHandler,
    keyboardContext: KeyboardContext,
    calloutContext: KeyboardCalloutContext?,
    rimeContext: RimeContext
  ) {
    self.keyboardLayoutProvider = keyboardLayoutProvider
    self.layoutConfig = .standard(for: keyboardContext)
    self.actionHandler = actionHandler
    self.appearance = appearance
    self.keyboardContext = keyboardContext
    self.calloutContext = calloutContext ?? .disabled
    self.actionCalloutContext = calloutContext?.action ?? .disabled
    self.inputCalloutContext = calloutContext?.input ?? .disabled
    self.rimeContext = rimeContext
    self.candidateViewState = keyboardContext.candidatesViewState
    self.currentKeyboardType = keyboardContext.keyboardType
    self.interfaceOrientation = keyboardContext.interfaceOrientation
    self.isKeyboardFloating = keyboardContext.isKeyboardFloating
    self.userInterfaceStyle = keyboardContext.colorScheme

    super.init(frame: .zero)

    constructViewHierarchy()
    activateViewConstraints()
    setupAppearance()

    combine()
  }

  deinit {
    subviews.forEach { $0.removeFromSuperview() }
  }

  override func setupAppearance() {
    backgroundColor = appearance.backgroundStyle.backgroundColor
    contentMode = .redraw
  }

  // MARK: - Layout

  /// 构建视图层次
  override func constructViewHierarchy() {
    insertSubview(backgroundImageView, at: 0)
    addSubview(messageView)
    if keyboardContext.enableToolbar {
      addSubview(toolbarView)
      addSubview(primaryKeyboardView)
    } else {
      addSubview(primaryKeyboardView)
    }
  }

  /// 激活约束
  override func activateViewConstraints() {
    NSLayoutConstraint.activate([
      backgroundImageView.topAnchor.constraint(equalTo: topAnchor),
      backgroundImageView.bottomAnchor.constraint(equalTo: bottomAnchor),
      backgroundImageView.leadingAnchor.constraint(equalTo: leadingAnchor),
      backgroundImageView.trailingAnchor.constraint(equalTo: trailingAnchor)
    ])

    // messageView 基础约束
    messageViewHeightConstraint = messageView.heightAnchor.constraint(equalToConstant: messageView.preferredContentHeight)
    NSLayoutConstraint.activate([
      messageView.topAnchor.constraint(equalTo: topAnchor),
      messageView.leadingAnchor.constraint(equalTo: leadingAnchor),
      messageView.trailingAnchor.constraint(equalTo: trailingAnchor),
      messageViewHeightConstraint!
    ])

    if keyboardContext.enableToolbar {
      // 工具栏高度约束
      toolbarHeightConstraint = toolbarView.heightAnchor.constraint(equalToConstant: keyboardContext.heightOfToolbar)

      // 工具栏顶部切换约束（收起时贴顶部，展开贴 messageView 底部）
      toolbarTopToRootConstraint = toolbarView.topAnchor.constraint(equalTo: topAnchor)
      toolbarTopToMessageViewConstraint = toolbarView.topAnchor.constraint(equalTo: messageView.bottomAnchor)

      let toolbarStaticConstraint = [
        toolbarView.leadingAnchor.constraint(equalTo: leadingAnchor),
        toolbarView.trailingAnchor.constraint(equalTo: trailingAnchor)
      ]

      toolbarCollapseDynamicConstraints = createToolbarCollapseDynamicConstraints()
      toolbarExpandDynamicConstraints = createToolbarExpandDynamicConstraints()

      NSLayoutConstraint.activate(toolbarStaticConstraint + [toolbarTopToRootConstraint!] + toolbarCollapseDynamicConstraints + [toolbarHeightConstraint!])
      if keyboardContext.isMessagePanelVisible {
        messageView.isHidden = false
        keyboardContext.activeMessageView = messageView
        toolbarTopToRootConstraint?.isActive = false
        toolbarTopToMessageViewConstraint?.isActive = true
      }
    } else {
      NSLayoutConstraint.activate(createNoToolbarConstraints())
    }
  }

  /// 工具栏静态约束（不会发生变动）
  func createToolbarStaticConstraints() -> [NSLayoutConstraint] {
    return [
      toolbarView.leadingAnchor.constraint(equalTo: leadingAnchor),
      toolbarView.trailingAnchor.constraint(equalTo: trailingAnchor)
    ]
  }

  /// 工具栏展开时动态约束
  func createToolbarExpandDynamicConstraints() -> [NSLayoutConstraint] {
    return [
      toolbarView.bottomAnchor.constraint(equalTo: bottomAnchor)
    ]
  }

  /// 工具栏收缩时动态约束
  func createToolbarCollapseDynamicConstraints() -> [NSLayoutConstraint] {
    return [
      primaryKeyboardView.topAnchor.constraint(equalTo: toolbarView.bottomAnchor),
      primaryKeyboardView.bottomAnchor.constraint(equalTo: bottomAnchor),
      primaryKeyboardView.leadingAnchor.constraint(equalTo: leadingAnchor),
      primaryKeyboardView.trailingAnchor.constraint(equalTo: trailingAnchor)
    ]
  }

  /// 无工具栏时约束
  func createNoToolbarConstraints() -> [NSLayoutConstraint] {
    return [
      primaryKeyboardView.topAnchor.constraint(equalTo: topAnchor),
      primaryKeyboardView.bottomAnchor.constraint(equalTo: bottomAnchor),
      primaryKeyboardView.leadingAnchor.constraint(equalTo: leadingAnchor),
      primaryKeyboardView.trailingAnchor.constraint(equalTo: trailingAnchor)
    ]
  }

  func combine() {
    // 监听 Message 面板展开/收起通知，动态调节 3 层垂直布局 (MessageView + Toolbar + 主键盘)
    NotificationCenter.default.publisher(for: NSNotification.Name(/* ToggleMessagePanelNotification */ "PF5EoWR3zZzRxy5NZfYprHU91diAHwX1QaHHFTuxabM=".qr_decrypt()))
      .receive(on: DispatchQueue.main)
      .sink { [weak self] notification in
        guard let self = self else { return }
        let show = notification.object as? Bool ?? false
        self.keyboardContext.isMessagePanelVisible = show
        self.keyboardContext.activeMessageView = show ? self.messageView : nil
        UIView.animate(withDuration: 0.25) {
          if show {
            self.keyboardContext.candidatesViewState = .collapse
            self.messageView.isHidden = false
            self.toolbarTopToRootConstraint?.isActive = false
            self.toolbarTopToMessageViewConstraint?.isActive = true
          } else {
            self.toolbarTopToMessageViewConstraint?.isActive = false
            self.toolbarTopToRootConstraint?.isActive = true
            self.messageView.isHidden = true
          }
          self.layoutIfNeeded()
        }
      }
      .store(in: &subscriptions)

    // 在开启工具栏的状态下，根据候选状态调节候选栏区域大小
    if keyboardContext.enableToolbar {
      keyboardContext.$candidatesViewState
        .receive(on: DispatchQueue.main)
        .sink { [weak self] in
          guard let self = self else { return }
          guard candidateViewState != $0 else { return }
          setNeedsLayout()
        }
        .store(in: &subscriptions)
    }

    // 跟踪 UIUserInterfaceStyle 变化
    keyboardContext.$traitCollection
      .receive(on: DispatchQueue.main)
      .sink { [weak self] in
        guard let self = self else { return }
        guard userInterfaceStyle != $0.userInterfaceStyle else { return }
        userInterfaceStyle = $0.userInterfaceStyle
        setupAppearance()
        if keyboardContext.enableToolbar {
          toolbarView.setNeedsLayout()
        }
        primaryKeyboardView.setNeedsLayout()
      }
      .store(in: &subscriptions)

    // 屏幕方向改变调整按键高度及按键内距
    keyboardContext.$interfaceOrientation
      .receive(on: DispatchQueue.main)
      .sink { [weak self] in
        guard let self = self else { return }
        guard $0 != self.interfaceOrientation else { return }
        self.interfaceOrientation = $0
        self.primaryKeyboardView.setNeedsLayout()
      }
      .store(in: &subscriptions)

    // iPad 浮动模式开启
    keyboardContext.$isKeyboardFloating
      .receive(on: DispatchQueue.main)
      .sink { [weak self] in
        guard let self = self else { return }
        guard self.isKeyboardFloating != $0 else { return }
        self.isKeyboardFloating = $0
        self.primaryKeyboardView.setNeedsLayout()
      }
      .store(in: &subscriptions)

    // 跟踪键盘类型变化
    keyboardContext.keyboardTypePublished
      .receive(on: DispatchQueue.main)
      .sink { [weak self] in
        guard let self = self else { return }
        guard $0 != currentKeyboardType else { return }
        currentKeyboardType = $0

        Logger.statistics.debug("KeyboardRootView keyboardType combine: \($0.yamlString)")

        guard let keyboardView = chooseKeyboard(keyboardType: $0) else {
          Logger.statistics.error("\($0.yamlString) cannot find keyboardView.")
          return
        }

        if keyboardContext.enableToolbar {
          // NSLayoutConstraint.deactivate(toolbarCollapseDynamicConstraints)
          toolbarCollapseDynamicConstraints.removeAll(keepingCapacity: true)
          toolbarExpandDynamicConstraints.removeAll(keepingCapacity: true)

          primaryKeyboardView.subviews.forEach { $0.removeFromSuperview() }
          primaryKeyboardView.removeFromSuperview()

          primaryKeyboardView = keyboardView
          addSubview(primaryKeyboardView)

          // 工具栏收缩时约束
          toolbarCollapseDynamicConstraints = createToolbarCollapseDynamicConstraints()

          // 工具栏展开时约束
          toolbarExpandDynamicConstraints = createToolbarExpandDynamicConstraints()

          NSLayoutConstraint.activate(toolbarCollapseDynamicConstraints)
        } else {
          NSLayoutConstraint.deactivate(constraints)
          primaryKeyboardView.removeFromSuperview()
          primaryKeyboardView = keyboardView
          addSubview(primaryKeyboardView)
          NSLayoutConstraint.activate(createNoToolbarConstraints())
        }
      }
      .store(in: &subscriptions)
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    updateMessageKeyboardHeight()
    // Logger.statistics.debug("KeyboardRootView: layoutSubviews()")

    // 检测候选栏状态是否发生变化
    guard candidateViewState != keyboardContext.candidatesViewState else { return }
    candidateViewState = keyboardContext.candidatesViewState

    // 候选栏收起
    if candidateViewState.isCollapse() {
      // 键盘显示
      toolbarHeightConstraint?.constant = keyboardContext.heightOfToolbar
      addSubview(primaryKeyboardView)
      NSLayoutConstraint.deactivate(toolbarExpandDynamicConstraints)
      NSLayoutConstraint.activate(toolbarCollapseDynamicConstraints)
    } else {
      // 键盘隐藏
      let toolbarHeight = primaryKeyboardView.bounds.height + keyboardContext.heightOfToolbar
      primaryKeyboardView.removeFromSuperview()

      toolbarHeightConstraint?.constant = toolbarHeight
      NSLayoutConstraint.deactivate(toolbarCollapseDynamicConstraints)
      NSLayoutConstraint.activate(toolbarExpandDynamicConstraints)
    }
  }

  private func updateMessageKeyboardHeight() {
    let primaryMessageView = primaryKeyboardView as? MessageView
    guard !messageView.isHidden || primaryMessageView != nil else {
      if lastReportedKeyboardHeight != nil {
        lastReportedKeyboardHeight = nil
        onKeyboardHeightChange?(nil)
      }
      return
    }
    guard bounds.width > 0 else { return }
    let primaryHeight = primaryMessageView?.preferredContentHeight
      ?? primaryKeyboardView.systemLayoutSizeFitting(
        CGSize(width: bounds.width, height: UIView.layoutFittingCompressedSize.height),
        withHorizontalFittingPriority: .required,
        verticalFittingPriority: .fittingSizeLevel
      ).height
    let panelHeight = messageView.isHidden ? 0 : messageView.preferredContentHeight
    let height = ceil(panelHeight + (keyboardContext.enableToolbar ? keyboardContext.heightOfToolbar : 0) + primaryHeight)
    guard height > 0, height.isFinite,
          lastReportedKeyboardHeight.map({ abs($0 - height) > 0.5 }) ?? true else { return }
    lastReportedKeyboardHeight = height
    onKeyboardHeightChange?(height)
  }

  /// 根据键盘类型选择键盘
  func chooseKeyboard(keyboardType: KeyboardType) -> UIView? {
//    // 从 cache 中获取键盘
//    if let tempKeyboardView = tempKeyboardViewCache[keyboardType] {
//      return tempKeyboardView
//    }

    // 生成临时键盘
    var tempKeyboardView: UIView? = nil
    switch keyboardType {
    case .numericNineGrid:
      tempKeyboardView = numericNineGridKeyboardView
    case .classifySymbolic:
      tempKeyboardView = classifySymbolicKeyboardView
    case .emojis:
      tempKeyboardView = emojisKeyboardView
    case .custom(let name, _) where name == "keyboardSelection":
      let view = SettingView(keyboardContext: keyboardContext)
      view.translatesAutoresizingMaskIntoConstraints = false
      tempKeyboardView = view
    case .custom(let name, _) where name == "messageSelection":
      let view = MessageView(keyboardContext: keyboardContext)
      let heightConstraint = view.heightAnchor.constraint(equalToConstant: view.preferredContentHeight)
      heightConstraint.isActive = true
      primaryMessageHeightConstraint = heightConstraint
      view.onContentHeightChange = { [weak self, weak view] height in
        guard let self, let view, self.primaryKeyboardView === view else { return }
        self.primaryMessageHeightConstraint?.constant = height
        self.setNeedsLayout()
      }
      view.translatesAutoresizingMaskIntoConstraints = false
      tempKeyboardView = view
    case .custom(let name, _) where name == "audioRecording":
      let view = RecordingView(
        keyboardContext: keyboardContext,
        openURL: { [weak actionHandler] url in
          // 统一交给键盘控制器处理：优先使用宿主 responder chain，找不到时
          // GoogsboardBaseInputViewController.openUrl 会自动使用 UIApplication 兜底。
          actionHandler?.handle(.url(url))
        }
      )
      view.translatesAutoresizingMaskIntoConstraints = false
      tempKeyboardView = view
    case .alphabetic, .numeric, .symbolic, .chinese, .chineseNumeric, .chineseSymbolic, .custom:
      tempKeyboardView = standerSystemKeyboard
    case .chineseNineGrid:
      tempKeyboardView = chineseNineGridKeyboardView
    default:
      // 注意：非临时键盘类型外的类型直接 return
      Logger.statistics.error("keyboardType: \(keyboardType.yamlString) not match tempKeyboardType")
      return nil
    }

    // 保存 cache
//    tempKeyboardViewCache[keyboardType] = tempKeyboardView
    return tempKeyboardView
  }
}
