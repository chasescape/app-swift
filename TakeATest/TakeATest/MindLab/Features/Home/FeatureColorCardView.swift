//
//  FeatureColorCardView.swift
//  MindLab
//

import UIKit

final class FeatureColorCardView: UIControl {
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let emojiLabel = UILabel()
    private let arrow = UIImageView(image: UIImage(systemName: "arrow.up.right"))

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.cornerRadius = AppTheme.Radius.card
        layer.cornerCurve = .continuous
        clipsToBounds = true

        titleLabel.font = AppTheme.Font.body(16)
        titleLabel.textColor = AppTheme.Color.ink
        titleLabel.numberOfLines = 2
        subtitleLabel.font = AppTheme.Font.caption(12)
        subtitleLabel.textColor = AppTheme.Color.secondaryText
        emojiLabel.font = .systemFont(ofSize: 34)
        arrow.tintColor = AppTheme.Color.ink
        arrow.backgroundColor = UIColor.white.withAlphaComponent(0.55)
        arrow.layer.cornerRadius = 14
        arrow.contentMode = .center

        [titleLabel, subtitleLabel, emojiLabel, arrow].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            emojiLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            emojiLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16),
            arrow.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            arrow.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -14),
            arrow.widthAnchor.constraint(equalToConstant: 28),
            arrow.heightAnchor.constraint(equalToConstant: 28),
            heightAnchor.constraint(equalToConstant: 140)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(title: String, subtitle: String, emoji: String, color: UIColor) {
        titleLabel.text = title
        subtitleLabel.text = subtitle
        emojiLabel.text = emoji
        backgroundColor = color
    }
}
