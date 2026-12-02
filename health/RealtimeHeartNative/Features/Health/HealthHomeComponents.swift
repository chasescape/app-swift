import SnapKit
import UIKit

enum HealthModuleColor {
    static let accent = UIColor(red: 61 / 255, green: 179 / 255, blue: 176 / 255, alpha: 1)
    static let accentText = UIColor(red: 7 / 255, green: 162 / 255, blue: 150 / 255, alpha: 1)
    static let patentText = UIColor(red: 28 / 255, green: 93 / 255, blue: 103 / 255, alpha: 1)
    static let secondaryText = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
    static let tertiaryText = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)
}

final class HealthGlassCardView: UIView {
    init() {
        super.init(frame: .zero)
        layer.cornerRadius = 20
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.cgColor
        backgroundColor = UIColor.white.withAlphaComponent(0.65)
    }

    required init?(coder: NSCoder) { nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        if layer.sublayers?.first(where: { $0.name == "healthCardGradient" }) == nil {
            let gradient = CAGradientLayer()
            gradient.name = "healthCardGradient"
            gradient.colors = [
                UIColor.white.withAlphaComponent(0.43).cgColor,
                UIColor.white.withAlphaComponent(0.8).cgColor
            ]
            gradient.startPoint = CGPoint(x: 0.5, y: 0)
            gradient.endPoint = CGPoint(x: 0.5, y: 1)
            gradient.frame = bounds
            gradient.cornerRadius = 20
            layer.insertSublayer(gradient, at: 0)
        } else if let gradient = layer.sublayers?.first(where: { $0.name == "healthCardGradient" }) {
            gradient.frame = bounds
        }
    }
}

final class HealthScanLineView: UIView {
    private let lineView = UIImageView(image: UIImage(named: "health_module_scan_line"))
    private var isAnimating = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = true
        lineView.contentMode = .scaleToFill
        addSubview(lineView)
    }

    required init?(coder: NSCoder) { nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        lineView.frame = CGRect(x: 0, y: bounds.midY - 20, width: bounds.width, height: 40)
    }

    func startAnimating() {
        guard !isAnimating, bounds.height > 0 else { return }
        isAnimating = true
        let travel = bounds.height - 40
        lineView.frame = CGRect(x: 0, y: 0, width: bounds.width, height: 40)
        UIView.animate(withDuration: 2.2, delay: 0, options: [.repeat, .autoreverse, .curveEaseInOut]) {
            self.lineView.frame.origin.y = travel
        }
    }
}

final class HealthFaceScanFrameView: UIView {
    private let corners: [UIView] = (0..<4).map { _ in UIView() }

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        corners.forEach { corner in
            corner.backgroundColor = .clear
            corner.layer.borderColor = UIColor.white.cgColor
            corner.layer.borderWidth = 2
            addSubview(corner)
        }
    }

    required init?(coder: NSCoder) { nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        let length: CGFloat = 15
        let inset: CGFloat = 24
        let rect = bounds.insetBy(dx: inset, dy: inset)
        configureCorner(corners[0], frame: CGRect(x: rect.minX, y: rect.minY, width: length, height: length), edges: [.top, .left])
        configureCorner(corners[1], frame: CGRect(x: rect.maxX - length, y: rect.minY, width: length, height: length), edges: [.top, .right])
        configureCorner(corners[2], frame: CGRect(x: rect.minX, y: rect.maxY - length, width: length, height: length), edges: [.bottom, .left])
        configureCorner(corners[3], frame: CGRect(x: rect.maxX - length, y: rect.maxY - length, width: length, height: length), edges: [.bottom, .right])
    }

    private func configureCorner(_ view: UIView, frame: CGRect, edges: [UIRectEdge]) {
        view.frame = frame
        view.layer.cornerRadius = 0
        view.layer.maskedCorners = []
        if edges.contains(.top) && edges.contains(.left) {
            view.layer.maskedCorners = [.layerMinXMinYCorner]
            view.layer.cornerRadius = 2
        }
        if edges.contains(.top) && edges.contains(.right) {
            view.layer.maskedCorners = [.layerMaxXMinYCorner]
            view.layer.cornerRadius = 2
        }
        if edges.contains(.bottom) && edges.contains(.left) {
            view.layer.maskedCorners = [.layerMinXMaxYCorner]
            view.layer.cornerRadius = 2
        }
        if edges.contains(.bottom) && edges.contains(.right) {
            view.layer.maskedCorners = [.layerMaxXMaxYCorner]
            view.layer.cornerRadius = 2
        }
        view.layer.borderWidth = 0
        let borderLayer = CAShapeLayer()
        borderLayer.strokeColor = UIColor.white.cgColor
        borderLayer.fillColor = UIColor.clear.cgColor
        borderLayer.lineWidth = 2
        let path = UIBezierPath()
        if edges.contains(.top) && edges.contains(.left) {
            path.move(to: CGPoint(x: 0, y: frame.height))
            path.addLine(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: frame.width, y: 0))
        } else if edges.contains(.top) && edges.contains(.right) {
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: frame.width, y: 0))
            path.addLine(to: CGPoint(x: frame.width, y: frame.height))
        } else if edges.contains(.bottom) && edges.contains(.left) {
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 0, y: frame.height))
            path.addLine(to: CGPoint(x: frame.width, y: frame.height))
        } else {
            path.move(to: CGPoint(x: frame.width, y: 0))
            path.addLine(to: CGPoint(x: frame.width, y: frame.height))
            path.addLine(to: CGPoint(x: 0, y: frame.height))
        }
        borderLayer.path = path.cgPath
        view.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        view.layer.addSublayer(borderLayer)
    }
}

