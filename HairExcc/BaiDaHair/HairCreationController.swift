import PhotosUI
import SnapKit
import UIKit

final class HairPhotoStrip: UIView, PHPickerViewControllerDelegate {
  enum SelectionStyle { case cornerCheck, outlined }
  let draft: CreationDraft
  weak var owner: UIViewController?
  var onChange: (() -> Void)?
  private let stack = UIStackView()
  private let cardStyle: Bool
  private let selectionStyle: SelectionStyle
  init(
    draft: CreationDraft, owner: UIViewController, cardStyle: Bool = false,
    selectionStyle: SelectionStyle = .cornerCheck
  ) {
    self.draft = draft
    self.owner = owner
    self.cardStyle = cardStyle
    self.selectionStyle = selectionStyle
    super.init(frame: .zero)
    if draft.photo == nil || draft.photo?.image == nil {
      draft.photo = HairStore.shared.recentValidPhoto()
    }
    let scroll = UIScrollView()
    scroll.showsHorizontalScrollIndicator = false
    addSubview(scroll)
    scroll.snp.makeConstraints { $0.edges.equalToSuperview() }
    stack.axis = .horizontal
    stack.spacing = cardStyle ? 8 : 10
    scroll.addSubview(stack)
    stack.snp.makeConstraints {
      $0.edges.equalTo(scroll.contentLayoutGuide)
      $0.height.equalTo(scroll.frameLayoutGuide)
    }
    snp.makeConstraints { $0.height.equalTo(cardStyle ? 108 : 116) }
    reload()
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  func reload() {
    stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
    let pick: UIButton
    if cardStyle {
      pick = HairPhotoUploadButton(frame: .zero)
      pick.addAction(UIAction { [weak self] _ in self?.chooseNew() }, for: .touchUpInside)
    } else {
      pick = hairButton("选新照片", symbol: "plus.circle.fill") { [weak self] in self?.chooseNew() }
      pick.configuration?.imagePlacement = .top
      pick.configuration?.background.backgroundColor = .white
      pick.configuration?.background.cornerRadius = 16
      pick.configuration?.contentInsets = .init(top: 12, leading: 4, bottom: 12, trailing: 4)
    }
    pick.snp.makeConstraints { $0.width.equalTo(96) }
    stack.addArrangedSubview(pick)
    var photos = HairStore.shared.photos.filter { $0.file != nil && $0.image != nil }
    if let current = draft.photo, current.file != nil,
      !photos.contains(where: { $0.id == current.id })
    {
      photos.append(current)
    }
    for photo in photos {
      let selected = draft.photo?.id == photo.id
      let tile = UIButton(type: .custom)
      tile.clipsToBounds = true
      tile.layer.cornerRadius = 16
      let outlined = selected && selectionStyle == .outlined
      tile.backgroundColor = outlined ? .hairMint : .clear
      let image = UIImageView(image: photo.image)
      image.contentMode = .scaleAspectFill
      image.clipsToBounds = true
      image.layer.cornerRadius = outlined ? 12 : 16
      image.isUserInteractionEnabled = false
      tile.addSubview(image)
      image.snp.makeConstraints { $0.edges.equalToSuperview().inset(outlined ? 4 : 0) }
      if selected {
        let check = UIImageView(image: UIImage(systemName: "checkmark"))
        check.tintColor = outlined ? .white : .hairInk
        check.backgroundColor = outlined ? .hairInk : .hairMint
        check.layer.cornerRadius = outlined ? 10 : 9
        check.contentMode = .center
        check.preferredSymbolConfiguration = .init(pointSize: outlined ? 10 : 9, weight: .bold)
        tile.addSubview(check)
        check.snp.makeConstraints {
          $0.trailing.equalToSuperview().inset(outlined ? 6 : 4)
          if outlined {
            $0.bottom.equalToSuperview().inset(6)
          } else {
            $0.top.equalToSuperview().inset(4)
          }
          $0.size.equalTo(outlined ? 20 : 18)
        }
      }
      tile.accessibilityLabel = "使用这张照片"
      tile.accessibilityValue = selected ? "已选中" : "未选中"
      tile.addAction(
        UIAction { [weak self] _ in
          guard let self else { return }
          guard photo.image != nil else {
            self.photoError()
            return
          }
          self.draft.photo = photo
          HairStore.shared.usePhoto(photo)
          self.reload()
          self.onChange?()
        }, for: .touchUpInside)
      tile.tag = photos.firstIndex(where: { $0.id == photo.id }) ?? 0
      let long = UILongPressGestureRecognizer(target: self, action: #selector(deletePhoto(_:)))
      tile.addGestureRecognizer(long)
      tile.accessibilityIdentifier = photo.id
      tile.snp.makeConstraints { $0.width.equalTo(96) }
      stack.addArrangedSubview(tile)
    }
  }
  func chooseNew() {
    var config = PHPickerConfiguration(photoLibrary: .shared())
    config.filter = .images
    config.selectionLimit = 1
    let picker = PHPickerViewController(configuration: config)
    picker.delegate = self
    owner?.present(picker, animated: true)
  }
  func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
    picker.dismiss(animated: true)
    guard let provider = results.first?.itemProvider else { return }
    guard provider.canLoadObject(ofClass: UIImage.self) else {
      photoError()
      return
    }
    provider.loadObject(ofClass: UIImage.self) { [weak self] object, error in
      DispatchQueue.main.async {
        guard let self, self.window != nil else { return }
        guard error == nil, let image = object as? UIImage else {
          self.photoError()
          return
        }
        do {
          self.draft.photo = try HairStore.shared.addPhoto(image)
          self.reload()
          self.onChange?()
        } catch { self.photoError() }
      }
    }
  }
  @objc private func deletePhoto(_ gesture: UILongPressGestureRecognizer) {
    guard gesture.state == .began, let id = gesture.view?.accessibilityIdentifier else { return }
    let alert = HairConfirmationController { [weak self] in
      guard let self else { return }
      let wasSelected = self.draft.photo?.id == id
      HairStore.shared.deletePhoto(id)
      if wasSelected {
        self.draft.photo = nil
      }
      self.reload()
      self.onChange?()
    }
    owner?.present(alert, animated: true)
  }
  private func photoError() {
    let alert = UIAlertController(
      title: "照片暂时无法使用", message: "图片读取失败，请重新选择一张照片。", preferredStyle: .alert)
    alert.addAction(
      UIAlertAction(title: "重新选图", style: .default) { [weak self] _ in self?.chooseNew() })
    alert.addAction(UIAlertAction(title: "取消", style: .cancel))
    owner?.present(alert, animated: true)
  }
}

private final class HairPhotoUploadButton: UIButton {
  private let outline = CAShapeLayer()
  override init(frame: CGRect) {
    super.init(frame: frame)
    outline.fillColor = UIColor.clear.cgColor
    outline.strokeColor = UIColor(hex: 0xBBBBBB).cgColor
    outline.lineWidth = 1
    outline.lineDashPattern = [4, 4]
    layer.addSublayer(outline)
    let plus = UIImageView(image: UIImage(systemName: "plus.circle.fill"))
    plus.tintColor = .hairInk
    plus.contentMode = .scaleAspectFit
    let label = hairLabel("上传照片", size: 16, weight: .medium, color: UIColor(hex: 0x646368))
    label.textAlignment = .center
    let content = hairVertical([plus, label], spacing: 6)
    content.isUserInteractionEnabled = false
    addSubview(content)
    content.snp.makeConstraints {
      $0.center.equalToSuperview()
      $0.leading.trailing.equalToSuperview().inset(8)
    }
    plus.snp.makeConstraints { $0.height.equalTo(30) }
    accessibilityLabel = "上传照片"
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func layoutSubviews() {
    super.layoutSubviews()
    outline.frame = bounds
    outline.path =
      UIBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), cornerRadius: 16).cgPath
  }
}

