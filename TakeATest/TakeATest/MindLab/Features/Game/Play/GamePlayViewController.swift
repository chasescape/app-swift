//
//  GamePlayViewController.swift
//  MindLab
//

import UIKit
import Combine
import SnapKit

final class GamePlayViewController: BaseViewController, UIGestureRecognizerDelegate {
    var onFinished: ((GameResult) -> Void)?
    var onExit: (() -> Void)?

    enum Stage {
        case countdown
        case trackingVideo
        case memoryPreview
        case playing
        case feedback(GameLevelResult)
    }

    let viewModel: GamePlayViewModel
    var cancellables = Set<AnyCancellable>()
    var timer: Timer?
    var countdownTimer: Timer?
    var pausedCountdownRemaining: TimeInterval?
    var pausedGameTimerRemaining: TimeInterval?
    var countdownRingView: CountdownRingView?
    var levelStartDate: Date?
    var stage: Stage = .countdown
    var selectedMemoryIndexes = Set<Int>()
    var selectedChoiceId: String?
    var pathMemorySelectedIds = Set<String>()
    var pathMemoryOptionButtons: [UIButton] = []
    weak var pathMemorySubmitButton: UIButton?
    weak var pathMemorySelectionHintLabel: UILabel?
    var selectedTrackingIds = Set<String>()
    var trackingMediaView: GameMediaView?
    weak var trackingInstructionLabel: UILabel?
    var nextSchulteNumber = 1
    var schulteMistakes = 0
    var stroopIndex = 0
    var stroopMistakes = 0
    var stroopRemainingSeconds = 0
    var stroopTotalSeconds = 0
    weak var stroopTimerLabel: UILabel?
    weak var stroopProgressView: UIProgressView?
    weak var stroopDisplayLabel: UILabel?
    var stroopAnswerFields: [UITextField] = []
    let stroopLetterSequence = Array("MMOMMMOOMMOMMMOOMMOO")
    var stroopRotationValues: [String] = []
    var stroopRotationIndex = 0
    var stroopRotationSecondsPerValue = 0
    let speechRecordingService = SpeechRecordingService()
    var stroopTranscript = ""
    var stroopExpectedSpeech = ""
    var foundDifferences = Set<Int>()
    var spotDifferenceTargetCount = 0

    let backgroundView = MindGameBackgroundView()
    let topBar = UIView()
    let backButton = BackButton(type: .system)
    let levelLabel = OutlinedLabel()
    let scrollView = UIScrollView()
    let contentStack = UIStackView()
    let bottomButton = UIButton(type: .system)
    let replayButton = UIButton(type: .system)
    let recordingStatusView = UIStackView()
    let recordingStatusLabel = UILabel()

    init(viewModel: GamePlayViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = false
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if isMovingFromParent || isBeingDismissed {
            invalidateTimers()
            trackingMediaView?.stop()
            speechRecordingService.stopImmediately()
        }
    }

    override func setupUI() {
        view.backgroundColor = GameStyle.style(for: viewModel.game).color

        view.addSubview(backgroundView)
        backgroundView.apply(game: viewModel.game)
        backgroundView.snp.makeConstraints { $0.edges.equalToSuperview() }

        configureTopBar()
        configureScrollView()
        configureBottomButton()
    }

    override func bindViewModel() {
        viewModel.$currentLevelIndex
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.beginLevel() }
            .store(in: &cancellables)

        viewModel.$isFinished
            .receive(on: DispatchQueue.main)
            .filter { $0 }
            .sink { [weak self] _ in self?.finishGame() }
            .store(in: &cancellables)

