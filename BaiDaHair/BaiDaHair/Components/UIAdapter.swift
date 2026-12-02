import UIKit

/// The design uses 390 × 844 device frames. The 1065pt home frame represents scroll content.
/// Use the containing view, rather than UIScreen.main, to support window and rotation changes.
struct UIAdapter {
  static let designSize = CGSize(width: 390, height: 844)
  static let designSafeArea = UIEdgeInsets(top: 44, left: 0, bottom: 34, right: 0)
  let size: CGSize
  let safeArea: UIEdgeInsets

  var widthScale: CGFloat { size.width / Self.designSize.width }
  var heightScale: CGFloat {
    max(1, size.height - safeArea.top - safeArea.bottom) / 766
  }
  func w(_ value: CGFloat) -> CGFloat { value * widthScale }
  func h(_ value: CGFloat) -> CGFloat { value * heightScale }
  func s(_ value: CGFloat) -> CGFloat { value * min(widthScale, heightScale) }
  /// Photo and illustration geometry follows one scale to preserve the composition.
  func artwork(_ value: CGFloat) -> CGFloat { w(value) }
  func font(_ size: CGFloat, weight: UIFont.Weight = .regular, style: UIFont.TextStyle = .body)
    -> UIFont
  {
    UIFontMetrics(forTextStyle: style).scaledFont(for: .systemFont(ofSize: s(size), weight: weight))
  }
}

extension UIColor {
  convenience init(hex: UInt32) {
    self.init(
      red: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255,
      blue: CGFloat(hex & 255) / 255, alpha: 1)
  }
  static let hairInk = UIColor(hex: 0x232526)
  static let hairMint = UIColor(hex: 0xA0F5F3)
  static let hairBackground = UIColor(hex: 0xF6F6F6)
}

func designImage(_ name: String) -> UIImageView {
  let image = UIImageView(image: UIImage(named: name))
  image.contentMode = .scaleAspectFit
  return image
}

func hairImageResource(_ name: String) -> UIImage? {
  UIImage(named: name)
    ?? UIImage(contentsOfFile: HairStore.directory.appendingPathComponent(name).path)
}
