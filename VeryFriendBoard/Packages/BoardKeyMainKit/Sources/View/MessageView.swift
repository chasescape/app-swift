//
//  MessageView.swift
//  HamsterKeyboardKit
//
//  Created by morse on 2026/05/26.
//

import UIKit
import SnapKit
import BoardUIKit
import BoardCoreKit
import BoardNetWork

public class MessageView: BoardNibOpenedLessView {
  public var onContentHeightChange: ((CGFloat) -> Void)?
  public private(set) var preferredContentHeight: CGFloat = 144
  private let maximumContentHeight: CGFloat = 250

  private let keyboardContext: KeyboardContext
  private var currentMode: String = /* smartReply */ "G9SLAqjFEtHZd9D+iAnfnA==".qr_decrypt() // /* smartReply */ "G9SLAqjFEtHZd9D+iAnfnA==".qr_decrypt() or /* expressForMe */ "RjYIcW2hINPYN5Zqm9GyZg==".qr_decrypt()
  
  private var currentInputText: String = ""
  private var inputResetVersion = 0
  private var templates: [String] = []
  private var isLoading: Bool = false
  private var emptyHint: String = /* 请在输入框输入文本后点击【确定】生成 */ "Wkq5RsnuA/vHnVbF14sFJeVgUWWyR/uDPJLMSkExDMDhnYxW78DH4Ratu02v7qLWlYgjARCpAd8gvEyb5QPcUg==".qr_decrypt()
  
  // UI 元素
  private let inputContainer = UIView()
  private let placeholderLabel = UILabel()
  private let inputTextLabel = UILabel()
  private let cursorView = UIView()
  private let confirmButton = UIButton(type: .custom)
  
  private let cardsScrollView = UIScrollView()
  private let cardsStackView = UIStackView()
  