        viewModel.start()
    }

    var level: GameLevelDTO { viewModel.currentLevel }

    func configureTopBar() {
        view.addSubview(topBar)
        topBar.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            make.left.equalToSuperview().offset(16)
            make.right.equalToSuperview().inset(16)
            make.height.equalTo(44)
        }

        backButton.addTarget(self, action: #selector(didTapBack), for: .touchUpInside)
        topBar.addSubview(backButton)
        backButton.snp.makeConstraints { make in
            make.left.centerY.equalToSuperview()
            make.size.equalTo(44)
        }

        levelLabel.font = UIFont(name: "PingFangSC-Semibold", size: 18) ?? .systemFont(ofSize: 18, weight: .heavy)
        levelLabel.textColor = .white
        levelLabel.outlineColor = .black
        levelLabel.outlineWidth = 4
        levelLabel.textAlignment = .center
        topBar.addSubview(levelLabel)
        levelLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.left.greaterThanOrEqualTo(backButton.snp.right).offset(12)
        }
    }

    func configureScrollView() {
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.keyboardDismissMode = .interactive
        let dismissKeyboardTap = UITapGestureRecognizer(target: self, action: #selector(dismissAnswerKeyboard))
        dismissKeyboardTap.cancelsTouchesInView = false
        dismissKeyboardTap.delegate = self
        scrollView.addGestureRecognizer(dismissKeyboardTap)
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(topBar.snp.bottom).offset(8)
            make.left.right.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(16)
        }

        contentStack.axis = .vertical
        contentStack.alignment = .fill
        contentStack.spacing = 16
        scrollView.addSubview(contentStack)
        contentStack.snp.makeConstraints { make in
            make.edges.equalTo(scrollView.contentLayoutGuide).inset(UIEdgeInsets(top: 8, left: 16, bottom: 24, right: 16))
            make.width.equalTo(scrollView.frameLayoutGuide).offset(-32)
        }
    }

    func configureBottomButton() {
        view.addSubview(bottomButton)
        view.addSubview(replayButton)
        let recordingIcon = UIImageView(image: UIImage(systemName: "waveform"))
        recordingIcon.tintColor = .white
        recordingIcon.contentMode = .scaleAspectFit
        recordingIcon.snp.makeConstraints { $0.size.equalTo(18) }
        recordingStatusLabel.text = "正在录音中…"
        recordingStatusLabel.font = UIFont(name: "PingFangSC-Regular", size: 13) ?? .systemFont(ofSize: 13)
        recordingStatusLabel.textColor = .white
        recordingStatusView.axis = .horizontal
        recordingStatusView.alignment = .center
        recordingStatusView.spacing = 8
        recordingStatusView.addArrangedSubview(recordingIcon)
        recordingStatusView.addArrangedSubview(recordingStatusLabel)
        recordingStatusView.isHidden = true
        view.addSubview(recordingStatusView)
        recordingStatusView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(bottomButton.snp.top).offset(-12)
        }

        var config = UIButton.Configuration.filled()
        config.baseBackgroundColor = .black
        config.baseForegroundColor = .white
        config.cornerStyle = .capsule
        config.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 18, bottom: 14, trailing: 18)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var out = incoming
            out.font = .systemFont(ofSize: 16, weight: .bold)
            return out
        }
        bottomButton.configuration = config
        bottomButton.addTarget(self, action: #selector(didTapBottomButton), for: .touchUpInside)
        bottomButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(247).priority(.high)
            make.left.greaterThanOrEqualToSuperview().offset(16)
            make.right.lessThanOrEqualToSuperview().inset(16)
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(66)
            make.height.equalTo(54)
        }

        var replayConfig = config
        replayConfig.baseBackgroundColor = .white
        replayConfig.baseForegroundColor = .black
        replayConfig.title = "再来一次"
        replayButton.configuration = replayConfig
        replayButton.isHidden = true
        replayButton.addTarget(self, action: #selector(didTapReplayButton), for: .touchUpInside)
        replayButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(247).priority(.high)
            make.left.greaterThanOrEqualToSuperview().offset(16)
            make.right.lessThanOrEqualToSuperview().inset(16)
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(8)
            make.height.equalTo(54)
        }
    }

    func beginLevel() {
        invalidateTimers()
        speechRecordingService.stopImmediately()
        stroopTranscript = ""
        stroopExpectedSpeech = ""
        recordingStatusView.isHidden = true
        replayButton.isHidden = true
        bottomButton.snp.updateConstraints { $0.width.equalTo(247).priority(.high) }
        replayButton.snp.updateConstraints { $0.width.equalTo(247).priority(.high) }
        bottomButton.snp.updateConstraints { make in
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(66)
            make.height.equalTo(54)
        }
        replayButton.snp.updateConstraints { make in
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(8)
            make.height.equalTo(54)
        }
        bottomButton.configuration?.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var out = incoming
            out.font = .systemFont(ofSize: 16, weight: .bold)
            return out
        }
        replayButton.configuration?.titleTextAttributesTransformer = bottomButton.configuration?.titleTextAttributesTransformer
        selectedChoiceId = nil
        pathMemorySelectedIds.removeAll()
        pathMemoryOptionButtons.removeAll()
        pathMemorySubmitButton = nil
        pathMemorySelectionHintLabel = nil
        selectedTrackingIds.removeAll()
        trackingMediaView?.stop()
        trackingMediaView = nil
        selectedMemoryIndexes.removeAll()
        nextSchulteNumber = 1
        schulteMistakes = 0
        stroopIndex = 0
        stroopMistakes = 0
        stroopRotationValues = []
        stroopRotationIndex = 0
        stroopRotationSecondsPerValue = 0
        foundDifferences.removeAll()
        spotDifferenceTargetCount = 0
        backgroundView.apply(game: viewModel.game)
        if level.type == .pathMemory {
            showPlaying()
        } else {
            showCountdown()
        }
    }

    func showCountdown() {
        stage = .countdown
        recordingStatusView.isHidden = true
        levelLabel.isHidden = false
        selectedChoiceId = nil
        selectedTrackingIds.removeAll()
        trackingMediaView?.stop()
        trackingMediaView = nil
        bottomButton.isHidden = true
        levelLabel.text = levelTitle(for: level.level)
        setScrollBottomInset(16)
        let style = GameStyle.style(for: viewModel.game)
        let total = 3
        var remaining = total
        let ring = CountdownRingView()
        countdownRingView = ring
        ring.set(number: remaining)
        replaceContent {
            let card = WhiteCardView()
            card.layer.cornerRadius = 22
            let title = UILabel()
            title.text = "游戏准备开始啦"
            title.font = UIFont(name: "PingFangSC-Semibold", size: 18) ?? .systemFont(ofSize: 18, weight: .semibold)
            title.textColor = UIColor(hex: 0x151515)
            title.textAlignment = .center
            let hint = UILabel()
            hint.text = style.countdownHint
            hint.font = UIFont(name: "PingFangSC-Medium", size: 14) ?? .systemFont(ofSize: 14, weight: .medium)
            hint.textColor = UIColor(hex: 0x16B8FF)
            hint.textAlignment = .center
            hint.numberOfLines = 0
            let stack = UIStackView(arrangedSubviews: [ring, title, hint])
            stack.axis = .vertical
            stack.alignment = .center
            stack.spacing = 10
            stack.setCustomSpacing(20, after: ring)
            card.addSubview(stack)
            ring.snp.makeConstraints { $0.size.equalTo(128) }
            stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 78, left: 20, bottom: 78, right: 20)) }

            let wrapper = UIView()
            wrapper.addSubview(card)
            card.snp.makeConstraints { make in
                make.center.equalToSuperview()
                make.left.right.equalToSuperview()
            }
            contentStack.addArrangedSubview(wrapper)
            wrapper.snp.makeConstraints { make in
                make.height.equalTo(scrollView.frameLayoutGuide).offset(-32)
            }
        }
        ring.animateCountdown(duration: TimeInterval(total))
        countdownTimer?.invalidate()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] timer in
            guard let self else { return }
            remaining -= 1
            if remaining <= 0 {
                timer.invalidate()
                self.countdownRingView = nil
                if case .ballTracking = self.level.config {
                    self.showTrackingVideo()
                } else if case .colorBlockMemory(let config) = self.level.config {
                    self.showMemoryPreview(config)
                } else if case .schulteGrid = self.level.config {
                    self.showSchulteVideo()
                } else {
                    self.showPlaying()
                }
                return
            }
            ring.set(number: remaining)
        }
    }

    func showPlaying() {
        countdownTimer?.invalidate()
        countdownTimer = nil
        if case .colorBlockMemory(let config) = level.config {
            showMemoryPreview(config)
            return
        }
        trackingMediaView?.pause()
        stage = .playing
        levelStartDate = Date()
        levelLabel.isHidden = false
        levelLabel.text = levelTitle(for: level.level)
        setScrollBottomInset(82)
        bottomButton.isHidden = false
        bottomButton.setTitle("确定", for: .normal)
        bottomButton.configuration?.baseBackgroundColor = UIColor.black.withAlphaComponent(level.type == .colorBlockMemory ? 0.35 : 1)
        bottomButton.isEnabled = false
        if case .ballTracking(let config) = level.config {
            if let trackingInstructionLabel {
                contentStack.removeArrangedSubview(trackingInstructionLabel)
                trackingInstructionLabel.removeFromSuperview()
            }
            contentStack.addArrangedSubview(promptLabel(config.question))
            contentStack.addArrangedSubview(choiceGrid(config))
            return
        }
        replaceContent {
            switch level.config {
            case .ballTracking:
                break
            case .colorBlockMemory:
                break
            case .schulteGrid(let config):
                showSchulteGrid(config)
            case .stroop(let config):
                showStroopBoard(config)
            case .spotDifference(let config):
                showDifferenceBoard(config)
            case .pathMemory(let config):
                showPathMemory(config)
            }
        }
    }

    func showFeedback(_ result: GameLevelResult) {
        PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
            "activity_name": "思维游戏题目",
            "content_name": viewModel.game.title,
            "current_level": level.level,
            "level_result": result.wrongCount == 0 ? "回答正确" : "回答错误"
        ])
        timer?.invalidate()
        timer = nil
        speechRecordingService.stopImmediately()
        trackingMediaView?.stop()
        trackingMediaView = nil
        recordingStatusView.isHidden = true
        stage = .feedback(result)
        levelLabel.isHidden = true
        bottomButton.isHidden = false
        bottomButton.isEnabled = true
        bottomButton.configuration?.baseBackgroundColor = .black
        let isSchulte = level.type == .schulteGrid
        let actionWidth = isSchulte ? 343 : 247
        bottomButton.snp.updateConstraints { $0.width.equalTo(actionWidth).priority(.high) }
        replayButton.snp.updateConstraints { $0.width.equalTo(actionWidth).priority(.high) }
        if isSchulte {
            bottomButton.snp.updateConstraints { make in
                make.bottom.equalTo(view.safeAreaLayoutGuide).inset(78)
                make.height.equalTo(56)
            }
            replayButton.snp.updateConstraints { make in
                make.bottom.equalTo(view.safeAreaLayoutGuide).inset(10)
                make.height.equalTo(56)
            }
            let figmaButtonFont = UIConfigurationTextAttributesTransformer { incoming in
                var out = incoming
                out.font = UIFont(name: "PingFangSC-Semibold", size: 18) ?? .systemFont(ofSize: 18, weight: .semibold)
                return out
            }
            bottomButton.configuration?.titleTextAttributesTransformer = figmaButtonFont
            replayButton.configuration?.titleTextAttributesTransformer = figmaButtonFont
        }
        setScrollBottomInset(isSchulte ? 140 : 82)
        replayButton.isHidden = !isSchulte
        let successTitle = viewModel.isLastLevel ? "查看结果" : "下一关"
        bottomButton.setTitle(isSchulte ? "下一关" : (result.wrongCount == 0 ? successTitle : "重新训练"), for: .normal)
        replaceContent {
            let topSpace = UIView()
            topSpace.snp.makeConstraints { $0.height.equalTo(isSchulte ? 18 : 44) }
            contentStack.addArrangedSubview(topSpace)
            let feedback: UIView
            if level.type == .schulteGrid {
                feedback = SchulteLevelFeedbackView(
                    levelTitle: levelTitle(for: level.level),
                    elapsedSeconds: result.elapsedSeconds,
                    bestElapsedSeconds: viewModel.bestSchulteTiming(levelId: result.levelId)
                )
            } else {
                feedback = GameLevelFeedbackView(
                    gameName: viewModel.game.title,
                    levelTitle: levelTitle(for: level.level),
                    isCorrect: result.wrongCount == 0
                )
            }
            contentStack.addArrangedSubview(feedback)
        }
    }

    func submitCurrentLevel() {
        countdownTimer?.invalidate()
        countdownTimer = nil
        let elapsed = Date().timeIntervalSince(levelStartDate ?? Date())
        let result: GameLevelResult
        switch level.config {
        case .ballTracking(let config):
            let expected = config.expectedAnswerIds
            let correct = selectedTrackingIds == expected
            result = GameLevelResult(
                levelId: level.levelId,
                score: correct ? 100 : 0,
                correctCount: selectedTrackingIds.intersection(expected).count,
                wrongCount: selectedTrackingIds.symmetricDifference(expected).count,
                elapsedSeconds: elapsed,
                payload: ["selected": selectedTrackingIds.sorted().joined(separator: ",")]
            )
        case .colorBlockMemory(let config):
            let expected = Set(config.highlightIndexes + config.extraHighlightIndexes)
            let correctCount = selectedMemoryIndexes.intersection(expected).count
            let wrongCount = selectedMemoryIndexes.subtracting(expected).count + expected.subtracting(selectedMemoryIndexes).count
            result = GameLevelResult(
                levelId: level.levelId,
                score: max(0, correctCount * 20 - wrongCount * 8),
                correctCount: correctCount,
                wrongCount: wrongCount,
                elapsedSeconds: elapsed,
                payload: ["selected": selectedMemoryIndexes.sorted().map(String.init).joined(separator: ",")]
            )
        case .schulteGrid(let config):
            let completedByVideo: Bool
            if case .trackingVideo = stage { completedByVideo = true } else { completedByVideo = false }
            result = GameLevelResult(levelId: level.levelId, score: max(0, 100 - schulteMistakes * 5),
                correctCount: completedByVideo ? config.numbers.count : nextSchulteNumber - 1,
                wrongCount: schulteMistakes, elapsedSeconds: elapsed,
                payload: ["completed": "\(config.numbers.count)", "source": completedByVideo ? "video" : "grid"])
            viewModel.saveSchulteTiming(levelId: level.levelId, elapsedSeconds: elapsed)
        case .stroop(let config):
            if level.level == 10 {
                let mCount = Int(stroopAnswerFields.first?.text ?? "") ?? -1
                let oCount = Int(stroopAnswerFields.last?.text ?? "") ?? -1
                let correct = mCount == 12 && oCount == 8
                result = GameLevelResult(levelId: level.levelId, score: correct ? 100 : 0,
                    correctCount: correct ? 2 : 0, wrongCount: correct ? 0 : 1,
                    elapsedSeconds: elapsed, payload: ["M": "\(mCount)", "O": "\(oCount)"])
            } else {
                let isCorrect = !config.recordsAudio || speechMatchesExpectedAnswer()
                result = GameLevelResult(levelId: level.levelId, score: isCorrect ? 100 : 0,
                    correctCount: isCorrect ? config.items.count : 0, wrongCount: isCorrect ? 0 : 1,
                    elapsedSeconds: elapsed,
                    payload: ["transcript": stroopTranscript, "expected": stroopExpectedSpeech])
            }
        case .spotDifference:
            let remaining = max(0, spotDifferenceTargetCount - foundDifferences.count)
            result = GameLevelResult(levelId: level.levelId,
                score: remaining == 0 ? 100 : 0,
                correctCount: foundDifferences.count, wrongCount: remaining,
                elapsedSeconds: elapsed,
                payload: ["found": foundDifferences.sorted().map(String.init).joined(separator: ",")])
        case .pathMemory(let config):
            let expectedAnswers = config.expectedAnswerIds
            let submittedAnswers = config.supportsMultipleSelection
                ? pathMemorySelectedIds
                : Set([selectedChoiceId].compactMap { $0 })
            let correct = submittedAnswers == expectedAnswers
            result = GameLevelResult(levelId: level.levelId, score: correct ? 100 : 0,
                correctCount: correct ? 1 : 0, wrongCount: correct ? 0 : 1,
                elapsedSeconds: elapsed,
                payload: ["selected": submittedAnswers.sorted().joined(separator: "|")])
        }
        // 轨迹记忆以一整关为判定单位。中间环节只负责采集/展示并继续，
        // 无论是否填写或答案是否正确，都不提前展示结果。
        if level.type == .pathMemory, !viewModel.isLastStageInCurrentLevel {
            viewModel.submit(levelResult: result)
            return
        }
        showFeedback(result)
    }

    func continueAfterFeedback(_ result: GameLevelResult) {
        if result.wrongCount > 0, level.type != .schulteGrid {
            if level.type == .pathMemory {
                // 轨迹记忆任一作答环节错误，都从当前关卡的第一个环节重新测试。
                viewModel.restartCurrentLevel()
            } else {
                beginLevel()
            }
        } else {
            viewModel.submit(levelResult: result)
        }
    }

    func finishGame() {
        invalidateTimers()
        do {
            onFinished?(try viewModel.makeResult())
        } catch {
            showError(title: "保存失败", message: error.localizedDescription)
        }
    }

    func setScrollBottomInset(_ inset: CGFloat) {
        scrollView.snp.updateConstraints { make in
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(inset)
        }
    }

    func levelTitle(for number: Int) -> String {
        let names = ["一", "二", "三", "四", "五", "六", "七", "八", "九", "十"]
        if number >= 1, number <= names.count {
            return "第\(names[number - 1])关"
        }
        return "第\(number)关"
    }

    func replaceContent(_ builder: () -> Void) {
        contentStack.arrangedSubviews.forEach {
            contentStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        builder()
        view.layoutIfNeeded()
        scrollView.setContentOffset(.zero, animated: false)
    }

    func promptLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 14, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }

    func invalidateTimers() {
        timer?.invalidate()
        timer = nil
        countdownTimer?.invalidate()
        countdownTimer = nil
        pausedCountdownRemaining = nil
        pausedGameTimerRemaining = nil
        countdownRingView = nil
    }

    @objc func didTapBack() {
        guard presentedViewController == nil else { return }
        pauseForExitConfirmation()
        let dialog = GameExitConfirmationViewController()
        dialog.modalPresentationStyle = .overFullScreen
        dialog.modalTransitionStyle = .crossDissolve
        dialog.onCancel = { [weak self] in self?.resumeAfterExitCancellation() }
        dialog.onConfirm = { [weak self] in
            guard let self else { return }
            PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
                "activity_name": "思维游戏题目",
                "content_name": self.viewModel.game.title,
                "current_level": self.level.level
            ])
            self.invalidateTimers()
            self.trackingMediaView?.stop()
            self.speechRecordingService.stopImmediately()
            if let onExit = self.onExit {
                onExit()
            } else {
                self.navigationController?.popToRootViewController(animated: true)
            }
        }
        present(dialog, animated: true)
    }

    func pauseForExitConfirmation() {
        if let countdownTimer, countdownTimer.isValid {
            pausedCountdownRemaining = max(0.01, countdownTimer.fireDate.timeIntervalSinceNow)
            countdownTimer.fireDate = .distantFuture
        }
        if case .countdown = stage { countdownRingView?.pauseAnimation() }
        if case .trackingVideo = stage { trackingMediaView?.pause() }
        speechRecordingService.pause()
        if let timer, timer.isValid {
            pausedGameTimerRemaining = max(0.01, timer.fireDate.timeIntervalSinceNow)
            timer.fireDate = .distantFuture
        }
    }

    func resumeAfterExitCancellation() {
        if let pausedCountdownRemaining, countdownTimer?.isValid == true {
            countdownTimer?.fireDate = Date().addingTimeInterval(pausedCountdownRemaining)
        }
        pausedCountdownRemaining = nil
        if case .countdown = stage { countdownRingView?.resumeAnimation() }
        if case .trackingVideo = stage { trackingMediaView?.resume() }
        speechRecordingService.resume()
        if let pausedGameTimerRemaining, timer?.isValid == true {
            timer?.fireDate = Date().addingTimeInterval(pausedGameTimerRemaining)
        }
        pausedGameTimerRemaining = nil
    }

    @objc func didTapBottomButton() {
        switch stage {
        case .trackingVideo:
            if case .schulteGrid = level.config {
                submitCurrentLevel()
            }
        case .memoryPreview:
            break
        case .playing:
            if case .pathMemory(let config) = level.config,
               !config.options.isEmpty,
               config.supportsMultipleSelection,
               pathMemorySelectedIds.count < config.requiredSelectionCount {
                showPathMemorySelectionHint(remaining: config.requiredSelectionCount - pathMemorySelectedIds.count)
                return
            }
            if case .stroop(let config) = level.config, config.recordsAudio {
                if level.level == 1 || level.level == 6 {
                    advanceStroopRotation()
                } else {
                    finishSpeechRecognitionAndSubmit()
                }
            } else {
                submitCurrentLevel()
            }
        case .feedback(let result):
            continueAfterFeedback(result)
        case .countdown:
            break
        }
    }

    @objc func didTapReplayButton() {
        guard case .feedback = stage, level.type == .schulteGrid else { return }
        beginLevel()
    }

    @objc func didChooseOption(_ sender: UIButton) {
        if case .ballTracking(let config) = level.config {
            guard let id = sender.accessibilityIdentifier else { return }
            let requiredCount = max(1, config.expectedAnswerIds.count)
            if selectedTrackingIds.contains(id) {
                selectedTrackingIds.remove(id)
            } else if selectedTrackingIds.count < requiredCount {
                selectedTrackingIds.insert(id)
            }
            sender.backgroundColor = selectedTrackingIds.contains(id) ? UIColor(hex: 0x18C7F4) : .white
            sender.setTitleColor(selectedTrackingIds.contains(id) ? .white : UIColor(hex: 0x101010), for: .normal)
            bottomButton.isEnabled = selectedTrackingIds.count == requiredCount
            return
        }
        selectedChoiceId = "\(sender.tag)"
        contentStack.arrangedSubviews
            .compactMap { $0 as? UIStackView }
            .flatMap { $0.arrangedSubviews }
            .compactMap { $0 as? UIStackView }
            .flatMap { $0.arrangedSubviews }
            .compactMap { $0 as? UIButton }
            .forEach {
                $0.backgroundColor = $0 === sender ? UIColor(hex: 0x16B8FF) : .white
                $0.setTitleColor($0 === sender ? .white : UIColor(hex: 0x101010), for: .normal)
            }
    }
}
