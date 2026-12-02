import UIKit

enum AppTheme: String {
    case dark, light

    static var current: AppTheme {
        get { AppTheme(rawValue: UserDefaults.standard.string(forKey: "app.theme") ?? "dark") ?? .dark }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: "app.theme")
            NotificationCenter.default.post(name: .themeDidChange, object: nil)
        }
    }

    var background: UIColor { self == .dark ? .nhBlack : .nhLightBackground }
    var foreground: UIColor { self == .dark ? .white : .nhBlack }
    var secondaryText: UIColor { self == .dark ? UIColor.white.withAlphaComponent(0.58) : UIColor.black.withAlphaComponent(0.52) }
    var surface: UIColor { self == .dark ? UIColor(white: 0.08, alpha: 1) : .white }
}

extension UIColor {
    static let nhBlack = UIColor(red: 5/255, green: 5/255, blue: 5/255, alpha: 1)
    static let nhPurple = UIColor(red: 199/255, green: 166/255, blue: 1, alpha: 1)
    static let nhOrange = UIColor(red: 1, green: 189/255, blue: 89/255, alpha: 1)
    static let nhBlue = UIColor(red: 145/255, green: 167/255, blue: 1, alpha: 1)
    static let nhPink = UIColor(red: 1, green: 102/255, blue: 189/255, alpha: 1)
    static let nhLightBackground = UIColor(red: 246/255, green: 242/255, blue: 1, alpha: 1)
}

extension Notification.Name {
    static let themeDidChange = Notification.Name("NearHire.themeDidChange")
    static let storeDidChange = Notification.Name("NearHire.storeDidChange")
}

extension UIView {
    func round(_ radius: CGFloat) { layer.cornerRadius = radius; layer.cornerCurve = .continuous; clipsToBounds = true }
}

extension UILabel {
    static func make(_ text: String = "", size: CGFloat, weight: UIFont.Weight = .regular, color: UIColor = .label) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: size, weight: weight)
        label.textColor = color
        return label
    }
}

extension UIButton {
    static func symbol(_ name: String, pointSize: CGFloat = 17, tint: UIColor = .label) -> UIButton {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(pointSize: pointSize, weight: .medium)), for: .normal)
        button.tintColor = tint
        return button
    }
}
