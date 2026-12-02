import UIKit

final class BackButton: UIButton {
    override init(frame: CGRect) {
        super.init(frame: frame)
        setImage(UIImage(systemName: "chevron.left"), for: .normal)
        tintColor = .black
        backgroundColor = UIColor.white.withAlphaComponent(0.8)
        layer.cornerRadius = 22
        clipsToBounds = true
        accessibilityLabel = "返回"
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