final class HairConfirmationController: UIViewController {
  enum Style { case photo, workDeletion, annotationDeletion, membership, saveFailure }
  private let onDelete: () -> Void
  private let heading: String
  private let detail: String
  private let cancelTitle: String
  private let confirmTitle: String
  private let style: Style
  private let card = UIView()

  init(
    title: String = "确定删除这张照片吗？",
    message: String = "仅删除当前选择的原图，您已生成的新发型作品不会受到影响",
    cancelTitle: String = "取消", confirmTitle: String = "删除", style: Style = .photo,
    onDelete: @escaping () -> Void
  ) {
    self.onDelete = onDelete
    heading = title
    detail = message
    self.cancelTitle = cancelTitle
    self.confirmTitle = confirmTitle
    self.style = style
    super.init(nibName: nil, bundle: nil)
    modalPresentationStyle = .overFullScreen
    modalTransitionStyle = .crossDissolve
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor =
      style == .membership ? UIColor(hex: 0x4D4D4D)
      : UIColor.black.withAlphaComponent(style == .photo ? 0.55 : 0.7)
    view.accessibilityViewIsModal = true

    card.backgroundColor = .white
    card.layer.cornerRadius = 24
    view.addSubview(card)
    card.snp.makeConstraints {
      $0.centerX.equalToSuperview()
      $0.centerY.equalToSuperview().offset(style == .photo || style == .saveFailure ? 0 : -49.5)
      $0.width.equalTo(312).priority(.high)
      $0.leading.greaterThanOrEqualTo(view.safeAreaLayoutGuide).offset(24)
      $0.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).inset(24)
    }

