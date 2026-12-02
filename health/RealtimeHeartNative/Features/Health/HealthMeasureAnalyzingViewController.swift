import AnuraHealthBridge
import SnapKit
import UIKit

/// 测量结束后的结果分析过渡页（Figma `1641:15719`）
final class HealthMeasureAnalyzingViewController: UIViewController {
    private enum Palette {
        static let page = UIColor(red: 232 / 255, green: 238 / 255, blue: 238 / 255, alpha: 1)
        static let stepCard = UIColor(red: 227 / 255, green: 241 / 255, blue: 243 / 255, alpha: 1)
        static let primaryText = UIColor(red: 51 / 255, green: 51 / 255, blue: 51 / 255, alpha: 1)
        static let secondaryText = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        static let tertiaryText = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)
    }

    private static let steps = [
        ("步骤一", "采集面部血流信息"),
        ("步骤二", "分析面部血流信息"),
        ("步骤三", "生成报告")
    ]

    private let scrollView = UIScrollView()
    private let headerView = AnalyzingHeaderView()
    private let progressCard = UIView()
    private let progressCardGradient = CAGradientLayer()
    private var stepRows: [AnalyzingStepRow] = []
    private var stepTimer: Timer?
    private var activeStep = -1
    private var heartRate: Int
    private var resultsReady: Bool
    private var minimumAnalysisElapsed = false
    private var didFail = false
    private var pendingFailureMessage: String?
    private var isPresentingReport = false
    private let usesLocalTrialReport: Bool
    /// 赛博装池 / 消费拟合池仅在步骤三「生成报告」等待
    private var resolvedReport: HealthScanReport?
    private var isResolvingReport = false

    init(heartRate: Int, resultsReady: Bool, usesLocalTrialReport: Bool = false) {
        self.heartRate = heartRate
        self.resultsReady = resultsReady
        self.usesLocalTrialReport = usesLocalTrialReport
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        if resultsReady {
            recordResult()
        }
        view.backgroundColor = Palette.page
        let titleLabel = UILabel()
        titleLabel.text = "结果分析"
        titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        titleLabel.textColor = Palette.primaryText
        navigationItem.titleView = titleLabel
        HealthNavigationController.installPlainBackButton(on: self, target: self, action: #selector(pop))

        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }

        let content = UIView()
        scrollView.addSubview(content)
        content.snp.makeConstraints {
            $0.edges.equalTo(scrollView.contentLayoutGuide)
            $0.width.equalTo(scrollView.frameLayoutGuide)
        }

        // 头部插画按 Figma 375 宽等比缩放，进度卡片压在插画底部
        content.addSubview(headerView)
        headerView.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(headerView.snp.width).multipliedBy(AnalyzingHeaderView.designSize.height / AnalyzingHeaderView.designSize.width)
        }

        configureProgressCard()
        content.addSubview(progressCard)
        progressCard.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(17)
            $0.top.equalTo(headerView.snp.bottom).multipliedBy(399.0 / AnalyzingHeaderView.designSize.height)
        }

        let disclaimer = UILabel()
        disclaimer.numberOfLines = 0
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineHeightMultiple = 1.5
        disclaimer.attributedText = NSAttributedString(
            string: "本检测旨在提供健康洞察、健康指标和疾病可能性评估，仅供参考。所提供的信息不能替代专业医疗建议和诊断，或者治疗",
            attributes: [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: Palette.tertiaryText,
                .paragraphStyle: paragraph
            ]
        )
        content.addSubview(disclaimer)
        disclaimer.snp.makeConstraints {
            $0.top.equalTo(progressCard.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview().inset(17)
            $0.bottom.equalToSuperview().inset(24)
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        progressCardGradient.frame = progressCard.bounds
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if usesLocalTrialReport {
            HGAnalytics.FakeTrial.track(HGAnalyticsState.FakeTrial.analyzingShow)
        } else {
            HGAnalytics.BloodPressureTab.track(HGAnalyticsState.BloodTab.analyzingShow)
        }
        headerView.startSweep()
        presentPendingFailureIfNeeded()
        guard activeStep < 0, !didFail else { return }
        activateStep(0)
        scheduleStep(after: 1.0) { [weak self] in
            self?.activateStep(1)
            self?.scheduleStep(after: 1.5) { [weak self] in
                self?.minimumAnalysisElapsed = true
                self?.advanceFromStepTwoIfPossible()
            }
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stepTimer?.invalidate()
        headerView.stopSweep()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .darkContent }

    private func configureProgressCard() {
        progressCard.layer.cornerRadius = 20
        progressCard.layer.borderWidth = 1
        progressCard.layer.borderColor = UIColor.white.cgColor
        progressCard.clipsToBounds = true
        progressCardGradient.colors = [
            UIColor.white.withAlphaComponent(0.43).cgColor,
            UIColor.white.withAlphaComponent(0.8).cgColor
        ]
        progressCard.layer.insertSublayer(progressCardGradient, at: 0)

        let title = UILabel()
        title.text = "健康检测分析中"
        title.font = .systemFont(ofSize: 16, weight: .medium)
        title.textColor = Palette.primaryText
        progressCard.addSubview(title)
        title.snp.makeConstraints {
            $0.top.equalToSuperview().inset(23)
            $0.leading.equalToSuperview().inset(15)
        }

        var previousRow: UIView?
        var previousNode: AnalyzingStepNode?
        for (index, step) in Self.steps.enumerated() {
            let row = AnalyzingStepRow(step: step.0, title: step.1, cardColor: Palette.stepCard)
            progressCard.addSubview(row)
            row.snp.makeConstraints {
                $0.leading.equalToSuperview().inset(43)
                $0.trailing.equalToSuperview().inset(16)
                $0.height.equalTo(66)
                if let previousRow {
                    $0.top.equalTo(previousRow.snp.bottom).offset(16)
                } else {
                    $0.top.equalToSuperview().inset(60)
                }
                if index == Self.steps.count - 1 {
                    $0.bottom.equalToSuperview().inset(24)
                }
            }

            let node = row.node
            progressCard.addSubview(node)
            node.snp.makeConstraints {
                $0.centerX.equalTo(progressCard.snp.leading).offset(23.5)
                $0.centerY.equalTo(row)
                $0.size.equalTo(15)
            }
            if let previousNode {
                let line = DashedVerticalLine()
                progressCard.addSubview(line)
                line.snp.makeConstraints {
                    $0.centerX.equalTo(node)
                    $0.width.equalTo(1)
                    $0.top.equalTo(previousNode.snp.bottom).offset(1)
                    $0.bottom.equalTo(node.snp.top).offset(-1)
                }
            }
            stepRows.append(row)
            previousRow = row
            previousNode = node
        }
    }

    /// 步骤二：仅等 DeepAffex 结果与最短展示；步骤三：赛博装池/拟合解析后再进报告
    private func advanceFromStepTwoIfPossible() {
        guard resultsReady,
              minimumAnalysisElapsed,
              activeStep == 1,
              !didFail else { return }
        activateStep(2)
        beginReportResolutionIfNeeded()
    }

    private func finishStepThreeIfPossible() {
        guard activeStep == 2,
              !didFail,
              resolvedReport != nil else { return }
        scheduleStep(after: 1.2) { [weak self] in
            self?.activateStep(nil)
            self?.scheduleStep(after: 0.6) { [weak self] in
                self?.openReportAndFinish()
            }
        }
    }

    /// 之前激活的步骤标为完成；传 nil 表示全部完成
    private func activateStep(_ index: Int?) {
        if activeStep >= 0, activeStep < stepRows.count {
            stepRows[activeStep].setState(.done)
        }
        activeStep = index ?? stepRows.count
        if let index, index < stepRows.count {
            stepRows[index].setState(.active)
        }
    }

    private func scheduleStep(after delay: TimeInterval, _ action: @escaping () -> Void) {
        stepTimer?.invalidate()
        stepTimer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { _ in action() }
    }

    private func recordResult() {
        StartupStore.shared.completeFirstMeasurementGuide()
    }

    private func beginReportResolutionIfNeeded() {
        guard activeStep == 2,
              resultsReady,
              resolvedReport == nil,
              !isResolvingReport else { return }
        isResolvingReport = true
        if usesLocalTrialReport {
            resolvedReport = HealthScanReport.makeDemo(
                from: PulseEstimate(bpm: heartRate, measuredAt: .now)
            )
            isResolvingReport = false
            finishStepThreeIfPossible()
            return
        }
        HGSaiboMeasurementReportResolver.resolve(heartRate: heartRate) { [weak self] report in
            DispatchQueue.main.async {
                guard let self else { return }
                self.isResolvingReport = false
                self.resolvedReport = report
                self.finishStepThreeIfPossible()
            }
        }
    }

    private func openReportAndFinish() {
        guard !isPresentingReport, let report = resolvedReport else { return }
        isPresentingReport = true

        if !usesLocalTrialReport {
            HealthStore.shared.saveScanMeasurement(report)
        } else {
            HGMembershipGate.markOneTimeHealthMeasurementTrialCompleted()
            print("[HGMembership] local trial report shown without API, upload, or persistence")
        }
        let detail = HealthReportViewController(report: report, usesLocalTrialReport: usesLocalTrialReport)
        guard let nav = navigationController,
              let root = nav.viewControllers.first else {
            navigationController?.popToRootViewController(animated: true)
            return
        }
        nav.setViewControllers([root, detail], animated: true)
    }

    @objc private func pop() {
        navigationController?.popViewController(animated: true)
    }
}

extension HealthMeasureAnalyzingViewController: HealthAnuraMeasuringHost {
    func anuraDidUpdateHeartRate(_ bpm: Int) {
        heartRate = bpm
    }

    func anuraDidCompleteMeasurement() {
        guard !resultsReady, !didFail else { return }
        resultsReady = true
        recordResult()
        advanceFromStepTwoIfPossible()
    }

    func anuraDidFail(_ message: String) {
        guard !resultsReady, !didFail else { return }
        didFail = true
        stepTimer?.invalidate()
        pendingFailureMessage = message
        presentPendingFailureIfNeeded()
    }

    private func presentPendingFailureIfNeeded() {
        guard let message = pendingFailureMessage, view.window != nil else { return }
        pendingFailureMessage = nil
        let alert = UIAlertController(title: "分析失败", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "知道了", style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }

    func anuraDidUpdateLighting(_ quality: Int) {}
    func anuraDidUpdateFaceLock(_ locked: Bool) {}
    func anuraDidGetConstraintsWarning(_ message: String) {}
    func anuraDidStartMeasuring(duration: TimeInterval) {}
    func anuraDidFinishCapturing() {}
    func anuraStartupFailed() {}
}

// MARK: - Header

private final class AnalyzingHeaderView: UIView {
    static let designSize = CGSize(width: 375, height: 529)

    private let topBand = UIView()
    private let backgroundImage = UIImageView(image: UIImage(named: "health_analyzing_bg"))
    private let glowLayers: [(CAGradientLayer, CGRect)] = [
        CGRect(x: 188, y: -50, width: 216, height: 208),
        CGRect(x: 99, y: -63, width: 216, height: 208),
        CGRect(x: -47, y: -104, width: 216, height: 208),
        CGRect(x: 64, y: -133, width: 216, height: 208)
    ].map { rect in
        let layer = CAGradientLayer()
        layer.type = .radial
        let glow = UIColor(red: 224 / 255, green: 246 / 255, blue: 250 / 255, alpha: 1)
        layer.colors = [glow.cgColor, glow.withAlphaComponent(0).cgColor]
        layer.startPoint = CGPoint(x: 0.5, y: 0.5)
        layer.endPoint = CGPoint(x: 1, y: 1)
        // Figma 为高斯模糊 44.75 的椭圆，按模糊外扩范围近似为径向渐变
        return (layer, rect.insetBy(dx: -rect.width * 0.43, dy: -rect.height * 0.43))
    }
    private let bottomFade = CAGradientLayer()
    private let headImage = UIImageView(image: UIImage(named: "health_analyzing_head"))
    private let sweepImage = UIImageView(image: UIImage(named: "health_analyzing_sweep"))
    private let cornerLayer = CAShapeLayer()
    private var isSweeping = false

    /// 四角框外框（设计坐标）
    private static let frameRect = CGRect(x: 88, y: 151, width: 199, height: 194)
    private static let sweepSize = CGSize(width: 307, height: 39)

    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = true
        backgroundImage.contentMode = .scaleAspectFill
        addSubview(backgroundImage)
        topBand.backgroundColor = UIColor(red: 237 / 255, green: 249 / 255, blue: 251 / 255, alpha: 1)
        addSubview(topBand)
        glowLayers.forEach { layer.addSublayer($0.0) }
        bottomFade.colors = [
            UIColor(red: 202 / 255, green: 235 / 255, blue: 238 / 255, alpha: 0.32).cgColor,
            UIColor(red: 232 / 255, green: 238 / 255, blue: 238 / 255, alpha: 1).cgColor
        ]
        bottomFade.locations = [0.1746, 1]
        layer.addSublayer(bottomFade)
        headImage.contentMode = .scaleAspectFill
        addSubview(headImage)
        cornerLayer.strokeColor = UIColor.white.cgColor
        cornerLayer.fillColor = UIColor.clear.cgColor
        cornerLayer.lineWidth = 5
        cornerLayer.lineCap = .round
        cornerLayer.lineJoin = .round
        layer.addSublayer(cornerLayer)
        sweepImage.contentMode = .scaleToFill
        addSubview(sweepImage)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        let scale = bounds.width / Self.designSize.width
        func scaled(_ rect: CGRect) -> CGRect {
            CGRect(x: rect.minX * scale, y: rect.minY * scale, width: rect.width * scale, height: rect.height * scale)
        }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        backgroundImage.frame = scaled(CGRect(x: -107, y: -29, width: 628, height: 831))
        topBand.frame = scaled(CGRect(x: 0, y: 0, width: 375, height: 90))
        glowLayers.forEach { $0.0.frame = scaled($0.1) }
        bottomFade.frame = scaled(CGRect(x: -30, y: 352, width: 434, height: 183))
        headImage.frame = scaled(CGRect(x: 23, y: 63, width: 330, height: 447))
        cornerLayer.frame = bounds
        cornerLayer.lineWidth = 5 * scale
        cornerLayer.path = Self.cornerPath(in: scaled(Self.frameRect), arm: 15 * scale, radius: 4 * scale)
        CATransaction.commit()
        if !isSweeping {
            sweepImage.frame = sweepFrame(atTop: true, scale: scale)
        }
    }

    func startSweep() {
        guard !isSweeping else { return }
        isSweeping = true
        layoutIfNeeded()
        let scale = bounds.width / Self.designSize.width
        sweepImage.frame = sweepFrame(atTop: true, scale: scale)
        UIView.animate(
            withDuration: 1.6,
            delay: 0,
            options: [.repeat, .autoreverse, .curveEaseInOut]
        ) {
            self.sweepImage.frame = self.sweepFrame(atTop: false, scale: scale)
        }
    }

    func stopSweep() {
        isSweeping = false
        sweepImage.layer.removeAllAnimations()
    }

    private func sweepFrame(atTop: Bool, scale: CGFloat) -> CGRect {
        let frame = Self.frameRect
        let y = atTop ? frame.minY : frame.maxY - Self.sweepSize.height
        let x = frame.midX - Self.sweepSize.width / 2
        return CGRect(x: x * scale, y: y * scale, width: Self.sweepSize.width * scale, height: Self.sweepSize.height * scale)
    }

    /// 四个 L 形圆角角标，线条中心落在外框边上
    private static func cornerPath(in rect: CGRect, arm: CGFloat, radius: CGFloat) -> CGPath {
        let path = UIBezierPath()
        // 左上
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + arm))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + radius))
        path.addQuadCurve(to: CGPoint(x: rect.minX + radius, y: rect.minY), controlPoint: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + arm, y: rect.minY))
        // 右上
        path.move(to: CGPoint(x: rect.maxX - arm, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - radius, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + radius), controlPoint: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + arm))
        // 右下
        path.move(to: CGPoint(x: rect.maxX, y: rect.maxY - arm))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - radius))
        path.addQuadCurve(to: CGPoint(x: rect.maxX - radius, y: rect.maxY), controlPoint: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX - arm, y: rect.maxY))
        // 左下
        path.move(to: CGPoint(x: rect.minX + arm, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + radius, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - radius), controlPoint: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - arm))
        return path.cgPath
    }
}

