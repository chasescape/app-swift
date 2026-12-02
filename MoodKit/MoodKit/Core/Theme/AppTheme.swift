//
//  AppTheme.swift
//  MoodKit
//
//  Visual tokens — adjust colors when cloning for a new product.
//

import UIKit

enum AppTheme {
    enum Color {
        static let background = UIColor.systemBackground
        static let primary = UIColor(hex: 0xFF7A45)
        static let primaryPressed = UIColor(hex: 0xE86530)
        static let ink = UIColor(hex: 0x1C1C1E)
        static let secondaryText = UIColor(hex: 0x8E8E93)
        static let cardBorder = UIColor(hex: 0xE5E5EA)
        static let tabBar = UIColor(hex: 0x1C1C1E)
    }

    enum Radius {
        static let card: CGFloat = 24
        static let button: CGFloat = 28
        static let small: CGFloat = 14
    }

    enum Spacing {
        static let page: CGFloat = 20
        static let section: CGFloat = 24
        static let item: CGFloat = 12
    }

    enum Font {
        static func hero(_ size: CGFloat = 28) -> UIFont {
            .systemFont(ofSize: size, weight: .bold)
        }

        static func title(_ size: CGFloat = 22) -> UIFont {
            .systemFont(ofSize: size, weight: .bold)
        }

        static func body(_ size: CGFloat = 16) -> UIFont {
            .systemFont(ofSize: size, weight: .medium)
        }

        static func caption(_ size: CGFloat = 13) -> UIFont {
            .systemFont(ofSize: size, weight: .medium)
        }
    }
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

extension UIView {
    func applyCardStyle(fill: UIColor = .secondarySystemBackground, radius: CGFloat = AppTheme.Radius.card) {
        backgroundColor = fill
        layer.cornerRadius = radius
        layer.cornerCurve = .continuous
        clipsToBounds = true
    }
}
