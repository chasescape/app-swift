import UIKit

final class GameLevelFeedbackView: UIView {
    init(gameName: String, levelTitle: String, isCorrect: Bool) {
        super.init(frame: .zero)

        let card = UIView()
        card.backgroundColor = .white
        card.layer.backgroundColor = UIColor.white.cgColor
        card.isOpaque = true
        card.layer.cornerRadius = 20
        card.layer.cornerCurve = .continuous
        card.clipsToBounds = true
        addSubview(card)
        card.translatesAutoresizingMaskIntoConstraints = false

        let titleImage = UIImageView(image: UIImage(named: "GameFeedbackTitle"))
        titleImage.contentMode = .scaleAspectFit
        addSubview(titleImage)
        titleImage.translatesAutoresizingMaskIntoConstraints = false

        let subtitle = UILabel()
        subtitle.text = "\(gameName) · \(levelTitle)"
        subtitle.font = UIFont(name: "PingFangSC-Regular", size: 13) ?? .systemFont(ofSize: 13)
        subtitle.textColor = UIColor(hex: 0x898989)
        subtitle.textAlignment = .center
        subtitle.adjustsFontSizeToFitWidth = true
        subtitle.minimumScaleFactor = 0.75

        let answer = UILabel()
        answer.text = isCorrect ? "回答正确" : "回答错误"
        answer.font = UIFont(name: "PingFangSC-Semibold", size: 30) ?? .systemFont(ofSize: 30, weight: .bold)
        answer.textColor = isCorrect ? UIColor(hex: 0x13B5FF) : UIColor(hex: 0xFF5338)
        answer.textAlignment = .center

        let tipsImage = UIImageView(image: UIImage(named: "GameFeedbackTips"))
        tipsImage.contentMode = .scaleAspectFit
        tipsImage.accessibilityLabel = "每天做前额叶训练，有助于提高专注力、记忆力和反应能力"

        let footer = UILabel()
        footer.text = isCorrect ? "· 真棒，继续冲关吧 ·" : "· 不要气馁，再接再厉 ·"
        footer.font = UIFont(name: "PingFangSC-Regular", size: 12) ?? .systemFont(ofSize: 12)
        footer.textColor = UIColor(hex: 0xA0A0A0)
        footer.textAlignment = .center

        [subtitle, answer, tipsImage, footer].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: topAnchor, constant: 26),
            card.leadingAnchor.constraint(equalTo: leadingAnchor),
            card.trailingAnchor.constraint(equalTo: trailingAnchor),
            card.bottomAnchor.constraint(equalTo: bottomAnchor),
            card.heightAnchor.constraint(equalToConstant: 426),

            titleImage.topAnchor.constraint(equalTo: topAnchor),
            titleImage.centerXAnchor.constraint(equalTo: centerXAnchor),
            titleImage.widthAnchor.constraint(equalToConstant: 182),
            titleImage.heightAnchor.constraint(equalToConstant: 59),

            subtitle.topAnchor.constraint(equalTo: card.topAnchor, constant: 38),
            subtitle.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            subtitle.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),

            answer.topAnchor.constraint(equalTo: subtitle.bottomAnchor, constant: 30),
            answer.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            answer.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),

            tipsImage.topAnchor.constraint(equalTo: answer.bottomAnchor, constant: 22),
            tipsImage.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 18),
            tipsImage.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -18),
            tipsImage.heightAnchor.constraint(equalTo: tipsImage.widthAnchor, multiplier: 204.0 / 590.0),

            footer.topAnchor.constraint(equalTo: tipsImage.bottomAnchor, constant: 8),
            footer.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            footer.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            footer.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -22)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

