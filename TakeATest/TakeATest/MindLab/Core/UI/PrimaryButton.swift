//
//  PrimaryButton.swift
//  MindLab
//

import UIKit

final class PrimaryButton: UIButton {
    convenience init(title: String) {
        self.init(frame: .zero)
        configuration?.title = title
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configure() {
        var config = UIButton.Configuration.filled()
        config.baseBackgroundColor = AppTheme.Color.primary
        config.baseForegroundColor = .white
        config.cornerStyle = .capsule
        config.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 24, bottom: 16, trailing: 24)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var out = incoming
            out.font = AppTheme.Font.body(17)
            return out
        }
        configuration = config
        heightAnchor.constraint(greaterThanOrEqualToConstant: 56).isActive = true
    }
}
