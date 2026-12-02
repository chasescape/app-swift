import SnapKit
import UIKit

private func cardCloseButton(label: String, action: @escaping () -> Void) -> UIButton {
  let button = UIButton(type: .custom)
  let circle = UIView()
  circle.backgroundColor = UIColor(hex: 0xE8E8E8)
  circle.layer.cornerRadius = 12
  circle.isUserInteractionEnabled = false
  let icon = UIImageView(image: UIImage(systemName: "xmark"))
  icon.tintColor = UIColor(hex: 0x646368)
  icon.contentMode = .scaleAspectFit
  icon.preferredSymbolConfiguration = .init(pointSize: 10, weight: .semibold)
  button.addSubview(circle)
  circle.addSubview(icon)
  circle.snp.makeConstraints { $0.center.equalToSuperview(); $0.size.equalTo(24) }
  icon.snp.makeConstraints { $0.center.equalToSuperview(); $0.size.equalTo(11) }
  button.snp.makeConstraints { $0.size.equalTo(44) }
  button.accessibilityLabel = label
  button.addAction(UIAction { _ in action() }, for: .touchUpInside)
  return button
}

final class HairAnnotationView: UIView {
  let image: UIImageView
  var marks: [HairMark]
  var active: UUID?
  var onSelect: ((UUID) -> Void)?
  var onPlace: ((CGPoint) -> Void)?
  var pending: CGPoint?
  private let lines = CAShapeLayer()
  private let pendingPin = UIImageView(image: UIImage(systemName: "plus.circle.fill"))
  private var pins: [UIButton] = []
  private var photoRect: CGRect {
    guard let size = image.image?.size, size.width > 0 else { return bounds }
    let scale = max(bounds.width / size.width, bounds.height / size.height)
    let width = size.width * scale
    let height = size.height * scale
    return CGRect(
      x: (bounds.width - width) / 2, y: (bounds.height - height) / 2, width: width, height: height)
  }
  init(imageName: String, marks: [HairMark], active: UUID?) {
    self.image = hairImage(imageName, mode: .scaleAspectFill)
    self.marks = marks
    self.active = active
    super.init(frame: .zero)
    backgroundColor = UIColor(hex: 0xE7E9E4)
    layer.cornerRadius = 16
    clipsToBounds = true
    addSubview(image)
    image.snp.makeConstraints { $0.edges.equalToSuperview() }
    lines.strokeColor = UIColor.white.cgColor
    lines.fillColor = UIColor.clear.cgColor
    lines.lineWidth = 1
    lines.lineDashPattern = [2, 2]
    layer.addSublayer(lines)
    pendingPin.tintColor = .hairMint
    pendingPin.backgroundColor = .hairInk
    pendingPin.layer.cornerRadius = 10
    pendingPin.contentMode = .scaleAspectFit
    pendingPin.isHidden = true
    pendingPin.isUserInteractionEnabled = false
    addSubview(pendingPin)
    for (index, mark) in marks.enumerated() {
      let pin = hairButton("\(index+1)") { [weak self] in self?.onSelect?(mark.id) }
      pin.configuration?.background.backgroundColor = .hairMint
      pin.configuration?.background.cornerRadius = 13
      pin.configuration?.contentInsets = .zero
      pin.accessibilityLabel = "查看标注 \(index+1)"
      addSubview(pin)
      pins.append(pin)
    }
    addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(place(_:))))
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func layoutSubviews() {
    super.layoutSubviews()
    let path = UIBezierPath()
    let rect = photoRect
    for (i, mark) in marks.enumerated() {
      let target = CGPoint(x: rect.minX + rect.width * mark.x, y: rect.minY + rect.height * mark.y)
      let origin = CGPoint(x: bounds.width * (mark.x < 0.5 ? 0.09 : 0.91), y: target.y)
      pins[i].frame = CGRect(x: origin.x - 13, y: origin.y - 13, width: 26, height: 26)
      path.move(to: target)
      path.addLine(to: origin)
    }
    if let pending {
      let point = CGPoint(
        x: rect.minX + rect.width * pending.x, y: rect.minY + rect.height * pending.y)
      pendingPin.frame = CGRect(x: point.x - 10, y: point.y - 10, width: 20, height: 20)
      pendingPin.isHidden = false
    } else {
      pendingPin.isHidden = true
    }
    lines.path = path.cgPath
  }
  @objc private func place(_ recognizer: UITapGestureRecognizer) {
    guard onPlace != nil else { return }
    let point = recognizer.location(in: self)
    let rect = photoRect
    guard rect.contains(point) else { return }
    onPlace?(CGPoint(x: (point.x - rect.minX) / rect.width, y: (point.y - rect.minY) / rect.height))
  }
}

