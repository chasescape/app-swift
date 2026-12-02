import UIKit
import SnapKit
import Kingfisher

final class SpotDifferenceGameView: UIView, GameLevelView {
    var onFinish: ((GameLevelResult) -> Void)?

    private var level: GameLevelDTO?
    private var config: SpotDifferenceConfig?
    private var foundIds = Set<String>()
    private var wrongCount = 0
    private var startDate: Date?
    private var timer: Timer?
    private let leftImageView = SpotDifferenceImageView()
    private let rightImageView = SpotDifferenceImageView()
    private let statusLabel = UILabel()
    private let startButton = PrimaryButton(title: "开始")

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(level: GameLevelDTO) {
        self.level = level
        guard case .spotDifference(let config) = level.config else { return }
        self.config = config
        leftImageView.load(url: config.leftImageURL)
        rightImageView.load(url: config.rightImageURL)
        updateStatus()
    }

    func start() {
        prepareLevel()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func prepareLevel() {
        foundIds.removeAll()
        wrongCount = 0
        startDate = nil
        rightImageView.clearMarkers()
        rightImageView.isUserInteractionEnabled = false
        startButton.isHidden = false
        updateStatus()
        timer?.invalidate()
        timer = nil
    }

    private func beginLevel() {
        foundIds.removeAll()
        wrongCount = 0
        startDate = Date()
        rightImageView.clearMarkers()
        rightImageView.isUserInteractionEnabled = true
        startButton.isHidden = true
        updateStatus()
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            self?.updateStatus()
        }
    }

