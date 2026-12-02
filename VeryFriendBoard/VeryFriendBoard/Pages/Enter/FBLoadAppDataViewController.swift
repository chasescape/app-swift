//
//  FBLoadAppDataViewController.swift
//  VeryFriendBoard
//
//  Created by xmiles on 23/7/2026.
//

import AVFoundation
import BoardEntryiOS
import BoardUIKit
import BoardKeyMainKit
import BoardCoreKit
import OSLog
import SnapKit
import UIKit
import VeryFriendlyBoardBaseSDK

final class FBLoadAppDataViewController: UIViewController {

    static let didCompleteKey = /* FBLoadAppDataViewController.didComplete */ "Edl+CLhmMhCu4MMuKf88oiRpReHsqVAs43jXBeHYd5Dcu5ugdl+Rs4CEQWm/2Oi3".qr_decrypt()

    var onCompletion: (() -> Void)?

    private let backgroundView: UIView = {
        let view = UIView()
        view.clipsToBounds = true
        view.backgroundColor = UIColor.hex(/* #DADEFF */ "Fo7XQNEm5kElkaFtMnm7eQ==".qr_decrypt())
        return view
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = /* 正在初始化键盘... */ "6+1/6QAjDowfCKaa39WUQXXY9erFr5hONTaHFvQcRt8=".qr_decrypt()
        label.textColor = UIColor.hex(/* #333333 */ "DvnCHMstzPPyXwh3LfjI6Q==".qr_decrypt())
        label.textAlignment = .center
        label.font = .systemFont(ofSize: adapt(18), weight: .medium)
        return label
    }()

