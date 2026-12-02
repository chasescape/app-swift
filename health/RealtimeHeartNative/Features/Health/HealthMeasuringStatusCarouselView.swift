import UIKit

/// 测量中主状态：单行文案向上滚动轮播（对齐截图里多行提示）
final class HealthMeasuringStatusCarouselView: UIView {
    struct Slide {
        let title: String
        /// 占整段测量总时长的比例（总和应为 1）
        let durationFraction: Double
    }

    private let outgoingLabel = UILabel()
    private let incomingLabel = UILabel()
    private var slides: [Slide] = []
    private var currentIndex = 0
    private var advanceTimer: Timer?
    private var totalDuration: TimeInterval = 30
    private var countdownProvider: (() -> Int)?

    var onIndexChange: ((Int) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = true
        configureLabel(outgoingLabel)
        configureLabel(incomingLabel)
        addSubview(outgoingLabel)
        addSubview(incomingLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        outgoingLabel.frame = bounds
        incomingLabel.frame = bounds.offsetBy(dx: 0, dy: bounds.height)
    }

    func configure(
        slides: [Slide],
        totalDuration: TimeInterval,
        countdownProvider: @escaping () -> Int
    ) {
        self.slides = slides
        self.totalDuration = max(totalDuration, 1)
        self.countdownProvider = countdownProvider
    }

    func start(from index: Int = 0) {
        stop()
        guard !slides.isEmpty else { return }
        currentIndex = min(max(index, 0), slides.count - 1)
        outgoingLabel.frame = bounds
        incomingLabel.frame = bounds.offsetBy(dx: 0, dy: bounds.height)
        outgoingLabel.alpha = 1
        incomingLabel.alpha = 1
        outgoingLabel.text = resolvedTitle(for: currentIndex)
        scheduleNextAdvance()
    }

    func stop() {
        advanceTimer?.invalidate()
        advanceTimer = nil
        layer.removeAllAnimations()
        outgoingLabel.layer.removeAllAnimations()
        incomingLabel.layer.removeAllAnimations()
    }

    /// 与 Demo 节奏对齐：无心率 → 第 1 条；刚有心率 → 第 3 条；采集中 → 第 4 条
    func jumpForMeasuringPhase(_ phase: HealthMeasuringSession.Phase) {
        let target: Int
        switch phase {
        case .extracting:
            target = 0
        case .heartRateReady:
            target = min(2, slides.count - 1)
        case .collecting:
            target = min(3, slides.count - 1)
        }
        guard target != currentIndex else {
            outgoingLabel.text = resolvedTitle(for: currentIndex)
            return
        }
        crossfadeTo(index: target, animated: true)
    }

    func refreshVisibleText() {
        outgoingLabel.text = resolvedTitle(for: currentIndex)
    }

    /// SDK 人脸/光线约束提示（测量开始前）
    func showTransientHint(_ text: String) {
        outgoingLabel.text = text
    }

    private func configureLabel(_ label: UILabel) {
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 2
    }

    private func resolvedTitle(for index: Int) -> String {
        guard slides.indices.contains(index) else { return "" }
        let base = slides[index].title
        if base.contains("{seconds}") {
            let seconds = max(countdownProvider?() ?? 0, 0)
            return base.replacingOccurrences(of: "{seconds}", with: "\(seconds)")
        }
        return base
    }

    private func scheduleNextAdvance() {
        advanceTimer?.invalidate()
        guard slides.indices.contains(currentIndex) else { return }
        let fraction = slides[currentIndex].durationFraction
        let interval = totalDuration * fraction
        advanceTimer = Timer.scheduledTimer(withTimeInterval: max(interval, 1.5), repeats: false) { [weak self] _ in
            self?.advance()
        }
    }

    private func advance() {
        guard slides.count > 1 else { return }
        let next = (currentIndex + 1) % slides.count
        crossfadeTo(index: next, animated: true)
    }

    private func crossfadeTo(index: Int, animated: Bool) {
        guard slides.indices.contains(index), index != currentIndex || animated else { return }
        currentIndex = index
        onIndexChange?(index)

        incomingLabel.text = resolvedTitle(for: index)
        incomingLabel.frame = bounds.offsetBy(dx: 0, dy: bounds.height)

        let animations = {
            self.outgoingLabel.frame = self.bounds.offsetBy(dx: 0, dy: -self.bounds.height)
            self.incomingLabel.frame = self.bounds
        }
        let completion: (Bool) -> Void = { _ in
            self.outgoingLabel.text = self.incomingLabel.text
            self.outgoingLabel.frame = self.bounds
            self.incomingLabel.frame = self.bounds.offsetBy(dx: 0, dy: self.bounds.height)
            self.scheduleNextAdvance()
        }

        if animated {
            UIView.animate(withDuration: 0.45, delay: 0, options: .curveEaseInOut, animations: animations, completion: completion)
        } else {
            animations()
            completion(true)
        }
    }
}

extension HealthMeasuringStatusCarouselView {
    /// 默认 30s 测量：按产品截图五行含义分配占比（可与 `HealthMeasuringSession.totalDuration` 同步）
    /// 主标题轮播；倒计时固定在测量页副文案（14pt 红色数字）
    static func defaultSlides() -> [Slide] {
        [
            Slide(title: "正在提取血流特征", durationFraction: 0.30),
            Slide(title: "请保持静止和周围光线明亮", durationFraction: 0.15),
            Slide(title: "心率测量已完成", durationFraction: 0.15),
            Slide(title: "继续采集面部信息中...", durationFraction: 0.40)
        ]
    }
}