final class HairCardController: HairFlowController {
  let work: HairWork
  private var card: HairCommunicationCard
  private var active: UUID?
  private var markRows: [UUID: UIView] = [:]
  private var generationState = 0  // 0 = loading, 1 = ready, 2 = failed
  init(work: HairWork) {
    self.work = work
    card = HairStore.shared.card(for: work)
    active = card.marks.first?.id
    super.init(nibName: nil, bundle: nil)
    if work.format == .card || HairStore.shared.hasCachedCard(work.id) { generationState = 1 }
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func viewDidLoad() {
    super.viewDidLoad()
    if generationState == 0 { generate() }
  }
  private func generate() {
    generationState = 0
    rebuild()
    let fail = HairStore.shared.analysisShouldFail
    DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
      guard let self else { return }
      self.generationState = fail ? 2 : 1
      if !fail { self.cache() }
      self.rebuild()
    }
  }
  override func layoutPage() {
    super.layoutPage()
    footer.distribution = .fill
  }
  override func render() {
    markRows.removeAll()
    pageTitle = generationState == 1 ? "发型卡" : "生成发型卡"
    let shareTop = UIButton(type: .custom)
    let shareCircle = UIView()
    shareCircle.backgroundColor = .white
    shareCircle.layer.cornerRadius = 16
    shareCircle.isUserInteractionEnabled = false
    let shareImage = UIImageView(image: UIImage(named: "resultShareIcon"))
    shareImage.contentMode = .scaleAspectFit
    shareTop.addSubview(shareCircle)
    shareCircle.addSubview(shareImage)
    shareCircle.snp.makeConstraints { $0.center.equalToSuperview(); $0.size.equalTo(32) }
    shareImage.snp.makeConstraints { $0.center.equalToSuperview(); $0.size.equalTo(20) }
    shareTop.accessibilityLabel = "分享完整发型卡"
    shareTop.addAction(UIAction { [weak self] _ in self?.showShare() }, for: .touchUpInside)
    shareTop.snp.makeConstraints { $0.size.equalTo(44) }
    rightButton = shareTop
    let photo = HairAnnotationView(imageName: card.imageName,
      marks: generationState == 1 ? card.marks : [], active: active)
    photo.snp.makeConstraints { $0.height.equalTo(a.w(340)) }
    photo.onSelect = { [weak self] id in self?.focusMark(id) }
    add(photo)
    guard generationState == 1 else {
      let label = hairLabel(generationState == 0 ? "正在整理剪发标注..." : "暂时未能生成标注...", size: a.s(18), weight: .semibold)
      label.textAlignment = .center
      add(label)
      let detail = hairLabel(generationState == 0 ? "正在整理沟通信息，请稍候" : "原效果已保留，可以重试", size: a.s(14), color: UIColor(hex: 0xBBBBBB))
      detail.textAlignment = .center
      add(detail)
      if generationState == 0 {
        let spinner = UIActivityIndicatorView(style: .medium)
        spinner.startAnimating(); add(spinner)
      } else {
        let row = UIView()
        let retry = hairButton("重新尝试", primary: true, symbol: "arrow.clockwise") { [weak self] in self?.generate() }
        row.addSubview(retry)
        retry.snp.makeConstraints { $0.centerX.top.bottom.equalToSuperview(); $0.width.equalTo(a.w(160)); $0.height.equalTo(48) }
        add(row)
      }
      return
    }
    cardSections(interactive: true, adapter: a).forEach(add)
    let share = cardFooterButton("分享", asset: "cardShareIcon", primary: false) {
      [weak self] in self?.showShare()
    }
    share.snp.makeConstraints { $0.width.equalTo(a.w(106)) }
    footer.addArrangedSubview(share)
    footer.addArrangedSubview(cardFooterButton("保存发型卡", asset: "cardSaveIcon", primary: true) {
      [weak self] in self?.export(share: false)
    })
  }
  private func focusMark(_ id: UUID) {
    active = id
    guard let row = markRows[id] else { return }
    view.layoutIfNeeded()
    let target = row.convert(row.bounds, to: scroll).insetBy(dx: 0, dy: -a.h(16))
    scroll.scrollRectToVisible(target, animated: true)
  }
  private func cardFooterButton(
    _ title: String, asset: String, primary: Bool, action: @escaping () -> Void
  ) -> UIButton {
    let button = UIButton(type: .custom)
    button.backgroundColor = primary ? .hairInk : UIColor(hex: 0xEBEBEB)
    button.layer.cornerRadius = a.w(28)
    let icon = UIImageView(image: UIImage(named: asset))
    icon.contentMode = .scaleAspectFit
    icon.snp.makeConstraints { $0.size.equalTo(a.s(20)) }
    let text = hairLabel(title, size: a.s(16), weight: .semibold,
      color: primary ? .hairMint : UIColor(hex: 0x646368))
    text.numberOfLines = 1
    let row = hairHorizontal([icon, text], equal: false, spacing: a.w(6))
    row.alignment = .center
    row.isUserInteractionEnabled = false
    button.addSubview(row)
    row.snp.makeConstraints { $0.center.equalToSuperview() }
    button.accessibilityLabel = title
    button.addAction(UIAction { _ in action() }, for: .touchUpInside)
    return button
  }
  private func cardSections(interactive: Bool, adapter a: UIAdapter) -> [UIView] {
    var sections: [UIView] = []
    let positions = HairDecoratedPanel(titleAsset: "cardPositionTitle", accessibilityTitle: "位置与要求", adapter: a)
    for (index, mark) in card.marks.enumerated() {
      let item = UIView()
      item.backgroundColor = UIColor(hex: 0xF6F6F6)
      item.layer.cornerRadius = a.s(16)
      let number = hairLabel("\(index + 1)", size: a.s(14), weight: .semibold)
      number.textAlignment = .center
      number.backgroundColor = .hairMint
      number.layer.cornerRadius = a.s(13); number.clipsToBounds = true
      number.snp.makeConstraints { $0.size.equalTo(a.s(26)) }
      let text = hairLabel(mark.text, size: a.s(15), weight: .medium)
      let paragraph = NSMutableParagraphStyle()
      paragraph.lineSpacing = a.h(3)
      text.attributedText = NSAttributedString(string: mark.text, attributes: [
        .font: text.font!, .foregroundColor: UIColor.hairInk, .paragraphStyle: paragraph
      ])
      let edit = UIButton(type: .custom)
      edit.setImage(UIImage(named: "cardEditIcon"), for: .normal)
      edit.accessibilityLabel = "修改标注 \(index + 1)"
      edit.addAction(UIAction { [weak self] _ in self?.edit(mark) }, for: .touchUpInside)
      edit.snp.makeConstraints { $0.size.equalTo(a.w(32)) }
      let row = hairHorizontal(interactive ? [number, text, edit] : [number, text], equal: false, spacing: a.w(8))
      row.alignment = .center
      item.addSubview(row)
      row.snp.makeConstraints { $0.edges.equalToSuperview().inset(a.w(14)) }
      if interactive { markRows[mark.id] = item }
      positions.content.addArrangedSubview(item)
    }
    let addMark = hairButton("添加标注", symbol: "plus.circle.fill") { [weak self] in self?.addMark() }
    addMark.configuration?.background.backgroundColor = UIColor(hex: 0xF6F6F6)
    addMark.configuration?.contentInsets = .init(top: 8, leading: 12, bottom: 8, trailing: 12)
    if interactive { positions.content.addArrangedSubview(addMark) }
    sections.append(positions)
    let notes = HairDecoratedPanel(titleAsset: "cardNotesTitle", accessibilityTitle: "注意事项", adapter: a)
    for (heading, text, symbol) in [("重点说明", card.points, "paintpalette.fill"), ("剪发注意事项", card.notes, "scissors")] {
      let icon = UIImageView(image: UIImage(systemName: symbol))
      icon.backgroundColor = .hairMint; icon.tintColor = .hairInk; icon.contentMode = .center
      icon.layer.cornerRadius = a.s(18)
      icon.snp.makeConstraints { $0.size.equalTo(a.s(36)) }
      let headingRow = hairHorizontal([icon, hairLabel(heading, size: a.s(18), weight: .semibold)], equal: false, spacing: a.w(12))
      notes.content.addArrangedSubview(hairVertical([headingRow, hairLabel(text, size: a.s(14), color: UIColor(hex: 0x888888))], spacing: a.h(8)))
    }
    sections.append(notes)
    let preferences = HairDecoratedPanel(titleAsset: "cardPreferencesTitle", accessibilityTitle: "我的偏好", adapter: a)
    for (key, value) in [("是否染发", card.dye), ("是否烫发", card.perm), ("颜色偏好", card.color)] {
      let row = UIView()
      row.backgroundColor = UIColor(hex: 0xF6F6F6); row.layer.cornerRadius = a.s(14)
      let name = hairLabel(key, size: a.s(15), color: UIColor(hex: 0x888888))
      let value = hairLabel(value, size: a.s(15)); value.textAlignment = .right
      let stack = hairHorizontal([name, value], equal: true)
      row.addSubview(stack)
      stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(a.w(14)) }
      preferences.content.addArrangedSubview(row)
    }
    let edit = hairButton("编辑信息") { [weak self] in
      guard let self else { return }
      self.push(HairCardFormController(card: self.card) { [weak self] in
        self?.card = $0; self?.cache(); self?.rebuild()
      })
    }
    edit.configuration?.background.backgroundColor = UIColor(hex: 0xF6F6F6)
    edit.configuration?.image = UIImage(named: "cardEditIcon")?.withRenderingMode(.alwaysOriginal)
    edit.configuration?.imagePadding = a.w(6)
    if interactive { preferences.content.addArrangedSubview(edit) }
    sections.append(preferences)
    return sections
  }
  private func showShare() {
    guard generationState == 1 else { return }
    let panel = HairCardShareController { [weak self] share in self?.export(share: share) }
    presentHairDrawer(panel, height: 200)
  }
  private func cache() { HairStore.shared.cacheCard(card, for: work) }
  private func edit(_ mark: HairMark, isNew: Bool = false) {
    let editor = HairAnnotationEditor(mark: mark, isNew: isNew) { [weak self] text in
      guard let self else { return }
      if let index = self.card.marks.firstIndex(where: { $0.id == mark.id }) {
        self.card.marks[index].text = text
      } else {
        var added = mark
        added.text = text
        self.card.marks.append(added)
      }
      self.active = mark.id
      self.cache()
      self.rebuild()
    }
    editor.onDelete = { [weak self] in
      self?.card.marks.removeAll { $0.id == mark.id }
      self?.cache()
      self?.rebuild()
    }
    presentHairDrawer(editor, height: 340)
  }
  private func addMark() {
    let placement = HairMarkPlacementController(card: card) { [weak self] point in
      self?.edit(HairMark(x: point.x, y: point.y, text: ""), isNew: true)
    }
    push(placement)
  }
  private func export(share: Bool) {
    cache()
    let exported = UIStackView()
    exported.axis = .vertical
    exported.spacing = 16
    exported.addArrangedSubview(hairLabel("剪发沟通卡", size: 13, color: UIColor(hex: 0x646368)))
    exported.addArrangedSubview(hairLabel(card.name, size: 24, weight: .semibold))
    let photo = HairAnnotationView(imageName: card.imageName, marks: card.marks, active: nil)
    photo.snp.makeConstraints { $0.height.equalTo(332) }
    exported.addArrangedSubview(photo)
    let adapter = UIAdapter(size: UIAdapter.designSize, safeArea: UIAdapter.designSafeArea)
    cardSections(interactive: false, adapter: adapter).forEach(exported.addArrangedSubview)
    let image = HairExport.document(exported)
    if share {
      HairExport.share(image, from: self)
    } else {
      HairStore.shared.saveCard(card, source: work)
      HairExport.save(image, from: self)
    }
  }
}

