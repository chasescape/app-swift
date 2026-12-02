import UIKit

enum AppTheme {
    static let background = UIColor(hex: 0xF7F3EB)
    static let ink = UIColor(hex: 0x14130F)
    static let surface = UIColor(hex: 0xFFFEFA)
    static let surface2 = UIColor(hex: 0xEEE8DC)
    static let gold = UIColor(hex: 0xD6AD5B)
    static let goldPale = UIColor(hex: 0x94691E)
    static let goldLight = UIColor(hex: 0xF4DBA4)
    static let cream = UIColor(hex: 0x171611)
    static let muted = UIColor(hex: 0x716D64)
    static let danger = UIColor(hex: 0xB05248)
    static let line = UIColor(hex: 0x4A3B20).withAlphaComponent(0.14)

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    enum Typography {
        static let pageTitle = scaled(34, weight: .bold, for: .largeTitle)
        static let screenTitle = scaled(28, weight: .bold, for: .title1)
        static let heroTitle = scaled(26, weight: .semibold, for: .title2)
        static let sectionTitle = scaled(19, weight: .semibold, for: .title3)
        static let cardTitle = scaled(16, weight: .semibold, for: .headline)
        static let body = scaled(15, weight: .regular, for: .body)
        static let bodyStrong = scaled(15, weight: .semibold, for: .body)
        static let supporting = scaled(13, weight: .regular, for: .subheadline)
        static let supportingStrong = scaled(13, weight: .semibold, for: .subheadline)
        static let caption = scaled(12, weight: .regular, for: .caption1)
        static let captionStrong = scaled(12, weight: .semibold, for: .caption1)
        static let eyebrow = scaled(11, weight: .bold, for: .caption2)
        static let priceHero = scaledDigits(30, weight: .bold, for: .title1)
        static let price = scaledDigits(21, weight: .bold, for: .title3)
        static let statistic = scaledDigits(26, weight: .bold, for: .title2)

        private static func scaled(
            _ size: CGFloat,
            weight: UIFont.Weight,
            for textStyle: UIFont.TextStyle
        ) -> UIFont {
            let base = UIFont.systemFont(ofSize: size, weight: weight)
            return UIFontMetrics(forTextStyle: textStyle).scaledFont(for: base)
        }

        private static func scaledDigits(
            _ size: CGFloat,
            weight: UIFont.Weight,
            for textStyle: UIFont.TextStyle
        ) -> UIFont {
            let base = UIFont.monospacedDigitSystemFont(ofSize: size, weight: weight)
            return UIFontMetrics(forTextStyle: textStyle).scaledFont(for: base)
        }
    }
}

extension UILabel {
    func useAppFont(_ font: UIFont, lines: Int = 1) {
        self.font = font
        numberOfLines = lines
        adjustsFontForContentSizeCategory = true
        if lines != 1 {
            lineBreakMode = .byWordWrapping
        }
    }
}

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xff) / 255,
            green: CGFloat((hex >> 8) & 0xff) / 255,
            blue: CGFloat(hex & 0xff) / 255,
            alpha: alpha
        )
    }
}

extension UIView {
    func applyCardStyle(radius: CGFloat = 24) {
        backgroundColor = AppTheme.surface
        layer.cornerRadius = radius
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = AppTheme.line.cgColor
        clipsToBounds = true
    }
}

final class WarmBackdropView: UIView {
    private let baseGradient = CAGradientLayer()
    private let glowGradient = CAGradientLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        baseGradient.colors = [
            UIColor(hex: 0xFFFDF8).cgColor,
            UIColor(hex: 0xF5EDDF).cgColor,
            UIColor(hex: 0xFAF7F1).cgColor
        ]
        baseGradient.startPoint = CGPoint(x: 0, y: 0)
        baseGradient.endPoint = CGPoint(x: 1, y: 1)
        layer.addSublayer(baseGradient)

        glowGradient.type = .radial
        glowGradient.colors = [
            UIColor(hex: 0xE8C57D, alpha: 0.22).cgColor,
            UIColor(hex: 0xF7F3EB, alpha: 0).cgColor
        ]
        glowGradient.locations = [0, 1]
        glowGradient.startPoint = CGPoint(x: 0.84, y: 0.08)
        glowGradient.endPoint = CGPoint(x: 0.18, y: 0.75)
        layer.addSublayer(glowGradient)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        baseGradient.frame = bounds
        glowGradient.frame = bounds
    }
}

extension UIImage {
    static func symbol(_ name: String, size: CGFloat = 18, weight: UIImage.SymbolWeight = .regular) -> UIImage? {
        UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(pointSize: size, weight: weight))
    }
}
