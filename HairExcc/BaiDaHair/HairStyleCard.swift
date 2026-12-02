import SnapKit
import UIKit

struct HairStyle {
  let id: Int
  let title: String
  let category: String
  let imageName: String
  let tall: Bool
  // Image fill geometry exported by Figma, relative to the visible photo slot.
  let imageRect: CGRect
  static let samples = [
    HairStyle(
      id: 0, title: "锁骨层次", category: "中长发", imageName: "imgRectangle279335673", tall: true,
      imageRect: CGRect(x: -0.1922, y: -0.0367, width: 1.3324, height: 1.3581)),
    HairStyle(
      id: 1, title: "自然微卷", category: "短发", imageName: "imgRectangle279335671", tall: false,
      imageRect: CGRect(x: 0, y: -0.038, width: 1, height: 1.3359)),
    HairStyle(
      id: 2, title: "自然微卷", category: "长发", imageName: "imgRectangle279335675", tall: false,
      imageRect: CGRect(x: -0.1368, y: -0.3945, width: 1.2736, height: 2.2626)),
    HairStyle(
      id: 3, title: "锁骨层次", category: "短发", imageName: "imgRectangle279335674", tall: true,
      imageRect: CGRect(x: -0.0903, y: 0.0008, width: 1.1806, height: 1.0547)),
  ]
  // Figma 37:28807: feed order fills the shorter column, rather than pairing equal-height rows.
  static let bangsStyles =
    [samples[0], samples[1], samples[3], samples[2]] + [
      HairStyle(
        id: 4, title: "锁骨层次", category: "长发", imageName: "design_f5697", tall: true,
        imageRect: CGRect(x: -0.0903, y: 0.0008, width: 1.1806, height: 1.0547)),
      HairStyle(
        id: 5, title: "自然微卷", category: "卷发", imageName: "design_7dbac", tall: false,
        imageRect: CGRect(x: 0, y: 0.0003, width: 1, height: 1.2545)),
    ]
  static let catalog = samples + Array(bangsStyles.suffix(2))
}

final class HairStyleCard: UIControl {
  let style: HairStyle
  var onFavorite: ((Int) -> Void)?
  private let photo = UIView()
  private let imageView: UIImageView
  private let titleLabel = UILabel()
  private let heart = UIButton(type: .custom)
  private var adapter: UIAdapter?
  var favorite = false { didSet { updateHeart() } }

  init(style: HairStyle) {
    self.style = style
    imageView = designImage(style.imageName)
    super.init(frame: .zero)
    backgroundColor = .white
    clipsToBounds = true
    photo.clipsToBounds = true
    photo.isUserInteractionEnabled = false
    imageView.contentMode = .scaleToFill  // The exported fill rectangle preserves the source aspect ratio.
    addSubview(photo)
    photo.addSubview(imageView)
    titleLabel.text = style.title
    titleLabel.textColor = .hairInk
    titleLabel.adjustsFontForContentSizeCategory = true
    addSubview(titleLabel)
    heart.backgroundColor = UIColor.white.withAlphaComponent(0.4)
    heart.addAction(
      UIAction { [weak self] _ in
        guard let self else { return }
        self.onFavorite?(self.style.id)
      }, for: .touchUpInside)
    addSubview(heart)
    accessibilityLabel = style.title
    accessibilityTraits = .button
    updateHeart()
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

  func apply(_ a: UIAdapter) {
    adapter = a
    layer.cornerRadius = a.s(24)
    photo.snp.remakeConstraints { make in
      make.top.leading.trailing.equalToSuperview()
      make.height.equalTo(photo.snp.width).multipliedBy(style.tall ? 1.4 : 1)
    }
    titleLabel.font = a.font(16, weight: .semibold)
    titleLabel.snp.remakeConstraints { make in
      make.leading.trailing.equalToSuperview().inset(a.w(12))
      make.top.equalTo(photo.snp.bottom).offset(a.h(12))
      make.bottom.lessThanOrEqualToSuperview().inset(a.h(12))
    }
    heart.layer.cornerRadius = a.s(18)
    heart.snp.remakeConstraints { make in
      make.top.trailing.equalToSuperview().inset(a.w(10))
      make.size.equalTo(a.s(36))
    }
    updateHeart()
    setNeedsLayout()
  }
  override func layoutSubviews() {
    super.layoutSubviews()
    let r = style.imageRect
    imageView.frame = CGRect(
      x: photo.bounds.width * r.minX, y: photo.bounds.height * r.minY,
      width: photo.bounds.width * r.width, height: photo.bounds.height * r.height)
  }
  private func updateHeart() {
    heart.setImage(UIImage(named: favorite ? "imgHeart" : "imgHeart1"), for: .normal)
    let inset = adapter?.s(8) ?? 8
    heart.imageEdgeInsets = UIEdgeInsets(top: inset, left: inset, bottom: inset, right: inset)
    heart.accessibilityLabel = favorite ? "取消收藏\(style.title)" : "收藏\(style.title)"
    heart.accessibilityValue = favorite ? "已收藏" : "未收藏"
  }
}