// MARK: - Steps

private final class AnalyzingStepRow: UIView {
    enum State { case pending, active, done }

    let node = AnalyzingStepNode()
    private let statusLabel = UILabel()

    init(step: String, title: String, cardColor: UIColor) {
        super.init(frame: .zero)
        backgroundColor = cardColor
        layer.cornerRadius = 16

        let stepLabel = UILabel()
        stepLabel.text = step
        stepLabel.font = .systemFont(ofSize: 12)
        stepLabel.textColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)
        addSubview(stepLabel)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 14, weight: .medium)
        titleLabel.textColor = UIColor(red: 51 / 255, green: 51 / 255, blue: 51 / 255, alpha: 1)
        addSubview(titleLabel)

        statusLabel.font = .systemFont(ofSize: 14)
        addSubview(statusLabel)

        stepLabel.snp.makeConstraints {
            $0.top.equalToSuperview().inset(16)
            $0.leading.equalToSuperview().inset(16)
        }
        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().inset(36)
            $0.leading.equalToSuperview().inset(16)
        }
        statusLabel.snp.makeConstraints {
            $0.centerY.equalToSuperview()
            $0.trailing.equalToSuperview().inset(16)
        }
        setState(.pending)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func setState(_ state: State) {
        node.setState(state)
        switch state {
        case .pending:
            statusLabel.text = nil
        case .active:
            statusLabel.text = "分析中..."
            statusLabel.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        case .done:
            statusLabel.text = "已完成"
            statusLabel.textColor = AppColor.primary
        }
    }
}