    private let progressTrackView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.78)
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.white.cgColor
        view.clipsToBounds = true
        return view
    }()

    private let progressFillView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.hex(/* #6B82FF */ "cCutFTkqCaUpxCUDDmf41A==".qr_decrypt())
        return view
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = /* 很快就好，请耐心等候 */ "lBmWVaNzc94qqQQo82zEY0DS67hvWXGz+aShSCgAq08=".qr_decrypt()
        label.textColor = UIColor.hex(/* #666666 */ "+0mlEejlbLy4uWY1tB6PSg==".qr_decrypt())
        label.textAlignment = .center
        label.font = .systemFont(ofSize: adapt(16), weight: .regular)
        return label
    }()

    private let retryButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(/* 重新初始化 */ "z5p5otWtZr0Eeh4DOdFNDQ==".qr_decrypt(), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adapt(16), weight: .medium)
        button.backgroundColor = UIColor.hex(/* #5B7CFF */ "Gr82vEMGbvLHt97ifGK2Gg==".qr_decrypt())
        button.layer.cornerRadius = adapt(22)
        button.isHidden = true
        return button
    }()

    private var player: AVQueuePlayer?
    private var playerLooper: AVPlayerLooper?
    private var playerLayer: AVPlayerLayer?
    private var hasStartedLoading = false
    private var progressWidthConstraint: Constraint?
    private var displayedProgress: CGFloat = 0
    private var progressAnimationTask: Task<Void, Never>?
    private var pageShownAt: Date?
    private var hasTrackedPageDuration = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupVideoPlayer()
        retryButton.addTarget(self, action: #selector(handleRetryTap), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if pageShownAt == nil {
            pageShownAt = Date()
        }
        player?.play()
        startLoadingIfNeeded()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        trackInitPageIfNeeded()
        progressAnimationTask?.cancel()
        player?.pause()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = backgroundView.bounds
        progressTrackView.layer.cornerRadius = progressTrackView.bounds.height / 2
        progressFillView.layer.cornerRadius = progressFillView.bounds.height / 2
    }

    private func setupUI() {
        view.backgroundColor = UIColor.hex(/* #DADEFF */ "Fo7XQNEm5kElkaFtMnm7eQ==".qr_decrypt())

        view.addSubview(backgroundView)
        view.addSubview(titleLabel)
        view.addSubview(progressTrackView)
        progressTrackView.addSubview(progressFillView)
        view.addSubview(subtitleLabel)
        view.addSubview(retryButton)

        backgroundView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        titleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(adapt(383))
        }

        progressTrackView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(adapt(32))
            make.top.equalToSuperview().offset(adapt(685))
            make.height.equalTo(adapt(14))
        }

        progressFillView.snp.makeConstraints { make in
            make.left.top.bottom.equalToSuperview()
            progressWidthConstraint = make.width.equalTo(0).constraint
        }

        subtitleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(progressTrackView.snp.bottom).offset(adapt(16))
        }

        retryButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(subtitleLabel.snp.bottom).offset(adapt(24))
            make.width.equalTo(adapt(160))
            make.height.equalTo(adapt(44))
        }
    }

    private func setupVideoPlayer() {
        guard let url = Bundle.main.url(forResource: /* loadAppData */ "yJkZBS8MsCA/+/3e0UmSFg==".qr_decrypt(), withExtension: /* mp4 */ "7pryOSB93JfK+mD0qoZfrg==".qr_decrypt()) else {
            return
        }

        let item = AVPlayerItem(url: url)
        let queuePlayer = AVQueuePlayer(playerItem: item)
        queuePlayer.isMuted = true
        queuePlayer.actionAtItemEnd = .none

        let layer = AVPlayerLayer(player: queuePlayer)
        layer.videoGravity = .resizeAspectFill
        backgroundView.layer.addSublayer(layer)

        player = queuePlayer
        playerLayer = layer
        playerLooper = AVPlayerLooper(player: queuePlayer, templateItem: item)
    }

    private func startLoadingIfNeeded() {
        guard !hasStartedLoading else { return }
        hasStartedLoading = true
        retryButton.isHidden = true
        runInitializationFlow()
    }

    @objc
    private func handleRetryTap() {
        hasStartedLoading = false
        startLoadingIfNeeded()
    }

    private func trackInitPageIfNeeded() {
        guard !hasTrackedPageDuration, let pageShownAt else { return }
        hasTrackedPageDuration = true
        let stayDuration = max(0, Int(Date().timeIntervalSince(pageShownAt)))
        BuryUploadUtil.keyboardPermissionGuideActivity(
            activityState: "初始化键盘页-展示",
            objectString1: String(stayDuration)
        )
    }

    private func runInitializationFlow() {
        updateProgress(0.06, animated: false)
        titleLabel.text = /* 正在初始化键盘... */ "6+1/6QAjDowfCKaa39WUQXXY9erFr5hONTaHFvQcRt8=".qr_decrypt()
        subtitleLabel.text = /* 很快就好，请耐心等候 */ "lBmWVaNzc94qqQQo82zEY0DS67hvWXGz+aShSCgAq08=".qr_decrypt()
        startProgressAnimation(to: 0.68)

        Task { [weak self] in
            guard let self else { return }

            do {
                try await self.initializeInputMethod()
                await self.updateLoadingState(title: /* 正在切换中文 9 键... */ "ejnCoy+dGA9eS/EO60iqooQJD5oFFoOQo9iDj4CTG+Y=".qr_decrypt(), progress: 0.72)
                self.startProgressAnimation(to: 0.88)
                try self.setupChineseNineGrid()
                await self.finishSuccessfully()
            } catch {
                await self.finishWithError(error)
            }
        }
    }

    private func initializeInputMethod() async throws {
        UserDefaults.standard.isFirstRunning = true
        try await HamsterBoardApThingspDependencyContainer.shared.settingsViewModel.loadAppData()
    }

    private func setupChineseNineGrid() throws {
        let rimeContext = HamsterBoardApThingspDependencyContainer.shared.rimeContext
        let t9Schema = rimeContext.schemas.first(where: { $0.schemaId == /* t9 */ "0yBV0fYzjTEn/o7Rsr5xPA==".qr_decrypt() })
            ?? BoarRimeTargetSchema(schemaId: /* t9 */ "0yBV0fYzjTEn/o7Rsr5xPA==".qr_decrypt(), schemaName: /* 中文九键 */ "OsvqIO862JfuT7xdmzWTpA==".qr_decrypt())

        
        rimeContext.selectSchemas = [t9Schema]
        rimeContext.currentSchema = t9Schema

        UserDefaults.hamster.selectSchemas = [t9Schema]
        UserDefaults.hamster.currentSchema = t9Schema

        var configuration = HamsterBoardApThingspDependencyContainer.shared.configuration
        try rimeContext.deployment(configuration: &configuration)
        HamsterBoardApThingspDependencyContainer.shared.configuration = configuration

        let nineGridType = KeyboardType.chineseNineGrid
        HamsterBoardApThingspDependencyContainer.shared.configuration.keyboard?.useKeyboardType = nineGridType.yamlString
        HamsterBoardApThingspDependencyContainer.shared.applicationConfiguration.keyboard?.useKeyboardType = nineGridType.yamlString
    }

    @MainActor
    private func updateLoadingState(title: String, progress: CGFloat) {
        progressAnimationTask?.cancel()
        titleLabel.text = title
        updateProgress(progress, animated: true)
    }

    @MainActor
    private func finishSuccessfully() {
        progressAnimationTask?.cancel()
        titleLabel.text = /* 键盘初始化完成 */ "OPsPv0aAINoIF2VEX+Bl07Qd9eq8OzDt9m72HR+l/iQ=".qr_decrypt()
        subtitleLabel.text = /* 正在进入好用键盘 */ "+HSRXA0+wZM6aUnsZW/dBc1O135OJ78H5zx1oS71/q0=".qr_decrypt()
        updateProgress(1, animated: true)
        UserDefaults.standard.set(true, forKey: Self.didCompleteKey)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
            self?.onCompletion?()
        }
    }

    @MainActor
    private func finishWithError(_ error: Error) {
        progressAnimationTask?.cancel()
        Logger.statistics.error("load app data error: \(error)")
        titleLabel.text = /* 初始化失败 */ "VcuT5zaAn7YUzOqy8i/IsQ==".qr_decrypt()
        subtitleLabel.text = error.localizedDescription
        updateProgress(0.12, animated: true)
        retryButton.isHidden = false
        hasStartedLoading = false
    }

    private func startProgressAnimation(to targetProgress: CGFloat) {
        progressAnimationTask?.cancel()

        progressAnimationTask = Task { @MainActor [weak self] in
            guard let self else { return }
            let target = max(0, min(1, targetProgress))

            while !Task.isCancelled && self.displayedProgress < target {
                let remaining = target - self.displayedProgress
                let step = min(max(remaining * 0.12, 0.008), 0.025)
                self.updateProgress(min(target, self.displayedProgress + step), animated: true)

                try? await Task.sleep(nanoseconds: 120_000_000)
            }
        }
    }

    private func updateProgress(_ progress: CGFloat, animated: Bool) {
        let clampedProgress = max(0, min(1, progress))
        displayedProgress = clampedProgress
        let trackWidth = UIScreen.main.bounds.width - adapt(64)
        progressWidthConstraint?.update(offset: trackWidth * clampedProgress)

        let animations = {
            self.view.layoutIfNeeded()
        }

        if animated {
            UIView.animate(withDuration: 0.35, delay: 0, options: [.curveEaseInOut], animations: animations)
        } else {
            animations()
        }
    }
}