  /// 消息标头（包含返回按钮与 智能回复/替我表达 选项卡）
  private lazy var headerBar: UIView = {
    let bar = UIView()
    bar.translatesAutoresizingMaskIntoConstraints = false
    
    // 1. 左侧返回按钮
    let backButton = UIButton(type: .custom)
    let config = UIImage.SymbolConfiguration(font: .systemFont(ofSize: 17, weight: .semibold))
    backButton.setImage(UIImage(systemName: /* chevron.left */ "ipVuMSM4A2g8pooRuQb5vg==".qr_decrypt(), withConfiguration: config), for: .normal)
    backButton.layer.cornerRadius = 18
    backButton.backgroundColor = .white
    backButton.tintColor = .darkGray
    backButton.layer.shadowColor = UIColor.black.cgColor
    backButton.layer.shadowOffset = CGSize(width: 0, height: 1)
    backButton.layer.shadowRadius = 1.5
    backButton.layer.shadowOpacity = 0.12
    
    backButton.addAction(UIAction(handler: { _ in
      UIView.animate(withDuration: 0.1, animations: {
        backButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
      }) { _ in
        UIView.animate(withDuration: 0.1) {
          backButton.transform = .identity
        }
      }
      NotificationCenter.default.post(
        name: NSNotification.Name(/* ToggleMessagePanelNotification */ "PF5EoWR3zZzRxy5NZfYprHU91diAHwX1QaHHFTuxabM=".qr_decrypt()),
        object: false
      )
    }), for: .touchUpInside)
    
    bar.addSubview(backButton)
    backButton.snp.makeConstraints { make in
      make.leading.equalToSuperview().offset(16)
      make.centerY.equalToSuperview()
      make.width.height.equalTo(36)
    }
    
    // 2. 中间 “智能回复” 与 “替我表达” 选项卡
    let segmentedContainer = UIView()
    segmentedContainer.backgroundColor = .white
    segmentedContainer.layer.cornerRadius = 18
    segmentedContainer.layer.shadowColor = UIColor.black.cgColor
    segmentedContainer.layer.shadowOffset = CGSize(width: 0, height: 1)
    segmentedContainer.layer.shadowRadius = 1.5
    segmentedContainer.layer.shadowOpacity = 0.12
    
    let smartReplyBtn = UIButton(type: .custom)
    smartReplyBtn.setTitle(/* 智能回复 */ "m/eSIU9Lwal/Y83pv7LT6A==".qr_decrypt(), for: .normal)
    smartReplyBtn.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
    smartReplyBtn.layer.cornerRadius = 15
    
    let expressForMeBtn = UIButton(type: .custom)
    expressForMeBtn.setTitle(/* 替我表达 */ "2HZbya5uDqmHg9eJ6nCS1A==".qr_decrypt(), for: .normal)
    expressForMeBtn.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
    expressForMeBtn.layer.cornerRadius = 15
    
    let isDark = keyboardContext.colorScheme == .dark
    let activeBg: UIColor = UIColor(red: 92/255, green: 124/255, blue: 246/255, alpha: 1)
    let inactiveTextColor = isDark ? UIColor(white: 0.7, alpha: 1.0) : UIColor(white: 0.35, alpha: 1.0)
    
    smartReplyBtn.backgroundColor = activeBg
    smartReplyBtn.setTitleColor(.white, for: .normal)
    expressForMeBtn.backgroundColor = .clear
    expressForMeBtn.setTitleColor(inactiveTextColor, for: .normal)
    
    smartReplyBtn.addAction(UIAction(handler: { [weak smartReplyBtn, weak expressForMeBtn] _ in
      smartReplyBtn?.backgroundColor = activeBg
      smartReplyBtn?.setTitleColor(.white, for: .normal)
      smartReplyBtn?.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
      
      expressForMeBtn?.backgroundColor = .clear
      expressForMeBtn?.setTitleColor(inactiveTextColor, for: .normal)
      expressForMeBtn?.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
      
      NotificationCenter.default.post(name: NSNotification.Name(/* MessageViewModeChanged */ "Rp+zGeuL43Oe52BVEzMtdn0Yp8dKM//ToiM7/WPZ22s=".qr_decrypt()), object: /* smartReply */ "G9SLAqjFEtHZd9D+iAnfnA==".qr_decrypt())
    }), for: .touchUpInside)
    
    expressForMeBtn.addAction(UIAction(handler: { [weak smartReplyBtn, weak expressForMeBtn] _ in
      expressForMeBtn?.backgroundColor = activeBg
      expressForMeBtn?.setTitleColor(.white, for: .normal)
      expressForMeBtn?.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
      
      smartReplyBtn?.backgroundColor = .clear
      smartReplyBtn?.setTitleColor(inactiveTextColor, for: .normal)
      smartReplyBtn?.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
      
      NotificationCenter.default.post(name: NSNotification.Name(/* MessageViewModeChanged */ "Rp+zGeuL43Oe52BVEzMtdn0Yp8dKM//ToiM7/WPZ22s=".qr_decrypt()), object: /* expressForMe */ "RjYIcW2hINPYN5Zqm9GyZg==".qr_decrypt())
    }), for: .touchUpInside)
    
    segmentedContainer.addSubview(smartReplyBtn)
    segmentedContainer.addSubview(expressForMeBtn)
    
    smartReplyBtn.snp.makeConstraints { make in
      make.leading.equalToSuperview().offset(3)
      make.top.equalToSuperview().offset(3)
      make.bottom.equalToSuperview().offset(-3)
      make.width.equalTo(88)
    }
    
    expressForMeBtn.snp.makeConstraints { make in
      make.trailing.equalToSuperview().offset(-3)
      make.top.equalToSuperview().offset(3)
      make.bottom.equalToSuperview().offset(-3)
      make.width.equalTo(88)
      make.leading.equalTo(smartReplyBtn.snp.trailing).offset(2)
    }
    
    bar.addSubview(segmentedContainer)
    segmentedContainer.snp.makeConstraints { make in
      make.centerX.equalToSuperview()
      make.centerY.equalToSuperview()
      make.height.equalTo(36)
    }
    
    return bar
  }()
  