    let title = hairLabel(heading, size: style == .photo ? 18 : 20, weight: .semibold)
    title.textAlignment = .center
    title.accessibilityTraits.insert(.header)
    let message = hairLabel(
      detail, size: 14,
      color: UIColor(hex: 0x888888))
    message.textAlignment = style == .membership || style == .saveFailure ? .center : .left
    if style != .photo {
      let paragraph = NSMutableParagraphStyle()
      paragraph.minimumLineHeight = 21
      paragraph.alignment = message.textAlignment
      message.attributedText = NSAttributedString(
        string: detail, attributes: [.paragraphStyle: paragraph])
    }
    let cancel = button(
      cancelTitle, background: UIColor(hex: 0xECECEC), foreground: UIColor(hex: 0xB8B8B8))
    cancel.addAction(
      UIAction { [weak self] _ in self?.dismiss(animated: true) }, for: .touchUpInside)
    let delete = button(
      confirmTitle,
      background: style == .annotationDeletion ? UIColor(hex: 0xFFF0F2) : .hairInk,
      foreground: style == .annotationDeletion ? UIColor(hex: 0xFF7D85) : .hairMint)
    delete.addAction(
      UIAction { [weak self] _ in
        guard let self else { return }
        self.view.isUserInteractionEnabled = false
        self.dismiss(animated: true, completion: self.onDelete)
      }, for: .touchUpInside)
    let buttons = hairHorizontal([cancel, delete], spacing: 10)
    if style == .photo {
      let messageContainer = UIView()
      messageContainer.addSubview(message)
      message.snp.makeConstraints {
        $0.top.bottom.equalToSuperview()
        $0.leading.trailing.equalToSuperview().inset(20)
      }
      let content = hairVertical([title, messageContainer, buttons], spacing: 12)
      card.addSubview(content)
      content.snp.makeConstraints {
        $0.top.equalToSuperview().offset(24)
        $0.leading.trailing.bottom.equalToSuperview().inset(16)
      }
    } else {
      [title, message, buttons].forEach(card.addSubview)
      title.snp.makeConstraints {
        $0.top.equalToSuperview().offset(24)
        $0.leading.trailing.equalToSuperview().inset(16)
        $0.height.greaterThanOrEqualTo(28)
      }
      message.snp.makeConstraints {
        $0.top.equalTo(title.snp.bottom).offset(8)
        $0.centerX.equalToSuperview()
        $0.width.equalToSuperview().multipliedBy(240.0 / 312)
        $0.height.greaterThanOrEqualTo(style == .membership || style == .saveFailure ? 21 : 42)
      }
      buttons.snp.makeConstraints {
        $0.top.equalTo(message.snp.bottom).offset(18)
        $0.leading.trailing.equalToSuperview().inset(16)
        $0.bottom.equalToSuperview().inset(16)
      }
    }
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    guard style != .photo else { return }
    let a = UIAdapter(size: view.bounds.size, safeArea: view.safeAreaInsets)
    card.snp.updateConstraints {
      $0.width.equalTo(a.w(312)).priority(.high)
      $0.centerY.equalToSuperview().offset(style == .saveFailure ? 0 : -a.h(49.5))
    }
  }

  private func button(_ title: String, background: UIColor, foreground: UIColor) -> UIButton {
    let button = UIButton(type: .system)
    button.setTitle(title, for: .normal)
    button.setTitleColor(foreground, for: .normal)
    button.titleLabel?.font = UIFontMetrics.default.scaledFont(
      for: .systemFont(ofSize: 16, weight: .semibold))
    button.titleLabel?.adjustsFontForContentSizeCategory = true
    button.backgroundColor = background
    button.layer.cornerRadius = 28
    button.snp.makeConstraints { $0.height.greaterThanOrEqualTo(56) }
    return button
  }

  override func accessibilityPerformEscape() -> Bool {
    dismiss(animated: true)
    return true
  }
}