final class SchulteLevelFeedbackView: UIView {
    init(levelTitle: String, elapsedSeconds: TimeInterval, bestElapsedSeconds: TimeInterval?) {
        super.init(frame: .zero)

        backgroundColor = .white
        layer.backgroundColor = UIColor.white.cgColor
        layer.cornerRadius = 20
        layer.cornerCurve = .continuous
        isOpaque = true

        let titleImage = UIImageView(image: UIImage(named: "GameFeedbackTitle"))
        titleImage.contentMode = .scaleAspectFit
        addSubview(titleImage)
        titleImage.translatesAutoresizingMaskIntoConstraints = false

        let subtitle = UILabel()
        subtitle.text = "动态圆盘舒尔特 · \(levelTitle)"
        subtitle.font = UIFont(name: "PingFangSC-Regular", size: 15) ?? .systemFont(ofSize: 15)
        subtitle.textColor = UIColor.black.withAlphaComponent(0.6)
        subtitle.textAlignment = .center

        let caption = UILabel()
        caption.text = "总用时"
        caption.font = UIFont(name: "PingFangSC-Semibold", size: 18) ?? .systemFont(ofSize: 18, weight: .semibold)
        caption.textColor = UIColor(hex: 0x333333)
        caption.textAlignment = .center

        let elapsed = UILabel()
        elapsed.text = Self.formatted(elapsedSeconds)
        elapsed.font = UIFont(name: "PingFangSC-Semibold", size: 44) ?? .systemFont(ofSize: 44, weight: .semibold)
        elapsed.textColor = UIColor(hex: 0x14B1FF)
        elapsed.textAlignment = .center

        let tips = UILabel()
        let bestSeconds = max(0, Int((bestElapsedSeconds ?? elapsedSeconds).rounded()))
        let bestValue = "\(bestSeconds)"
        let tipsText = "👍超过全网95%用户\n👍拥有顶尖专注力\n👍历史最佳：\(bestValue)秒"
        let tipsFont = UIFont(name: "PingFangSC-Regular", size: 15) ?? .systemFont(ofSize: 15)
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        paragraph.minimumLineHeight = 18
        paragraph.maximumLineHeight = 18
        paragraph.lineSpacing = 10
        let attributedTips = NSMutableAttributedString(
            string: tipsText,
            attributes: [
                .font: tipsFont,
                .foregroundColor: UIColor(hex: 0x666666),
                .paragraphStyle: paragraph
            ]
        )
        let tipsNSString = tipsText as NSString
        attributedTips.addAttribute(
            .foregroundColor,
            value: UIColor(hex: 0x13B5FF),
            range: tipsNSString.range(of: "95%")
        )
        attributedTips.addAttribute(
            .foregroundColor,
            value: UIColor(hex: 0x13B5FF),
            range: tipsNSString.range(of: bestValue, options: .backwards)
        )
        tips.attributedText = attributedTips
        tips.textAlignment = .center
        tips.numberOfLines = 3
        tips.backgroundColor = UIColor(hex: 0xF6F6F6)
        tips.layer.borderColor = UIColor(hex: 0xEEEEEE).cgColor
        tips.layer.borderWidth = 1
        tips.layer.cornerRadius = 20
        tips.clipsToBounds = true

        let pins = UIImageView(image: UIImage(named: "SchulteResultPins"))
        pins.contentMode = .scaleAspectFit
        pins.isUserInteractionEnabled = false

        let footer = UILabel()
        footer.text = "· 坚持锻炼，激发前额叶潜力 ·"
        footer.font = UIFont(name: "PingFangSC-Regular", size: 13) ?? .systemFont(ofSize: 13)
        footer.textColor = UIColor.black.withAlphaComponent(0.4)
        footer.textAlignment = .center

        [subtitle, caption, elapsed, tips, pins, footer].forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 426),
            titleImage.topAnchor.constraint(equalTo: topAnchor, constant: -26),
            titleImage.centerXAnchor.constraint(equalTo: centerXAnchor),
            titleImage.widthAnchor.constraint(equalToConstant: 181),
            titleImage.heightAnchor.constraint(equalToConstant: 56),
            subtitle.topAnchor.constraint(equalTo: topAnchor, constant: 37),
            subtitle.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            subtitle.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            caption.topAnchor.constraint(equalTo: topAnchor, constant: 94),
            caption.centerXAnchor.constraint(equalTo: centerXAnchor),
            caption.heightAnchor.constraint(equalToConstant: 24),
            elapsed.topAnchor.constraint(equalTo: topAnchor, constant: 127),
            elapsed.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            elapsed.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            tips.topAnchor.constraint(equalTo: topAnchor, constant: 221),
            tips.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            tips.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            tips.heightAnchor.constraint(equalToConstant: 129),
            pins.centerXAnchor.constraint(equalTo: tips.centerXAnchor),
            pins.centerYAnchor.constraint(equalTo: tips.topAnchor),
            pins.widthAnchor.constraint(equalTo: tips.widthAnchor, multiplier: 0.88),
            pins.heightAnchor.constraint(equalTo: pins.widthAnchor, multiplier: 52.0 / 504.0),
            footer.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            footer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            footer.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -22)
        ])
    }

    private static func formatted(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds.rounded()))
        return "\(total / 60)分\(total % 60)秒"
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}