func healthMetricTag(title: String, systemImage: String) -> UIView {
    let container = UIView()
    container.backgroundColor = UIColor.white.withAlphaComponent(0.55)
    container.layer.cornerRadius = 8
    container.layer.borderWidth = 1
    container.layer.borderColor = UIColor.white.cgColor
    let icon = UIImageView(image: UIImage(systemName: systemImage))
    icon.tintColor = HealthModuleColor.accent
    icon.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold)
    let label = UILabel()
    label.text = title
    label.font = .systemFont(ofSize: 14, weight: .medium)
    label.textColor = UIColor.black.withAlphaComponent(0.7)
    container.addSubview(icon)
    container.addSubview(label)
    icon.snp.makeConstraints { $0.leading.equalToSuperview().inset(9); $0.centerY.equalToSuperview(); $0.size.equalTo(20) }
    label.snp.makeConstraints { $0.leading.equalTo(icon.snp.trailing).offset(4); $0.trailing.equalToSuperview().inset(8); $0.centerY.equalToSuperview() }
    container.snp.makeConstraints { $0.height.equalTo(32) }
    return container
}

func healthSectionTitle(_ text: String) -> UILabel {
    let label = UILabel()
    label.text = text
    label.font = .systemFont(ofSize: 18, weight: .semibold)
    label.textColor = AppColor.text
    return label
}

func healthMetricValue(title: String, value: String, unit: String, hint: String, sparkline: UIView? = nil) -> UIView {
    let container = UIView()
    let titleLabel = UILabel()
    titleLabel.text = title
    titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
    titleLabel.textColor = AppColor.text
    let valueLabel = UILabel()
    valueLabel.text = value
    valueLabel.font = .monospacedDigitSystemFont(ofSize: 28, weight: .bold)
    valueLabel.textColor = AppColor.text
    let unitLabel = UILabel()
    unitLabel.text = unit
    unitLabel.font = .systemFont(ofSize: 14)
    unitLabel.textColor = HealthModuleColor.tertiaryText
    let hintLabel = UILabel()
    hintLabel.text = hint
    hintLabel.font = .systemFont(ofSize: 11)
    hintLabel.textColor = HealthModuleColor.tertiaryText
    hintLabel.numberOfLines = 2
    container.addSubview(titleLabel)
    container.addSubview(valueLabel)
    container.addSubview(unitLabel)
    container.addSubview(hintLabel)
    titleLabel.snp.makeConstraints { $0.top.leading.equalToSuperview(); $0.trailing.lessThanOrEqualToSuperview() }
    valueLabel.snp.makeConstraints { $0.top.equalTo(titleLabel.snp.bottom).offset(8); $0.leading.equalToSuperview() }
    unitLabel.snp.makeConstraints { $0.leading.equalTo(valueLabel.snp.trailing).offset(6); $0.bottom.equalTo(valueLabel).offset(-4) }
    if let sparkline {
        container.addSubview(sparkline)
        sparkline.snp.makeConstraints { $0.trailing.equalToSuperview(); $0.centerY.equalTo(valueLabel); $0.width.equalTo(55); $0.height.equalTo(32) }
    }
    hintLabel.snp.makeConstraints { $0.top.equalTo(valueLabel.snp.bottom).offset(10); $0.leading.trailing.bottom.equalToSuperview() }
    return container
}