/// 进度节点：外环 15pt（主题色 23% / 灰 35%）+ 内点 7.5pt
private final class AnalyzingStepNode: UIView {
    private let halo = UIView()
    private let dot = UIView()
    private static let pendingColor = UIColor(red: 199 / 255, green: 199 / 255, blue: 199 / 255, alpha: 1)

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        halo.layer.cornerRadius = 7.5
        dot.layer.cornerRadius = 3.75
        addSubview(halo)
        addSubview(dot)
        halo.snp.makeConstraints { $0.edges.equalToSuperview() }
        dot.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.size.equalTo(7.5)
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func setState(_ state: AnalyzingStepRow.State) {
        halo.layer.removeAllAnimations()
        switch state {
        case .pending:
            halo.backgroundColor = Self.pendingColor.withAlphaComponent(0.35)
            dot.backgroundColor = Self.pendingColor
        case .active:
            halo.backgroundColor = AppColor.primary.withAlphaComponent(0.23)
            dot.backgroundColor = AppColor.primary
            let pulse = CABasicAnimation(keyPath: "transform.scale")
            pulse.fromValue = 1
            pulse.toValue = 1.35
            pulse.duration = 0.7
            pulse.autoreverses = true
            pulse.repeatCount = .infinity
            halo.layer.add(pulse, forKey: "pulse")
        case .done:
            halo.backgroundColor = AppColor.primary.withAlphaComponent(0.23)
            dot.backgroundColor = AppColor.primary
        }
    }
}

private final class DashedVerticalLine: UIView {
    private let shape = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        shape.strokeColor = UIColor.black.withAlphaComponent(0.1).cgColor
        shape.lineWidth = 1
        shape.lineCap = .round
        shape.lineDashPattern = [5, 5]
        layer.addSublayer(shape)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        let path = UIBezierPath()
        path.move(to: CGPoint(x: bounds.midX, y: 0))
        path.addLine(to: CGPoint(x: bounds.midX, y: bounds.height))
        shape.frame = bounds
        shape.path = path.cgPath
    }
}