extension UIViewController {
  func presentMembershipUnavailable() {
    HairSDKService.shared.presentMembership(from: self)
  }
}

final class HairColorPicker: UIView {
  private let draft: CreationDraft
  var onChange: (() -> Void)?
  private let large: Bool
  private let compact: Bool
  private var circles: [Int: UIImageView] = [:]
  private var checks: [Int: UIImageView] = [:]
  private var buttons: [Int: UIButton] = [:]
  init(draft: CreationDraft, large: Bool = false, compact: Bool = false) {
    self.draft = draft
    self.large = large
    self.compact = compact
    super.init(frame: .zero)
    reload()
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  func reload() {
    subviews.forEach { $0.removeFromSuperview() }
    circles.removeAll()
    checks.removeAll()
    buttons.removeAll()
    let circleSize: CGFloat = 46
    let order = large ? [0, 2, 1, 3, 4, 5] : Array(HairStore.colors.indices)
    let items = order.map { index -> UIView in
      let button = UIButton(type: .custom)
      let circle = hairImage(HairStore.colorAssets[index], mode: .scaleAspectFit)
      circle.isUserInteractionEnabled = false
      circle.layer.cornerRadius = circleSize / 2
      button.addSubview(circle)
      circle.snp.makeConstraints {
        $0.top.equalToSuperview().offset(large || compact ? 0 : 4)
        $0.centerX.equalToSuperview()
        $0.size.equalTo(circleSize)
      }
      if index == 0 {
        let preserve = hairImage("design_a34c0", mode: .scaleAspectFit)
        button.addSubview(preserve)
        preserve.snp.makeConstraints {
          $0.center.equalTo(circle)
          $0.size.equalTo(circleSize * 0.55)
        }
      }
      let check = UIImageView(image: UIImage(systemName: "checkmark"))
      check.tintColor = .hairInk
      check.backgroundColor = .hairMint
      check.layer.cornerRadius = 9
      check.preferredSymbolConfiguration = .init(pointSize: 9, weight: .semibold)
      check.contentMode = .center
      button.addSubview(check)
      check.snp.makeConstraints {
        $0.top.trailing.equalTo(circle)
        $0.size.equalTo(18)
      }
      let label = hairLabel(HairStore.colors[index], size: large ? 16 : 13)
      label.textAlignment = .center
      label.numberOfLines = 1
      button.addSubview(label)
      label.snp.makeConstraints {
        $0.top.equalTo(circle.snp.bottom).offset(8)
        $0.centerX.equalToSuperview()
      }
      button.snp.makeConstraints { $0.width.equalTo(large ? (index == 0 ? 64 : 48) : 64) }
      button.accessibilityLabel = HairStore.colors[index]
      button.addAction(
        UIAction { [weak self] _ in
          guard let self else { return }
          self.draft.color = index
          self.updateSelection()
          self.onChange?()
        }, for: .touchUpInside)
      circles[index] = circle
      checks[index] = check
      buttons[index] = button
      return button
    }
    let row = hairScrollRow(items, spacing: large ? 10 : 8)
    addSubview(row)
    row.snp.makeConstraints { $0.edges.equalToSuperview() }
    snp.remakeConstraints { $0.height.equalTo(large || compact ? 76 : 85) }
    updateSelection()
  }
  private func updateSelection() {
    for (index, button) in buttons {
      let selected = index == draft.color
      button.accessibilityValue = selected ? "已选中" : "未选中"
      checks[index]?.isHidden = !selected
      circles[index]?.layer.borderWidth = selected && !large ? 2 : 0
      circles[index]?.layer.borderColor = UIColor.hairMint.cgColor
    }
  }
}

final class HairCreationController: HairFlowController {
  let draft: CreationDraft
  let onSubmit: (UUID) -> Void
  init(draft: CreationDraft, onSubmit: @escaping (UUID) -> Void) {
    self.draft = draft
    self.onSubmit = onSubmit
    super.init(nibName: nil, bundle: nil)
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func render() {
    if draft.video {
      renderMotionSheet()
      return
    }
    pageTitle = draft.inherited ? "" : "制作" + draft.title
    onBack = { [weak self] in
      self?.dismiss(animated: true)
    }
    if !draft.inherited {
      title("选择照片", size: 18)
      let photos = HairPhotoStrip(draft: draft, owner: self)
      photos.onChange = { [weak self] in
        guard let self else { return }
        self.footer.arrangedSubviews.compactMap { $0 as? UIButton }.forEach {
          $0.isEnabled = self.draft.photo != nil || self.draft.sourceResult != nil
        }
      }
      add(photos)
    }
    if !draft.inherited { title("选择发色", size: 18) }
    add(HairColorPicker(draft: draft, compact: draft.inherited))
    let submit = hairButton("开始制作", primary: true)
    { [weak self] in self?.submit() }
    submit.configuration?.image = UIImage(named: "detailimgMagicWandTo2")?.withRenderingMode(.alwaysOriginal)
    submit.configuration?.imagePadding = 6
    submit.isEnabled = draft.photo != nil || draft.sourceResult != nil

    footer.addArrangedSubview(submit)
  }
  override func customizeHeader() {
    guard draft.video || draft.inherited else { return }
    header.subviews.compactMap { $0 as? UILabel }.forEach { $0.removeFromSuperview() }
    let heading = hairLabel(draft.video ? (draft.inherited ? "选择动作" : "选择照片") : "选择发色", size: a.w(18), weight: .semibold)
    header.addSubview(heading)
    heading.snp.makeConstraints {
      $0.leading.equalToSuperview().offset(a.w(20))
      $0.centerY.equalToSuperview()
    }
    if let close = header.subviews.compactMap({ $0 as? UIButton }).first {
      close.snp.remakeConstraints {
        $0.trailing.equalToSuperview().inset(a.w(16))
        $0.centerY.equalToSuperview()
      }
    }
  }
  override func layoutPage() {
    super.layoutPage()
    guard draft.video || draft.inherited else { return }
    header.snp.remakeConstraints {
      $0.top.leading.trailing.equalToSuperview()
      $0.height.equalTo(a.w(48))
    }
    footer.snp.remakeConstraints {
      $0.leading.trailing.equalToSuperview().inset(a.w(16))
      $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(a.w(8))
      $0.height.equalTo(a.w(56))
    }
    scroll.snp.remakeConstraints {
      $0.top.equalTo(header.snp.bottom).offset(a.w(draft.video ? 8 : 4))
      $0.leading.trailing.equalToSuperview()
      $0.bottom.equalTo(footer.snp.top).offset(-a.w(draft.video ? 16 : 12))
    }
    body.spacing = a.w(16)
    body.snp.remakeConstraints {
      $0.edges.equalTo(scroll.contentLayoutGuide).inset(UIEdgeInsets(top: 0, left: a.w(20), bottom: 0, right: 0))
      $0.width.equalTo(scroll.frameLayoutGuide).offset(-a.w(20))
    }
  }

  private func renderMotionSheet() {
    pageTitle = ""
    onBack = { [weak self] in self?.dismiss(animated: true) }
    if !draft.inherited {
      let photos = HairPhotoStrip(
        draft: draft, owner: self, cardStyle: true, selectionStyle: .outlined)
      photos.onChange = { [weak self] in
        guard let self else { return }
        self.footer.arrangedSubviews.compactMap { $0 as? UIButton }.forEach {
          $0.isEnabled = self.draft.photo != nil || self.draft.sourceResult != nil
        }
      }
      add(photos)
      let motionHeading = hairLabel("选择动作", size: a.w(18), weight: .semibold)
      add(motionHeading)
      body.setCustomSpacing(a.w(10), after: motionHeading)
    }
    let choices = HairStore.motions.enumerated().map { i, name -> UIView in
      let button = UIButton(type: .custom)
      let image = hairImage("detailimgRectangle15")
      image.layer.cornerRadius = a.w(16)
      image.isUserInteractionEnabled = false
      button.addSubview(image)
      image.snp.makeConstraints {
        $0.top.leading.trailing.equalToSuperview()
        $0.height.equalTo(a.w(108))
      }
      let check = UIImageView(image: UIImage(systemName: "checkmark"))
      check.tintColor = .hairInk
      check.backgroundColor = .hairMint
      check.layer.cornerRadius = a.w(10)
      check.contentMode = .center
      check.preferredSymbolConfiguration = .init(pointSize: a.w(10), weight: .semibold)
      check.isHidden = draft.motion != i
      button.addSubview(check)
      check.snp.makeConstraints {
        $0.top.trailing.equalTo(image).inset(a.w(4))
        $0.size.equalTo(a.w(20))
      }
      let label = hairLabel(name, size: a.w(16))
      label.textAlignment = .center
      button.addSubview(label)
      label.snp.makeConstraints {
        $0.top.equalTo(image.snp.bottom).offset(a.w(8))
        $0.leading.trailing.bottom.equalToSuperview()
        $0.height.equalTo(a.w(22))
      }
      button.snp.makeConstraints { $0.width.equalTo(a.w(96)) }
      button.accessibilityLabel = name
      button.accessibilityValue = draft.motion == i ? "已选中" : "未选中"
      button.addAction(UIAction { [weak self] _ in
        self?.draft.motion = i
        self?.rebuild()
      }, for: .touchUpInside)
      return button
    }
    let row = hairScrollRow(choices, spacing: a.w(8))
    row.snp.makeConstraints { $0.height.equalTo(a.w(138)) }
    add(row)
    let submit = hairButton("开始制作", primary: true) { [weak self] in self?.submit() }
    submit.configuration?.image = UIImage(named: "detailimgMagicWandTo2")?.withRenderingMode(.alwaysOriginal)
    submit.configuration?.imagePadding = 6
    submit.isEnabled = draft.photo != nil || draft.sourceResult != nil
    footer.addArrangedSubview(submit)
  }
  private func submit() {
    guard HairStore.shared.entitled else {
      message("暂时无法制作", "照片和选择已保留。会员权益与正式购买接口尚未接入。")
      return
    }
    guard draft.photo?.image != nil || draft.sourceResult != nil else {
      message("照片暂时无法使用", "请重新选择照片。")
      return
    }
    footer.arrangedSubviews.compactMap { $0 as? UIButton }.forEach { $0.isEnabled = false }
    let taskID = HairStore.shared.submit(draft)
    dismiss(animated: true) { [onSubmit] in onSubmit(taskID) }
  }
}

final class HairOptionsController: HairFlowController {
  let mode: HairFunction
  let draft: CreationDraft
  private var lengthCards: [UIButton] = []
  private var lengthChecks: [UIImageView] = []
  init(mode: HairFunction, resuming saved: CreationDraft? = nil) {
    self.mode = mode
    draft = HairStore.shared.draft(
      key: "option-" + mode.rawValue, style: HairStyle.samples[0], function: mode)
    if let saved { draft.restore(from: saved) }
    super.init(nibName: nil, bundle: nil)
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func viewDidLoad() {
    super.viewDidLoad()
    if mode == .volume {
      let background = HairGenerationBackground()
      background.isUserInteractionEnabled = false
      view.insertSubview(background, at: 0)
      background.snp.makeConstraints { $0.edges.equalToSuperview() }
    }
  }
  override func customizeHeader() {
    guard mode == .volume || mode == .color,
      let back = header.subviews.compactMap({ $0 as? UIButton }).first
    else {
      return
    }
    back.configuration?.background.backgroundColor = .white
    back.configuration?.background.cornerRadius = a.s(16)
    back.configuration?.preferredSymbolConfigurationForImage = .init(
      pointSize: a.s(12), weight: .medium)
    back.configuration?.contentInsets = .zero
    back.snp.remakeConstraints {
      $0.leading.equalToSuperview().offset(a.w(16))
      $0.centerY.equalToSuperview()
      $0.size.equalTo(a.s(32))
    }
  }
  override func render() {
    if mode == .volume {
      renderLengthOptions()
      return
    }
    pageTitle = mode == .bangs ? "试刘海" : mode == .volume ? "长头发" : "换发色"
    if mode == .color {
      let photos = HairPhotoStrip(draft: draft, owner: self, cardStyle: true)
      photos.onChange = { [weak self] in
        guard let self else { return }
        self.footer.arrangedSubviews.compactMap { $0 as? UIButton }.forEach {
          $0.isEnabled = self.draft.photo != nil
        }
      }
      add(colorPanel("选择照片", child: photos, bottom: 26))
      add(colorPanel("选择发色", child: HairColorPicker(draft: draft, large: true), bottom: 20))
      let submit = hairButton("开始制作", primary: true) { [weak self] in
        guard let self else { return }
        guard HairStore.shared.entitled else {
          self.message("暂时无法制作", "照片与选色已保留，请查看可用权益。")
          return
        }
        guard self.draft.photo?.image != nil else {
          self.message("请重新选择照片")
          return
        }
        let id = HairStore.shared.submit(self.draft)
        self.push(HairProgressController(taskID: id))
      }
      submit.isEnabled = draft.photo != nil
      submit.configuration?.image = UIImage(named: "detailimgMagicWandTo2")?.preparingThumbnail(
        of: CGSize(width: 20, height: 20))
      submit.configuration?.imagePadding = 6

      footer.addArrangedSubview(submit)
    } else {
      if mode == .volume {
        title("想让头发长多少？", size: 22)
        hint("在原有发型上延长，保留喜欢的感觉")
      }
      let names = mode == .bangs ? ["八字刘海", "空气刘海", "侧分刘海", "无刘海"] : ["自然加长", "明显加长"]
      for row in stride(from: 0, to: names.count, by: 2) {
        add(
          hairHorizontal(
            (row..<min(row + 2, names.count)).map { i in
              let image = hairImage(
                mode == .volume
                  ? "hairLength_\(i)"
                  : [
                    "imgRectangle279335673", "imgRectangle279335671", "imgRectangle279335675",
                    "imgRectangle279335674",
                  ][i], mode: mode == .volume ? .scaleAspectFit : .scaleAspectFill)
              image.snp.makeConstraints { $0.height.equalTo(self.a.w(mode == .volume ? 230 : 210)) }
              let label = hairLabel(
                names[i] + (draft.option == i ? "  ✓" : ""), size: 16, weight: .semibold)
              label.textAlignment = .center
              let stack = hairVertical([image, label], spacing: 10)
              let button = UIButton(type: .custom)
              button.addSubview(stack)
              stack.isUserInteractionEnabled = false
              stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(8) }
              button.backgroundColor = .white
              button.layer.cornerRadius = 24
              button.clipsToBounds = true
              button.layer.borderWidth = draft.option == i ? 2 : 0
              button.layer.borderColor = UIColor.hairMint.cgColor
              button.accessibilityLabel = names[i]
              button.accessibilityValue = draft.option == i ? "已选中" : "未选中"
              button.addAction(
                UIAction { [weak self] _ in
                  self?.draft.option = i
                  self?.rebuild()
                }, for: .touchUpInside)
              return button
            }))
      }
      action(mode == .volume ? "下一步" : "试试这个刘海") { [weak self] in
        guard let self else { return }
        self.presentHairCreation(self.draft) { [weak self] in
          self?.push(HairProgressController(taskID: $0))
        }
      }
    }
  }

