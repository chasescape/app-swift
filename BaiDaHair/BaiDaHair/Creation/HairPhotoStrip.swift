import PhotosUI
import SnapKit
import UIKit

final class HairPhotoStrip: UIView, PHPickerViewControllerDelegate {
  enum SelectionStyle { case cornerCheck, outlined }
  let draft: CreationDraft
  private let viewModel: HairCreationViewModel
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
    viewModel = HairCreationViewModel(draft: draft)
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
          self.viewModel.selectPhoto(photo)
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
          try self.viewModel.addPhoto(image)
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
      self.viewModel.deletePhoto(id)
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
