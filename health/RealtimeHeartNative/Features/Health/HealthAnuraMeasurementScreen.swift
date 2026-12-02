import AVFoundation
import AnuraCore
import SnapKit
import UIKit

/// 官方测量页子类：SDK 负责相机与 pipeline，上层叠 Figma `1631:53735` 的自研 UI
final class HealthAnuraMeasurementScreen: AnuraMeasurementViewController {
    var onClose: (() -> Void)?

    /// 逐项关闭 SDK 自带控件，由本页自研 UI 替代；每次只动一项，便于定位对测量的影响
    static func applyUICustomization(to config: MeasurementUIConfiguration) {
        // 第 2 步 · 第 1 项：心率、直方图、logo（与底部卡片重叠）
        config.showHeartRateDuringMeasurement = false
        config.showHistograms = false
        config.logoImage = nil
        // 第 2 步 · 第 2 项：光线星星 → 顶部光线胶囊
        config.showLightingQualityStars = false
        // 第 2 步 · 第 3 项：状态文案、开测提示、倒计时 → 底部卡片上方的中文状态文案
        config.showStatusMessages = false
        config.showMeasurementStartedMessage = false
        config.showCountdown = false
        config.timerTextColor = .clear
        // 第 3 步：圆框与遮罩只改透明色，SDK 仍按原几何判断人脸位置；四角框对齐到圆框位置
        config.overlayBackgroundColor = .clear
        config.measurementOutlineActiveColor = .clear
        config.measurementOutlineInactiveColor = .clear
    }

    static func applyMeasurementCustomization(to config: MeasurementConfiguration) {
        // 第 4 步：关闭白屏补光（椭圆外的 white.mp4），周围由本页控制；暗光失败率变高再打开
        config.screenLightControlEnabled = false
    }

