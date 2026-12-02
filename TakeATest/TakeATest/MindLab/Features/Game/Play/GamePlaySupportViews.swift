import UIKit
import SnapKit
import Kingfisher

final class SchulteTargetView: UIView {
    private let numbers: [Int]
    private let onSelect: (Int) -> Void
    private var completed = Set<Int>()

    init(numbers: [Int], onSelect: @escaping (Int) -> Void) {
        self.numbers = numbers
        self.onSelect = onSelect
        super.init(frame: .zero)
        backgroundColor = .white
        layer.cornerRadius = 14
        snp.makeConstraints { $0.height.equalTo(360) }
        let tap = UITapGestureRecognizer(target: self, action: #selector(tapped(_:)))
        addGestureRecognizer(tap)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func draw(_ rect: CGRect) {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) * 0.42
        UIColor.black.setFill()
        UIBezierPath(ovalIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)).fill()
        let count = numbers.count
        for (index, number) in numbers.enumerated() {
            let angle = CGFloat(index) * 2 * .pi / CGFloat(count) - .pi / 2
            let ring = index % 2 == 0 ? radius * 0.52 : radius * 0.82
            let point = CGPoint(x: center.x + cos(angle) * ring, y: center.y + sin(angle) * ring)
            let cell = CGRect(x: point.x - 15, y: point.y - 15, width: 30, height: 30)
            (index.isMultiple(of: 2) ? UIColor.white : UIColor(hex: 0xE9E9E9)).setFill()
            UIBezierPath(ovalIn: cell).fill()
            let text = completed.contains(number) ? "✓" : "\(number)"
            let attributes: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 11, weight: .bold), .foregroundColor: UIColor.black]
            let size = (text as NSString).size(withAttributes: attributes)
            (text as NSString).draw(at: CGPoint(x: point.x - size.width / 2, y: point.y - size.height / 2), withAttributes: attributes)
        }
    }

    @objc private func tapped(_ gesture: UITapGestureRecognizer) {
        let point = gesture.location(in: self)
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = min(bounds.width, bounds.height) * 0.42
        for (index, number) in numbers.enumerated() {
            let angle = CGFloat(index) * 2 * .pi / CGFloat(numbers.count) - .pi / 2
            let ring = index % 2 == 0 ? radius * 0.52 : radius * 0.82
            let target = CGPoint(x: center.x + cos(angle) * ring, y: center.y + sin(angle) * ring)
            if hypot(point.x - target.x, point.y - target.y) < 18 {
                if !completed.contains(number) { onSelect(number); if number == completed.count + 1 { completed.insert(number); setNeedsDisplay() } }
                return
            }
        }
    }
}

final class DifferenceMazeView: UIView {
    var onTap: ((CGPoint) -> Void)?
    private let imageView = UIImageView()
    private var marks: [NormalizedPoint] = []

    init(imageName: String, imageURL: URL? = nil) {
        super.init(frame: .zero)
        backgroundColor = .clear
        layer.cornerRadius = 12
        clipsToBounds = true
        let placeholder = UIImage(named: imageName)
        imageView.image = placeholder
        if let imageURL {
            imageView.kf.setImage(
                with: imageURL,
                placeholder: placeholder,
                options: [.transition(.fade(0.2)), .cacheOriginalImage]
            )
        }
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = false
        addSubview(imageView)
        imageView.snp.makeConstraints { $0.edges.equalToSuperview() }
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped(_:))))
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func mark(hotspot: NormalizedPoint) {
        marks.append(hotspot)
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        subviews.filter { $0 !== imageView }.forEach { $0.removeFromSuperview() }
        let contentFrame = imageContentFrame()
        for mark in marks {
            let center = CGPoint(
                x: contentFrame.minX + mark.x * contentFrame.width,
                y: contentFrame.minY + mark.y * contentFrame.height
            )
            let diameter = min(contentFrame.width, contentFrame.height) * mark.radius * 2
            let marker = UIView(frame: CGRect(
                x: center.x - diameter / 2,
                y: center.y - diameter / 2,
                width: diameter,
                height: diameter
            ))
            marker.layer.cornerRadius = diameter / 2
            marker.layer.borderWidth = 4
            marker.layer.borderColor = UIColor(hex: 0xF05D8D).cgColor
            marker.backgroundColor = UIColor.white.withAlphaComponent(0.22)
            marker.isUserInteractionEnabled = false
            addSubview(marker)
        }
    }

    @objc private func tapped(_ gesture: UITapGestureRecognizer) {
        let point = gesture.location(in: self)
        let contentFrame = imageContentFrame()
        guard contentFrame.contains(point), contentFrame.width > 0, contentFrame.height > 0 else { return }
        onTap?(CGPoint(
            x: (point.x - contentFrame.minX) / contentFrame.width,
            y: (point.y - contentFrame.minY) / contentFrame.height
        ))
    }

    func contains(_ point: CGPoint, hotspot: NormalizedPoint) -> Bool {
        let contentFrame = imageContentFrame()
        let tapPoint = CGPoint(
            x: point.x * contentFrame.width,
            y: point.y * contentFrame.height
        )
        let hotspotPoint = CGPoint(
            x: hotspot.x * contentFrame.width,
            y: hotspot.y * contentFrame.height
        )
        let radius = min(contentFrame.width, contentFrame.height) * hotspot.radius
        return hypot(tapPoint.x - hotspotPoint.x, tapPoint.y - hotspotPoint.y) <= radius
    }

    private func imageContentFrame() -> CGRect {
        guard let image = imageView.image,
              image.size.width > 0,
              image.size.height > 0,
              bounds.width > 0,
              bounds.height > 0 else { return bounds }
        let scale = min(bounds.width / image.size.width, bounds.height / image.size.height)
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        return CGRect(
            x: (bounds.width - size.width) / 2,
            y: (bounds.height - size.height) / 2,
            width: size.width,
            height: size.height
        )
    }
}

