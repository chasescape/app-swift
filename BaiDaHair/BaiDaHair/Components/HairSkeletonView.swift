import UIKit

/// A decorative loading surface; stops animating offscreen or with Reduce Motion.
final class HairSkeletonView: UIView {
  private let shimmer = CAGradientLayer()
  var isAnimating = true { didSet { updateAnimation() } }
  override var isHidden: Bool { didSet { updateAnimation() } }

  override init(frame: CGRect) {
    super.init(frame: frame)
    isUserInteractionEnabled = false
    accessibilityElementsHidden = true
    backgroundColor = UIColor(hex: 0xE9EEEE)
    clipsToBounds = true
    shimmer.colors = [UIColor.clear.cgColor, UIColor.white.withAlphaComponent(0.65).cgColor,
      UIColor.clear.cgColor]
    shimmer.startPoint = CGPoint(x: 0, y: 0.5)
    shimmer.endPoint = CGPoint(x: 1, y: 0.5)
    shimmer.locations = [-1, -0.5, 0]
    layer.addSublayer(shimmer)
    NotificationCenter.default.addObserver(self, selector: #selector(updateAnimation),
      name: UIAccessibility.reduceMotionStatusDidChangeNotification, object: nil)
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func didMoveToWindow() {
    super.didMoveToWindow()
    updateAnimation()
  }
  override func layoutSubviews() {
    super.layoutSubviews()
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    shimmer.frame = bounds
    CATransaction.commit()
    updateAnimation()
  }
  @objc private func updateAnimation() {
    guard window != nil, !isHidden, isAnimating, !UIAccessibility.isReduceMotionEnabled else {
      shimmer.removeAnimation(forKey: "shimmer")
      return
    }
    guard shimmer.animation(forKey: "shimmer") == nil else { return }
    let animation = CABasicAnimation(keyPath: "locations")
    animation.fromValue = [-1, -0.5, 0]
    animation.toValue = [1, 1.5, 2]
    animation.duration = 1.35
    animation.repeatCount = .infinity
    shimmer.add(animation, forKey: "shimmer")
  }
}

/// Mirrors the uneven two-column template feed without inventing template data.
final class HairTemplateSkeletonGrid: UIView {
  private let ratios: [CGFloat] = [1.4, 1, 1, 1.4, 1.3, 1]
  private var cards: [UIView] = []
  private var photos: [HairSkeletonView] = []
  private var titles: [HairSkeletonView] = []
  override var isHidden: Bool {
    didSet { (photos + titles).forEach { $0.isAnimating = !isHidden } }
  }
  override init(frame: CGRect) {
    super.init(frame: frame)
    isUserInteractionEnabled = false
    accessibilityElementsHidden = true
    for _ in ratios {
      let card = UIView()
      card.backgroundColor = .white
      card.clipsToBounds = true
      let photo = HairSkeletonView()
      let title = HairSkeletonView()
      card.addSubview(photo)
      card.addSubview(title)
      addSubview(card)
      cards.append(card)
      photos.append(photo)
      titles.append(title)
    }
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  func contentHeight(for width: CGFloat) -> CGFloat { frames(for: width).map(\.maxY).max() ?? 0 }
  private func frames(for width: CGFloat) -> [CGRect] {
    let scale = width / 358
    let gap = 8 * scale
    let cardWidth = max(0, (width - gap) / 2)
    var bottoms: [CGFloat] = [0, 0]
    return ratios.map { ratio in
      let column = bottoms[0] <= bottoms[1] ? 0 : 1
      let frame = CGRect(x: CGFloat(column) * (cardWidth + gap), y: bottoms[column],
        width: cardWidth, height: cardWidth * ratio + 50 * scale)
      bottoms[column] = frame.maxY + gap
      return frame
    }
  }
  override func layoutSubviews() {
    super.layoutSubviews()
    let scale = bounds.width / 358
    for (index, frame) in frames(for: bounds.width).enumerated() {
      cards[index].frame = frame
      cards[index].layer.cornerRadius = 24 * scale
      let photoHeight = frame.width * ratios[index]
      photos[index].frame = CGRect(x: 0, y: 0, width: frame.width, height: photoHeight)
      titles[index].frame = CGRect(x: 12 * scale, y: photoHeight + 16 * scale,
        width: frame.width * 0.58, height: 14 * scale)
      titles[index].layer.cornerRadius = 7 * scale
    }
  }
}
