import UIKit

final class ThinkHomeHeadingBarView: UIView {
    private let titleLabel = UILabel()
    private var titleLeadingConstraint: NSLayoutConstraint?
    private var titleTopConstraint: NSLayoutConstraint?
    private var titleTrailingConstraint: NSLayoutConstraint?
    private var titleBottomConstraint: NSLayoutConstraint?

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear
        titleLabel.text = "每日前额叶训练"
        titleLabel.font = UIFont(name: "PingFangSC-Semibold", size: 15) ?? .systemFont(ofSize: 15, weight: .semibold)
        titleLabel.textColor = .black
        titleLabel.numberOfLines = 0
        titleLabel.lineBreakMode = .byWordWrapping
        titleLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)
        titleLeadingConstraint = titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16)
        titleTopConstraint = titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 28)
        titleTrailingConstraint = titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16)
        titleBottomConstraint = titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -14)
        NSLayoutConstraint.activate([
            titleLeadingConstraint!,
            titleTopConstraint!,
            titleTrailingConstraint!,
            titleBottomConstraint!
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func updateLayout(horizontalInset: CGFloat, scale: CGFloat) {
        titleLeadingConstraint?.constant = horizontalInset
        titleTopConstraint?.constant = 28 * scale
        titleTrailingConstraint?.constant = -horizontalInset
        titleBottomConstraint?.constant = -14 * scale
        titleLabel.font = UIFont(name: "PingFangSC-Semibold", size: 15 * scale)
            ?? .systemFont(ofSize: 15 * scale, weight: .semibold)
    }

    func setStuckProgress(_ progress: CGFloat) {
        backgroundColor = UIColor.white.withAlphaComponent(progress)
    }
}

final class SlidingDockTabBar: UIView {
    struct Item {
        let title: String
        let normalIcon: String
        let selectedIcon: String
        let fallback: String
        let action: Selector
    }

    private let stack = UIStackView()
    private var buttons: [DockTabItemView] = []
    private var items: [Item] = []
    private weak var target: AnyObject?
    private var selectedIndex = 0
    private let feedbackGenerator = UIImpactFeedbackGenerator(style: .light)

    override init(frame: CGRect) {
        super.init(frame: frame)
        stack.axis = .horizontal
        stack.alignment = .fill
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(items: [Item], target: AnyObject, selectedIndex: Int = 0) {
        self.items = items
        self.target = target
        buttons.forEach { $0.removeFromSuperview() }
        buttons = items.enumerated().map { index, item in
            let button = DockTabItemView(
                title: item.title,
                normal: Self.tabImage(named: item.normalIcon, fallback: item.fallback),
                selected: Self.tabImage(named: item.selectedIcon, fallback: item.fallback)
            )
            button.tag = index
            button.accessibilityLabel = item.title
            button.addTarget(self, action: #selector(prepareFeedback), for: .touchDown)
            button.addTarget(self, action: #selector(tapItem(_:)), for: .touchUpInside)
            stack.addArrangedSubview(button)
            return button
        }
        select(index: selectedIndex, animated: false)
    }

    func select(index: Int, animated: Bool, completion: (() -> Void)? = nil) {
        guard buttons.indices.contains(index) else { return }
        selectedIndex = index
        buttons.enumerated().forEach { offset, button in
            button.setSelected(offset == index, animated: animated && offset == index)
        }
        // 图标切换和页面转场同时开始，避免底栏先动、页面随后才滑动。
        completion?()
    }

    @objc private func tapItem(_ sender: UIControl) {
        let index = sender.tag
        guard items.indices.contains(index), let target else { return }
        feedbackGenerator.impactOccurred(intensity: 0.65)
        let action = items[index].action
        let changed = index != selectedIndex
        select(index: index, animated: changed) {
            _ = target.perform(action)
        }
    }

    @objc private func prepareFeedback() {
        feedbackGenerator.prepare()
    }

    private static func tabImage(named: String, fallback: String) -> UIImage? {
        if let asset = UIImage(named: named) {
            return asset.withRenderingMode(.alwaysOriginal)
        }
        return UIImage(systemName: fallback)
    }
}

enum DockGlassEffect {
    static func makeView(tintColor: UIColor? = nil, isInteractive: Bool = false) -> UIVisualEffectView {
        let effect: UIVisualEffect
        if #available(iOS 26.0, *) {
            let glassEffect = UIGlassEffect(style: .regular)
            glassEffect.tintColor = tintColor
            glassEffect.isInteractive = isInteractive
            effect = glassEffect
        } else {
            effect = UIBlurEffect(style: .systemMaterial)
        }
        return UIVisualEffectView(effect: effect)
    }
}

private final class DockTabItemView: UIControl {
    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let content = UIStackView()
    private let normalImage: UIImage?
    private let selectedImage: UIImage?

    override var isHighlighted: Bool {
        didSet { updatePressedAppearance() }
    }

    init(title: String, normal: UIImage?, selected: UIImage?) {
        self.normalImage = normal
        self.selectedImage = selected
        super.init(frame: .zero)
        content.axis = .vertical
        content.alignment = .center
        content.spacing = 2
        content.isUserInteractionEnabled = false
        iconView.contentMode = .scaleAspectFit
        iconView.tintColor = UIColor(hex: 0xC6C6C6)
        iconView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = title
        titleLabel.textColor = UIColor(hex: 0xC6C6C6)
        titleLabel.font = UIFont(name: "PingFangSC-Regular", size: 12) ?? .systemFont(ofSize: 12)
        titleLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        content.addArrangedSubview(iconView)
        content.addArrangedSubview(titleLabel)
        content.translatesAutoresizingMaskIntoConstraints = false
        addSubview(content)
        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 36),
            iconView.heightAnchor.constraint(equalToConstant: 36),
            content.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
            content.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4),
            content.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -1),
            widthAnchor.constraint(greaterThanOrEqualToConstant: 48)
        ])
        setSelected(false, animated: false)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func updatePressedAppearance() {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        UIView.animate(
            withDuration: isHighlighted ? 0.1 : 0.2,
            delay: 0,
            usingSpringWithDamping: isHighlighted ? 1 : 0.7,
            initialSpringVelocity: isHighlighted ? 0 : 0.45,
            options: [.allowUserInteraction, .beginFromCurrentState]
        ) {
            self.content.transform = self.isHighlighted
                ? CGAffineTransform(scaleX: 0.92, y: 0.92)
                : .identity
            self.content.alpha = self.isHighlighted ? 0.78 : 1
        }
    }

    func setSelected(_ selected: Bool, animated: Bool = false) {
        UIView.transition(
            with: iconView,
            duration: animated ? 0.1 : 0,
            options: [.transitionCrossDissolve, .allowAnimatedContent, .allowUserInteraction],
            animations: { self.iconView.image = selected ? self.selectedImage : self.normalImage }
        )
        titleLabel.textColor = selected ? UIColor(hex: 0x111111) : UIColor(hex: 0xBEBEBE)
        titleLabel.font = selected
            ? (UIFont(name: "PingFangSC-Semibold", size: 12) ?? .systemFont(ofSize: 12, weight: .semibold))
            : (UIFont(name: "PingFangSC-Regular", size: 12) ?? .systemFont(ofSize: 12))
        accessibilityTraits = selected ? [.button, .selected] : .button

        guard animated, !UIAccessibility.isReduceMotionEnabled else {
            iconView.transform = .identity
            return
        }
        iconView.transform = CGAffineTransform(translationX: 0, y: 2).scaledBy(x: 0.82, y: 0.82)
        UIView.animate(
            withDuration: 0.1,
            delay: 0,
            options: [.curveEaseOut, .allowUserInteraction],
            animations: {
                self.iconView.transform = CGAffineTransform(translationX: 0, y: -4).scaledBy(x: 1.16, y: 1.16)
            },
            completion: { _ in
                UIView.animate(
                    withDuration: 0.16,
                    delay: 0,
                    usingSpringWithDamping: 0.58,
                    initialSpringVelocity: 0.8,
                    options: [.allowUserInteraction, .beginFromCurrentState],
                    animations: { self.iconView.transform = .identity }
                )
            }
        )
    }
}

