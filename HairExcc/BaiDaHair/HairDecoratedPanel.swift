import SnapKit
import UIKit

/// Decorative artwork stays at its design ratio; editable content determines the panel height.
final class HairDecoratedPanel: UIView {
  let content = UIStackView()
  init(titleAsset: String, accessibilityTitle: String, adapter a: UIAdapter, verticalScale: CGFloat? = nil, artworkScale: CGFloat? = nil) {
    super.init(frame: .zero)
    clipsToBounds = true
    let vertical = verticalScale ?? a.widthScale
    let artwork = artworkScale ?? a.widthScale
    // Keep the original wave, blue-to-white gradient and bottom corners intact.
    // Only the plain white middle grows when the text gets longer.
    let white = UIImageView(image: UIImage(named: "cardGradientBase")?.resizableImage(
      withCapInsets: UIEdgeInsets(top: 120, left: 0, bottom: 24, right: 0), resizingMode: .stretch))
    white.setContentCompressionResistancePriority(.fittingSizeLevel, for: .vertical)
    white.setContentHuggingPriority(.fittingSizeLevel, for: .vertical)
    white.isAccessibilityElement = false
    white.isUserInteractionEnabled = false
    addSubview(white)
    white.snp.makeConstraints { $0.edges.equalToSuperview() }
    let decoration = hairImage("analysisDecoration", mode: .scaleToFill)
    decoration.isAccessibilityElement = false
    decoration.isUserInteractionEnabled = false
    addSubview(decoration)
    decoration.snp.makeConstraints {
      $0.top.trailing.equalToSuperview()
      $0.width.equalTo(358 * artwork)
      $0.height.equalTo(340 * artwork)
    }
    let title = hairImage(titleAsset, mode: .scaleAspectFit)
    title.isAccessibilityElement = true
    title.accessibilityLabel = accessibilityTitle
    title.accessibilityTraits = .header
    addSubview(title)
    title.snp.makeConstraints {
      $0.top.equalToSuperview().offset(6 * vertical)
      $0.leading.equalToSuperview().offset(a.w(20))
      $0.width.equalTo(153 * artwork)
      $0.height.equalTo(38 * artwork)
    }
    content.axis = .vertical
    content.spacing = a.h(16)
    addSubview(content)
    content.snp.makeConstraints {
      $0.top.equalToSuperview().offset(76 * vertical)
      $0.leading.trailing.equalToSuperview().inset(a.w(20))
      $0.bottom.equalToSuperview().inset(verticalScale == nil ? a.h(20) : 17 * vertical)
    }
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

func hairCardSectionLabel(_ text: String, adapter a: UIAdapter) -> UIView {
  let label = hairLabel(text, size: a.s(16), color: UIColor(hex: 0x888888))
  let stripe = UIView()
  stripe.backgroundColor = .hairMint
  stripe.layer.cornerRadius = 2
  stripe.snp.makeConstraints { $0.width.equalTo(3); $0.height.equalTo(a.s(16)) }
  let row = hairHorizontal([stripe, label], equal: false, spacing: a.w(7))
  row.alignment = .center
  return row
}