final class MindGameBackgroundView: UIView {
    private let imageView = UIImageView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        clipsToBounds = true
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        addSubview(imageView)
        imageView.snp.makeConstraints { $0.edges.equalToSuperview() }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func apply(gameId: String) {
        let style = GameStyle.style(for: gameId)
        backgroundColor = style.color
        imageView.image = UIImage(named: style.playBackgroundName)
    }

    func apply(game: GameItem) {
        let style = GameStyle.style(for: game)
        backgroundColor = style.color
        imageView.image = UIImage(named: style.playBackgroundName)
    }
}

class WhiteCardView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
        layer.cornerRadius = 14
        layer.cornerCurve = .continuous
        clipsToBounds = true
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

final class CountdownRingView: UIView {
    private let trackLayer = CAShapeLayer()
    private let progressLayer = CAShapeLayer()
    private let numberLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.strokeColor = UIColor(hex: 0xE8EAEB).cgColor
        trackLayer.lineWidth = 9
        trackLayer.lineCap = .round
        layer.addSublayer(trackLayer)

        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.strokeColor = UIColor.black.cgColor
        progressLayer.lineWidth = 9
        progressLayer.lineCap = .round
        progressLayer.strokeEnd = 1
        layer.addSublayer(progressLayer)

        numberLabel.font = .systemFont(ofSize: 56, weight: .semibold)
        numberLabel.textColor = .black
        numberLabel.textAlignment = .center
        addSubview(numberLabel)
        numberLabel.snp.makeConstraints { $0.edges.equalToSuperview() }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func set(number: Int) {
        numberLabel.text = "\(number)"
    }

    func animateCountdown(duration: TimeInterval) {
        let animation = CABasicAnimation(keyPath: "strokeEnd")
        animation.fromValue = 1
        animation.toValue = 0
        animation.duration = duration
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        progressLayer.strokeEnd = 0
        progressLayer.add(animation, forKey: "countdown")
    }

    func pauseAnimation() {
        let pausedTime = progressLayer.convertTime(CACurrentMediaTime(), from: nil)
        progressLayer.speed = 0
        progressLayer.timeOffset = pausedTime
    }

    func resumeAnimation() {
        let pausedTime = progressLayer.timeOffset
        progressLayer.speed = 1
        progressLayer.timeOffset = 0
        progressLayer.beginTime = 0
        progressLayer.beginTime = progressLayer.convertTime(CACurrentMediaTime(), from: nil) - pausedTime
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let inset: CGFloat = 18
        let path = UIBezierPath(
            arcCenter: CGPoint(x: bounds.midX, y: bounds.midY),
            radius: (min(bounds.width, bounds.height) / 2) - inset,
            startAngle: -.pi / 2,
            endAngle: .pi * 1.5,
            clockwise: true
        )
        trackLayer.path = path.cgPath
        progressLayer.path = path.cgPath
        trackLayer.frame = bounds
        progressLayer.frame = bounds
    }
}

final class OutlinedLabel: UILabel {
    var outlineWidth: CGFloat = 4
    var outlineColor: UIColor = .black

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + outlineWidth * 2, height: size.height + outlineWidth * 2)
    }

    override func drawText(in rect: CGRect) {
        let inset = rect.insetBy(dx: outlineWidth, dy: outlineWidth)
        guard let context = UIGraphicsGetCurrentContext() else {
            super.drawText(in: inset)
            return
        }
        let fill = textColor
        context.setLineWidth(outlineWidth)
        context.setLineJoin(.round)
        context.setTextDrawingMode(.stroke)
        textColor = outlineColor
        super.drawText(in: inset)
        context.setTextDrawingMode(.fill)
        textColor = fill
        super.drawText(in: inset)
    }
}