  public init(keyboardContext: KeyboardContext) {
    self.keyboardContext = keyboardContext
    super.init(frame: .zero)
    setupSubview()
    setupNotification()
    renderCards()
  }
  
  deinit {
    NotificationCenter.default.removeObserver(self)
  }

  public override func layoutSubviews() {
    super.layoutSubviews()
    guard bounds.width > 32 else { return }
    let contentHeight = cardsStackView.systemLayoutSizeFitting(
      CGSize(width: bounds.width - 32, height: UIView.layoutFittingCompressedSize.height),
      withHorizontalFittingPriority: .required,
      verticalFittingPriority: .fittingSizeLevel
    ).height
    // Header 44 + input gap 4 + input 36 + results gap 8 + bottom inset 8.
    let height = min(ceil(100 + contentHeight), maximumContentHeight)
    guard abs(preferredContentHeight - height) > 0.5 else { return }
    preferredContentHeight = height
    onContentHeightChange?(height)
  }
  
  // MARK: - Public Input Control Methods for Keyboard Typing
  
  public func appendInputText(_ text: String) {
    currentInputText += text
    inputTextLabel.text = currentInputText
    placeholderLabel.isHidden = !currentInputText.isEmpty
  }
  
  public func deleteInputText() {
    guard !currentInputText.isEmpty else { return }
    currentInputText.removeLast()
    inputTextLabel.text = currentInputText
    placeholderLabel.isHidden = !currentInputText.isEmpty
  }
  
  public func clearInputText() {
    dismissInputPasteMenu()
    inputResetVersion += 1
    currentInputText = ""
    inputTextLabel.text = ""
    placeholderLabel.isHidden = false
  }

  public override var canBecomeFirstResponder: Bool { true }