    private let overlay = PassthroughView()
    private let titleLabel = UILabel()
    private let closeButton = UIButton(type: .system)
    private let lightingBadge = PaddedLabel(horizontalInset: 16)
    private let statusLabel = UILabel()
    private let scanFrameView = UIImageView(
        image: UIImage(named: "health_measure_scan_kuang")?
            .resizableImage(withCapInsets: UIEdgeInsets(top: 50, left: 50, bottom: 50, right: 50), resizingMode: .stretch)
            .withRenderingMode(.alwaysTemplate)
    )
    private var lastOutlineRect: CGRect?
    private var isFaceLocked = false
    private var statusKey = "idle"
    private let statusContainer = UIView()
    /// SDK 渲染相机画面的视图，frame 与圆框外接矩形一致（3:4）
    private weak var cameraView: UIView?
    private var cameraRotationDevice: AVCaptureDevice?
    private var cameraRotationCoordinator: AnyObject?
    private let topFade = CAGradientLayer()
    private let bottomFade = CAGradientLayer()
    private var measuringStartDate: Date?
    private var measuringDuration: TimeInterval = 0
    private var warningVisibleUntil = Date.distantPast
    private var statusTimer: Timer?
    private let bottomCard = UIView()
    private let bottomCardGradient = CAGradientLayer()
    private let heartRateValueLabel = UILabel()
    private let heartRateUnitLabel = UILabel()
    private let heartIcon = UIImageView(image: UIImage(named: "health_home_chip_heart"))
    private let waveView = HeartbeatWaveView()
    private var animatedBPM: Int?
    private static let heartRateValueFont = UIFont(name: "DINAlternate-Bold", size: 54) ?? .systemFont(ofSize: 54, weight: .bold)
    private let disclaimerLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        overlay.backgroundColor = .clear
        view.addSubview(overlay)
        overlay.snp.makeConstraints { $0.edges.equalToSuperview() }
        topFade.colors = [UIColor.black.cgColor, UIColor.black.withAlphaComponent(0).cgColor]
        bottomFade.colors = [0, 0.2, 0.45, 0.65, 0.75].map { UIColor.black.withAlphaComponent($0).cgColor }
        bottomFade.locations = [0, 0.3, 0.6, 0.85, 1]
        overlay.layer.addSublayer(topFade)
        overlay.layer.addSublayer(bottomFade)
        scanFrameView.contentMode = .scaleToFill
        scanFrameView.tintColor = .white
        scanFrameView.isHidden = true
        overlay.addSubview(scanFrameView)
        configureTopBar()
        configureBottomCard()
        configureStatusLabel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        startHeartbeatAnimations()
        statusTimer?.invalidate()
        statusTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.refreshStatus()
            // SDK 相机启动后才建圆框图层，且不一定触发本页 layout
            self?.alignToSDKCamera()
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        statusTimer?.invalidate()
        statusTimer = nil
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // SDK 会在相机启动后继续往 view 上加子视图，保持自研 UI 在最上层
        view.bringSubviewToFront(overlay)
        bottomCardGradient.frame = bottomCard.bounds
        alignToSDKCamera()
    }

    /// 相机画面按屏幕宽度等比放大（只改显示，SDK 仍按原始画面判断人脸），四角框和上下渐变跟随放大后的区域
    private func alignToSDKCamera() {
        guard let outline = findSDKOutlineRect() else { return }
        if outline != lastOutlineRect {
            lastOutlineRect = outline
            print("[Anura] outline rect=\(outline)")
        }
        if cameraView == nil, let found = findCameraView(matching: outline) {
            cameraView = found
            if #available(iOS 17.0, *) {
                cameraRotationDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front)
                if let cameraRotationDevice {
                    cameraRotationCoordinator = AVCaptureDevice.RotationCoordinator(
                        device: cameraRotationDevice,
                        previewLayer: view.layer
                    )
                }
            }
            print("[Anura] camera view found \(type(of: found)) frame=\(found.frame)")
        }

        // 横向 drawable 不等于画面一定需要旋转：新机型的前置摄像头可能原生输出竖向画面。
        // 只在 drawable 为横向且设备报告需要旋转时修正 SDK 的显示层，不改变采集/人脸检测。
        let bounds = view.bounds
        let contentAspect = cameraContentAspect()
        let rotationAngle: CGFloat
        if #available(iOS 17.0, *),
           let cameraRotationCoordinator = cameraRotationCoordinator as? AVCaptureDevice.RotationCoordinator {
            rotationAngle = cameraRotationCoordinator.videoRotationAngleForHorizonLevelPreview
        } else {
            rotationAngle = 90
        }
        let needsPortraitRotation = contentAspect > 1 && Int(rotationAngle.rounded()) % 180 != 0
        // 未旋转时不能用横向 drawable 的比例推算显示高度；SDK 的相机视图本身是竖向的。
        let portraitAspect = needsPortraitRotation ? 1 / contentAspect
            : (contentAspect <= 1 ? contentAspect : outline.width / outline.height)
        let contentHeight = outline.width / portraitAspect
        let scale = max(bounds.width / outline.width, bounds.height / contentHeight)
        let offsetY = bounds.midY - outline.midY
        let transform = CGAffineTransform(translationX: 0, y: offsetY)
            .rotated(by: needsPortraitRotation ? rotationAngle * .pi / 180 : 0)
            .scaledBy(x: scale, y: scale)
        if let cameraView, cameraView.transform != transform {
            cameraView.transform = transform
        }
        let displayedOutline = CGRect(
            x: outline.midX - outline.width * scale / 2,
            y: outline.midY + offsetY - outline.height * scale / 2,
            width: outline.width * scale,
            height: outline.height * scale
        )

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        topFade.frame = CGRect(x: 0, y: 0, width: bounds.width, height: 200)
        let bottomFadeLength: CGFloat = 360
        bottomFade.frame = CGRect(x: 0, y: bounds.height - bottomFadeLength, width: bounds.width, height: bottomFadeLength)
        CATransaction.commit()

        // 中心对准 SDK 圆框中心（SDK 按此位置判断人脸是否居中）；保持 Figma 229:222 比例，
        // 宽度按圆框显示宽度取比例：SDK 要求的最小人脸尺寸下，Figma 原尺寸 229 装不下脸
        let frameWidth = min(displayedOutline.width * 0.6, bounds.width - 64)
        let frameSize = CGSize(width: frameWidth, height: frameWidth * 222 / 229)
        scanFrameView.frame = CGRect(
            x: displayedOutline.midX - frameSize.width / 2,
            y: displayedOutline.midY - frameSize.height / 2,
            width: frameSize.width,
            height: frameSize.height
        )
        scanFrameView.isHidden = false
    }

    /// 相机画面宽高比（宽 / 高），优先取 Metal 图层的 drawableSize，否则按竖屏 9:16
    private func cameraContentAspect() -> CGFloat {
        var size: CGSize?
        func visit(_ layer: CALayer) {
            guard size == nil else { return }
            if let metal = layer as? CAMetalLayer, metal.drawableSize.width > 0, metal.drawableSize.height > 0 {
                size = metal.drawableSize
                return
            }
            layer.sublayers?.forEach(visit)
        }
        if let cameraView { visit(cameraView.layer) }
        guard let size else { return 9.0 / 16.0 }
        return size.width / size.height
    }

    private func findCameraView(matching outline: CGRect) -> UIView? {
        func visit(_ v: UIView) -> UIView? {
            for sub in v.subviews where sub !== overlay {
                let frame = sub.convert(sub.bounds, to: view)
                if abs(frame.minX - outline.minX) < 1, abs(frame.minY - outline.minY) < 1,
                   abs(frame.width - outline.width) < 1, abs(frame.height - outline.height) < 1 {
                    return sub
                }
                if let found = visit(sub) { return found }
            }
            return nil
        }
        return visit(view)
    }

    private func findSDKOutlineRect() -> CGRect? {
        let bounds = view.bounds
        var best: CGRect?
        func visit(_ layer: CALayer) {
            if layer === overlay.layer { return }
            if let shape = layer as? CAShapeLayer, let path = shape.path {
                let rect = shape.convert(path.boundingBoxOfPath, to: view.layer)
                let coversScreen = rect.width >= bounds.width * 0.95 && rect.height >= bounds.height * 0.95
                let ratio = rect.width / max(rect.height, 1)
                if !coversScreen, rect.width > 120, (0.6...1.4).contains(ratio), rect.width > (best?.width ?? 0) {
                    best = rect
                }
            }
            layer.sublayers?.forEach(visit)
        }
        visit(view.layer)
        return best
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    func updateHeartRate(_ bpm: Int) {
        heartRateValueLabel.font = Self.heartRateValueFont
        heartRateValueLabel.text = "\(bpm)"
        heartRateUnitLabel.isHidden = false
        // 每次改节奏都会重启动画，小幅波动不跟
        if let animatedBPM, abs(bpm - animatedBPM) < 3 { return }
        let isFirstHeartRate = animatedBPM == nil
        animatedBPM = bpm
        if isFirstHeartRate {
            HealthMeasuringHaptics.heartRateAppeared()
        }
        startHeartbeatAnimations()
    }

    private func startHeartbeatAnimations() {
        waveView.setBPM(animatedBPM)
        guard let animatedBPM else {
            heartIcon.layer.removeAnimation(forKey: "beat")
            return
        }
        let beat = CAKeyframeAnimation(keyPath: "transform.scale")
        // 峰值对齐波形 R 波（每跳 26% 处），与扫描亮点同步
        beat.values = [1, 1, 1.2, 1, 1.1, 1, 1]
        beat.keyTimes = [0, 0.16, 0.26, 0.36, 0.46, 0.58, 1]
        beat.duration = 60 / Double(animatedBPM)
        beat.repeatCount = .infinity
        beat.isRemovedOnCompletion = false
        heartIcon.layer.add(beat, forKey: "beat")
    }

    func updateLighting(_ quality: Int) {
        lightingBadge.isHidden = false
        switch quality {
        case 4...:
            lightingBadge.text = "💡 环境光线较好"
        case 3:
            lightingBadge.text = "💡 环境光线一般"
        default:
            lightingBadge.text = "💡 光线较暗，请到明亮处"
        }
    }

    func showWarning(_ message: String) {
        warningVisibleUntil = Date().addingTimeInterval(2)
        setStatus(message, key: "warning:\(message)")
        updateScanFrameColor()
    }

    /// key 变化时向上滚动切换；同一 key 只更新文字（倒计时数字）
    private func setStatus(_ text: String, key: String) {
        if key != statusKey {
            statusKey = key
            if statusLabel.text != nil {
                let transition = CATransition()
                transition.type = .push
                transition.subtype = .fromBottom
                transition.duration = 0.35
                transition.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                statusLabel.layer.add(transition, forKey: "scroll")
            }
        }
        statusLabel.text = text
    }

    func setFaceLocked(_ locked: Bool) {
        isFaceLocked = locked
        updateScanFrameColor()
    }

    /// 人脸对准且无警告时四角框变主题色，提示用户已锁定
    private func updateScanFrameColor() {
        let highlighted = isFaceLocked && Date() >= warningVisibleUntil
        let color = highlighted ? AppColor.primary : UIColor.white
        guard scanFrameView.tintColor != color else { return }
        UIView.transition(with: scanFrameView, duration: 0.25, options: .transitionCrossDissolve) {
            self.scanFrameView.tintColor = color
        }
    }

    func startMeasuringCountdown(duration: TimeInterval) {
        measuringStartDate = Date()
        measuringDuration = duration
        warningVisibleUntil = .distantPast
        refreshStatus()
        // 服务器约 15 秒后才回第一个心率，期间提示正在计算
        if animatedBPM == nil {
            heartRateValueLabel.font = .systemFont(ofSize: 24, weight: .medium)
            heartRateValueLabel.text = "计算中..."
            heartRateUnitLabel.isHidden = true
            waveView.setScanning(true)
        }
    }

    /// 测量期间按时长均分轮播；nil 为倒计时（开测时和临近结束各一次）
    private static let progressMessages: [String?] = [
        nil,
        "请保持静止和周围光线明亮",
        "正在提取血流特征",
        "心率测量已完成",
        "继续采集面部信息中...",
        nil
    ]

    private func refreshStatus() {
        updateScanFrameColor()
        let now = Date()
        guard now >= warningVisibleUntil else { return }
        guard let start = measuringStartDate, measuringDuration > 0 else {
            setStatus("请将面部置于框内，保持静止", key: "idle")
            return
        }
        let elapsed = now.timeIntervalSince(start)
        let remaining = Int(ceil(measuringDuration - elapsed))
        guard remaining > 0 else {
            setStatus("正在生成结果...", key: "done")
            return
        }

        let messages = Self.progressMessages
        let slot = measuringDuration / Double(messages.count)
        let index = min(Int(elapsed / slot), messages.count - 1)
        setStatus(messages[index] ?? "预计还需\(remaining)秒后采集完成", key: "slot\(index)")
    }

    @objc private func closeTapped() {
        onClose?()
    }

    private func configureTopBar() {
        closeButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        closeButton.tintColor = .white
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        overlay.addSubview(closeButton)

        titleLabel.text = "测量中"
        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textColor = .white
        overlay.addSubview(titleLabel)

        closeButton.snp.makeConstraints {
            $0.leading.equalToSuperview().inset(8)
            $0.top.equalTo(overlay.safeAreaLayoutGuide)
            $0.size.equalTo(44)
        }
        titleLabel.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.centerY.equalTo(closeButton)
        }

        lightingBadge.font = .systemFont(ofSize: 14)
        lightingBadge.textColor = .white
        lightingBadge.textAlignment = .center
        lightingBadge.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        lightingBadge.layer.cornerRadius = 19
        lightingBadge.layer.borderWidth = 1
        lightingBadge.layer.borderColor = UIColor.white.withAlphaComponent(0.29).cgColor
        lightingBadge.clipsToBounds = true
        lightingBadge.isHidden = true
        overlay.addSubview(lightingBadge)
        lightingBadge.snp.makeConstraints {
            $0.top.equalTo(closeButton.snp.bottom).offset(8)
            $0.centerX.equalToSuperview()
            $0.height.equalTo(38)
        }
    }

    private func configureStatusLabel() {
        statusLabel.text = "请将面部置于框内，保持静止"
        statusLabel.font = .systemFont(ofSize: 16, weight: .medium)
        statusLabel.textColor = .white
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0
        statusLabel.layer.shadowColor = UIColor.black.cgColor
        statusLabel.layer.shadowOpacity = 0.5
        statusLabel.layer.shadowRadius = 3
        statusLabel.layer.shadowOffset = .zero
        // 裁边让滚动切换时文字只在这一行内进出
        statusContainer.clipsToBounds = true
        overlay.addSubview(statusContainer)
        statusContainer.addSubview(statusLabel)
        statusContainer.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(32)
            $0.bottom.equalTo(bottomCard.snp.top).offset(-24)
        }
        statusLabel.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 4, left: 0, bottom: 4, right: 0))
        }
    }

    private func configureBottomCard() {
        bottomCard.layer.cornerRadius = 16
        bottomCard.layer.borderWidth = 1
        bottomCard.layer.borderColor = UIColor.white.withAlphaComponent(0.85).cgColor
        bottomCard.clipsToBounds = true
        bottomCard.backgroundColor = UIColor.white.withAlphaComponent(0.12)
        bottomCard.isUserInteractionEnabled = false
        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
        bottomCard.addSubview(blur)
        blur.snp.makeConstraints { $0.edges.equalToSuperview() }
        bottomCardGradient.colors = [
            UIColor.white.withAlphaComponent(0.22).cgColor,
            UIColor.white.withAlphaComponent(0.06).cgColor
        ]
        bottomCardGradient.startPoint = CGPoint(x: 0.5, y: 0)
        bottomCardGradient.endPoint = CGPoint(x: 0.5, y: 1)
        bottomCard.layer.insertSublayer(bottomCardGradient, at: 0)
        overlay.addSubview(bottomCard)

        let heart = heartIcon
        heart.contentMode = .scaleAspectFit
        bottomCard.addSubview(heart)

        heartRateValueLabel.text = "--"
        heartRateValueLabel.font = Self.heartRateValueFont
        heartRateValueLabel.textColor = .white
        bottomCard.addSubview(heartRateValueLabel)

        heartRateUnitLabel.text = "次 / 分"
        heartRateUnitLabel.font = .systemFont(ofSize: 20)
        heartRateUnitLabel.textColor = .white
        bottomCard.addSubview(heartRateUnitLabel)

        let wave = waveView
        bottomCard.addSubview(wave)

        disclaimerLabel.text = "本检测旨在提供健康洞察、健康指标和疾病可能性评估，仅供参考。所提供的信息不能替代专业医疗建议和诊断，或者治疗"
        disclaimerLabel.font = .systemFont(ofSize: 11)
        disclaimerLabel.textColor = UIColor.white.withAlphaComponent(0.8)
        disclaimerLabel.numberOfLines = 0
        bottomCard.addSubview(disclaimerLabel)

        bottomCard.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.bottom.equalTo(overlay.safeAreaLayoutGuide).inset(8)
            $0.height.equalTo(178)
        }
        heart.snp.makeConstraints {
            $0.top.leading.equalToSuperview().inset(20)
            $0.size.equalTo(25)
        }
        heartRateValueLabel.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(36)
            $0.top.equalTo(heart.snp.bottom).offset(8)
            // 固定高度：切换「计算中...」小字时右侧心电线不跟着上下跳
            $0.height.equalTo(ceil(Self.heartRateValueFont.lineHeight))
        }
        heartRateUnitLabel.snp.makeConstraints {
            $0.leading.equalTo(heartRateValueLabel.snp.trailing).offset(8)
            $0.bottom.equalTo(heartRateValueLabel).offset(-8)
        }
        wave.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(32)
            $0.centerY.equalTo(heartRateValueLabel)
            $0.width.equalTo(140)
            $0.height.equalTo(57)
        }
        disclaimerLabel.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalToSuperview().inset(16)
        }
    }
}