final class HairAnnotationEditor: HairFlowController {
  let mark: HairMark
  let isNew: Bool
  let onSave: (String) -> Void
  var onDelete: (() -> Void)?
  private let textView = UITextView()
  init(mark: HairMark, isNew: Bool, onSave: @escaping (String) -> Void) {
    self.mark = mark
    self.isNew = isNew
    self.onSave = onSave
    super.init(nibName: nil, bundle: nil)
    textView.text = mark.text
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func customizeHeader() {
    header.subviews.forEach { $0.removeFromSuperview() }
    let title = hairLabel(pageTitle, size: a.s(18), weight: .semibold)
    let close = cardCloseButton(label: "关闭标注") { [weak self] in self?.dismiss(animated: true) }
    header.addSubview(title); header.addSubview(close)
    title.snp.makeConstraints {
      $0.leading.equalToSuperview().offset(a.w(20))
      $0.centerY.equalToSuperview().offset(a.h(5))
      $0.trailing.lessThanOrEqualTo(close.snp.leading)
    }
    close.snp.makeConstraints {
      $0.trailing.equalToSuperview().inset(a.w(10))
      $0.centerY.equalToSuperview().offset(a.h(2))
    }
  }
  override func layoutPage() {
    super.layoutPage()
    footer.snp.remakeConstraints {
      $0.leading.trailing.equalToSuperview().inset(a.w(16)); $0.height.equalTo(56)
      $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(6).priority(750)
      $0.bottom.lessThanOrEqualTo(view.keyboardLayoutGuide.snp.top).offset(-6)
    }
  }
  override func render() {
    pageTitle = "补充这个位置的要求"
    onBack = { [weak self] in self?.dismiss(animated: true) }
    textView.font = UIFontMetrics.default.scaledFont(for: .systemFont(ofSize: 16))
    textView.layer.cornerRadius = 24
    textView.backgroundColor = UIColor(hex: 0xEBEBEB)
    textView.textContainerInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
    textView.snp.remakeConstraints { $0.height.equalTo(a.h(150)) }
    add(textView)
    if !isNew {
      let delete = hairButton("删除标注") { [weak self] in
        guard let self else { return }
        let confirm = HairConfirmationController(title: "确认删除这条标注？", message: "只删除这条标注，照片和其他内容不受影响", style: .annotationDeletion) {
          self.onDelete?(); self.dismiss(animated: true)
        }
        self.present(confirm, animated: true)
      }
      delete.configuration?.background.backgroundColor = UIColor(hex: 0xF8E9EA)
      delete.configurationUpdateHandler = { button in button.configuration?.baseForegroundColor = UIColor(hex: 0xFF7D85) }
      footer.addArrangedSubview(delete)
    }
    action("完成") { [weak self] in
      guard let self else { return }
      let text = self.textView.text.trimmingCharacters(in: .whitespacesAndNewlines)
      guard !text.isEmpty else {
        self.message("请填写标注说明")
        return
      }
      self.onSave(String(text.prefix(240)))
      self.dismiss(animated: true)
    }
  }
}

final class HairMarkPlacementController: HairFlowController {
  let card: HairCommunicationCard
  let onPlace: (CGPoint) -> Void
  private var point: CGPoint?
  init(card: HairCommunicationCard, onPlace: @escaping (CGPoint) -> Void) {
    self.card = card
    self.onPlace = onPlace
    super.init(nibName: nil, bundle: nil)
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func render() {
    pageTitle = "添加标注"
    let photo = HairAnnotationView(imageName: card.imageName, marks: card.marks, active: nil)
    photo.pending = point
    photo.snp.makeConstraints { $0.height.equalTo(a.w(340)) }
    photo.onPlace = { [weak self] in
      self?.point = $0
      self?.rebuild()
    }
    add(photo)
    let tip = hairLabel(point == nil ? "点一下你想说明的位置" : "点其他位置可以重新定位", size: a.s(14), color: .white)
    tip.backgroundColor = UIColor.hairInk.withAlphaComponent(0.5)
    tip.textAlignment = .center; tip.layer.cornerRadius = 16; tip.clipsToBounds = true
    photo.addSubview(tip)
    tip.snp.makeConstraints { $0.centerX.equalToSuperview(); $0.bottom.equalToSuperview().inset(12); $0.width.equalTo(a.w(230)); $0.height.equalTo(32) }
    let next = hairButton("下一步", primary: true) { [weak self] in
      guard let self, let point = self.point else { return }
      self.navigationController?.popViewController(animated: true)
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { self.onPlace(point) }
    }
    next.isEnabled = point != nil

    footer.addArrangedSubview(next)
  }
}


final class HairCardFormController: HairFlowController {
  private var card: HairCommunicationCard
  private let onSave: (HairCommunicationCard) -> Void
  private var fields: [String: UITextField] = [:]
  private var areas: [String: UITextView] = [:]
  init(card: HairCommunicationCard, onSave: @escaping (HairCommunicationCard) -> Void) {
    self.card = card; self.onSave = onSave
    super.init(nibName: nil, bundle: nil)
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func layoutPage() {
    super.layoutPage()
    footer.snp.remakeConstraints {
      $0.leading.trailing.equalToSuperview().inset(a.w(16)); $0.height.equalTo(56)
      $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(6).priority(750)
      $0.bottom.lessThanOrEqualTo(view.keyboardLayoutGuide.snp.top).offset(-6)
    }
  }
  override func render() {
    pageTitle = "编辑偏好"
    for (key, title, value) in [("name", "发型名称", card.name), ("points", "重点说明", card.points), ("notes", "剪发注意事项", card.notes)] {
      add(hairCardSectionLabel(title, adapter: a))
      if key == "name" {
        let field: UITextField
        if let existing = fields[key] { field = existing } else {
          field = UITextField(); field.text = value; fields[key] = field
        }
        field.font = a.font(16); field.backgroundColor = UIColor(hex: 0xEBEBEB)
        field.layer.cornerRadius = a.s(18)
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: a.w(16), height: 1)); field.leftViewMode = .always
        field.rightView = UIView(frame: CGRect(x: 0, y: 0, width: a.w(16), height: 1)); field.rightViewMode = .always
        field.accessibilityLabel = title
        field.snp.remakeConstraints { $0.height.equalTo(a.h(62)) }
        add(field)
      } else {
        let field: UITextView
        if let existing = areas[key] { field = existing } else {
          field = UITextView(); field.text = value; areas[key] = field
        }
        field.font = a.font(16); field.backgroundColor = UIColor(hex: 0xEBEBEB)
        field.layer.cornerRadius = a.s(18)
        field.textContainerInset = UIEdgeInsets(top: 16, left: 12, bottom: 16, right: 12)
        field.accessibilityLabel = title
        field.isScrollEnabled = false
        field.snp.remakeConstraints { $0.height.greaterThanOrEqualTo(a.h(key == "points" ? 90 : 84)) }
        add(field)
      }
    }
    for (key, title) in [("dye", "是否染发"), ("perm", "是否烫发")] {
      add(hairCardSectionLabel(title, adapter: a))
      let buttons = ["待定", "是", "否"].map { value -> UIButton in
        let button = hairButton(value) { [weak self] in
          guard let self else { return }
          if key == "dye" { self.card.dye = value } else { self.card.perm = value }
          self.rebuild()
        }
        let selected = (key == "dye" ? card.dye : card.perm) == value
        button.configuration?.background.backgroundColor = selected ? .hairMint : UIColor(hex: 0xEBEBEB)
        button.configuration?.background.cornerRadius = a.s(18)
        button.accessibilityLabel = title + "：" + value
        button.accessibilityValue = selected ? "已选中" : "未选中"
        return button
      }
      let row = hairHorizontal(buttons, spacing: a.w(8))
      row.snp.makeConstraints { $0.height.equalTo(a.h(62)) }
      add(row)
    }
    action("完成") { [weak self] in
      guard let self else { return }
      let name = self.fields["name"]?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      guard !name.isEmpty else { self.message("请填写发型名称"); return }
      self.card.name = String(name.prefix(30))
      self.card.points = String((self.areas["points"]?.text ?? "").prefix(300))
      self.card.notes = String((self.areas["notes"]?.text ?? "").prefix(300))
      self.onSave(self.card)
      self.navigationController?.popViewController(animated: true)
    }
  }
}

final class HairCardShareController: UIViewController {
  private let onChoose: (Bool) -> Void
  init(onChoose: @escaping (Bool) -> Void) {
    self.onChoose = onChoose
    super.init(nibName: nil, bundle: nil)
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .hairBackground
    let title = hairLabel("分享完整发型卡", size: 16, weight: .semibold)
    let close = cardCloseButton(label: "关闭分享") { [weak self] in self?.dismiss(animated: true) }
    view.addSubview(title); view.addSubview(close)
    title.snp.makeConstraints { $0.leading.top.equalToSuperview().offset(20) }
    close.snp.makeConstraints { $0.trailing.equalToSuperview().inset(12); $0.centerY.equalTo(title) }
    let buttons = [("分享", "cardShareIcon", true), ("保存到相册", "cardSaveIcon", false)].map { item in
      let button = hairButton(item.0) { [weak self] in
        guard let self else { return }
        self.dismiss(animated: true) { self.onChoose(item.2) }
      }
      button.configuration?.image = UIImage(named: item.1)?.withRenderingMode(.alwaysTemplate)
      button.configuration?.baseForegroundColor = .hairInk
      button.configuration?.imagePadding = 6
      button.configuration?.background.backgroundColor = UIColor(hex: 0xEBEBEB)
      button.configuration?.background.cornerRadius = 20
      return button
    }
    let row = hairHorizontal(buttons)
    view.addSubview(row)
    row.snp.makeConstraints { $0.top.equalTo(title.snp.bottom).offset(24); $0.leading.trailing.equalToSuperview().inset(20); $0.height.equalTo(80) }
  }
}
