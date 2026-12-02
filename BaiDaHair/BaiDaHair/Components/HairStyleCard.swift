import SnapKit
import UIKit

final class HairStyleCard: UIControl {
  let style: HairStyle
  var onFavorite: ((Int) -> Void)?
  var onImageSizeChanged: (() -> Void)?
  private(set) var photoAspectRatio: CGFloat
  private let photo = UIView()
  private let imageView: UIImageView
  private let titleLabel = UILabel()
  private let heart = UIButton(type: .custom)
  private var adapter: UIAdapter?
  private var imageSkeleton: HairSkeletonView?
  var favorite = false { didSet { updateHeart() } }

  init(style: HairStyle) {
    self.style = style
    let cachedImage = style.remoteImageURL.flatMap { HairRemoteImageLoader.cachedImage(for: $0) }
    photoAspectRatio = cachedImage.map { $0.size.height / max(1, $0.size.width) }
      ?? (style.tall ? 1.4 : 1)
    imageView = style.remoteImageURL == nil ? designImage(style.imageName) : UIImageView(image: cachedImage)
    super.init(frame: .zero)
    backgroundColor = .white
    clipsToBounds = true
    photo.clipsToBounds = true
    photo.isUserInteractionEnabled = false
    imageView.contentMode = style.remoteImageURL == nil ? .scaleToFill : .scaleAspectFit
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
    if let url = style.remoteImageURL, cachedImage == nil {
      let skeleton = HairSkeletonView()
      photo.addSubview(skeleton)
      skeleton.snp.makeConstraints { $0.edges.equalToSuperview() }
      imageSkeleton = skeleton
      HairRemoteImageLoader.load(url) { [weak self] image in
        guard let self else { return }
        self.imageSkeleton?.isAnimating = false
        guard let image, image.size.width > 0, image.size.height > 0 else { return }
        UIView.transition(with: self.photo,
          duration: UIAccessibility.isReduceMotionEnabled ? 0 : 0.25,
          options: [.transitionCrossDissolve, .allowAnimatedContent]) {
          self.imageView.image = image
          self.imageSkeleton?.removeFromSuperview()
          self.imageSkeleton = nil
        }
        let ratio = image.size.height / image.size.width
        guard ratio.isFinite, abs(self.photoAspectRatio - ratio) > 0.001 else { return }
        self.photoAspectRatio = ratio
        if let adapter = self.adapter { self.apply(adapter) }
        self.onImageSizeChanged?()
      }
    }
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

  func apply(_ a: UIAdapter) {
    adapter = a
    layer.cornerRadius = a.s(24)
    photo.snp.remakeConstraints { make in
      make.top.leading.trailing.equalToSuperview()
      make.height.equalTo(photo.snp.width).multipliedBy(photoAspectRatio)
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
