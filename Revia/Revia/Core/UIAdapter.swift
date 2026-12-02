import UIKit

/// 393×852 is the full-screen H5 artboard. Safe-area offsets are applied separately.
/// Container-based metrics also work in multi-window environments; image dimensions use s().
struct UIAdapter {
    static let designWidth: CGFloat = 393
    static let designHeight: CGFloat = 852
    let size: CGSize
    var widthScale: CGFloat { size.width / Self.designWidth }
    var heightScale: CGFloat { size.height / Self.designHeight }
    func w(_ value: CGFloat) -> CGFloat { value * widthScale }
    func h(_ value: CGFloat) -> CGFloat { value * heightScale }
    func s(_ value: CGFloat) -> CGFloat { value * min(widthScale, heightScale) }
    func font(_ size: CGFloat, _ weight: UIFont.Weight = .regular, style: UIFont.TextStyle = .body) -> UIFont {
        UIFontMetrics(forTextStyle: style).scaledFont(for: .systemFont(ofSize: s(size), weight: weight))
    }
}
