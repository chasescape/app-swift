import UIKit

final class GameCompletionSuccessView: UIView {
    init(gameName: String) {
        super.init(frame: .zero)

        let cardBackground = UIView()
        cardBackground.backgroundColor = .white
        cardBackground.layer.cornerRadius = 18
        cardBackground.layer.cornerCurve = .continuous
        cardBackground.translatesAutoresizingMaskIntoConstraints = false
        addSubview(cardBackground)

        let artwork = UIImageView(image: UIImage(named: "GameCompletionSuccess"))
        artwork.contentMode = .scaleAspectFit
        addSubview(artwork)
        artwork.translatesAutoresizingMaskIntoConstraints = false

        let gameNameLabel = UILabel()
        gameNameLabel.text = gameName
        gameNameLabel.font = UIFont(name: "SFPro-Black", size: 32)
            ?? UIFont.systemFont(ofSize: 32, weight: .black)
        gameNameLabel.textColor = .black
        gameNameLabel.textAlignment = .center
        gameNameLabel.adjustsFontSizeToFitWidth = true
        gameNameLabel.minimumScaleFactor = 0.75
        gameNameLabel.numberOfLines = 1
        addSubview(gameNameLabel)
        gameNameLabel.translatesAutoresizingMaskIntoConstraints = false

        let labelPosition = UILayoutGuide()
        addLayoutGuide(labelPosition)
        NSLayoutConstraint.activate([
            cardBackground.topAnchor.constraint(equalTo: topAnchor, constant: 55),
            cardBackground.leadingAnchor.constraint(equalTo: leadingAnchor),
            cardBackground.trailingAnchor.constraint(equalTo: trailingAnchor),
            cardBackground.bottomAnchor.constraint(equalTo: bottomAnchor),

            artwork.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            artwork.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            artwork.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            artwork.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10),
            heightAnchor.constraint(equalTo: widthAnchor, multiplier: 868.0 / 590.0),

            labelPosition.topAnchor.constraint(equalTo: artwork.topAnchor),
            labelPosition.leadingAnchor.constraint(equalTo: artwork.leadingAnchor),
            labelPosition.widthAnchor.constraint(equalTo: artwork.widthAnchor),
            labelPosition.heightAnchor.constraint(equalTo: artwork.widthAnchor, multiplier: 700.0 / 590.0),

            gameNameLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            gameNameLabel.centerYAnchor.constraint(equalTo: labelPosition.bottomAnchor, constant: 23),
            gameNameLabel.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 32),
            gameNameLabel.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -32)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}
