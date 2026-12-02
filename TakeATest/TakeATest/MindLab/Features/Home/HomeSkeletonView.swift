import UIKit

final class HomeSkeletonView: UIView {
    private let banner = SkeletonBlockView(cornerRadius: 20)
    private let title = SkeletonBlockView(cornerRadius: 6)
    private let categories = (0..<5).map { _ in SkeletonBlockView(cornerRadius: 26) }
    private let cards = (0..<4).map { _ in SkeletonBlockView(cornerRadius: 18) }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
        isUserInteractionEnabled = true
        [banner, title].forEach(addSubview)
        categories.forEach(addSubview)
        cards.forEach(addSubview)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        window == nil ? stopAnimating() : startAnimating()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let metrics = UIAdapter.metrics(for: bounds.size)
        let maxWidth = metrics.contentWidth
        let contentOriginX = (bounds.width - maxWidth) / 2
        let side = metrics.homeSideInset
        let contentWidth = maxWidth - side * 2
        let bannerHeight = min(max(contentWidth * (152.0 / 345.0), metrics.h(152)), 280)
        banner.frame = CGRect(x: contentOriginX + side, y: metrics.h(53), width: contentWidth, height: bannerHeight)

        let categoryWidth = metrics.s(52)
        let categoryGap = metrics.w(12)
        let categoryY = banner.frame.maxY + metrics.h(23)
        for (index, item) in categories.enumerated() {
            item.frame = CGRect(
                x: contentOriginX + side + CGFloat(index) * (categoryWidth + categoryGap),
                y: categoryY,
                width: categoryWidth,
                height: categoryWidth
            )
        }

        let titleY = categoryY + categoryWidth + metrics.h(28)
        title.frame = CGRect(x: contentOriginX + side, y: titleY, width: metrics.w(88), height: metrics.h(18))
        let columns = metrics.recommendationColumns
        let gap = metrics.w(8)
        let cardWidth = (contentWidth - CGFloat(columns - 1) * gap) / CGFloat(columns)
        let cardHeight = min(max(cardWidth * (207.0 / 167.5), metrics.h(190)), 268)
        for (index, card) in cards.enumerated() {
            let row = CGFloat(index / columns)
            let column = CGFloat(index % columns)
            card.frame = CGRect(
                x: contentOriginX + side + column * (cardWidth + gap),
                y: title.frame.maxY + metrics.h(24) + row * (cardHeight + metrics.h(12)),
                width: cardWidth,
                height: cardHeight
            )
        }
    }

    func hideAnimated(completion: (() -> Void)? = nil) {
        guard superview != nil else { return }
        UIView.animate(withDuration: 0.12, delay: 0, options: [.curveEaseOut, .allowUserInteraction]) {
            self.alpha = 0
        } completion: { _ in
            self.removeFromSuperview()
            completion?()
        }
    }

    private func startAnimating() {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        let animation = CABasicAnimation(keyPath: "opacity")
        animation.fromValue = 0.52
        animation.toValue = 1
        animation.duration = 0.85
        animation.autoreverses = true
        animation.repeatCount = .infinity
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        allBlocks.enumerated().forEach { index, block in
            animation.beginTime = CACurrentMediaTime() + Double(index % 4) * 0.06
            block.layer.add(animation, forKey: "skeletonPulse")
        }
    }

    private func stopAnimating() {
        allBlocks.forEach { $0.layer.removeAnimation(forKey: "skeletonPulse") }
    }

    private var allBlocks: [UIView] { [banner, title] + categories + cards }
}

private final class SkeletonBlockView: UIView {
    init(cornerRadius: CGFloat) {
        super.init(frame: .zero)
        backgroundColor = UIColor(hex: 0xE9F0F2)
        layer.cornerRadius = cornerRadius
        layer.cornerCurve = .continuous
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}
