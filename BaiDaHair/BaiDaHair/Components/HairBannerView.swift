import SnapKit
import UIKit

final class HairBannerView: UIView {
  var onTry: (() -> Void)?
  private let gradient = CAGradientLayer()
  private let pattern = UIView()
  private let portrait = designImage("imgImage73")
  private let titleClip = UIView()
  private let title = designImage("imgImage72")
  private let subtitle = UILabel()
  private let underline = designImage("imgVector105")
  private let avatar = designImage("imgEllipse970")
  private let arrow = designImage("img1974536361")
  private let action = UIButton(type: .custom)
  private var tiles: [UIView] = []

  override init(frame: CGRect) {
    super.init(frame: frame)
    clipsToBounds = true
    gradient.colors = [UIColor(hex: 0x9FF4F2).cgColor, UIColor(hex: 0xB9E9F7).cgColor]
    layer.insertSublayer(gradient, at: 0)
    [pattern, portrait, titleClip, subtitle, underline, avatar, arrow, action].forEach(addSubview)
    titleClip.clipsToBounds = true
    titleClip.addSubview(title)
    for row in 0..<7 {
      for col in 0..<12 {
        let tile = UIView()
        tile.backgroundColor = .white.withAlphaComponent((row + col) % 2 == 0 ? 0.35 : 0.2)
        pattern.addSubview(tile)
        tiles.append(tile)
      }
    }
    subtitle.text = "找到适合你的新造型"
    subtitle.textColor = .black
    action.backgroundColor = .hairInk
    action.setTitle("立即体验  ›", for: .normal)
    action.setTitleColor(.hairMint, for: .normal)
    action.addAction(UIAction { [weak self] _ in self?.onTry?() }, for: .touchUpInside)
    action.accessibilityLabel = "立即体验 AI 换发型"
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func layoutSubviews() {
    super.layoutSubviews()
    gradient.frame = bounds
  }

  func apply(_ a: UIAdapter) {
    let u = a.widthScale
    layer.cornerRadius = a.s(32)
    pattern.snp.remakeConstraints { make in
      make.left.equalToSuperview().offset(97 * u)
      make.top.equalToSuperview().offset(-11 * u)
      make.width.equalTo(249 * u)
      make.height.equalTo(144 * u)
    }
    for (index, tile) in tiles.enumerated() {
      tile.layer.cornerRadius = 6 * u
      tile.snp.remakeConstraints { make in
        make.left.equalToSuperview().offset(CGFloat(index % 12) * 21 * u)
        make.top.equalToSuperview().offset(CGFloat(index / 12) * 21 * u)
        make.size.equalTo(18 * u)
      }
    }
    portrait.snp.remakeConstraints { make in
      make.left.equalToSuperview().offset(-36 * u)
      make.top.equalToSuperview().offset(-50 * u)
      make.width.equalTo(213 * u)
      make.height.equalTo(378 * u)
    }
    titleClip.snp.remakeConstraints { make in
      make.left.equalToSuperview().offset(151 * u)
      make.top.equalToSuperview().offset(49 * u)
      make.width.equalTo(152.866 * u)
      make.height.equalTo(53.503 * u)
    }
    title.snp.remakeConstraints { make in
      make.left.right.equalToSuperview()
      make.top.equalToSuperview().offset(-32.89 * u)
      make.height.equalTo(114.91 * u)
    }
    subtitle.font = .systemFont(ofSize: a.s(13))
    subtitle.attributedText = NSAttributedString(
      string: "找到适合你的新造型",
      attributes: [
        .font: UIFont.systemFont(ofSize: a.s(13)), .kern: a.s(3.38),
        .foregroundColor: UIColor.black,
      ])
    subtitle.snp.remakeConstraints { make in
      make.left.equalToSuperview().offset(155.69 * u)
      make.top.equalToSuperview().offset(102.5 * u)
    }
    underline.snp.remakeConstraints { make in
      make.left.equalToSuperview().offset(156 * u)
      make.top.equalToSuperview().offset(116 * u)
      make.width.equalTo(142.5 * u)
      make.height.equalTo(7.64 * u)
    }
    avatar.snp.remakeConstraints { make in
      make.left.equalToSuperview().offset(106 * u)
      make.top.equalToSuperview().offset(136 * u)
      make.size.equalTo(55 * u)
    }
    arrow.transform = CGAffineTransform(rotationAngle: .pi / 180 * 174.61).scaledBy(x: 1, y: -1)
    arrow.snp.remakeConstraints { make in
      make.left.equalToSuperview().offset(124 * u)
      make.top.equalToSuperview().offset(109 * u)
      make.size.equalTo(29.88 * u)
    }
    action.layer.cornerRadius = 23.5 * u
    action.titleLabel?.font = a.font(16, weight: .bold)
    action.snp.remakeConstraints { make in
      make.left.equalToSuperview().offset(188 * u)
      make.top.equalToSuperview().offset(143 * u)
      make.width.equalTo(116 * u)
      make.height.equalTo(47 * u)
    }
  }
}
