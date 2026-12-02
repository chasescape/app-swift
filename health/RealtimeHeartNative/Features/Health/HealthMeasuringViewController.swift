import AnuraHealthBridge
import AVFoundation
import SnapKit
import UIKit

/// 扫脸测量中（Figma `1631:53735`；流程参考 Anura Demo 中途 `HR_BPM`）
final class HealthMeasuringViewController: UIViewController {
    private let usesLocalTrialReport: Bool
    private let cameraPreview = HealthFaceCameraPreview()
    private let session = HealthMeasuringSession()

    private let gradientOverlay = UIView()
    private let topGradient = CAGradientLayer()
    private let bottomGradient = CAGradientLayer()
    private var didRevealGradientOverlay = false
    private let scanLineView = UIImageView(image: UIImage(named: "health_module_scan_line"))

    private let lightingBadge = UILabel()
    private let statusCarousel = HealthMeasuringStatusCarouselView()
    private let statusSecondaryLabel = UILabel()
    private let heartRateValueLabel = UILabel()
    private let heartRateUnitLabel = UILabel()
    private let disclaimerLabel = UILabel()
    private let bottomCard = UIView()
    private let bottomCardGradient = CAGradientLayer()

    private var scanRegionHeight: CGFloat = 0
    private weak var scanRegionView: UIView?
    private var scanLineTopConstraint: Constraint?
    private var isScanAnimating = false
    private var usesLocalMeasuringEngine = false
    private var anuraRemainingSeconds = 30
    private var remainingSeconds = 30
    private var anuraMeasurementActive = false
    private var countdownRefreshTimer: Timer?
    private weak var anuraEngineView: UIView?
    private let engineContainer = UIViewController()
    private var anuraEngineMilestone: String?
    private var engineWatchdog: Timer?
    private let launchStatusLabel = UILabel()
    private var lastAnuraHeartRate = 72
    private var didPresentDemoAnura = false
    /// SDK 可能重复回调取消 / 最后一块结果，完成与失败只处理第一次
    private var didEndAnuraSession = false
    private weak var anuraScreen: HealthAnuraMeasurementScreen?
    /// 84h 拟合池：只走本地 UI + 假数据，不拉起 DeepAffex
    private var usesSimulatedPoolFlow = false
    private var didFinishSimulatedMeasurement = false
    private var isWaitingPoolRefill = false
    private var didPlayHeartRateReadyHaptic = false
    private var measuringPulseTimer: Timer?