struct GameCardStyle {
    struct Glow {
        let centerX: CGFloat
        let centerY: CGFloat
        let radiusX: CGFloat
        let radiusY: CGFloat
    }

    let color: UIColor
    let glows: [Glow]

    /// 动态追踪、颜色干扰：顶部光晕更靠上
    static let tallGlows: [Glow] = [
        .init(centerX: 0.0839, centerY: -0.2987, radiusX: 0.6695, radiusY: 0.4937),
        .init(centerX: 0.9242, centerY: 1.1572, radiusX: 0.4768, radiusY: 0.456)
    ]

    /// 其余四张：顶部光晕更贴近上沿
    static let standardGlows: [Glow] = [
        .init(centerX: 0.0839, centerY: -0.1102, radiusX: 0.6695, radiusY: 0.422),
        .init(centerX: 0.9242, centerY: 1.1344, radiusX: 0.4768, radiusY: 0.3898)
    ]
}

final class SlantedGameCardBackgroundView: UIView {
    private let style: GameCardStyle

    init(style: GameCardStyle) {
        self.style = style
        super.init(frame: .zero)
        backgroundColor = .clear
        isOpaque = false
        contentMode = .redraw
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext(), rect.width > 0, rect.height > 0 else { return }
        let width = rect.width
        let height = rect.height
        let path = cardPath(width: width, height: height)

        context.addPath(path.cgPath)
        context.clip()
        context.setFillColor(style.color.cgColor)
        context.fill(rect)

        guard let glow = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: [UIColor.white.withAlphaComponent(0.3).cgColor, UIColor.white.withAlphaComponent(0).cgColor] as CFArray,
            locations: [0, 1]
        ) else { return }