  public override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
    action == #selector(paste(_:)) && UIPasteboard.general.hasStrings
  }

  public override func paste(_ sender: Any?) {
    guard let text = UIPasteboard.general.string, !text.isEmpty else {
      showPasteFailure()
      return
    }
    appendInputText(text)
  }

  public override func canPaste(_ itemProviders: [NSItemProvider]) -> Bool {
    itemProviders.contains { $0.canLoadObject(ofClass: NSString.self) }
  }

  public override func paste(itemProviders: [NSItemProvider]) {
    guard let provider = itemProviders.first(where: { $0.canLoadObject(ofClass: NSString.self) }) else {
      showPasteFailure()
      return
    }
    let resetVersion = inputResetVersion
    provider.loadObject(ofClass: NSString.self) { [weak self] object, _ in
      DispatchQueue.main.async {
        guard let self = self, self.inputResetVersion == resetVersion else { return }
        guard let text = object as? String, !text.isEmpty else {
          self.showPasteFailure()
          return
        }
        self.appendInputText(text)
      }
    }
  }

  @objc private func handleInputLongPress(_ gesture: UILongPressGestureRecognizer) {
    guard gesture.state == .began else { return }
    guard UIPasteboard.general.hasStrings else {
      showPasteFailure()
      return
    }
    guard becomeFirstResponder() else { return }
    if #available(iOS 16.0, *),
       let interaction = inputContainer.interactions.first(where: { $0 is UIEditMenuInteraction }) as? UIEditMenuInteraction {
      let configuration = UIEditMenuConfiguration(identifier: nil, sourcePoint: gesture.location(in: inputContainer))
      interaction.presentEditMenu(with: configuration)
    } else {
      UIMenuController.shared.showMenu(from: inputContainer, rect: inputContainer.bounds)
    }
  }

  private func dismissInputPasteMenu() {
    if #available(iOS 16.0, *) {
      (inputContainer.interactions.first(where: { $0 is UIEditMenuInteraction }) as? UIEditMenuInteraction)?.dismissMenu()
    } else {
      UIMenuController.shared.hideMenu()
    }
  }

  private func showPasteFailure() {
    let message = "剪贴板中没有可粘贴的文字"
    if templates.isEmpty && !isLoading {
      emptyHint = message
      renderCards()
    }
    UIAccessibility.post(notification: .announcement, argument: message)
  }
  
  private func setupNotification() {
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleModeChanged(_:)),
      name: NSNotification.Name(/* MessageViewModeChanged */ "Rp+zGeuL43Oe52BVEzMtdn0Yp8dKM//ToiM7/WPZ22s=".qr_decrypt()),
      object: nil
    )
  }
  
  @objc private func handleModeChanged(_ notification: Notification) {
    guard let mode = notification.object as? String else { return }
    self.currentMode = mode
    
    // 重置输入与状态
    self.clearInputText()
    self.cursorView.isHidden = false
    self.templates = []
    self.isLoading = false
    
    if mode == /* smartReply */ "G9SLAqjFEtHZd9D+iAnfnA==".qr_decrypt() {
      placeholderLabel.text = /* 请输入对方说的话，点击确定生成高情商回复 */ "JIpxuUzBLaWEWXrXxmSHZGjvt7QgVjXfBW0q2yItcP5tkRKEDp2UnwNtmlM0k2dQbQdZJXWq+SwyTg+SG5DEXQ==".qr_decrypt()
    } else {
      placeholderLabel.text = /* 请输入要表达的要点，点击确定生成高情商表达 */ "3X1ETaiHI8ALsbYAupVpvVWKYQGiM6C9kzX+SJAZ2mQTu+iUecVLepnBvaAdOgORFIprcI7LTQxPXzvi57ZMLQ==".qr_decrypt()
    }
    
    self.emptyHint = /* 请在输入框输入文本后点击【确定】生成 */ "Wkq5RsnuA/vHnVbF14sFJeVgUWWyR/uDPJLMSkExDMDhnYxW78DH4Ratu02v7qLWlYgjARCpAd8gvEyb5QPcUg==".qr_decrypt()
    self.renderCards()
  }
  
  private func renderCards() {
    defer {
      cardsScrollView.setContentOffset(.zero, animated: false)
      setNeedsLayout()
    }
    let isDark = keyboardContext.colorScheme == .dark
    cardsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
    
    if isLoading {
      let loadingCard = createHintCardView(text: /* 🤖 正在智能生成中，请稍候... */ "dDsRxVA7ux/EH0mK3rbzXiWLf2ae9JaJWiEkLkd53G2EP2OFrsmvKdDdus160F0s".qr_decrypt(), isDark: isDark)
      cardsStackView.addArrangedSubview(loadingCard)
      return
    }
    
    if templates.isEmpty {
      let emptyCard = createHintCardView(text: "💡 \(emptyHint)", isDark: isDark)
      cardsStackView.addArrangedSubview(emptyCard)
      return
    }
    
    for text in templates {
      let card = createCardView(text: text, isDark: isDark)
      cardsStackView.addArrangedSubview(card)
    }
  }
  
  private func createHintCardView(text: String, isDark: Bool) -> UIView {
    let card = UIView()
    card.layer.cornerRadius = 8
    card.backgroundColor = isDark ? UIColor(white: 0.18, alpha: 1.0) : .white
    card.layer.borderColor = isDark ? UIColor(white: 0.3, alpha: 1.0).cgColor : UIColor(red: 228/255, green: 231/255, blue: 240/255, alpha: 1).cgColor
    card.layer.borderWidth = 1
    
    let label = UILabel()
    label.text = text
    label.font = .systemFont(ofSize: 13, weight: .regular)
    label.textColor = isDark ? .lightGray : .gray
    label.textAlignment = .center
    label.numberOfLines = 0
    card.addSubview(label)
    
    label.snp.makeConstraints { make in
      make.leading.equalToSuperview().offset(12)
      make.trailing.equalToSuperview().offset(-12)
      make.top.bottom.equalToSuperview().inset(12)
    }
    
    card.snp.makeConstraints { make in
      make.height.greaterThanOrEqualTo(44)
    }
    
    return card
  }
  
  private func createCardView(text: String, isDark: Bool) -> UIView {
    let card = UIView()
    card.layer.cornerRadius = 8
    card.backgroundColor = isDark ? UIColor(white: 0.18, alpha: 1.0) : .white
    card.layer.borderColor = isDark ? UIColor(white: 0.3, alpha: 1.0).cgColor : UIColor(red: 228/255, green: 231/255, blue: 240/255, alpha: 1).cgColor
    card.layer.borderWidth = 1
    
    // 点击逻辑：上屏并缩放
    let cardTap = BlockTapGesture { [weak self] in
      guard let self = self else { return }
      self.keyboardContext.textDocumentProxy.insertText(text)
      
      UIView.animate(withDuration: 0.1, animations: {
        card.transform = CGAffineTransform(scaleX: 0.98, y: 0.98)
      }) { _ in
        UIView.animate(withDuration: 0.1) {
          card.transform = .identity
        }
      }
    }
    card.addGestureRecognizer(cardTap)
    card.isUserInteractionEnabled = true
    
    // 长回答完整换行，超过面板最大高度后在结果容器内滚动。
    let label = UILabel()
    label.text = text
    label.font = .systemFont(ofSize: 13, weight: .medium)
    label.textColor = isDark ? .white : .darkGray
    label.numberOfLines = 0
    label.lineBreakMode = .byWordWrapping
    card.addSubview(label)
    
    // 右侧复制/上屏图标 ❐
    let iconLabel = UILabel()
    iconLabel.text = /* ❐ */ "Ntz2RRWf89Y1BfzUtWYStw==".qr_decrypt()
    iconLabel.font = .systemFont(ofSize: 14, weight: .medium)
    iconLabel.textColor = isDark ? .lightGray : .gray
    card.addSubview(iconLabel)
    
    iconLabel.snp.makeConstraints { make in
      make.trailing.equalToSuperview().offset(-14)
      make.centerY.equalToSuperview()
      make.width.height.equalTo(18)
    }
    
    label.snp.makeConstraints { make in
      make.leading.equalToSuperview().offset(14)
      make.top.bottom.equalToSuperview().inset(12)
      make.trailing.equalTo(iconLabel.snp.leading).offset(-8)
    }
    
    card.snp.makeConstraints { make in
      make.height.greaterThanOrEqualTo(44)
    }
    
    return card
  }
  
  private func setupSubview() {
    backgroundColor = .clear
    clipsToBounds = true
    let isDark = keyboardContext.colorScheme == .dark
    
    // 1. 顶部 Header 标头
    addSubview(headerBar)
    headerBar.snp.makeConstraints { make in
      make.top.leading.trailing.equalToSuperview()
      make.height.equalTo(44)
    }
    
    // 2. 输入行容器
    let inputRow = UIView()
    addSubview(inputRow)
    inputRow.snp.makeConstraints { make in
      make.top.equalTo(headerBar.snp.bottom).offset(4)
      make.leading.equalToSuperview().offset(16)
      make.trailing.equalToSuperview().offset(-16)
      make.height.equalTo(36)
    }
    
    // 输入框盒样式
    inputContainer.backgroundColor = isDark ? UIColor(white: 0.18, alpha: 1.0) : .white
    inputContainer.layer.cornerRadius = 8
    inputContainer.layer.borderColor = isDark ? UIColor(white: 0.3, alpha: 1.0).cgColor : UIColor(red: 228/255, green: 231/255, blue: 240/255, alpha: 1).cgColor
    inputContainer.layer.borderWidth = 1
    inputContainer.clipsToBounds = true
    inputRow.addSubview(inputContainer)
    pasteConfiguration = UIPasteConfiguration(forAccepting: NSString.self)
    inputContainer.addGestureRecognizer(UILongPressGestureRecognizer(target: self, action: #selector(handleInputLongPress(_:))))
    if #available(iOS 16.0, *) {
      inputContainer.addInteraction(UIEditMenuInteraction(delegate: nil))
    }
    
    // 占位符 Label
    placeholderLabel.text = /* 请输入对方说的话，点击确定生成高情商回复 */ "JIpxuUzBLaWEWXrXxmSHZGjvt7QgVjXfBW0q2yItcP5tkRKEDp2UnwNtmlM0k2dQbQdZJXWq+SwyTg+SG5DEXQ==".qr_decrypt()
    placeholderLabel.font = .systemFont(ofSize: 13)
    placeholderLabel.textColor = isDark ? .gray : .lightGray
    inputContainer.addSubview(placeholderLabel)
    placeholderLabel.snp.makeConstraints { make in
      make.leading.equalToSuperview().offset(10)
      make.trailing.lessThanOrEqualToSuperview().offset(-10)
      make.centerY.equalToSuperview()
    }
    
    // 真实输入文本展示 Label
    inputTextLabel.font = .systemFont(ofSize: 13, weight: .medium)
    inputTextLabel.textColor = isDark ? .white : .darkGray
    inputTextLabel.lineBreakMode = .byTruncatingHead
    inputContainer.addSubview(inputTextLabel)
    inputTextLabel.snp.makeConstraints { make in
      make.leading.equalToSuperview().offset(10)
      make.trailing.lessThanOrEqualToSuperview().offset(-14)
      make.centerY.equalToSuperview()
    }
    
    // 光标动效
    cursorView.backgroundColor = UIColor(red: 92/255, green: 124/255, blue: 246/255, alpha: 1)
    inputContainer.addSubview(cursorView)
    cursorView.snp.makeConstraints { make in
      make.leading.equalTo(inputTextLabel.snp.trailing).offset(2)
      make.centerY.equalToSuperview()
      make.width.equalTo(1.5)
      make.height.equalTo(15)
    }
    
    // 让光标闪烁
    UIView.animate(withDuration: 0.8, delay: 0, options: [.repeat, .autoreverse], animations: {
      self.cursorView.alpha = 0
    }, completion: nil)
    
    // 确定按钮
    confirmButton.setTitle(/* 确定 */ "3ILbEd4apRV9CVjt7zIDtw==".qr_decrypt(), for: .normal)
    confirmButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
    confirmButton.layer.cornerRadius = 8
    confirmButton.backgroundColor = isDark ? UIColor(white: 0.28, alpha: 1.0) : UIColor(red: 92/255, green: 124/255, blue: 246/255, alpha: 1)
    confirmButton.setTitleColor(.white, for: .normal)
    inputRow.addSubview(confirmButton)
    
    confirmButton.snp.makeConstraints { make in
      make.trailing.equalToSuperview()
      make.top.bottom.equalToSuperview()
      make.width.equalTo(64)
    }
    
    inputContainer.snp.makeConstraints { make in
      make.leading.top.bottom.equalToSuperview()
      make.trailing.equalTo(confirmButton.snp.leading).offset(-10)
    }
    
    // 点击【确定】按钮动作：真正调用 BoardNetWork 接口生成卡片！
    confirmButton.addAction(UIAction(handler: { [weak self] _ in
      guard let self = self else { return }
      
      // 点击缩放动效
      UIView.animate(withDuration: 0.1, animations: {
        self.confirmButton.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
      }) { _ in
        UIView.animate(withDuration: 0.1) {
          self.confirmButton.transform = .identity
        }
      }
      
      let query = self.currentInputText.trimmingCharacters(in: .whitespacesAndNewlines)
      guard !query.isEmpty else {
        self.emptyHint = /* 请输入文本内容后再点击【确定】 */ "V+NCUmqFufmrBIRlf6bQHkxsdDPo8C9FfdeOhhFOvELvqUVTt1mVDk4rAYuPgPYy".qr_decrypt()
        self.templates = []
        self.renderCards()
        return
      }
      
      self.isLoading = true
      self.renderCards()
      self.fetchAIReply(query: query)
    }), for: .touchUpInside)
    
    // 3. 卡片垂直可滚动容器 (支持超过 3 个项目时平滑上下滑动)
    cardsScrollView.showsVerticalScrollIndicator = true
    cardsScrollView.alwaysBounceVertical = false
    cardsScrollView.contentInsetAdjustmentBehavior = .never
    addSubview(cardsScrollView)
    
    cardsScrollView.snp.makeConstraints { make in
      make.top.equalTo(inputRow.snp.bottom).offset(8)
      make.leading.equalToSuperview().offset(16)
      make.trailing.equalToSuperview().offset(-16)
      make.bottom.equalToSuperview().offset(-8)
    }
    
    cardsStackView.axis = .vertical
    cardsStackView.spacing = 8
    cardsStackView.alignment = .fill
    cardsScrollView.addSubview(cardsStackView)
    
    cardsStackView.snp.makeConstraints { make in
      make.edges.equalTo(cardsScrollView.contentLayoutGuide)
      make.width.equalTo(cardsScrollView.frameLayoutGuide)
    }
  }
  
  // MARK: - BoardNetWork 真实 API 调用与解析
  
  private func fetchAIReply(query: String) {
    let demandType = currentMode == /* smartReply */ "G9SLAqjFEtHZd9D+iAnfnA==".qr_decrypt() ? /* reply */ "Nqt8NBbjIrICnK0gTSPPCw==".qr_decrypt() : /* express */ "Odcif7oNq9aEuPfs8f4SKQ==".qr_decrypt()
    let payload: [String: String] = [
      /* originalText */ "NgZDYIuMBkCBrA6YtGonCg==".qr_decrypt(): query,
      /* demandType */ "QdIxuGibwQCBaKXWswXABA==".qr_decrypt(): demandType
    ]
    
    let usrMsg: String
    if let data = try? JSONSerialization.data(withJSONObject: payload, options: []),
       let str = String(data: data, encoding: .utf8) {
      usrMsg = str
    } else {
      usrMsg = query
    }
    
    let deviceID = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
    let timestamp = Int64(Date().timeIntervalSince1970 * 1000)
    let sessionId = "\(deviceID)-\(timestamp)"
    
    let requestBody: [String: Any] = [
      /* appName */ "hXBI/0mZhz7w91lWxRJhmg==".qr_decrypt(): /* 好友输入法 */ "J6IbkyfAAB7uBa1LCUyFVg==".qr_decrypt(),
      /* enableCitation */ "p7UiUWQW/irhUeaZABlDpg==".qr_decrypt(): true,
      /* enableSystemMemory */ "twNI0eNkc7Am//qf5BgQoURk9nby6a0VnB1aPTPIerQ=".qr_decrypt(): true,
      /* enableWebSearch */ "EjfWv+hRUiVzweLxU8+ekA==".qr_decrypt(): true,
      /* multiChat */ "Z80A8iiZQ6F88ovimEeBFg==".qr_decrypt(): true,
      /* prdId */ "aCqYE1NwYTgEkHshD0Iq7A==".qr_decrypt(): BoardManager.shared.getProductCode(),
      /* saveChatHistory */ "cDpiDT3zyS8MRzuUzUZ9QA==".qr_decrypt(): false,
      /* sessionId */ "Tu7EuyRWb8amVDSHYLz73w==".qr_decrypt(): sessionId,
      /* theme */ "3h262rPtx1H8i+uqkbZxCw==".qr_decrypt(): /* haoyongjianpan */ "F5M6BDMFXGl6TcNVnRcdFw==".qr_decrypt(),
      /* usrMsg */ "prBs9/EYS15FIWxE1NoVMg==".qr_decrypt(): usrMsg
    ]
    
    DrIdiotlightMullet().deflateOutfaceInterlocutor(
      PressphotographerKetembillatree.messageTc,
      putinNumerateParenchyma: .post,
      shackAwakenCulvert: [/* data */ "xeO8eHiBaoXxHvPdIM82vA==".qr_decrypt(): requestBody]
    ) { [weak self] response in
      DispatchQueue.main.async {
        guard let self = self else { return }
        self.isLoading = false
        let parsedList = self.parseResponseContent(from: response)
        if parsedList.isEmpty {
          self.emptyHint = /* 生成无结果，请换个表述试一试 */ "b7GSpECbebCh1JFZ/Es2d4W3Yc4PbE54rspqtaaGi+Udl6AhKLW8qaN9vOciZg67".qr_decrypt()
          self.templates = []
        } else {
          self.templates = parsedList
        }
        self.renderCards()
      }
    } blockJawboneMorphology: { [weak self] code, msg in
      DispatchQueue.main.async {
        guard let self = self else { return }
        self.isLoading = false
        self.emptyHint = msg.isEmpty ? /* 网络请求失败，请稍后重试 */ "sAMpptkSKcGBEDrgTnGebNXiMF4Bys/LAfiRDNeAM6qPWBvV9c/5juOEdErw6CUY".qr_decrypt() : msg
        self.templates = []
        self.renderCards()
      }
    }
  }
  
  private func parseResponseContent(from response: Any) -> [String] {
    var rawContent: String = ""
    if let str = response as? String {
      rawContent = str
    } else if let dict = response as? [String: Any] {
      let dataDict = dict[/* data */ "xeO8eHiBaoXxHvPdIM82vA==".qr_decrypt()] as? [String: Any] ?? dict
      if let msgDict = dataDict[/* message */ "Q6hwwwHj4mdiJu0uFpeWpQ==".qr_decrypt()] as? [String: Any],
         let content = msgDict[/* content */ "wgSJXNeq4dVFUQeKTlNBiw==".qr_decrypt()] as? String {
        rawContent = content
      } else if let content = dataDict[/* content */ "wgSJXNeq4dVFUQeKTlNBiw==".qr_decrypt()] as? String {
        rawContent = content
      }
    }
    
    let trimmed = rawContent.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return [] }
    
    // 尝试 JSON 解析 resultList
    if let data = trimmed.data(using: .utf8),
       let json = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
      if let resultList = json[/* resultList */ "RFnqrCGx1D5bLURBuNsAjA==".qr_decrypt()] as? [String] {
        let cleaned = resultList
          .map { self.cleanOptionPrefix($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
          .filter { !$0.isEmpty }
        if !cleaned.isEmpty { return cleaned }
      }
      if let msg = json[/* msg */ "sc/Oa0IjY25iKnmnporGwA==".qr_decrypt()] as? String {
        let trimmedMsg = self.cleanOptionPrefix(msg.trimmingCharacters(in: .whitespacesAndNewlines))
        if !trimmedMsg.isEmpty { return [trimmedMsg] }
      }
    }
    
    // 按行切割
    let lines = trimmed
      .components(separatedBy: .newlines)
      .map { self.cleanOptionPrefix($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
      .filter { !$0.isEmpty }
    
    return lines.isEmpty ? [cleanOptionPrefix(trimmed)] : lines
  }
  
  private func cleanOptionPrefix(_ text: String) -> String {
    let pattern = #"^\s*(?:[\d一二三四五六七八九十]+[\.、)]|[-*•])\s*"#
    return text.replacingOccurrences(of: pattern, with: "", options: .regularExpression)
  }
}