    init(usesLocalTrialReport: Bool = false) {
        self.usesLocalTrialReport = usesLocalTrialReport
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    /// 自研 Figma 壳（`useDemoStyleAnuraPresentation == false` 时启用）
    private var usesCustomMeasuringShell: Bool {
        HealthAnuraConfig.useAnuraPipeline && !HealthAnuraConfig.useDemoStyleAnuraPresentation
    }

    private var usesLocalMeasuringShell: Bool {
        usesLocalTrialReport || usesCustomMeasuringShell || !HealthAnuraConfig.useAnuraPipeline
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        edgesForExtendedLayout = .all
        extendedLayoutIncludesOpaqueBars = true
        view.backgroundColor = .black
        view.clipsToBounds = true
        navigationController?.view.backgroundColor = .black
        navigationItem.title = "测量中"
        navigationItem.largeTitleDisplayMode = .never

        if HealthAnuraConfig.useAnuraPipeline, !usesLocalTrialReport {
            prepareMeasurementPipelineIfNeeded()
        }

        if usesLocalMeasuringShell {
            if usesCustomMeasuringShell, !usesLocalTrialReport {
                configureEngineContainer()
            }
            configureCamera()
            configureOverlays()
            configureBottomCard()
            bindSession()
        } else if HealthAnuraConfig.useAnuraPipeline {
            configureLaunchPlaceholder()
        } else {
            configureCamera()
            configureOverlays()
            configureBottomCard()
            bindSession()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationController?.navigationBar.shadowImage = UIImage()
        navigationController?.navigationBar.isTranslucent = true
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
        installWhiteBackButton()

        if usesLocalTrialReport {
            startStatusCarousel()
            cameraPreview.start()
            session.start()
            startMeasuringPulseTimer()
        } else if usesCustomMeasuringShell {
            startStatusCarousel()
            if usesLocalMeasuringEngine == false {
                cameraPreview.stop()
            } else {
                cameraPreview.start()
                session.start()
                startMeasuringPulseTimer()
            }
        } else if !HealthAnuraConfig.useAnuraPipeline {
            startStatusCarousel()
            cameraPreview.start()
            session.start()
            startMeasuringPulseTimer()
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        let leaving = isMovingFromParent || isBeingDismissed
        guard leaving else { return }
        engineWatchdog?.invalidate()
        engineWatchdog = nil
        didPresentDemoAnura = false
        HealthAnuraMeasurementCoordinator.shared.detach()
        if usesSimulatedPoolFlow, !didFinishSimulatedMeasurement {
            HGSaiboFittedPoolStore.cancelSimulatedMeasurement()
        }
        if usesLocalMeasuringShell {
            stopStatusCarousel()
        }
        stopMeasuringPulseTimer()
        session.stop()
        cameraPreview.stop()
        stopScanAnimation()
        navigationController?.navigationBar.tintColor = AppColor.text
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: AppColor.text]
    }

    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        if usesLocalMeasuringShell {
            expandEmbeddedEngineToFullScreen()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard usesLocalMeasuringShell else { return }

        expandEmbeddedEngineToFullScreen()
        anuraEngineView?.frame = engineContainer.view.bounds
        layoutFullScreenCameraBackground()
        reorderMeasuringSubviewLayers()
        guard view.bounds.width > 0, view.bounds.height > 0 else { return }
        gradientOverlay.frame = view.bounds
        topGradient.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: 224)
        bottomGradient.frame = CGRect(x: 0, y: view.bounds.height - 369, width: view.bounds.width, height: 369)
        bottomCardGradient.frame = bottomCard.bounds
        if !didRevealGradientOverlay {
            didRevealGradientOverlay = true
            gradientOverlay.alpha = 1
        }

        if let region = scanRegionView, region.bounds.height > 40 {
            let h = region.bounds.height
            if abs(h - scanRegionHeight) > 1 {
                scanRegionHeight = h
            }
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if usesLocalTrialReport {
            HGAnalytics.FakeTrial.track(HGAnalyticsState.FakeTrial.measuringShow)
        } else {
            HGAnalytics.BloodPressureTab.track(HGAnalyticsState.BloodTab.measuringShow)
        }

        if isWaitingPoolRefill { return }

        if shouldGateCameraOnEachAppear {
            HealthCameraPermission.ensureVideoAccess(from: self) { [weak self] in
                self?.presentAnuraMeasurementIfNeeded()
            } onDenied: { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
            return
        }

        presentAnuraMeasurementIfNeeded()
    }

    /// 本地摄像头预览 / 脉率模拟：拒绝后再次进入仍弹自定义相机引导
    private var shouldGateCameraOnEachAppear: Bool {
        if usesLocalTrialReport { return true }
        if !HealthAnuraConfig.useAnuraPipeline { return true }
        if usesCustomMeasuringShell, usesLocalMeasuringEngine { return true }
        return false
    }

    private func presentAnuraMeasurementIfNeeded() {
        if usesLocalTrialReport {
            HealthCameraPermission.ensureVideoAccess(from: self) { [weak self] in
                self?.presentAnuraMeasurementIfNeededAfterCameraGranted()
            } onDenied: { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
            return
        }
        let shouldPresentAnura = !didPresentDemoAnura
            && HealthAnuraConfig.useAnuraPipeline
            && (usesSimulatedPoolFlow || HealthAnuraConfig.useDemoStyleAnuraPresentation)
        let shouldPresentEmbeddedAnura = usesCustomMeasuringShell
            && usesLocalMeasuringEngine == false
            && !didPresentDemoAnura

        if shouldPresentAnura || shouldPresentEmbeddedAnura {
            HealthCameraPermission.ensureVideoAccess(from: self) { [weak self] in
                self?.presentAnuraMeasurementIfNeededAfterCameraGranted()
            } onDenied: { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
            return
        }

        presentAnuraMeasurementIfNeededAfterCameraGranted()
    }

    private func presentAnuraMeasurementIfNeededAfterCameraGranted() {
        if usesLocalTrialReport {
            view.layoutIfNeeded()
            startScanAnimationIfNeeded()
            return
        }
        let shouldPresentAnura = !didPresentDemoAnura
            && HealthAnuraConfig.useAnuraPipeline
            && (usesSimulatedPoolFlow || HealthAnuraConfig.useDemoStyleAnuraPresentation)

        if shouldPresentAnura {
            didPresentDemoAnura = true
            didEndAnuraSession = false
            if usesSimulatedPoolFlow {
                configureSimulatedAnuraPresentation()
            }
            HealthAnuraMeasurementCoordinator.shared.presentDemoMeasurement(
                from: self,
                host: self,
                licenseKey: HealthAnuraConfig.licenseKey,
                studyID: HealthAnuraConfig.studyID,
                apiHostname: HealthAnuraConfig.apiHostname,
                makeController: { [weak self] measurementConfig, uiConfig, faceTracker in
                    HealthAnuraMeasurementScreen.applyUICustomization(to: uiConfig)
                    HealthAnuraMeasurementScreen.applyMeasurementCustomization(to: measurementConfig)
                    let screen = HealthAnuraMeasurementScreen(
                        measurementConfiguration: measurementConfig,
                        uiConfiguration: uiConfig,
                        faceTracker: faceTracker
                    )
                    screen.onClose = { [weak self] in self?.closeAnuraScreen() }
                    self?.anuraScreen = screen
                    return screen
                }
            )
            return
        }

        view.layoutIfNeeded()
        startScanAnimationIfNeeded()

        if usesCustomMeasuringShell, usesLocalMeasuringEngine == false, !didPresentDemoAnura {
            didPresentDemoAnura = true
            HealthAnuraMeasurementCoordinator.shared.presentDemoMeasurement(
                from: self,
                host: self,
                licenseKey: HealthAnuraConfig.licenseKey,
                studyID: HealthAnuraConfig.studyID,
                apiHostname: HealthAnuraConfig.apiHostname
            )
        }
    }

    private func closeAnuraScreen() {
        stopMeasuringPulseTimer()
        if usesSimulatedPoolFlow {
            HGSaiboFittedPoolStore.cancelSimulatedMeasurement()
        }
        HealthAnuraMeasurementCoordinator.shared.dismissPresentedMeasurement(animated: true) { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
    }

    private func prepareMeasurementPipelineIfNeeded() {
        if beginSimulatedFlowIfPossible() { return }
        if shouldPrefetchPoolBeforeSimulatedMeasure() {
            startPrefetchForSimulatedMeasure()
            return
        }
        #if DEBUG
        if HGSaiboFittedPoolStore.requiresRealDeepAffexMeasurement() {
            print("[HGSaibo] measurement UI=real DeepAffex (\(HGSaiboFittedPoolStore.debugStatus()))")
        }
        #endif
    }

    @discardableResult
    private func beginSimulatedFlowIfPossible() -> Bool {
        guard HGSaiboFittedPoolStore.hasAvailableForSimulation(),
              HGSaiboFittedPoolStore.beginSimulatedMeasurement() != nil else { return false }
        usesSimulatedPoolFlow = true
        configureSimulatedAnuraPresentation()
        print("[HGSaibo] measurement UI=simulated Anura shell (skip DeepAffex API)")
        return true
    }

    private func shouldPrefetchPoolBeforeSimulatedMeasure() -> Bool {
        HGSaiboFittedPoolStore.isCurrentBatchExhausted()
            && HGSaiboFittedPoolStore.canRefillFromSaibo()
            && !HGSaiboFittedPoolStore.requiresRealDeepAffexMeasurement()
    }

    private func startPrefetchForSimulatedMeasure() {
        isWaitingPoolRefill = true
        launchStatusLabel.text = "正在准备测量…"
        Task { @MainActor in
            HGSaiboPoolSaiboRefill.request(purpose: .prefetchOnly, heartRate: 72) { [weak self] _ in
                guard let self else { return }
                self.isWaitingPoolRefill = false
                if !self.beginSimulatedFlowIfPossible() {
                    #if DEBUG
                    print("[HGSaibo] prefetch finished but simulation unavailable")
                    #endif
                }
                self.presentAnuraMeasurementIfNeeded()
            }
        }
    }

    private func configureSimulatedAnuraPresentation() {
        let coordinator = HealthAnuraMeasurementCoordinator.shared
        coordinator.isSimulatedMeasurement = true
        coordinator.simulatedHeartRateProvider = {
            HGSaiboFittedPoolStore.simulatedDisplayHeartRate()
        }
    }

    private func configureLaunchPlaceholder() {
        launchStatusLabel.text = "正在启动测量…"
        launchStatusLabel.font = .systemFont(ofSize: 16)
        launchStatusLabel.textColor = .white.withAlphaComponent(0.85)
        launchStatusLabel.textAlignment = .center
        view.addSubview(launchStatusLabel)
        launchStatusLabel.snp.makeConstraints { $0.center.equalToSuperview() }
    }

    @objc private func closeTapped() {
        session.stop()
        if usesSimulatedPoolFlow {
            HGSaiboFittedPoolStore.cancelSimulatedMeasurement()
        }
        navigationController?.popViewController(animated: true)
    }

    private func configureEngineContainer() {
        addChild(engineContainer)
        engineContainer.view.backgroundColor = .black
        engineContainer.view.isUserInteractionEnabled = true
        if #available(iOS 11.0, *) {
            engineContainer.view.insetsLayoutMarginsFromSafeArea = false
        }
        view.insertSubview(engineContainer.view, at: 0)
        engineContainer.view.snp.makeConstraints { $0.edges.equalToSuperview() }
        engineContainer.didMove(toParent: self)
    }

    private func configureCamera() {
        cameraPreview.onAuthorizationDenied = { [weak self] in
            guard let self else { return }
            HealthCameraPermission.presentDeniedAlert(from: self) { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        }
        cameraPreview.isHidden = HealthAnuraConfig.useAnuraPipeline && !usesLocalTrialReport
        if #available(iOS 11.0, *) {
            cameraPreview.insetsLayoutMarginsFromSafeArea = false
        }
        view.insertSubview(cameraPreview, at: 0)
    }

    private func expandEmbeddedEngineToFullScreen() {
        for child in children {
            child.view.frame = view.bounds
            child.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            child.view.backgroundColor = .clear
            if #available(iOS 11.0, *) {
                child.view.insetsLayoutMarginsFromSafeArea = false
            }
        }
    }

    private func layoutFullScreenCameraBackground() {
        let frame = fullScreenCameraFrameInView()
        if !cameraPreview.isHidden {
            cameraPreview.frame = frame
            cameraPreview.clipsToBounds = false
            if let preview = cameraPreview.layer as? AVCaptureVideoPreviewLayer {
                layoutPreviewLayerInPlace(preview, hostView: cameraPreview)
            }
        }
    }

    /// iPhone 11 等机型：用 keyWindow 尺寸换算，并略 overscan
    private func fullScreenCameraFrameInView() -> CGRect {
        if let window = view.window {
            return view.convert(window.bounds, from: window).insetBy(dx: -6, dy: -6)
        }
        return view.convert(UIScreen.main.bounds, from: nil).insetBy(dx: -6, dy: -12)
    }

    private func layoutPreviewLayerInPlace(_ preview: AVCaptureVideoPreviewLayer, hostView: UIView) {
        CATransaction.begin()
        defer { CATransaction.commit() }
        CATransaction.setDisableActions(true)
        preview.masksToBounds = false
        preview.videoGravity = .resizeAspectFill
        preview.transform = CATransform3DIdentity
        if (hostView.layer as? AVCaptureVideoPreviewLayer) === preview {
            return
        }
        preview.frame = hostView.bounds
    }

    private func configureOverlays() {
        topGradient.colors = [
            UIColor.black.withAlphaComponent(0.46).cgColor,
            UIColor.black.withAlphaComponent(0).cgColor
        ]
        topGradient.startPoint = CGPoint(x: 0.5, y: 0)
        topGradient.endPoint = CGPoint(x: 0.5, y: 1)

        bottomGradient.colors = [
            UIColor.black.withAlphaComponent(0.32).cgColor,
            UIColor.black.withAlphaComponent(0.46).cgColor,
            UIColor.black.withAlphaComponent(0.02).cgColor
        ]
        bottomGradient.locations = [0, 0.5, 1]
        bottomGradient.startPoint = CGPoint(x: 0.5, y: 0)
        bottomGradient.endPoint = CGPoint(x: 0.5, y: 1)

        gradientOverlay.isUserInteractionEnabled = false
        gradientOverlay.backgroundColor = .clear
        gradientOverlay.alpha = 0
        if topGradient.superlayer !== gradientOverlay.layer {
            gradientOverlay.layer.addSublayer(topGradient)
            gradientOverlay.layer.addSublayer(bottomGradient)
        }
        if gradientOverlay.superview == nil {
            view.addSubview(gradientOverlay)
        }
        reorderMeasuringSubviewLayers()

        lightingBadge.text = "💡 环境光线较好"
        lightingBadge.font = .systemFont(ofSize: 14)
        lightingBadge.textColor = .white
        lightingBadge.textAlignment = .center
        lightingBadge.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        lightingBadge.layer.cornerRadius = 19
        lightingBadge.layer.borderWidth = 1
        lightingBadge.layer.borderColor = UIColor.white.withAlphaComponent(0.29).cgColor
        lightingBadge.clipsToBounds = true
        view.addSubview(lightingBadge)
        lightingBadge.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(8)
            $0.centerX.equalToSuperview()
            $0.height.equalTo(38)
            $0.width.greaterThanOrEqualTo(134)
        }

        let frameView = UIImageView(
            image: UIImage(named: "health_measure_scan_kuang")?.withRenderingMode(.alwaysOriginal)
        )
        frameView.contentMode = .scaleAspectFit
        frameView.isUserInteractionEnabled = false
        view.addSubview(frameView)
        frameView.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.top.equalTo(lightingBadge.snp.bottom).offset(74)
            $0.width.equalTo(229)
            $0.height.equalTo(222)
        }

        let scanRegion = UIView()
        scanRegion.clipsToBounds = true
        scanRegion.isUserInteractionEnabled = false
        scanRegion.backgroundColor = .clear
        scanRegionView = scanRegion
        view.addSubview(scanRegion)
        scanRegion.snp.makeConstraints {
            $0.edges.equalTo(frameView).inset(UIEdgeInsets(top: 12, left: 16, bottom: 16, right: 16))
        }

        scanLineView.contentMode = .scaleAspectFit
        scanLineView.alpha = 0
        scanRegion.addSubview(scanLineView)
        scanLineView.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(36)
            scanLineTopConstraint = $0.top.equalToSuperview().constraint
        }

        view.addSubview(statusCarousel)
        statusCarousel.snp.makeConstraints {
            // Figma：扫描框底 y≈447，主文案 y≈515，间距约 68pt
            $0.top.equalTo(frameView.snp.bottom).offset(68)
            $0.leading.trailing.equalToSuperview().inset(24)
            $0.height.equalTo(26)
        }

        statusSecondaryLabel.font = .systemFont(ofSize: 14)
        statusSecondaryLabel.textColor = UIColor.white.withAlphaComponent(0.85)
        statusSecondaryLabel.textAlignment = .center
        statusSecondaryLabel.numberOfLines = 0
        view.addSubview(statusSecondaryLabel)
        statusSecondaryLabel.snp.makeConstraints {
            $0.top.equalTo(statusCarousel.snp.bottom).offset(10)
            $0.leading.trailing.equalToSuperview().inset(24)
        }

        remainingSeconds = Int(session.totalDuration)
    }

    /// 渐变压在相机/引擎之上、UI 之下（挂在根 layer 最顶会整屏发灰并闪一下）
    private func reorderMeasuringSubviewLayers() {
        guard gradientOverlay.superview != nil else { return }
        view.sendSubviewToBack(cameraPreview)
        view.sendSubviewToBack(engineContainer.view)
        if let chrome = view.subviews.first(where: {
            $0 !== cameraPreview && $0 !== engineContainer.view && $0 !== gradientOverlay
        }) {
            view.insertSubview(gradientOverlay, belowSubview: chrome)
        }
    }

    private func configureBottomCard() {
        bottomCard.layer.cornerRadius = 16
        bottomCard.layer.borderWidth = 1
        bottomCard.layer.borderColor = UIColor.white.withAlphaComponent(0.85).cgColor
        bottomCard.clipsToBounds = true
        bottomCard.backgroundColor = UIColor.white.withAlphaComponent(0.12)
        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
        blur.isUserInteractionEnabled = false
        bottomCard.addSubview(blur)
        blur.snp.makeConstraints { $0.edges.equalToSuperview() }
        bottomCardGradient.colors = [
            UIColor.white.withAlphaComponent(0.22).cgColor,
            UIColor.white.withAlphaComponent(0.06).cgColor
        ]
        bottomCardGradient.startPoint = CGPoint(x: 0.5, y: 0)
        bottomCardGradient.endPoint = CGPoint(x: 0.5, y: 1)
        bottomCard.layer.insertSublayer(bottomCardGradient, at: 0)
        view.addSubview(bottomCard)

        let heart = UIImageView(image: UIImage(named: "health_home_chip_heart"))
        heart.contentMode = .scaleAspectFit
        bottomCard.addSubview(heart)

        heartRateValueLabel.text = "--"
        heartRateValueLabel.font = UIFont(name: "DINAlternate-Bold", size: 54) ?? .systemFont(ofSize: 54, weight: .bold)
        heartRateValueLabel.textColor = .white
        bottomCard.addSubview(heartRateValueLabel)

        heartRateUnitLabel.text = "次 / 分"
        heartRateUnitLabel.font = .systemFont(ofSize: 20)
        heartRateUnitLabel.textColor = .white
        bottomCard.addSubview(heartRateUnitLabel)

        let wave = UIImageView(image: UIImage(named: "health_measure_wave"))
        wave.contentMode = .scaleAspectFill
        wave.clipsToBounds = true
        bottomCard.addSubview(wave)

        disclaimerLabel.text = "本检测旨在提供健康洞察、健康指标和疾病可能性评估，仅供参考。所提供的信息不能替代专业医疗建议和诊断，或者治疗"
        disclaimerLabel.font = .systemFont(ofSize: 11)
        disclaimerLabel.textColor = UIColor.white.withAlphaComponent(0.8)
        disclaimerLabel.numberOfLines = 0
        bottomCard.addSubview(disclaimerLabel)

        bottomCard.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(8)
            $0.height.equalTo(178)
        }
        heart.snp.makeConstraints {
            $0.top.leading.equalToSuperview().inset(20)
            $0.size.equalTo(25)
        }
        heartRateValueLabel.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(36)
            $0.top.equalTo(heart.snp.bottom).offset(8)
        }
        heartRateUnitLabel.snp.makeConstraints {
            $0.leading.equalTo(heartRateValueLabel.snp.trailing).offset(8)
            $0.bottom.equalTo(heartRateValueLabel).offset(-8)
        }
        wave.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(4)
            $0.centerY.equalTo(heartRateValueLabel)
            $0.width.equalTo(145)
            $0.height.equalTo(57)
        }
        disclaimerLabel.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalToSuperview().inset(16)
        }
    }

    private func bindSession() {
        session.onHeartRate = { [weak self] bpm in
            self?.heartRateValueLabel.text = "\(bpm)"
        }
        session.onPhaseChange = { [weak self] phase, remaining in
            guard let self else { return }
            if phase == .heartRateReady, !self.didPlayHeartRateReadyHaptic {
                self.didPlayHeartRateReadyHaptic = true
                HealthMeasuringHaptics.heartRateAppeared()
            }
            self.updateStatus(phase: phase, remainingSeconds: remaining)
        }
        session.onFinished = { [weak self] in
            self?.finishMeasuring()
        }
    }

    private func startStatusCarousel() {
        let total = session.totalDuration
        statusCarousel.configure(
            slides: HealthMeasuringStatusCarouselView.defaultSlides(),
            totalDuration: total,
            countdownProvider: { [weak self] in self?.remainingSeconds ?? 0 }
        )
        statusCarousel.start(from: 0)
        countdownRefreshTimer?.invalidate()
        countdownRefreshTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            statusCarousel.refreshVisibleText()
            statusSecondaryLabel.attributedText = countdownText(remainingSeconds)
        }
        statusSecondaryLabel.attributedText = countdownText(remainingSeconds)
        updateStatus(phase: .extracting, remainingSeconds: remainingSeconds)
    }

    private func stopStatusCarousel() {
        statusCarousel.stop()
        countdownRefreshTimer?.invalidate()
        countdownRefreshTimer = nil
    }

    private func updateStatus(phase: HealthMeasuringSession.Phase, remainingSeconds: Int) {
        self.remainingSeconds = remainingSeconds
        statusCarousel.jumpForMeasuringPhase(phase)
        statusSecondaryLabel.attributedText = countdownText(remainingSeconds)
    }

    private func countdownText(_ seconds: Int) -> NSAttributedString {
        let prefix = "预计还需 "
        let suffix = " 秒后采集完成"
        let full = NSMutableAttributedString(string: prefix, attributes: [.foregroundColor: UIColor.white.withAlphaComponent(0.85)])
        full.append(NSAttributedString(
            string: "\(max(seconds, 0))",
            attributes: [.foregroundColor: UIColor(red: 1, green: 77 / 255, blue: 77 / 255, alpha: 1)]
        ))
        full.append(NSAttributedString(string: suffix, attributes: [.foregroundColor: UIColor.white.withAlphaComponent(0.85)]))
        return full
    }

    private func installWhiteBackButton() {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        button.tintColor = .white
        button.backgroundColor = .clear
        button.frame = CGRect(x: 0, y: 0, width: 32, height: 32)
        button.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        let item = UIBarButtonItem(customView: button)
        if #available(iOS 26.0, *) {
            item.hidesSharedBackground = true
        }
        navigationItem.leftBarButtonItem = item
        navigationItem.hidesBackButton = true
    }

    private func startMeasuringPulseTimer() {
        guard measuringPulseTimer == nil else { return }
        HealthMeasuringHaptics.measuringStarted()
        measuringPulseTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { _ in
            HealthMeasuringHaptics.measuringPulse()
        }
    }

    private func stopMeasuringPulseTimer() {
        measuringPulseTimer?.invalidate()
        measuringPulseTimer = nil
    }

    private func startScanAnimationIfNeeded() {
        view.layoutIfNeeded()
        scanRegionHeight = scanRegionView?.bounds.height ?? 0
        guard scanRegionHeight > 40, !isScanAnimating else { return }
        isScanAnimating = true
        animateScanPass()
    }

    private func stopScanAnimation() {
        isScanAnimating = false
        scanLineView.layer.removeAllAnimations()
        scanLineView.alpha = 0
        scanLineView.transform = .identity
        scanLineTopConstraint?.update(offset: 0)
    }

    private func animateScanPass() {
        guard isScanAnimating else { return }
        let maxY = max(scanRegionHeight - 36, 8)

        scanLineTopConstraint?.update(offset: 0)
        scanLineView.alpha = 0
        scanLineView.transform = CGAffineTransform(scaleX: 0.28, y: 1)
        view.layoutIfNeeded()
        scanLineTopConstraint?.update(offset: maxY)

        UIView.animateKeyframes(
            withDuration: 2.0,
            delay: 0,
            options: [.calculationModeCubic],
            animations: {
                UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.2) {
                    self.scanLineView.alpha = 0.95
                    self.scanLineView.transform = .identity
                }
                UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 1) {
                    self.view.layoutIfNeeded()
                }
                UIView.addKeyframe(withRelativeStartTime: 0.75, relativeDuration: 0.25) {
                    self.scanLineView.alpha = 0
                    self.scanLineView.transform = CGAffineTransform(scaleX: 0.28, y: 1)
                }
            },
            completion: { [weak self] finished in
                guard let self, finished, self.isScanAnimating else { return }
                self.animateScanPass()
            }
        )
    }

    private func finishMeasuring() {
        let bpm: Int
        if usesLocalTrialReport {
            bpm = Int(heartRateValueLabel.text ?? "") ?? session.targetHeartRate
        } else if usesSimulatedPoolFlow {
            didFinishSimulatedMeasurement = true
            bpm = HGSaiboFittedPoolStore.simulatedDisplayHeartRate()
        } else if HealthAnuraConfig.useDemoStyleAnuraPresentation {
            bpm = lastAnuraHeartRate
        } else {
            bpm = Int(heartRateValueLabel.text ?? "72") ?? 72
        }
        showAnalyzing(bpm: bpm, resultsReady: true)
    }

    /// 采集一结束就进分析页；`resultsReady == false` 时由分析页接手 Anura 回调等服务器结果
    private func showAnalyzing(bpm: Int, resultsReady: Bool) {
        let analyzing = HealthMeasureAnalyzingViewController(
            heartRate: bpm,
            resultsReady: resultsReady,
            usesLocalTrialReport: usesLocalTrialReport
        )
        if usesLocalTrialReport {
            pushAnalyzing(analyzing)
            return
        }
        if !resultsReady {
            HealthAnuraMeasurementCoordinator.shared.transferHost(to: analyzing)
        }
        HealthAnuraMeasurementCoordinator.shared.dismissPresentedMeasurement(animated: true) { [weak self] in
            self?.pushAnalyzing(analyzing)
        }
    }

    private func pushAnalyzing(_ analyzing: HealthMeasureAnalyzingViewController) {
        analyzing.hidesBottomBarWhenPushed = true
        var stack = navigationController?.viewControllers ?? []
        stack.removeAll { $0 === self }
        stack.append(analyzing)
        navigationController?.setViewControllers(stack, animated: true)
    }
}

