import UIKit
import SnapKit
import AVFoundation
import Lottie

/// A local, interactive demonstration; no microphone or server TTS is needed.
final class FBReadingTrialViewController: UIViewController, AVSpeechSynthesizerDelegate, UIScrollViewDelegate {
    private static let hasShownTrialKey = "veryFriendBoard.onboarding.didShowReadingTrial"
    static var hasShownTrial: Bool {
        UserDefaults.standard.bool(forKey: hasShownTrialKey)
    }

    var onCompletion: (() -> Void)?
    private let synthesizer = AVSpeechSynthesizer()
    private var activeUtterance: AVSpeechUtterance?
    private var hasFinished = false
    private var hasTried = false
    private var hasCheckedInitialVolume = false
    private var hasTrackedPageShown = false
    private let scrollView = UIScrollView()
    private let messagesStack = UIStackView()
    private let skipButton = UIButton(type: .system)
    private let guidance = FBReadingTrialGuidanceView()
    private var messageButtons: [UIButton] = []
    private var toast: UILabel?
    private var toastWork: DispatchWorkItem?
    private let messages = [
        "下班啦？", "刚忙完，正准备去买点吃的。",
        "今天会不会很冷啊，听说降温了。", "有点，风挺大的，你出门记得多穿件外套。",
        "好嘞，打算吃点啥？", "随便吃点热乎的，暖和一下。",
        "冬天快到了，适合吃点热乎乎的。", "是啊，吃完浑身都舒服。"
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        synthesizer.delegate = self
        view.backgroundColor = UIColor(hex: "DFE1F8")
        let background = UIImageView(image: UIImage(named: "feature_preference_bg"))
        background.contentMode = .scaleToFill
        view.addSubview(background)
        background.snp.makeConstraints { $0.edges.equalToSuperview() }
        view.addSubview(scrollView)
        scrollView.delegate = self
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.showsVerticalScrollIndicator = false
        scrollView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(adaptView(adapt: 70))
            $0.leading.trailing.equalToSuperview()
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(adaptView(adapt: 16))
        }
        scrollView.addSubview(messagesStack)
        messagesStack.axis = .vertical
        messagesStack.spacing = adaptView(adapt: 16)
        messagesStack.snp.makeConstraints {
            $0.edges.equalTo(scrollView.contentLayoutGuide).inset(UIEdgeInsets(top: 0, left: adaptView(adapt: 16), bottom: 16, right: adaptView(adapt: 16)))
            $0.width.equalTo(scrollView.frameLayoutGuide).offset(-adaptView(adapt: 32))
        }
        for (index, text) in messages.enumerated() { addMessage(text, index: index) }
        view.addSubview(guidance)
        guidance.isAccessibilityElement = true
        guidance.accessibilityLabel = "点一下聊天消息，试试屏幕点读"
        guidance.snp.makeConstraints { $0.edges.equalToSuperview() }
        skipButton.setTitle("跳过试玩", for: .normal)
        skipButton.setTitleColor(UIColor(hex: "888888"), for: .normal)
        skipButton.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 16))
        skipButton.accessibilityIdentifier = "readingTrial.skip"
        skipButton.addTarget(self, action: #selector(skipTrial), for: .touchUpInside)
        view.addSubview(skipButton)
        skipButton.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(adaptView(adapt: 8))
            $0.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            $0.height.greaterThanOrEqualTo(44)
        }
        NotificationCenter.default.addObserver(self, selector: #selector(audioInterrupted), name: AVAudioSession.interruptionNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(audioInterrupted), name: UIApplication.didEnterBackgroundNotification, object: nil)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard !hasTried, messageButtons.count > 2 else { return }
        scrollView.layoutIfNeeded()
        messagesStack.layoutIfNeeded()
        messageButtons.forEach { $0.superview?.layoutIfNeeded() }
        guidance.target = messageButtons[2].convert(messageButtons[2].bounds, to: guidance)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !hasTrackedPageShown {
            hasTrackedPageShown = true
            // 展示过就不再重复，包括跳过试玩或中途退出 App 的情况。
            UserDefaults.standard.set(true, forKey: Self.hasShownTrialKey)
            BuryUploadUtil.readingTrialActivity(activityState: "引导动画页-展示")
        }
        if !hasTried {
            guidance.start()
            DispatchQueue.main.async { [weak self] in self?.updateGuidanceTarget() }
        }
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) { updateGuidanceTarget() }

    private func updateGuidanceTarget() {
        guard !hasTried, messageButtons.count > 2 else { return }
        view.layoutIfNeeded()
        let button = messageButtons[2]
        guidance.target = button.convert(button.bounds, to: guidance)
        guidance.layoutIfNeeded()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        activeUtterance = nil
        synthesizer.stopSpeaking(at: .immediate)
        guidance.stop()
        toastWork?.cancel()
        releaseAudioSession()
    }

    deinit { NotificationCenter.default.removeObserver(self) }

    private func addMessage(_ text: String, index: Int) {
        let outgoing = index % 2 == 1
        let row = UIView()
        let avatar = UIImageView(image: FBPersonaArtwork.roundAvatar(for: outgoing ? "坦率直白" : "暖心治愈"))
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = adaptView(adapt: 21)
        avatar.clipsToBounds = true
        row.addSubview(avatar)
        avatar.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.size.equalTo(adaptView(adapt: 42))
            if outgoing { $0.trailing.equalToSuperview() } else { $0.leading.equalToSuperview() }
            $0.bottom.lessThanOrEqualToSuperview()
        }
        let button = UIButton(type: .custom)
        button.tag = index
        button.accessibilityIdentifier = "readingTrial.message.\(index)"
        button.accessibilityLabel = text
        button.accessibilityHint = "轻点朗读这条消息"
        button.backgroundColor = outgoing ? UIColor(hex: "5A7BFF") : .white
        button.layer.cornerRadius = adaptView(adapt: 14)
        button.layer.maskedCorners = outgoing
            ? [.layerMinXMinYCorner, .layerMinXMaxYCorner, .layerMaxXMaxYCorner]
            : [.layerMaxXMinYCorner, .layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        button.setTitle(text, for: .normal)
        button.setTitleColor(outgoing ? .white : UIColor(hex: "333333"), for: .normal)
        button.titleLabel?.font = UIFont(name: "PingFangSC-Regular", size: adaptView(adapt: 14))
        button.titleLabel?.numberOfLines = 0
        button.titleLabel?.textAlignment = .left
        button.contentHorizontalAlignment = .left
        button.contentEdgeInsets = UIEdgeInsets(top: adaptView(adapt: 10), left: adaptView(adapt: 12), bottom: adaptView(adapt: 10), right: adaptView(adapt: 12))
        // UIButton's intrinsic size does not account for wrapping its title.
        let textWidth = min((text as NSString).size(withAttributes: [.font: button.titleLabel!.font!]).width, adaptView(adapt: 245))
        let textHeight = (text as NSString).boundingRect(with: CGSize(width: textWidth, height: .greatestFiniteMagnitude), options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: [.font: button.titleLabel!.font!], context: nil).height
        row.addSubview(button)
        button.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.width.equalTo(ceil(textWidth) + adaptView(adapt: 24))
            $0.height.equalTo(max(adaptView(adapt: 42), ceil(textHeight) + adaptView(adapt: 20)))
            if outgoing { $0.trailing.equalTo(avatar.snp.leading).offset(-adaptView(adapt: 12)) }
            else { $0.leading.equalTo(avatar.snp.trailing).offset(adaptView(adapt: 12)) }
        }
        button.addTarget(self, action: #selector(readMessage(_:)), for: .touchUpInside)
        messageButtons.append(button)
        messagesStack.addArrangedSubview(row)
    }

    private func preferredReadingVoice() -> AVSpeechSynthesisVoice? {
        // 只选择设备实际可用的普通话女声：优先高音质，同音质优先「语舒」。
        let voices = AVSpeechSynthesisVoice.speechVoices().filter {
            $0.language == "zh-CN" && $0.gender == .female
        }
        return voices.sorted {
            if $0.quality != $1.quality { return $0.quality.rawValue > $1.quality.rawValue }
            let firstIsYushu = $0.identifier.localizedCaseInsensitiveContains("yushu")
            let secondIsYushu = $1.identifier.localizedCaseInsensitiveContains("yushu")
            if firstIsYushu != secondIsYushu { return firstIsYushu }
            return $0.identifier < $1.identifier
        }.first ?? AVSpeechSynthesisVoice(language: "zh-CN")
    }

    @objc private func readMessage(_ sender: UIButton) {
        guard !hasFinished else { return }
        BuryUploadUtil.readingTrialActivity(activityState: "用户点击消息")
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try session.setActive(true)
            // 只检查本页第一次点击；音量不足时保留试玩引导，下一次点击直接播放。
            let shouldCheckVolume = !hasCheckedInitialVolume
            hasCheckedInitialVolume = true
            if shouldCheckVolume, session.outputVolume < 0.25 {
                showToast("调大声音才能听得更清晰哦")
                releaseAudioSession()
                return
            }
            guard let voice = preferredReadingVoice() else {
                showToast("暂时无法播报，请稍后再试")
                releaseAudioSession()
                return
            }
            activeUtterance = nil
            synthesizer.stopSpeaking(at: .immediate)
            hasTried = true
            guidance.isHidden = true
            guidance.stop()
            let utterance = AVSpeechUtterance(string: messages[sender.tag])
            utterance.voice = voice
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
            activeUtterance = utterance
            messageButtons.forEach { $0.layer.borderWidth = 0 }
            sender.layer.borderColor = UIColor(hex: "9A87FF").cgColor
            sender.layer.borderWidth = 2
            toastWork?.cancel()
            toast?.removeFromSuperview()
            toast = nil
            synthesizer.speak(utterance)
        } catch {
            showToast("暂时无法播报，请再点一下试试")
            releaseAudioSession()
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        guard activeUtterance === utterance, !hasFinished else { return }
        activeUtterance = nil
        hasFinished = true
        releaseAudioSession()
        let success = FBReadingTrialSuccessViewController()
        success.onCompletion = onCompletion
        guard let window = view.window else { return }
        window.rootViewController = success
        UIView.transition(with: window, duration: 0.25, options: .transitionCrossDissolve, animations: nil)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        guard activeUtterance === utterance else { return }
        activeUtterance = nil
        messageButtons.forEach { $0.layer.borderWidth = 0 }
    }

    @objc private func audioInterrupted() {
        activeUtterance = nil
        synthesizer.stopSpeaking(at: .immediate)
        messageButtons.forEach { $0.layer.borderWidth = 0 }
        releaseAudioSession()
    }

    @objc private func skipTrial() {
        guard !hasFinished else { return }
        hasFinished = true
        BuryUploadUtil.readingTrialActivity(activityState: "跳过试玩")
        activeUtterance = nil
        synthesizer.stopSpeaking(at: .immediate)
        releaseAudioSession()
        onCompletion?()
    }

    private func releaseAudioSession() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func showToast(_ text: String) {
        toastWork?.cancel()
        toast?.removeFromSuperview()
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: adaptView(adapt: 15))
        label.textColor = .white
        label.textAlignment = .center
        label.backgroundColor = UIColor.black.withAlphaComponent(0.65)
        label.layer.cornerRadius = adaptView(adapt: 10)
        label.clipsToBounds = true
        view.addSubview(label)
        label.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.height.equalTo(adaptView(adapt: 44))
            $0.width.equalTo(adaptView(adapt: 250))
        }
        toast = label
        UIAccessibility.post(notification: .announcement, argument: text)
        let work = DispatchWorkItem { [weak label] in label?.removeFromSuperview() }
        toastWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: work)
    }
}