    private func setupUI() {
        statusLabel.font = AppTheme.Font.caption()
        statusLabel.textColor = AppTheme.Color.secondaryText
        statusLabel.textAlignment = .center
        startButton.addTarget(self, action: #selector(startTapped), for: .touchUpInside)

        let imageStack = UIStackView(arrangedSubviews: [leftImageView, rightImageView])
        imageStack.axis = .horizontal
        imageStack.spacing = 10
        imageStack.distribution = .fillEqually

        let tap = UITapGestureRecognizer(target: self, action: #selector(tapRightImage(_:)))
        rightImageView.addGestureRecognizer(tap)
        rightImageView.isUserInteractionEnabled = false

        let stack = UIStackView(arrangedSubviews: [statusLabel, imageStack, startButton])
        stack.axis = .vertical
        stack.spacing = 12
        addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    @objc private func tapRightImage(_ gesture: UITapGestureRecognizer) {
        guard let config, let level, startDate != nil else { return }
        let point = gesture.location(in: rightImageView)
        guard let normalized = rightImageView.normalizedImagePoint(from: point) else {
            markWrong(at: point)
            return
        }

        if let hit = config.differences.first(where: { difference in
            guard !foundIds.contains(difference.id) else { return false }
            let dx = normalized.x - difference.x
            let dy = normalized.y - difference.y
            return sqrt(dx * dx + dy * dy) <= difference.radius
        }) {
            foundIds.insert(hit.id)
            rightImageView.addHitMarker(normalizedPoint: CGPoint(x: hit.x, y: hit.y), normalizedRadius: hit.radius)
            if foundIds.count == config.differences.count {
                finish(level: level)
            }
        } else {
            markWrong(at: point)
        }
    }

    @objc private func startTapped() {
        beginLevel()
    }

    private func markWrong(at point: CGPoint) {
        wrongCount += 1
        rightImageView.addWrongMarker(at: point)
        updateStatus()
    }

    private func finish(level: GameLevelDTO) {
        timer?.invalidate()
        timer = nil
        rightImageView.isUserInteractionEnabled = false
        let elapsed = Date().timeIntervalSince(startDate ?? Date())
        updateStatus(elapsed: elapsed)
        onFinish?(GameLevelResult(
            levelId: level.levelId,
            score: max(0, 100 - wrongCount * 3),
            correctCount: foundIds.count,
            wrongCount: wrongCount,
            elapsedSeconds: elapsed,
            payload: [
                "elapsed": String(format: "%.2f", elapsed),
                "wrongCount": "\(wrongCount)"
            ]
        ))
    }

    private func updateStatus(elapsed: TimeInterval? = nil) {
        let seconds = elapsed ?? startDate.map { Date().timeIntervalSince($0) } ?? 0
        let total = config?.differences.count ?? 0
        statusLabel.text = String(
            format: "用时 %02d:%02d   已找到 %d/%d   错误 %d 次",
            Int(seconds) / 60,
            Int(seconds) % 60,
            foundIds.count,
            total,
            wrongCount
        )
    }
}

private final class SpotDifferenceImageView: UIView {
    private let imageView = UIImageView()
    private let placeholderLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        applyCardStyle(fill: .secondarySystemBackground, radius: AppTheme.Radius.small)
        imageView.contentMode = .scaleAspectFit
        placeholderLabel.text = "图片区域"
        placeholderLabel.font = AppTheme.Font.caption()
        placeholderLabel.textColor = AppTheme.Color.secondaryText
        placeholderLabel.textAlignment = .center

        addSubview(imageView)
        addSubview(placeholderLabel)
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        placeholderLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func load(url: URL?) {
        clearMarkers()
        placeholderLabel.isHidden = false
        imageView.kf.cancelDownloadTask()
        imageView.image = nil

        guard let url else { return }
        if url.isFileURL {
            imageView.image = UIImage(contentsOfFile: url.path)
            placeholderLabel.isHidden = imageView.image != nil
            return
        }

        imageView.kf.setImage(
            with: url,
            options: [.transition(.fade(0.2)), .cacheOriginalImage]
        ) { [weak self] result in
            if case .success = result {
                self?.placeholderLabel.isHidden = true
            }
        }
    }

    func normalizedImagePoint(from viewPoint: CGPoint) -> CGPoint? {
        let frame = imageContentFrame()
        guard frame.contains(viewPoint), frame.width > 0, frame.height > 0 else { return nil }
        return CGPoint(
            x: (viewPoint.x - frame.minX) / frame.width,
            y: (viewPoint.y - frame.minY) / frame.height
        )
    }

    func addHitMarker(normalizedPoint: CGPoint, normalizedRadius: CGFloat) {
        let frame = imageContentFrame()
        let center = CGPoint(
            x: frame.minX + normalizedPoint.x * frame.width,
            y: frame.minY + normalizedPoint.y * frame.height
        )
        let radius = max(14, min(frame.width, frame.height) * normalizedRadius)
        let marker = UIView(frame: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
        marker.layer.cornerRadius = radius
        marker.layer.borderWidth = 3
        marker.layer.borderColor = AppTheme.Color.primary.cgColor
        marker.backgroundColor = AppTheme.Color.primary.withAlphaComponent(0.12)
        marker.isUserInteractionEnabled = false
        addSubview(marker)
    }

    func addWrongMarker(at point: CGPoint) {
        let label = UILabel(frame: CGRect(x: point.x - 12, y: point.y - 12, width: 24, height: 24))
        label.text = "×"
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 24, weight: .bold)
        label.textColor = .systemRed
        label.isUserInteractionEnabled = false
        addSubview(label)

        UIView.animate(withDuration: 0.2, delay: 0.5, options: []) {
            label.alpha = 0
        } completion: { _ in
            label.removeFromSuperview()
        }
    }

    func clearMarkers() {
        subviews
            .filter { $0 !== imageView && $0 !== placeholderLabel }
            .forEach { $0.removeFromSuperview() }
    }

    private func imageContentFrame() -> CGRect {
        guard let image = imageView.image else { return bounds }
        let imageSize = image.size
        guard imageSize.width > 0, imageSize.height > 0, bounds.width > 0, bounds.height > 0 else {
            return bounds
        }

        let scale = min(bounds.width / imageSize.width, bounds.height / imageSize.height)
        let width = imageSize.width * scale
        let height = imageSize.height * scale
        return CGRect(
            x: (bounds.width - width) / 2,
            y: (bounds.height - height) / 2,
            width: width,
            height: height
        )
    }
}

extension UIColor {
    convenience init(hexString: String) {
        let scanner = Scanner(string: hexString.replacingOccurrences(of: "#", with: ""))
        var hex: UInt64 = 0
        scanner.scanHexInt64(&hex)
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