/// 监护仪式心电图：亮点从左往右扫描，前方留一段空隙擦掉上一轮，扫完一屏回到左侧；
/// 每屏固定 `beatsPerSweep` 跳，扫描周期由心率决定
private final class HeartbeatWaveView: UIView {
    private static let beatsPerSweep = 3
    private static let gapWidth: CGFloat = 16

    /// 一次心跳的波形，x 为周期内位置，y 向上为正（-1...1）
    private static let beatPoints: [CGPoint] = [
        CGPoint(x: 0, y: 0), CGPoint(x: 0.12, y: 0), CGPoint(x: 0.16, y: 0.12),
        CGPoint(x: 0.2, y: -0.06), CGPoint(x: 0.26, y: 0.95), CGPoint(x: 0.32, y: -0.8),
        CGPoint(x: 0.38, y: 0.08), CGPoint(x: 0.42, y: 0), CGPoint(x: 0.5, y: 0),
        CGPoint(x: 0.57, y: 0.35), CGPoint(x: 0.64, y: -0.06), CGPoint(x: 0.68, y: 0),
        CGPoint(x: 1, y: 0)
    ]
    private static let lineColor = UIColor(red: 1, green: 0.27, blue: 0.36, alpha: 1)

    private let traceLayer = CALayer()
    private let glowLayer = CAShapeLayer()
    private let coreLayer = CAShapeLayer()
    private let gapMask = CAGradientLayer()
    private let headDot = CALayer()
    private var bpm: Int?
    private var isScanning = false
    private var laidOutSize = CGSize.zero
    private var period: CGFloat { max(bounds.width / CGFloat(Self.beatsPerSweep), 1) }

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        glowLayer.strokeColor = Self.lineColor.cgColor
        glowLayer.lineWidth = 2.5
        glowLayer.shadowColor = Self.lineColor.cgColor
        glowLayer.shadowRadius = 4
        glowLayer.shadowOpacity = 1
        glowLayer.shadowOffset = .zero
        coreLayer.strokeColor = UIColor(red: 1, green: 0.85, blue: 0.87, alpha: 1).cgColor
        coreLayer.lineWidth = 1
        for shape in [glowLayer, coreLayer] {
            shape.fillColor = nil
            shape.lineJoin = .round
            shape.lineCap = .round
            traceLayer.addSublayer(shape)
        }
        layer.addSublayer(traceLayer)

