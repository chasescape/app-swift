//
//  ContentCardCell.swift
//  MindLab
//
//  Shared card for Test / Game lists and Home recommendation sections.
//

import UIKit
import Kingfisher

final class ContentCardCell: UICollectionViewCell {
    static let reuseId = "ContentCardCell"

    private let coverView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let metaLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(_ item: ContentListable) {
        titleLabel.text = item.title
        subtitleLabel.text = item.subtitle
        subtitleLabel.isHidden = item.subtitle == nil
        if let minutes = item.estimatedMinutes {
            metaLabel.text = "约 \(minutes) 分钟"
            metaLabel.isHidden = false
        } else {
            metaLabel.isHidden = true
        }
        coverView.image = nil
        coverView.kf.cancelDownloadTask()
        guard let url = item.coverURL else { return }
        coverView.kf.setImage(with: url, options: [.transition(.fade(0.2)), .cacheOriginalImage])
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        coverView.kf.cancelDownloadTask()
        coverView.image = nil
    }

    private func setup() {
        contentView.backgroundColor = .secondarySystemBackground
        contentView.layer.cornerRadius = 12
        contentView.clipsToBounds = true

        coverView.contentMode = .scaleAspectFill
        coverView.backgroundColor = .tertiarySystemFill
        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.numberOfLines = 2
        subtitleLabel.font = .preferredFont(forTextStyle: .subheadline)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 2
        metaLabel.font = .preferredFont(forTextStyle: .caption1)
        metaLabel.textColor = .tertiaryLabel

        let textStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel, metaLabel])
        textStack.axis = .vertical
        textStack.spacing = 4

        [coverView, textStack].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }

        NSLayoutConstraint.activate([
            coverView.topAnchor.constraint(equalTo: contentView.topAnchor),
            coverView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            coverView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            coverView.heightAnchor.constraint(equalTo: coverView.widthAnchor, multiplier: 0.56),

            textStack.topAnchor.constraint(equalTo: coverView.bottomAnchor, constant: 10),
            textStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
            textStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            textStack.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -10)
        ])
    }
}