  private func colorPanel(_ title: String, child: UIView, bottom: CGFloat) -> UIView {
    let panel = UIView()
    panel.backgroundColor = .white
    panel.layer.cornerRadius = a.s(16)
    panel.clipsToBounds = true
    let label = hairLabel(title, size: a.s(18), weight: .semibold)
    panel.addSubview(label)
    panel.addSubview(child)
    label.snp.makeConstraints {
      $0.top.leading.equalToSuperview().offset(16)
      $0.trailing.lessThanOrEqualToSuperview().inset(16)
      $0.height.greaterThanOrEqualTo(25)
    }
    child.snp.makeConstraints {
      $0.top.equalTo(label.snp.bottom).offset(12)
      $0.leading.equalToSuperview().offset(16)
      $0.trailing.equalToSuperview()
      $0.bottom.equalToSuperview().inset(bottom)
    }
    return panel
  }

  private func renderLengthOptions() {
    lengthCards.removeAll()
    lengthChecks.removeAll()
    pageTitle = ""
    let heading = hairLabel("先选长度，再上传照片", size: a.s(26), weight: .semibold)
    heading.textAlignment = .center
    heading.snp.makeConstraints { $0.height.greaterThanOrEqualTo(a.h(36)) }
    let detail = hairLabel("一张清晰正脸照，轻松预览不同长发效果", size: a.s(16), color: UIColor(hex: 0xBEBEBE))
    detail.textAlignment = .center
    detail.snp.makeConstraints { $0.height.greaterThanOrEqualTo(a.h(22)) }
    let intro = hairVertical([heading, detail], spacing: a.h(7))
    let introSlot = UIView()
    introSlot.addSubview(intro)
    intro.snp.makeConstraints {
      $0.top.equalToSuperview().offset(a.h(4))
      $0.leading.trailing.bottom.equalToSuperview()
    }
    add(introSlot)
    body.setCustomSpacing(a.h(33), after: introSlot)

    let titles = ["轻度延长", "深度延长"]
    let details = ["小幅拉长，更贴近真实原发丝", "明显变长，快速看出长发变化"]
    for index in 0..<2 {
      let card = UIButton(type: .custom)
      card.backgroundColor = .white
      card.layer.cornerRadius = a.s(16)
      let image = hairImage("hairLength_\(index)", mode: .scaleAspectFit)
      image.backgroundColor = UIColor(hex: 0xEEEEEE)
      image.layer.cornerRadius = a.s(12)
      let title = hairLabel(titles[index], size: a.s(18), weight: .semibold)
      let detail = hairLabel(details[index], size: a.s(12), color: UIColor(hex: 0xBEBEBE))
      let text = hairVertical([title, detail], spacing: a.h(8))
      let check = UIImageView()
      check.backgroundColor = draft.option == index ? .hairMint : UIColor(hex: 0xE5E5E5)
      check.layer.cornerRadius = a.s(13)
      if draft.option == index {
        check.image = UIImage(systemName: "checkmark")
        check.tintColor = .hairInk
        check.preferredSymbolConfiguration = .init(pointSize: a.s(11), weight: .medium)
        check.contentMode = .center
      }
      for child in [image, text, check] {
        child.isUserInteractionEnabled = false
        card.addSubview(child)
      }
      card.snp.makeConstraints { $0.height.greaterThanOrEqualTo(a.s(145)) }
      image.snp.makeConstraints {
        $0.leading.top.bottom.equalToSuperview().inset(a.s(12))
        $0.width.equalTo(a.s(100))
        $0.height.equalTo(a.s(121))
      }
      text.snp.makeConstraints {
        $0.leading.equalTo(image.snp.trailing).offset(a.w(12))
        $0.trailing.equalToSuperview().inset(a.w(16))
        $0.centerY.equalToSuperview()
        $0.top.greaterThanOrEqualToSuperview().offset(a.s(30))
        $0.bottom.lessThanOrEqualToSuperview().inset(a.s(12))
      }
      check.snp.makeConstraints {
        $0.top.trailing.equalToSuperview().inset(a.s(12))
        $0.size.equalTo(a.s(26))
      }
      card.accessibilityLabel = titles[index]
      card.accessibilityValue = draft.option == index ? "已选中" : "未选中"
      card.accessibilityHint = details[index]
      card.addAction(
        UIAction { [weak self] _ in
          guard let self else { return }
          self.draft.option = index
          self.updateLengthSelection()
        }, for: .touchUpInside)
      lengthCards.append(card)
      lengthChecks.append(check)
      add(card)
      body.setCustomSpacing(a.h(12), after: card)
    }
    let next = hairButton("下一步", primary: true) { [weak self] in
      guard let self else { return }
      self.presentHairCreation(self.draft) { [weak self] in
        self?.push(HairProgressController(taskID: $0))
      }
    }
    next.configuration?.image = UIImage(named: "detailimgMagicWandTo2")?.preparingThumbnail(
      of: CGSize(width: 20, height: 20))
    next.configuration?.imagePadding = 6
    footer.addArrangedSubview(next)
  }

  private func updateLengthSelection() {
    for (index, card) in lengthCards.enumerated() {
      let selected = draft.option == index
      card.accessibilityValue = selected ? "已选中" : "未选中"
      let check = lengthChecks[index]
      check.backgroundColor = selected ? .hairMint : UIColor(hex: 0xE5E5E5)
      check.image = selected ? UIImage(systemName: "checkmark") : nil
      check.tintColor = .hairInk
      check.preferredSymbolConfiguration = .init(pointSize: a.s(11), weight: .medium)
      check.contentMode = .center
    }
  }
}