final class TrackingBoardView: UIView {
    private var dots: [CGPoint] = []

    init() {
        super.init(frame: .zero)
        backgroundColor = UIColor(hex: 0x071A32)
        layer.cornerRadius = 14
        layer.borderColor = UIColor.white.cgColor
        layer.borderWidth = 6
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.18
        layer.shadowOffset = CGSize(width: 0, height: 5)
        layer.shadowRadius = 8
        snp.makeConstraints { $0.height.equalTo(220) }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        if dots.isEmpty {
            dots = [
                CGPoint(x: bounds.width * 0.38, y: bounds.height * 0.19),
                CGPoint(x: bounds.width * 0.30, y: bounds.height * 0.42),
                CGPoint(x: bounds.width * 0.48, y: bounds.height * 0.35),
                CGPoint(x: bounds.width * 0.60, y: bounds.height * 0.43),
                CGPoint(x: bounds.width * 0.23, y: bounds.height * 0.54),
                CGPoint(x: bounds.width * 0.54, y: bounds.height * 0.58),
                CGPoint(x: bounds.width * 0.33, y: bounds.height * 0.70),
                CGPoint(x: bounds.width * 0.66, y: bounds.height * 0.75),
                CGPoint(x: bounds.width * 0.42, y: bounds.height * 0.84),
                CGPoint(x: bounds.width * 0.70, y: bounds.height * 0.64)
            ]
            setNeedsDisplay()
        }
    }

    override func draw(_ rect: CGRect) {
        let context = UIGraphicsGetCurrentContext()
        UIColor(hex: 0x12345B).setStroke()
        for x in stride(from: CGFloat(18), to: rect.width - 18, by: 18) {
            UIBezierPath(rect: CGRect(x: x, y: 24, width: 0.5, height: rect.height - 48)).stroke()
        }
        for y in stride(from: CGFloat(24), to: rect.height - 24, by: 18) {
            UIBezierPath(rect: CGRect(x: 18, y: y, width: rect.width - 36, height: 0.5)).stroke()
        }
        context?.setFillColor(UIColor.white.withAlphaComponent(0.9).cgColor)
        dots.forEach { point in
            context?.fillEllipse(in: CGRect(x: point.x - 5, y: point.y - 5, width: 10, height: 10))
        }
    }
}

final class MemoryGridView: UIView {
    private var selected = Set<Int>()
    private let config: ColorBlockMemoryConfig
    private let onChange: (Set<Int>) -> Void
    private var buttons = [UIButton]()
    private var isAnswering = false

    init(config: ColorBlockMemoryConfig, onChange: @escaping (Set<Int>) -> Void) {
        self.config = config
        self.onChange = onChange
        super.init(frame: .zero)
        build()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func build() {
        backgroundColor = .white
        layer.cornerRadius = 12
        clipsToBounds = true
        let grid = UIStackView()
        grid.axis = .vertical
        grid.spacing = 4
        grid.distribution = .fillEqually
        addSubview(grid)
        grid.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(5)
            make.height.equalTo(grid.snp.width)
        }

        let highlighted = Set(config.highlightIndexes + config.extraHighlightIndexes)
        var index = 0
        for _ in 0..<config.gridRows {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 4
            row.distribution = .fillEqually
            for _ in 0..<config.gridColumns {
                let button = UIButton(type: .custom)
                button.tag = index
                button.layer.cornerRadius = 6
                button.backgroundColor = highlighted.contains(index) ? UIColor(hex: 0x7E58F4) : UIColor(hex: 0xDADADA)
                button.isUserInteractionEnabled = false
                button.addTarget(self, action: #selector(toggle(_:)), for: .touchUpInside)
                buttons.append(button)
                row.addArrangedSubview(button)
                index += 1
            }
            grid.addArrangedSubview(row)
        }
    }

    func beginAnswering() {
        isAnswering = true
        buttons.forEach {
            $0.backgroundColor = UIColor(hex: 0xDADADA)
            $0.isUserInteractionEnabled = true
        }
    }

    @objc private func toggle(_ sender: UIButton) {
        guard isAnswering else { return }
        if selected.contains(sender.tag) {
            selected.remove(sender.tag)
            sender.backgroundColor = UIColor(hex: 0xDADADA)
        } else {
            let targetCount = Set(config.highlightIndexes + config.extraHighlightIndexes).count
            guard selected.count < targetCount else { return }
            selected.insert(sender.tag)
            sender.backgroundColor = UIColor(hex: 0x7E58F4)
        }
        onChange(selected)
    }
}
