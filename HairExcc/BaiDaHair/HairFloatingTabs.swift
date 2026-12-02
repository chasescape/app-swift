import SnapKit
import UIKit

final class HairFloatingTabs: UIVisualEffectView {
  private let homePill = UIView()
  private let worksPill = UIView()
  private let indicator = UIView()
  private let home = UIButton(type: .custom)
  private let works = UIButton(type: .custom)
  private var progress: CGFloat
  private var displayedIndex = -1
  private var dragStart: CGFloat = 0
  var onDragProgress: ((CGFloat, Bool) -> Void)?

  convenience init(onHome: @escaping () -> Void) {
    self.init(selectedIndex: 1) { index in if index == 0 { onHome() } }
  }
  init(selectedIndex: Int, onSelect: @escaping (Int) -> Void) {
    progress = CGFloat(selectedIndex)
    super.init(effect: nil)
    clipsToBounds = true
    backgroundColor = .white
    contentView.backgroundColor = .white
    layer.borderWidth = 1
    layer.borderColor = UIColor.white.cgColor
    for pill in [homePill, worksPill] {
      pill.backgroundColor = UIColor(hex: 0xF3F3F3)
      contentView.addSubview(pill)
    }
    indicator.backgroundColor = UIColor(hex: 0xA5F0F0)
    contentView.addSubview(indicator)
    for (index, button) in [home, works].enumerated() {
      let title = index == 0 ? "发型" : "作品"
      button.setTitle("  " + title, for: .normal)
      button.titleLabel?.font = UIFontMetrics.default.scaledFont(
        for: .systemFont(ofSize: 14, weight: .semibold))
      button.titleLabel?.adjustsFontForContentSizeCategory = true
      button.accessibilityLabel = title
      button.addAction(UIAction { _ in onSelect(index) }, for: .touchUpInside)
      contentView.addSubview(button)
    }
    update(progress: progress)
    addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(dragged(_:))))
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

  func update(progress: CGFloat) {
    self.progress = min(1, max(0, progress))
    let index = Int(self.progress.rounded())
    if displayedIndex != index {
      displayedIndex = index
      for (i, button) in [home, works].enumerated() {
        let selected = index == i
        let asset =
          i == 0
          ? (selected ? "imgFrame2147228781" : "design_26768")
          : (selected ? "design_f3ee3" : "imgFrame2147228785")
        button.setImage(
          UIImage(named: asset)?.preparingThumbnail(of: CGSize(width: 24, height: 24)), for: .normal
        )
        button.setTitleColor(selected ? .hairInk : UIColor(hex: 0xBBBBBB), for: .normal)
        button.accessibilityTraits = selected ? [.button, .selected] : .button
      }
    }
    layoutIndicator()
  }
  override func layoutSubviews() {
    super.layoutSubviews()
    layer.cornerRadius = bounds.height / 2
    let width = max(0, (bounds.width - 15) / 2)
    let height = max(0, bounds.height - 10)
    homePill.frame = CGRect(x: 5, y: 5, width: width, height: height)
    worksPill.frame = CGRect(x: 10 + width, y: 5, width: width, height: height)
    homePill.layer.cornerRadius = height / 2
    worksPill.layer.cornerRadius = height / 2
    home.frame = CGRect(x: 5, y: 5, width: width, height: height)
    works.frame = CGRect(x: 10 + width, y: 5, width: width, height: height)
    layoutIndicator()
  }
  private func layoutIndicator() {
    let width = max(0, (bounds.width - 15) / 2)
    let height = max(0, bounds.height - 10)
    indicator.frame = CGRect(x: 5 + progress * (width + 5), y: 5, width: width, height: height)
    indicator.layer.cornerRadius = height / 2
  }
  @objc private func dragged(_ gesture: UIPanGestureRecognizer) {
    if gesture.state == .began { dragStart = progress }
    let distance = max(1, (bounds.width - 5) / 2)
    let value = min(1, max(0, dragStart + gesture.translation(in: self).x / distance))
    switch gesture.state {
    case .began, .changed: onDragProgress?(value, false)
    case .ended: onDragProgress?(value, true)
    case .cancelled, .failed: onDragProgress?(dragStart, true)
    default: break
    }
  }
}

final class HairWorksLogo: UIView {
  private let image = hairImage("design_06f5b", mode: .scaleToFill)
  private let maskImage = hairImage("design_ed7be", mode: .scaleToFill)
  override init(frame: CGRect) {
    super.init(frame: frame)
    clipsToBounds = true
    addSubview(image)
    mask = maskImage
    isAccessibilityElement = true
    accessibilityLabel = "我的作品"
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func layoutSubviews() {
    super.layoutSubviews()
    image.frame = CGRect(
      x: bounds.width * -0.0308, y: bounds.height * -0.5,
      width: bounds.width * 1.0617, height: bounds.height * 2.0195)
    maskImage.frame = bounds
  }
}