        gapMask.startPoint = CGPoint(x: 0, y: 0.5)
        gapMask.endPoint = CGPoint(x: 1, y: 0.5)

        headDot.bounds = CGRect(x: 0, y: 0, width: 3, height: 3)
        headDot.cornerRadius = 1.5
        // 粉白扫头高光
        headDot.backgroundColor = UIColor(red: 1, green: 0.92, blue: 0.94, alpha: 1).cgColor
        headDot.shadowColor = Self.lineColor.cgColor
        headDot.shadowRadius = 3
        headDot.shadowOpacity = 1
        headDot.shadowOffset = .zero
        headDot.isHidden = true
        layer.addSublayer(headDot)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.size != laidOutSize else { return }
        laidOutSize = bounds.size
        render()
    }

    /// `bpm == nil` 表示还没测出心率：只画静止的基线
    func setBPM(_ bpm: Int?) {
        self.bpm = bpm.map { max($0, 30) }
        render()
    }

    /// 已开始采集但心率未出：平线上亮点空扫，表示正在采集
    func setScanning(_ scanning: Bool) {
        guard isScanning != scanning else { return }
        isScanning = scanning
        render()
    }

    private func render() {
        let width = bounds.width
        guard width > 0 else { return }
        let points = makePoints()
        let path = CGMutablePath()
        path.addLines(between: points)

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        traceLayer.frame = bounds
        glowLayer.path = path
        coreLayer.path = path
        CATransaction.commit()

        let sweepDuration: Double
        if let bpm {
            sweepDuration = 60 / Double(bpm) * Double(Self.beatsPerSweep)
        } else if isScanning {
            sweepDuration = 2.5
        } else {
            traceLayer.mask = nil
            gapMask.removeAllAnimations()
            headDot.removeAllAnimations()
            headDot.isHidden = true
            return
        }

        // 遮罩宽两屏，正中是空隙（左缘硬切为扫描头，右侧渐显为上一轮旧线），整体右移一屏即空隙扫过一遍
        let gap = Self.gapWidth / (width * 2)
        gapMask.colors = [UIColor.black, .black, .clear, .clear, .black, .black].map(\.cgColor)
        gapMask.locations = [0, 0.5, 0.5, NSNumber(value: Double(0.5 + gap * 0.6)), NSNumber(value: Double(0.5 + gap)), 1]
        gapMask.frame = CGRect(x: -width, y: 0, width: width * 2, height: bounds.height)
        traceLayer.mask = gapMask
        let sweep = CABasicAnimation(keyPath: "position.x")
        sweep.fromValue = 0
        sweep.toValue = width
        sweep.duration = sweepDuration
        sweep.repeatCount = .infinity
        sweep.isRemovedOnCompletion = false
        gapMask.add(sweep, forKey: "sweep")

        // 亮点沿波形走，x 随时间匀速
        headDot.isHidden = false
        let follow = CAKeyframeAnimation(keyPath: "position")
        follow.values = points.map { NSValue(cgPoint: $0) }
        follow.keyTimes = points.map { NSNumber(value: Double($0.x / width)) }
        follow.calculationMode = .linear
        follow.duration = sweepDuration
        follow.repeatCount = .infinity
        follow.isRemovedOnCompletion = false
        headDot.add(follow, forKey: "follow")
    }

    private func makePoints() -> [CGPoint] {
        let midY = bounds.midY
        guard bpm != nil else {
            return [CGPoint(x: 0, y: midY), CGPoint(x: bounds.width, y: midY)]
        }
        let amplitude = bounds.height / 2 - 6
        var points = [CGPoint(x: 0, y: midY)]
        for beat in 0..<Self.beatsPerSweep {
            let originX = CGFloat(beat) * period
            for point in Self.beatPoints.dropFirst() {
                points.append(CGPoint(x: originX + point.x * period, y: midY - point.y * amplitude))
            }
        }
        return points
    }
}

private final class PaddedLabel: UILabel {
    private let horizontalInset: CGFloat

    init(horizontalInset: CGFloat) {
        self.horizontalInset = horizontalInset
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + horizontalInset * 2, height: size.height)
    }
}

/// 只拦截落在子控件上的触摸，其余交给下面的 SDK 视图
private final class PassthroughView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit === self ? nil : hit
    }
}