private final class FBReadingTrialGuidanceView: UIView {
    var target: CGRect = .zero { didSet { setNeedsLayout() } }
    private let shade = CAShapeLayer()
    private let hand = LottieAnimationView(name: "reading_trial_hand")
    private let hint = UILabel()
    private let mascot = UIImageView(image: UIImage(named: "add_style_success"))
    private let line = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.addSublayer(shade)
        shade.fillRule = .evenOdd
        shade.fillColor = UIColor.black.withAlphaComponent(0.7).cgColor
        hand.contentMode = .scaleAspectFit
        hand.loopMode = .loop
        hand.isUserInteractionEnabled = false
        addSubview(hand)
        hint.text = "点一下试试吧~ ✨"
        hint.textAlignment = .center
        hint.textColor = .white
        hint.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .medium)
        hint.backgroundColor = UIColor(hex: "5A7BFF")
        hint.layer.cornerRadius = adaptView(adapt: 12)
        hint.clipsToBounds = true
        addSubview(hint)
        mascot.contentMode = .scaleAspectFit
        addSubview(mascot)
        line.backgroundColor = UIColor(hex: "8F83FF")
        addSubview(line)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        // Let real taps through the spotlight to the underlying chat bubble.
        !target.insetBy(dx: -3, dy: -3).contains(point)
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        shade.frame = bounds
        let path = UIBezierPath(rect: bounds)
        path.append(UIBezierPath(roundedRect: target.insetBy(dx: -2, dy: -2), cornerRadius: adaptView(adapt: 14)))
        shade.path = path.cgPath
        hand.frame = CGRect(x: target.maxX - adaptView(adapt: 46), y: target.maxY - adaptView(adapt: 6), width: adaptView(adapt: 90), height: adaptView(adapt: 118))
        hint.frame = CGRect(x: max(adaptView(adapt: 80), target.midX - adaptView(adapt: 80)), y: target.maxY + adaptView(adapt: 110), width: adaptView(adapt: 165), height: adaptView(adapt: 42))
        mascot.frame = CGRect(x: hint.frame.minX - adaptView(adapt: 15), y: hint.frame.minY - adaptView(adapt: 7), width: adaptView(adapt: 60), height: adaptView(adapt: 55))
        line.frame = CGRect(x: target.midX, y: target.maxY + 3, width: 1, height: max(0, hint.frame.minY - target.maxY - 3))
    }
    func start() { hand.play() }
    func stop() { hand.stop() }
}

