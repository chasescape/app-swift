//
//  CategoryIconCell.swift
//  MindLab
//

import UIKit

final class CategoryIconCell: UICollectionViewCell {
    static let reuseId = "CategoryIconCell"

    private let iconBackplate = UIView()
    private let glowView = UIView()
    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let artworkView = UIImageView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        iconBackplate.layer.cornerRadius = 20
        iconBackplate.layer.cornerCurve = .continuous
        iconBackplate.layer.shadowColor = UIColor.black.cgColor
        iconBackplate.layer.shadowOpacity = 0.08
        iconBackplate.layer.shadowRadius = 8
        iconBackplate.layer.shadowOffset = CGSize(width: 0, height: 4)

        glowView.layer.cornerRadius = 16
        glowView.layer.cornerCurve = .continuous
        glowView.alpha = 0.68

        iconView.contentMode = .scaleAspectFit
        iconView.tintColor = .white

        titleLabel.font = AppTheme.Font.caption(12)
        titleLabel.textAlignment = .center
        titleLabel.textColor = AppTheme.Color.ink
        titleLabel.numberOfLines = 1

        artworkView.contentMode = .scaleAspectFit
        artworkView.translatesAutoresizingMaskIntoConstraints = false
        artworkView.isHidden = true
        contentView.addSubview(artworkView)

        [iconBackplate, titleLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
        [glowView, iconView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            iconBackplate.addSubview($0)
        }

        NSLayoutConstraint.activate([
            artworkView.topAnchor.constraint(equalTo: contentView.topAnchor),
            artworkView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            artworkView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            artworkView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            iconBackplate.topAnchor.constraint(equalTo: contentView.topAnchor),
            iconBackplate.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            iconBackplate.widthAnchor.constraint(equalToConstant: 54),
            iconBackplate.heightAnchor.constraint(equalToConstant: 54),
            glowView.topAnchor.constraint(equalTo: iconBackplate.topAnchor, constant: 7),
            glowView.leadingAnchor.constraint(equalTo: iconBackplate.leadingAnchor, constant: 8),
            glowView.trailingAnchor.constraint(equalTo: iconBackplate.trailingAnchor, constant: -8),
            glowView.heightAnchor.constraint(equalToConstant: 24),
            iconView.centerXAnchor.constraint(equalTo: iconBackplate.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconBackplate.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 29),
            iconView.heightAnchor.constraint(equalToConstant: 29),
            titleLabel.topAnchor.constraint(equalTo: iconBackplate.bottomAnchor, constant: 7),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            titleLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(imageName: String, selected: Bool) {
        artworkView.image = UIImage(named: imageName)
        artworkView.isHidden = false
        iconBackplate.isHidden = true
        titleLabel.isHidden = true
        artworkView.alpha = selected ? 1 : 0.94
    }

    func configure(title: String, symbolName: String, color: UIColor, selected: Bool) {
        artworkView.isHidden = true
        iconBackplate.isHidden = false
        titleLabel.isHidden = false
        titleLabel.text = title
        iconView.image = UIImage(systemName: symbolName)
        iconBackplate.backgroundColor = color
        glowView.backgroundColor = UIColor.white.withAlphaComponent(0.82)
        iconBackplate.layer.borderWidth = selected ? 2 : 0
        iconBackplate.layer.borderColor = UIColor(hex: 0x20B8FF).cgColor
        titleLabel.font = selected ? AppTheme.Font.body(12) : AppTheme.Font.caption(12)
    }

    func configure(title: String, emoji: String, color: UIColor, selected: Bool) {
        let symbolName: String
        switch emoji {
        case "⚡": symbolName = "bolt.fill"
        case "🧩": symbolName = "puzzlepiece.extension.fill"
        case "🧮": symbolName = "function"
        case "🎯": symbolName = "target"
        default: symbolName = "sparkles"
        }
        configure(title: title, symbolName: symbolName, color: color, selected: selected)
    }
}
