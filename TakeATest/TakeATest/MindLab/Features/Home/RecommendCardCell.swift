//
//  RecommendCardCell.swift
//  MindLab
//
//  2-column recommend card used by Psych / Games home grids.
//

import UIKit
import Kingfisher

struct RecommendationCardConfiguration {
    enum Background {
        case gradient(UIColor, UIColor? = nil)
        case image(String)
        case remote(URL, fallbackImageName: String)
    }

    enum Artwork {
        case systemSymbol(String)
        case image(String)
        case none
    }

    var title: String
    var testedText: String = "👥 0 人测试"
    var actionText: String? = "测一测"
    var background: Background
    var artwork: Artwork
    var backgroundContentsRect: CGRect = CGRect(x: 0, y: 0, width: 1, height: 1)
    var cornerRadius: CGFloat = 20
    var titleTopOffset: CGFloat = 55
    var titleFont: UIFont = .systemFont(ofSize: 18, weight: .heavy)
    var artworkSize: CGSize = CGSize(width: 90, height: 90)
    var artworkOffset: CGPoint = CGPoint(x: 8, y: 8)
    var usesIconBackplate: Bool = false
    var showsDotPattern: Bool = false
}

final class RecommendationCardView: UIView {
    private let gradientLayer = CAGradientLayer()
    private let dotLayer = CAShapeLayer()
    private let backgroundImageView = UIImageView()
    private let testedLabel = UILabel()
    private let titleLabel = UILabel()
    private let actionLabel = UILabel()
    private let iconBackplate = UIView()
    private let artworkView = UIImageView()
    private var artworkConstraints: [NSLayoutConstraint] = []
    private var configuration: RecommendationCardConfiguration?
    private var representedBackgroundURL: URL?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        updateDotPattern()
    }

    func configure(_ configuration: RecommendationCardConfiguration) {
        backgroundImageView.kf.cancelDownloadTask()
        representedBackgroundURL = nil
        self.configuration = configuration
        layer.cornerRadius = configuration.cornerRadius
        backgroundImageView.layer.contentsRect = configuration.backgroundContentsRect
        testedLabel.text = configuration.testedText
        titleLabel.text = configuration.title
        titleLabel.font = configuration.titleFont
        if let actionText = configuration.actionText {
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.alignment = .center
            paragraphStyle.minimumLineHeight = 24
            paragraphStyle.maximumLineHeight = 24
            actionLabel.attributedText = NSAttributedString(
                string: actionText,
                attributes: [.paragraphStyle: paragraphStyle]
            )
        } else {
            actionLabel.attributedText = nil
        }
        actionLabel.isHidden = configuration.actionText == nil
        dotLayer.isHidden = !configuration.showsDotPattern
        iconBackplate.isHidden = !configuration.usesIconBackplate

        switch configuration.background {
        case .gradient(let tint, let endColor):
            backgroundImageView.image = nil
            gradientLayer.isHidden = false
            gradientLayer.colors = [tint.cgColor, (endColor ?? tint.withAlphaComponent(0.72)).cgColor]
            gradientLayer.startPoint = CGPoint(x: 0, y: 0)
            gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        case .image(let imageName):
            backgroundImageView.image = UIImage(named: imageName)
            gradientLayer.isHidden = true
        case .remote(let url, let fallbackImageName):
            let fallbackImage = UIImage(named: fallbackImageName)
            backgroundImageView.image = fallbackImage
            gradientLayer.isHidden = false
            representedBackgroundURL = url
            backgroundImageView.kf.setImage(
                with: url,
                placeholder: fallbackImage,
                options: [.transition(.fade(0.2)), .cacheOriginalImage, .onFailureImage(fallbackImage)]
            ) { [weak self] result in
                guard self?.representedBackgroundURL == url else { return }
                if case .success = result {
                    self?.gradientLayer.isHidden = true
                }
            }
        }

        switch configuration.artwork {
        case .systemSymbol(let symbolName):
            artworkView.image = UIImage(systemName: symbolName)
            artworkView.tintColor = .white
        case .image(let imageName):
            artworkView.image = UIImage(named: imageName)
            artworkView.tintColor = nil
        case .none:
            artworkView.image = nil
        }

        updateArtworkConstraints(configuration)
    }

    private func setup() {
        layer.cornerCurve = .continuous
        clipsToBounds = true
        layer.insertSublayer(gradientLayer, at: 0)
        layer.addSublayer(dotLayer)

        // 后端封面保持原始宽高比，超出卡片的部分直接居中裁切，避免压缩变形。
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true
        testedLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        testedLabel.textColor = .white.withAlphaComponent(0.78)
        titleLabel.numberOfLines = 2
        titleLabel.textColor = .white

        actionLabel.font = .systemFont(ofSize: 16, weight: .heavy)
        actionLabel.textAlignment = .center
        actionLabel.textColor = UIColor(hex: 0x333333)
        actionLabel.backgroundColor = .white
        actionLabel.layer.cornerRadius = 19
        actionLabel.layer.cornerCurve = .continuous
        actionLabel.clipsToBounds = true

        iconBackplate.backgroundColor = UIColor.white.withAlphaComponent(0.34)
        iconBackplate.layer.cornerRadius = 26
        iconBackplate.layer.cornerCurve = .continuous
        iconBackplate.transform = CGAffineTransform(rotationAngle: -0.24)
        artworkView.contentMode = .scaleAspectFit

        [backgroundImageView, testedLabel, titleLabel, actionLabel, iconBackplate, artworkView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }

        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: topAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: bottomAnchor),
            testedLabel.topAnchor.constraint(equalTo: topAnchor, constant: 17),
            testedLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            testedLabel.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -12),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -12),
            actionLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            actionLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16),
            actionLabel.widthAnchor.constraint(equalToConstant: 78),
            actionLabel.heightAnchor.constraint(equalToConstant: 38),
            iconBackplate.trailingAnchor.constraint(equalTo: trailingAnchor, constant: 18),
            iconBackplate.bottomAnchor.constraint(equalTo: bottomAnchor, constant: 14),
            iconBackplate.widthAnchor.constraint(equalToConstant: 92),
            iconBackplate.heightAnchor.constraint(equalToConstant: 78)
        ])
    }

    private func updateArtworkConstraints(_ configuration: RecommendationCardConfiguration) {
        NSLayoutConstraint.deactivate(artworkConstraints)
        let top = titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: configuration.titleTopOffset)
        top.priority = .defaultHigh

        if configuration.usesIconBackplate {
            artworkConstraints = [
                top,
                artworkView.centerXAnchor.constraint(equalTo: iconBackplate.centerXAnchor),
                artworkView.centerYAnchor.constraint(equalTo: iconBackplate.centerYAnchor),
                artworkView.widthAnchor.constraint(equalToConstant: 42),
                artworkView.heightAnchor.constraint(equalToConstant: 42)
            ]
        } else {
            artworkConstraints = [
                top,
                artworkView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: configuration.artworkOffset.x),
                artworkView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: configuration.artworkOffset.y),
                artworkView.widthAnchor.constraint(equalToConstant: configuration.artworkSize.width),
                artworkView.heightAnchor.constraint(equalToConstant: configuration.artworkSize.height)
            ]
        }
        NSLayoutConstraint.activate(artworkConstraints)
        bringSubviewToFront(testedLabel)
        bringSubviewToFront(titleLabel)
        bringSubviewToFront(actionLabel)
        bringSubviewToFront(iconBackplate)
        bringSubviewToFront(artworkView)
    }

    private func updateDotPattern() {
        guard configuration?.showsDotPattern == true else { return }
        let path = UIBezierPath()
        let spacing: CGFloat = 17
        for y in stride(from: bounds.height * 0.34, to: bounds.height - 12, by: spacing) {
            for x in stride(from: bounds.width * 0.55, to: bounds.width - 10, by: spacing) {
                path.append(UIBezierPath(ovalIn: CGRect(x: x, y: y, width: 3, height: 3)))
            }
        }
        dotLayer.path = path.cgPath
        dotLayer.fillColor = UIColor.white.withAlphaComponent(0.12).cgColor
    }
}

