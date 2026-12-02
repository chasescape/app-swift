import SnapKit
import UIKit

/// Detail composition from Figma 37:28512. Imagery and title follow the selected hairstyle.
final class HairPreviewController: UIViewController {
  private let style: HairStyle
  private let function: HairFunction
  private let original: InputPhoto?
  private let creationSessionID = UUID()
  private var creationDrafts: [Bool: CreationDraft] = [:]
  private let header = UIView()
  private let titleLabel = UILabel()
  private let back = UIButton(type: .custom)
  private let heart = UIButton(type: .custom)
  private let scroll = UIScrollView()
  private let photoSlot = UIView()
  private let photo: UIImageView
  private let buttons = UIStackView()
  private let motion = UIButton(type: .custom)
  private let tryButton = UIButton(type: .custom)
  private var lastSize = CGSize.zero
  private var lastInsets = UIEdgeInsets.zero
  private var favorite: Bool {
    Set(UserDefaults.standard.array(forKey: "favoriteStyleIDs") as? [Int] ?? [0]).contains(style.id)
  }

  init(style: HairStyle, function: HairFunction = .style, original: InputPhoto? = nil) {
    self.style = style
    self.function = function
    self.original = original
    photo = designImage(style.id == 3 ? "detailimgRectangle15" : style.imageName)
    super.init(nibName: nil, bundle: nil)
    modalPresentationStyle = .fullScreen
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .hairBackground
    [header, scroll, buttons].forEach(view.addSubview)
    [back, titleLabel, heart].forEach(header.addSubview)
    titleLabel.text = style.id == 3 ? "轻盈短发" : style.title
    titleLabel.textColor = .hairInk
    titleLabel.adjustsFontForContentSizeCategory = true
    back.setImage(UIImage(named: "detailimg5")?.withHorizontallyFlippedOrientation(), for: .normal)
    back.accessibilityLabel = "返回"
    back.addAction(
      UIAction { [weak self] _ in self?.navigationController?.popViewController(animated: true) },
      for: .touchUpInside)
    for button in [back, heart] {
      button.backgroundColor = .white
      button.layer.borderWidth = 0.5
      button.layer.borderColor = UIColor.black.withAlphaComponent(0.1).cgColor
    }
    heart.addAction(
      UIAction { [weak self] _ in
        guard let self else { return }
        var ids = Set(UserDefaults.standard.array(forKey: "favoriteStyleIDs") as? [Int] ?? [0])
        if self.favorite { ids.remove(self.style.id) } else { ids.insert(self.style.id) }
        UserDefaults.standard.set(Array(ids), forKey: "favoriteStyleIDs")
        self.updateHeart()
        NotificationCenter.default.post(name: .hairFavoritesChanged, object: nil)
      }, for: .touchUpInside)
    updateHeart()
    scroll.contentInsetAdjustmentBehavior = .never
    scroll.addSubview(photoSlot)
    photoSlot.clipsToBounds = true
    photoSlot.backgroundColor = UIColor(hex: 0xECECEC)
    photoSlot.addSubview(photo)
    buttons.axis = .horizontal
    [motion, tryButton].forEach(buttons.addArrangedSubview)
    motion.backgroundColor = UIColor(hex: 0xECECEC)
    motion.setTitle(" 看动态效果", for: .normal)
    motion.setTitleColor(UIColor(hex: 0x646368), for: .normal)
    motion.setImage(UIImage(named: "detailimgFilming"), for: .normal)
    tryButton.backgroundColor = .hairInk
    tryButton.setTitle(" 试试这款", for: .normal)
    tryButton.setTitleColor(.hairMint, for: .normal)
    tryButton.setImage(UIImage(named: "detailimgMagicWandTo2"), for: .normal)
    motion.addAction(
      UIAction { [weak self] _ in self?.openCreation(video: true) }, for: .touchUpInside)
    tryButton.addAction(
      UIAction { [weak self] _ in self?.openCreation(video: false) }, for: .touchUpInside)

  }
  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    guard lastSize != view.bounds.size || lastInsets != view.safeAreaInsets else { return }
    lastSize = view.bounds.size
    lastInsets = view.safeAreaInsets
    let a = UIAdapter(size: view.bounds.size, safeArea: view.safeAreaInsets)
    titleLabel.font = a.font(18, weight: .semibold)
    header.snp.remakeConstraints { make in
      make.top.equalTo(view.safeAreaLayoutGuide)
      make.leading.trailing.equalToSuperview()
      make.height.equalTo(a.h(54))
    }
    titleLabel.snp.remakeConstraints { $0.center.equalToSuperview() }
    back.layer.cornerRadius = a.s(16)
    back.snp.remakeConstraints { make in
      make.leading.equalToSuperview().offset(a.w(16))
      make.centerY.equalToSuperview()
      make.size.equalTo(a.s(32))
    }
    back.imageEdgeInsets = UIEdgeInsets(
      top: a.s(11), left: a.s(13), bottom: a.s(11), right: a.s(13))
    heart.layer.cornerRadius = a.s(18)
    heart.snp.remakeConstraints { make in
      make.trailing.equalToSuperview().inset(a.w(16))
      make.centerY.equalToSuperview()
      make.size.equalTo(a.s(36))
    }
    heart.imageEdgeInsets = UIEdgeInsets(top: a.s(8), left: a.s(8), bottom: a.s(8), right: a.s(8))
    buttons.spacing = a.w(10)
    buttons.snp.remakeConstraints { make in
      make.leading.trailing.equalToSuperview().inset(a.w(16))
      make.bottom.equalTo(view.safeAreaLayoutGuide).inset(a.h(6))
      make.height.equalTo(max(44, a.h(56)))
    }
    motion.snp.remakeConstraints { $0.width.equalToSuperview().multipliedBy(143.0 / 358) }
    for button in [motion, tryButton] {
      button.layer.cornerRadius = max(44, a.h(56)) / 2
      button.titleLabel?.font = a.font(16, weight: button === motion ? .medium : .semibold)
    }
    scroll.snp.remakeConstraints { make in
      make.top.equalTo(header.snp.bottom).offset(a.h(20))
      make.leading.trailing.equalToSuperview()
      make.bottom.equalTo(buttons.snp.top).offset(-a.h(38))
    }
    photoSlot.snp.remakeConstraints { make in
      make.edges.equalTo(scroll.contentLayoutGuide)
      make.width.equalTo(scroll.frameLayoutGuide)
      make.height.equalTo(a.w(592))
    }
    if style.id == 3 {
      photo.snp.remakeConstraints { make in
        make.centerX.equalToSuperview()
        make.top.bottom.equalToSuperview()
        make.width.equalToSuperview().multipliedBy(1.21)
      }
      photo.contentMode = .scaleToFill
    } else {
      photo.snp.remakeConstraints { $0.edges.equalToSuperview() }
      photo.contentMode = .scaleAspectFill
    }
  }
  private func openCreation(video: Bool) {
    let draft: CreationDraft
    if let existing = creationDrafts[video] {
      draft = existing
    } else {
      draft = HairStore.shared.draft(
        key: "preview-\(creationSessionID)-\(video)", style: style, function: function)
      draft.photo = original
      draft.video = video
      creationDrafts[video] = draft
    }
    presentHairCreation(draft) { [weak self] id in
      self?.navigationController?.pushViewController(
        HairProgressController(taskID: id), animated: true)
    }
  }
  func restoreCreationDraft(_ draft: CreationDraft) {
    creationDrafts[draft.video] = draft
    HairStore.shared.drafts["preview-\(creationSessionID)-\(draft.video)"] = draft
  }
  private func updateHeart() {
    heart.setImage(UIImage(named: favorite ? "imgHeart" : "imgHeart1"), for: .normal)
    heart.accessibilityLabel = favorite ? "取消收藏" : "收藏发型"
  }
}

extension Notification.Name {
  static let hairFavoritesChanged = Notification.Name("hairFavoritesChanged")
}