final class HealthSparkBarsView: UIView {
    var barColor: UIColor = HealthModuleColor.accent { didSet { setNeedsDisplay() } }
    private let heights: [CGFloat]

    init(heights: [CGFloat], color: UIColor) {
        self.heights = heights
        self.barColor = color
        super.init(frame: .zero)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) { nil }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        let count = heights.count
        let spacing: CGFloat = 3
        let width = (rect.width - spacing * CGFloat(count - 1)) / CGFloat(count)
        for (index, heightRatio) in heights.enumerated() {
            let barHeight = rect.height * heightRatio
            let x = CGFloat(index) * (width + spacing)
            let y = rect.height - barHeight
            let path = UIBezierPath(roundedRect: CGRect(x: x, y: y, width: width, height: barHeight), cornerRadius: width / 2)
            context.setFillColor(barColor.cgColor)
            context.addPath(path.cgPath)
            context.fillPath()
        }
    }
}

final class HealthGaugeView: UIView {
    private let titleLabel = UILabel()
    private let valueLabel = UILabel()

    init(title: String) {
        super.init(frame: .zero)
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 14)
        titleLabel.textColor = HealthModuleColor.secondaryText
        titleLabel.textAlignment = .center
        valueLabel.attributedText = NSAttributedString(
            string: "--%",
            attributes: [
                .font: UIFont.monospacedDigitSystemFont(ofSize: 24, weight: .bold),
                .foregroundColor: AppColor.text
            ]
        )
        addSubview(titleLabel)
        addSubview(valueLabel)
        titleLabel.snp.makeConstraints { $0.bottom.equalToSuperview(); $0.centerX.equalToSuperview() }
        valueLabel.snp.makeConstraints { $0.centerX.equalToSuperview(); $0.bottom.equalTo(titleLabel.snp.top).offset(-8) }
    }

    required init?(coder: NSCoder) { nil }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        let center = CGPoint(x: rect.midX, y: rect.maxY - 8)
        let radius = min(rect.width, rect.height) * 0.42
        let track = UIBezierPath(arcCenter: center, radius: radius, startAngle: .pi, endAngle: 0, clockwise: true)
        context.setStrokeColor(UIColor(white: 0.9, alpha: 1).cgColor)
        context.setLineWidth(6)
        context.addPath(track.cgPath)
        context.strokePath()
    }
}

final class HealthBloodPressureScaleView: UIView {
    override func draw(_ rect: CGRect) {
        let colors: [UIColor] = [
            UIColor(red: 77 / 255, green: 177 / 255, blue: 236 / 255, alpha: 1),
            UIColor(red: 163 / 255, green: 229 / 255, blue: 1 / 255, alpha: 1),
            UIColor(red: 1, green: 187 / 255, blue: 0, alpha: 1),
            UIColor(red: 254 / 255, green: 112 / 255, blue: 22 / 255, alpha: 1)
        ]
        let segmentWidth = rect.width / CGFloat(colors.count)
        for (index, color) in colors.enumerated() {
            let segmentRect = CGRect(x: CGFloat(index) * segmentWidth, y: 0, width: segmentWidth, height: rect.height)
            let path = UIBezierPath(roundedRect: segmentRect, cornerRadius: index == 0 || index == colors.count - 1 ? 4 : 0)
            color.setFill()
            path.fill()
        }
    }
}
