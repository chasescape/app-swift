import UIKit

/// 手机继续使用设计稿原图；iPad/宽屏改用可伸缩渐变和独立标题，
/// 避免把包含文字的手机长图放大裁切后造成标题偏移、渐变断层。
final class AdaptiveHomeBackgroundView: UIView {
    private let phoneArtworkView = UIImageView(image: UIImage(named: "HomeBackground"))
    private let baseGradientLayer = CAGradientLayer()
    private let rightGlowLayer = CAGradientLayer()
    private let rightGlowMaskLayer = CAGradientLayer()
    private let titleLabel = UILabel()
    private let underlineView = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .white

        phoneArtworkView.contentMode = .scaleAspectFill
        phoneArtworkView.clipsToBounds = true
        addSubview(phoneArtworkView)

        baseGradientLayer.colors = [
            UIColor(hex: 0xC8F5FA).cgColor,
            UIColor(hex: 0xEBFBFC).cgColor,
            UIColor.white.cgColor
        ]
        baseGradientLayer.locations = [0, 0.38, 0.76]
        baseGradientLayer.startPoint = CGPoint(x: 0.15, y: 0)
        baseGradientLayer.endPoint = CGPoint(x: 0.35, y: 0.72)
        layer.insertSublayer(baseGradientLayer, at: 0)

        rightGlowLayer.colors = [
            UIColor.clear.cgColor,
            UIColor(hex: 0x75DCEF).withAlphaComponent(0.88).cgColor
        ]
        rightGlowLayer.startPoint = CGPoint(x: 0.28, y: 0.1)
        rightGlowLayer.endPoint = CGPoint(x: 1, y: 0.1)
        rightGlowMaskLayer.colors = [
            UIColor.black.cgColor,
            UIColor.black.withAlphaComponent(0.72).cgColor,
            UIColor.clear.cgColor
        ]
        rightGlowMaskLayer.locations = [0, 0.38, 1]
        rightGlowMaskLayer.startPoint = CGPoint(x: 0.5, y: 0)
        rightGlowMaskLayer.endPoint = CGPoint(x: 0.5, y: 1)
        rightGlowLayer.mask = rightGlowMaskLayer
        layer.insertSublayer(rightGlowLayer, above: baseGradientLayer)

        titleLabel.text = "测一测"
        titleLabel.textColor = .black
        titleLabel.font = UIFont(name: "PingFangSC-Semibold", size: 38)
            ?? .systemFont(ofSize: 38, weight: .semibold)
        addSubview(titleLabel)

        underlineView.backgroundColor = UIColor(hex: 0x69DDF2)
        underlineView.layer.cornerRadius = 4
        underlineView.transform = CGAffineTransform(rotationAngle: -0.16)
        addSubview(underlineView)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        let metrics = UIAdapter.metrics(for: bounds.size)
        let usesWideArtwork = metrics.usesRegularWidth

        phoneArtworkView.isHidden = usesWideArtwork
        baseGradientLayer.isHidden = !usesWideArtwork
        rightGlowLayer.isHidden = !usesWideArtwork
        titleLabel.isHidden = !usesWideArtwork
        underlineView.isHidden = !usesWideArtwork

        guard usesWideArtwork else {
            phoneArtworkView.frame = bounds
            return
        }

        baseGradientLayer.frame = bounds
        rightGlowLayer.frame = CGRect(
            x: 0,
            y: 0,
            width: bounds.width,
            height: min(bounds.height, 560)
        )
        rightGlowMaskLayer.frame = rightGlowLayer.bounds

        let contentOriginX = (bounds.width - metrics.contentWidth) / 2
        let titleScale = min(metrics.uniformScale, 1.16)
        titleLabel.font = UIFont(name: "PingFangSC-Semibold", size: 38 * titleScale)
            ?? .systemFont(ofSize: 38 * titleScale, weight: .semibold)
        titleLabel.sizeToFit()
        titleLabel.frame.origin = CGPoint(
            x: contentOriginX + metrics.homeSideInset,
            y: safeAreaInsets.top + metrics.h(22)
        )

        let underlineSize = CGSize(
            width: min(titleLabel.bounds.width * 0.92, metrics.w(132)),
            height: metrics.s(8)
        )
        underlineView.bounds = CGRect(origin: .zero, size: underlineSize)
        underlineView.center = CGPoint(
            x: titleLabel.frame.minX + metrics.w(8) + underlineSize.width / 2,
            y: titleLabel.frame.maxY + metrics.h(2) + underlineSize.height / 2
        )
        underlineView.layer.cornerRadius = underlineView.bounds.height / 2
    }
}
