import SnapKit
import UIKit

/// Shared original transparent Figma background, composited over the page color.
final class HairGenerationBackground: UIView {
  private let image = UIImageView(image: UIImage(named: "hairPageBackground"))
  override init(frame: CGRect) {
    super.init(frame: frame)
    backgroundColor = .hairBackground
    clipsToBounds = true
    image.contentMode = .scaleAspectFill
    addSubview(image)
    image.snp.makeConstraints { $0.edges.equalToSuperview() }
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