final class RecommendCardCell: UICollectionViewCell {
    static let reuseId = "RecommendCardCell"

    private let cardView = RecommendationCardView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        cardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(cardView)
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(title: String, subtitle: String?, symbolName: String, tint: UIColor) {
        cardView.configure(.init(
            title: "现在的ta真的\n适合你吗？",
            background: .gradient(tint),
            artwork: .systemSymbol(symbolName),
            titleTopOffset: 55,
            usesIconBackplate: true,
            showsDotPattern: true
        ))
    }

    func configure(title: String, subtitle: String?, emoji: String, tint: UIColor) {
        let symbolName: String
        switch emoji {
        case "⚡": symbolName = "bolt.fill"
        case "🧩": symbolName = "puzzlepiece.extension.fill"
        case "🧮": symbolName = "function"
        case "🎯": symbolName = "target"
        default: symbolName = "sparkles"
        }
        cardView.configure(.init(
            title: title,
            background: .gradient(tint),
            artwork: .systemSymbol(symbolName),
            titleTopOffset: 55,
            usesIconBackplate: true,
            showsDotPattern: true
        ))
    }

    func configure(
        title: String,
        backgroundImageName: String,
        artworkImageName: String,
        remoteCoverURL: URL? = nil,
        testedCount: Int? = nil,
        cropsRemoteCoverToRightHalf: Bool = false
    ) {
        cardView.configure(.init(
            title: title,
            testedText: "👥 \(testedCount ?? 0) 人测试",
            background: remoteCoverURL.map {
                RecommendationCardConfiguration.Background.remote($0, fallbackImageName: backgroundImageName)
            }
                ?? .image(backgroundImageName),
            artwork: remoteCoverURL == nil ? .image(artworkImageName) : .none,
            backgroundContentsRect: remoteCoverURL != nil && cropsRemoteCoverToRightHalf
                ? CGRect(x: 0.5, y: 0, width: 0.5, height: 1)
                : CGRect(x: 0, y: 0, width: 1, height: 1),
            titleTopOffset: 55,
            artworkSize: CGSize(width: 80, height: 80),
            artworkOffset: CGPoint(x: -0.5, y: 0)
        ))
    }
}
