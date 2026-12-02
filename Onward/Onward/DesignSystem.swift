import UIKit
import SnapKit

enum AppColor {
    static let ink = UIColor(hex: 0x101725)
    static let muted = UIColor(hex: 0x7D8798)
    static let navy = UIColor(hex: 0x071B35)
    static let navyLight = UIColor(hex: 0x0D355D)
    static let ice = UIColor(hex: 0xEAF3FF)
    static let surface = UIColor(hex: 0xF6F8FB)
    static let line = UIColor(hex: 0xE9EDF3)
    static let blue = UIColor(hex: 0x4C9EFF)
    static let green = UIColor(hex: 0x278F70)
    static let violet = UIColor(hex: 0x7668D9)
    static let orange = UIColor(hex: 0xDB7B35)
}

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }
}

extension UIFont {
    static func onward(_ size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        .systemFont(ofSize: size, weight: weight)
    }
}

extension UIView {
    func applyCardShadow(opacity: Float = 0.08, radius: CGFloat = 18, y: CGFloat = 9) {
        layer.shadowColor = UIColor(hex: 0x1E334D).cgColor
        layer.shadowOpacity = opacity
        layer.shadowRadius = radius
        layer.shadowOffset = CGSize(width: 0, height: y)
    }

    func installKeyboardDismissGesture() {
        guard gestureRecognizers?.contains(where: { $0 is KeyboardDismissGesture }) != true else { return }
        addGestureRecognizer(KeyboardDismissGesture(dismissing: self))
    }
}

final class KeyboardDismissGesture: UITapGestureRecognizer, UIGestureRecognizerDelegate {
    private weak var dismissingView: UIView?

    init(dismissing view: UIView) {
        dismissingView = view
        super.init(target: nil, action: nil)
        cancelsTouchesInView = false
        delegate = self
        addTarget(self, action: #selector(dismissKeyboard))
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func dismissKeyboard() {
        dismissingView?.endEditing(true)
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var view = touch.view
        while let currentView = view {
            if currentView is UIControl { return false }
            view = currentView.superview
        }
        return true
    }
}

final class GradientView: UIView {
    private let gradient = CAGradientLayer()

    init(colors: [UIColor], start: CGPoint = .zero, end: CGPoint = CGPoint(x: 1, y: 1)) {
        super.init(frame: .zero)
        gradient.colors = colors.map(\.cgColor)
        gradient.startPoint = start
        gradient.endPoint = end
        layer.insertSublayer(gradient, at: 0)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradient.frame = bounds
        gradient.cornerRadius = layer.cornerRadius
    }
}

final class InsetLabel: UILabel {
    var insets = UIEdgeInsets(top: 5, left: 9, bottom: 5, right: 9)

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: insets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + insets.left + insets.right, height: size.height + insets.top + insets.bottom)
    }
}

final class IconBadgeView: UIView {
    init(symbol: String, tint: UIColor, background: UIColor, size: CGFloat = 38) {
        super.init(frame: .zero)
        backgroundColor = background
        layer.cornerRadius = size * 0.32

        let imageView = UIImageView(image: UIImage(systemName: symbol))
        imageView.tintColor = tint
        imageView.contentMode = .scaleAspectFit
        addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(size * 0.46)
        }
        snp.makeConstraints { $0.width.height.equalTo(size) }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

final class SectionHeaderView: UIView {
    init(title: String, action: String? = nil, tap: (() -> Void)? = nil) {
        super.init(frame: .zero)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .onward(17, weight: .bold)
        titleLabel.textColor = AppColor.ink
        addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.leading.centerY.equalToSuperview()
        }

        if let action {
            var configuration = UIButton.Configuration.plain()
            var attributedTitle = AttributedString(action)
            attributedTitle.font = .onward(11, weight: .semibold)
            configuration.attributedTitle = attributedTitle
            configuration.image = UIImage(systemName: "chevron.right")
            configuration.imagePlacement = .trailing
            configuration.imagePadding = 2
            configuration.baseForegroundColor = AppColor.muted
            configuration.contentInsets = .zero
            let button = UIButton(configuration: configuration)
            if let tap { button.addAction(UIAction { _ in tap() }, for: .touchUpInside) }
            addSubview(button)
            button.snp.makeConstraints { make in
                make.trailing.centerY.equalToSuperview()
            }
        }

        snp.makeConstraints { $0.height.equalTo(28) }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

class BaseScrollViewController: UIViewController {
    let scrollView = UIScrollView()
    let contentView = UIView()
    let contentStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(contentStack)

        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }
        contentStack.axis = .vertical
        contentStack.spacing = 14
        contentStack.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(22)
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalToSuperview().inset(118)
        }
        view.installKeyboardDismissGesture()
    }

    func spacer(_ height: CGFloat) -> UIView {
        let view = UIView()
        view.snp.makeConstraints { $0.height.equalTo(height) }
        return view
    }
}

func makeLabel(_ text: String, size: CGFloat, weight: UIFont.Weight = .regular, color: UIColor = AppColor.ink, lines: Int = 1) -> UILabel {
    let label = UILabel()
    label.text = text
    label.font = .onward(size, weight: weight)
    label.textColor = color
    label.numberOfLines = lines
    return label
}

func makeCircleButton(symbol: String, accessibilityLabel: String) -> UIButton {
    var configuration = UIButton.Configuration.plain()
    configuration.image = UIImage(systemName: symbol)
    configuration.baseForegroundColor = AppColor.ink
    let button = UIButton(configuration: configuration)
    button.backgroundColor = UIColor.white.withAlphaComponent(0.94)
    button.layer.cornerRadius = 22
    button.applyCardShadow(opacity: 0.08, radius: 12, y: 6)
    button.accessibilityLabel = accessibilityLabel
    button.snp.makeConstraints { $0.width.height.equalTo(44) }
    return button
}