        for spec in style.glows {
            drawGlow(
                in: context,
                gradient: glow,
                center: CGPoint(x: width * spec.centerX, y: height * spec.centerY),
                radiusX: width * spec.radiusX,
                radiusY: height * spec.radiusY
            )
        }
    }

    private func cardPath(width: CGFloat, height: CGFloat) -> UIBezierPath {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 0, y: 36))
        path.addCurve(to: CGPoint(x: 27, y: 0), controlPoint1: CGPoint(x: 0, y: 12), controlPoint2: CGPoint(x: 9, y: -1))
        path.addLine(to: CGPoint(x: width - 25, y: 17))
        path.addCurve(to: CGPoint(x: width, y: 48), controlPoint1: CGPoint(x: width - 8, y: 19), controlPoint2: CGPoint(x: width, y: 30))
        path.addLine(to: CGPoint(x: width, y: height - 30))
        path.addCurve(to: CGPoint(x: width - 30, y: height), controlPoint1: CGPoint(x: width, y: height - 12), controlPoint2: CGPoint(x: width - 12, y: height))
        path.addLine(to: CGPoint(x: 30, y: height))
        path.addCurve(to: CGPoint(x: 0, y: height - 30), controlPoint1: CGPoint(x: 12, y: height), controlPoint2: CGPoint(x: 0, y: height - 12))
        path.close()
        return path
    }

    private func drawGlow(in context: CGContext, gradient: CGGradient, center: CGPoint, radiusX: CGFloat, radiusY: CGFloat) {
        context.saveGState()
        context.translateBy(x: center.x, y: center.y)
        context.scaleBy(x: radiusX, y: radiusY)
        context.drawRadialGradient(gradient, startCenter: .zero, startRadius: 0,
                                   endCenter: .zero, endRadius: 1, options: [])
        context.restoreGState()
    }
}