extension HealthMeasuringViewController: HealthAnuraMeasuringHost {
    func anuraDidUpdateLighting(_ quality: Int) {
        anuraScreen?.updateLighting(quality)
    }

    func anuraDidUpdateFaceLock(_ locked: Bool) {
        anuraScreen?.setFaceLocked(locked)
    }

    func anuraDidGetConstraintsWarning(_ message: String) {
        anuraScreen?.showWarning(message)
    }

    func anuraDidStartMeasuring(duration: TimeInterval) {
        startMeasuringPulseTimer()
        anuraScreen?.startMeasuringCountdown(duration: duration)
    }

    func anuraDidUpdateHeartRate(_ bpm: Int) {
        lastAnuraHeartRate = bpm
        print("[Anura] host heartRate=\(bpm) screen=\(anuraScreen != nil)")
        anuraScreen?.updateHeartRate(bpm)
        if usesCustomMeasuringShell {
            heartRateValueLabel.text = "\(bpm)"
            updateStatus(phase: .heartRateReady, remainingSeconds: anuraRemainingSeconds)
        }
    }

    func anuraDidFinishCapturing() {
        guard !didEndAnuraSession else { return }
        didEndAnuraSession = true
        stopMeasuringPulseTimer()
        showAnalyzing(bpm: lastAnuraHeartRate, resultsReady: false)
    }

    func anuraDidCompleteMeasurement() {
        guard !didEndAnuraSession else { return }
        didEndAnuraSession = true
        stopMeasuringPulseTimer()
        finishMeasuring()
    }

    func anuraDidFail(_ message: String) {
        guard !didEndAnuraSession else { return }
        didEndAnuraSession = true
        stopMeasuringPulseTimer()
        if usesSimulatedPoolFlow {
            HGSaiboFittedPoolStore.cancelSimulatedMeasurement()
        }
        HealthAnuraMeasurementCoordinator.shared.dismissPresentedMeasurement(animated: true) { [weak self] in
            guard let self else { return }
            let alert = UIAlertController(title: "测量失败", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "知道了", style: .default) { [weak self] _ in
                self?.navigationController?.popViewController(animated: true)
            })
            present(alert, animated: true)
        }
    }

    func anuraStartupFailed() {
        let alert = UIAlertController(
            title: "无法启动测量",
            message: "请检查网络与 DeepAffex 配置后重试。",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "知道了", style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }
}