final class FBReadingTrialSuccessViewController: UIViewController {
    var onCompletion: (() -> Void)?
    private var hasCompleted = false
    private var hasTrackedPageShown = false
    override func viewDidLoad() {
        super.viewDidLoad()
        let background = UIImageView(image: UIImage(named: "feature_preference_bg"))
        background.contentMode = .scaleToFill
        view.addSubview(background)
        background.snp.makeConstraints { $0.edges.equalToSuperview() }
        let mascot = UIImageView(image: UIImage(named: "add_style_success"))
        mascot.contentMode = .scaleAspectFit
        view.addSubview(mascot)
        mascot.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(adaptView(adapt: 165))
            $0.width.equalTo(adaptView(adapt: 140))
            $0.height.equalTo(adaptView(adapt: 130))
        }
        let title = UILabel()
        title.text = "非常棒！"
        title.font = .systemFont(ofSize: adaptView(adapt: 20), weight: .semibold)
        title.textColor = UIColor(hex: "333333")
        view.addSubview(title)
        title.snp.makeConstraints { $0.centerX.equalToSuperview(); $0.top.equalTo(mascot.snp.bottom).offset(adaptView(adapt: 20)) }
        let subtitle = UILabel()
        subtitle.text = "您已成功完成一次点读"
        subtitle.font = .systemFont(ofSize: adaptView(adapt: 16))
        subtitle.textColor = UIColor(hex: "888888")
        view.addSubview(subtitle)
        subtitle.snp.makeConstraints { $0.centerX.equalToSuperview(); $0.top.equalTo(title.snp.bottom).offset(adaptView(adapt: 8)) }
        let button = UIButton(type: .system)
        button.setTitle("继续", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .medium)
        button.backgroundColor = UIColor(hex: "5A7BFF")
        button.layer.cornerRadius = adaptView(adapt: 24)
        button.accessibilityIdentifier = "readingTrial.continue"
        button.addTarget(self, action: #selector(complete), for: .touchUpInside)
        view.addSubview(button)
        button.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            $0.height.equalTo(adaptView(adapt: 48))
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(adaptView(adapt: 40))
            $0.top.greaterThanOrEqualTo(subtitle.snp.bottom).offset(adaptView(adapt: 24))
        }
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !hasTrackedPageShown else { return }
        hasTrackedPageShown = true
        BuryUploadUtil.readingTrialActivity(activityState: "试玩完成页-展示")
    }

    @objc private func complete() {
        guard !hasCompleted else { return }
        hasCompleted = true
        BuryUploadUtil.readingTrialActivity(activityState: "试玩完成页-继续")
        onCompletion?()
    }
}
