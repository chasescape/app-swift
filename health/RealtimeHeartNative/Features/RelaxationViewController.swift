import AVFoundation
import SnapKit
import UIKit

final class RelaxationViewController: UIViewController {
    private let breathingGuide = BreathingGuideView()
    private let breathingButton = PrimaryButton(title: "开始 1 分钟呼吸练习")
    private let whiteNoiseButton = UIButton(type: .system)
    private let rainButton = UIButton(type: .system)
    private let sleepNoiseButton = UIButton(type: .system)
    private let latestSleepLabel = UILabel()
    private let sleepDetailLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        makeTitle("呼吸与放松")
        view.backgroundColor = AppColor.background
        configureView()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshSleepSummary()
        refreshNoiseButtons()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        breathingGuide.stop()
        breathingButton.setTitle("开始 1 分钟呼吸练习", for: .normal)
    }

    private func configureView() {
        let scroll = UIScrollView()
        scroll.alwaysBounceVertical = true
        let content = UIStackView()
        content.axis = .vertical
        content.spacing = 16
        view.addSubview(scroll)
        scroll.addSubview(content)
        scroll.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }
        content.snp.makeConstraints { $0.edges.equalToSuperview().inset(16); $0.width.equalTo(scroll).offset(-32) }

        let intro = UILabel()
        intro.text = "用一段平稳呼吸，给身体一点放松的空间"
        intro.font = .systemFont(ofSize: 17, weight: .semibold)
        intro.textColor = AppColor.text
        content.addArrangedSubview(intro)
        content.addArrangedSubview(breathingCard())

        content.addArrangedSubview(sectionTitle("舒缓声音", detail: "选择一种声音，随时切换"))
        content.addArrangedSubview(whiteNoiseCard())
        content.addArrangedSubview(rainSoundCard())

        content.addArrangedSubview(sectionTitle("睡眠记录", detail: "记录昨晚的入睡与醒来时间"))
        content.addArrangedSubview(sleepCard())
        let notice = UILabel()
        notice.text = "放松训练用于日常身心调节；持续不适请咨询专业人士。"
        notice.font = .systemFont(ofSize: 12)
        notice.textColor = .tertiaryLabel
        notice.textAlignment = .center
        notice.numberOfLines = 0
        content.addArrangedSubview(notice)
        notice.snp.makeConstraints { $0.bottom.equalToSuperview().inset(8) }
    }

    private func breathingCard() -> UIView {
        let card = cardView()
        let title = UILabel()
        title.text = "引导式呼吸"
        title.font = .systemFont(ofSize: 18, weight: .bold)
        let detail = UILabel()
        detail.text = "吸气 4 秒，呼气 4 秒，循环进行"
        detail.font = .systemFont(ofSize: 13)
        detail.textColor = .secondaryLabel
        breathingButton.addTarget(self, action: #selector(toggleBreathing), for: .touchUpInside)
        card.addSubview(title); card.addSubview(detail); card.addSubview(breathingGuide); card.addSubview(breathingButton)
        title.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview().inset(18) }
        detail.snp.makeConstraints { $0.top.equalTo(title.snp.bottom).offset(5); $0.leading.trailing.equalToSuperview().inset(18) }
        breathingGuide.snp.makeConstraints { $0.top.equalTo(detail.snp.bottom).offset(16); $0.centerX.equalToSuperview(); $0.width.height.equalTo(184) }
        breathingButton.snp.makeConstraints { $0.top.equalTo(breathingGuide.snp.bottom).offset(16); $0.leading.trailing.bottom.equalToSuperview().inset(18); $0.height.equalTo(52) }
        return card
    }

    private func whiteNoiseCard() -> UIView {
        let card = cardView()
        let icon = UIImageView(image: UIImage(systemName: "waveform"))
        icon.tintColor = .systemIndigo
        icon.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 27, weight: .semibold)
        let title = UILabel(); title.text = "白噪音"; title.font = .systemFont(ofSize: 17, weight: .semibold)
        let detail = UILabel(); detail.text = "均匀的环境声，适合专注或放松"; detail.font = .systemFont(ofSize: 13); detail.textColor = .secondaryLabel; detail.numberOfLines = 0
        configureSoundButton(whiteNoiseButton)
        whiteNoiseButton.addTarget(self, action: #selector(toggleWhiteNoise), for: .touchUpInside)
        card.addSubview(icon); card.addSubview(title); card.addSubview(detail); card.addSubview(whiteNoiseButton)
        icon.snp.makeConstraints { $0.leading.top.equalToSuperview().inset(18); $0.width.height.equalTo(30) }
        title.snp.makeConstraints { $0.leading.equalTo(icon.snp.trailing).offset(12); $0.top.equalTo(icon).offset(1); $0.trailing.equalTo(whiteNoiseButton.snp.leading).offset(-10) }
        detail.snp.makeConstraints { $0.top.equalTo(title.snp.bottom).offset(4); $0.leading.equalTo(title); $0.trailing.equalTo(whiteNoiseButton.snp.leading).offset(-10); $0.bottom.equalToSuperview().inset(18) }
        whiteNoiseButton.snp.makeConstraints { $0.trailing.equalToSuperview().inset(16); $0.centerY.equalToSuperview(); $0.width.equalTo(80); $0.height.equalTo(36) }
        return card
    }

    private func rainSoundCard() -> UIView {
        let card = cardView()
        let icon = UIImageView(image: UIImage(systemName: "cloud.rain.fill"))
        icon.tintColor = .systemBlue
        icon.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 27, weight: .semibold)
        let title = UILabel(); title.text = "雨声"; title.font = .systemFont(ofSize: 17, weight: .semibold)
        let detail = UILabel(); detail.text = "轻柔雨滴声，适合入睡与舒缓压力"; detail.font = .systemFont(ofSize: 13); detail.textColor = .secondaryLabel; detail.numberOfLines = 0
        configureSoundButton(rainButton)
        rainButton.addTarget(self, action: #selector(toggleRain), for: .touchUpInside)
        card.addSubview(icon); card.addSubview(title); card.addSubview(detail); card.addSubview(rainButton)
        icon.snp.makeConstraints { $0.leading.top.equalToSuperview().inset(18); $0.width.height.equalTo(30) }
        title.snp.makeConstraints { $0.leading.equalTo(icon.snp.trailing).offset(12); $0.top.equalTo(icon).offset(1); $0.trailing.equalTo(rainButton.snp.leading).offset(-10) }
        detail.snp.makeConstraints { $0.top.equalTo(title.snp.bottom).offset(4); $0.leading.equalTo(title); $0.trailing.equalTo(rainButton.snp.leading).offset(-10); $0.bottom.equalToSuperview().inset(18) }
        rainButton.snp.makeConstraints { $0.trailing.equalToSuperview().inset(16); $0.centerY.equalToSuperview(); $0.width.equalTo(80); $0.height.equalTo(36) }
        return card
    }

    private func sleepCard() -> UIView {
        let card = cardView()
        let icon = UIImageView(image: UIImage(systemName: "bed.double.fill"))
        icon.tintColor = .systemPurple
        icon.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 25, weight: .semibold)
        let title = UILabel(); title.text = "最近睡眠"; title.font = .systemFont(ofSize: 17, weight: .semibold)
        latestSleepLabel.font = .systemFont(ofSize: 23, weight: .bold)
        latestSleepLabel.textColor = AppColor.text
        sleepDetailLabel.font = .systemFont(ofSize: 13)
        sleepDetailLabel.textColor = .secondaryLabel
        sleepDetailLabel.numberOfLines = 0
        let record = PrimaryButton(title: "记录睡眠")
        record.addTarget(self, action: #selector(recordSleep), for: .touchUpInside)
        configureSoundButton(sleepNoiseButton)
        sleepNoiseButton.addTarget(self, action: #selector(toggleWhiteNoise), for: .touchUpInside)
        card.addSubview(icon); card.addSubview(title); card.addSubview(latestSleepLabel); card.addSubview(sleepDetailLabel); card.addSubview(record); card.addSubview(sleepNoiseButton)
        icon.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(18); $0.width.height.equalTo(28) }
        title.snp.makeConstraints { $0.leading.equalTo(icon.snp.trailing).offset(10); $0.centerY.equalTo(icon) }
        latestSleepLabel.snp.makeConstraints { $0.top.equalTo(icon.snp.bottom).offset(16); $0.leading.trailing.equalToSuperview().inset(18) }
        sleepDetailLabel.snp.makeConstraints { $0.top.equalTo(latestSleepLabel.snp.bottom).offset(5); $0.leading.trailing.equalToSuperview().inset(18) }
        record.snp.makeConstraints { $0.top.equalTo(sleepDetailLabel.snp.bottom).offset(16); $0.leading.bottom.equalToSuperview().inset(18); $0.height.equalTo(48) }
        sleepNoiseButton.snp.makeConstraints { $0.leading.equalTo(record.snp.trailing).offset(10); $0.trailing.equalToSuperview().inset(18); $0.centerY.equalTo(record); $0.width.equalTo(112); $0.height.equalTo(48) }
        return card
    }

    private func sectionTitle(_ title: String, detail: String) -> UIView {
        let container = UIView()
        let titleLabel = UILabel(); titleLabel.text = title; titleLabel.font = .systemFont(ofSize: 17, weight: .bold)
        let detailLabel = UILabel(); detailLabel.text = detail; detailLabel.font = .systemFont(ofSize: 12); detailLabel.textColor = .secondaryLabel; detailLabel.textAlignment = .right
        container.addSubview(titleLabel); container.addSubview(detailLabel)
        titleLabel.snp.makeConstraints { $0.leading.equalToSuperview().inset(2); $0.centerY.equalToSuperview() }
        detailLabel.snp.makeConstraints { $0.leading.greaterThanOrEqualTo(titleLabel.snp.trailing).offset(8); $0.trailing.equalToSuperview().inset(2); $0.centerY.equalToSuperview() }
        container.snp.makeConstraints { $0.height.equalTo(24) }
        return container
    }

    private func cardView() -> UIView {
        let card = UIView()
        card.backgroundColor = .white.withAlphaComponent(0.86)
        card.layer.cornerRadius = 22
        return card
    }

    private func configureSoundButton(_ button: UIButton) {
        button.configuration = .tinted()
        button.configuration?.baseForegroundColor = .systemIndigo
        button.configuration?.baseBackgroundColor = .systemIndigo
        button.configuration?.cornerStyle = .capsule
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
    }

    private func refreshSleepSummary() {
        guard let latest = HealthStore.shared.sleepRecords.first else {
            latestSleepLabel.text = "暂无记录"
            sleepDetailLabel.text = "记录一次睡眠，帮助回顾自己的作息"
            return
        }
        let hours = latest.durationMinutes / 60
        let minutes = latest.durationMinutes % 60
        latestSleepLabel.text = "\(hours) 小时 \(minutes) 分"
        let formatter = DateFormatter(); formatter.locale = Locale(identifier: "zh_CN"); formatter.dateFormat = "MM 月 dd 日  HH:mm"
        sleepDetailLabel.text = "\(formatter.string(from: latest.bedtime)) 入睡\n\(formatter.string(from: latest.wakeTime)) 醒来"
    }

    private func refreshNoiseButtons() {
        let activeSound = AmbientSoundPlayer.shared.activeSound
        whiteNoiseButton.setTitle(activeSound == .whiteNoise ? "停止" : "播放", for: .normal)
        rainButton.setTitle(activeSound == .rain ? "停止" : "播放", for: .normal)
        sleepNoiseButton.setTitle(activeSound == .whiteNoise ? "停止白噪音" : "睡眠白噪音", for: .normal)
    }

    @objc private func toggleBreathing() {
        if breathingGuide.isRunning {
            breathingGuide.stop()
            breathingButton.setTitle("开始 1 分钟呼吸练习", for: .normal)
        } else {
            breathingGuide.start()
            breathingButton.setTitle("暂停练习", for: .normal)
        }
    }

    @objc private func toggleWhiteNoise() {
        toggleSound(.whiteNoise)
    }

    @objc private func toggleRain() {
        toggleSound(.rain)
    }

    private func toggleSound(_ sound: AmbientSound) {
        do {
            try AmbientSoundPlayer.shared.toggle(sound)
            refreshNoiseButtons()
        } catch {
            print(error.localizedDescription)
            let alert = UIAlertController(title: "无法播放声音", message: "请检查设备音量或音频输出设置后重试。", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "知道了", style: .default))
            present(alert, animated: true)
        }
    }

    @objc private func recordSleep() {
        let sheet = SleepEntryViewController()
        sheet.onSave = { [weak self] record in
            HealthStore.shared.save(record)
            self?.refreshSleepSummary()
        }
        sheet.modalPresentationStyle = .pageSheet
        if let presentation = sheet.sheetPresentationController {
            presentation.detents = [.medium(), .large()]
            presentation.prefersGrabberVisible = true
            presentation.preferredCornerRadius = 28
        }
        present(sheet, animated: true)
    }
}

private final class BreathingGuideView: UIView {
    private let outerRing = UIView()
    private let orb = UIView()
    private let phaseLabel = UILabel()
    private let detailLabel = UILabel()
    private(set) var isRunning = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        outerRing.layer.borderColor = AppColor.primary.withAlphaComponent(0.26).cgColor
        outerRing.layer.borderWidth = 10
        outerRing.backgroundColor = AppColor.primary.withAlphaComponent(0.05)
        orb.backgroundColor = AppColor.primary.withAlphaComponent(0.8)
        phaseLabel.text = "准备好"
        phaseLabel.font = .systemFont(ofSize: 24, weight: .bold)
        phaseLabel.textColor = AppColor.text
        phaseLabel.textAlignment = .center
        detailLabel.text = "跟随圆环缓慢呼吸"
        detailLabel.font = .systemFont(ofSize: 12)
        detailLabel.textColor = .secondaryLabel
        detailLabel.textAlignment = .center
        addSubview(outerRing); addSubview(orb); addSubview(phaseLabel); addSubview(detailLabel)
        outerRing.snp.makeConstraints { $0.edges.equalToSuperview().inset(8) }
        orb.snp.makeConstraints { $0.center.equalToSuperview(); $0.width.height.equalTo(92) }
        phaseLabel.snp.makeConstraints { $0.centerX.equalToSuperview(); $0.centerY.equalToSuperview().offset(-5) }
        detailLabel.snp.makeConstraints { $0.top.equalTo(phaseLabel.snp.bottom).offset(4); $0.leading.trailing.equalToSuperview().inset(14) }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        outerRing.layer.cornerRadius = outerRing.bounds.width / 2
        orb.layer.cornerRadius = orb.bounds.width / 2
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        animateInhale()
    }

    func stop() {
        isRunning = false
        orb.layer.removeAllAnimations()
        orb.transform = .identity
        phaseLabel.text = "准备好"
        detailLabel.text = "跟随圆环缓慢呼吸"
    }

    private func animateInhale() {
        guard isRunning else { return }
        phaseLabel.text = "吸气"
        detailLabel.text = "缓慢吸气 4 秒"
        UIView.animate(withDuration: 4, delay: 0, options: [.curveEaseInOut]) { self.orb.transform = CGAffineTransform(scaleX: 1.45, y: 1.45) } completion: { [weak self] _ in self?.animateExhale() }
    }

    private func animateExhale() {
        guard isRunning else { return }
        phaseLabel.text = "呼气"
        detailLabel.text = "缓慢呼气 4 秒"
        UIView.animate(withDuration: 4, delay: 0, options: [.curveEaseInOut]) { self.orb.transform = .identity } completion: { [weak self] _ in self?.animateInhale() }
    }

    required init?(coder: NSCoder) { nil }
}

private final class SleepEntryViewController: UIViewController {
    var onSave: ((SleepRecord) -> Void)?
    private let bedtimePicker = UIDatePicker()
    private let wakeTimePicker = UIDatePicker()
    private let errorLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        configureView()
    }

    private func configureView() {
        let title = UILabel(); title.text = "记录睡眠"; title.font = .systemFont(ofSize: 23, weight: .bold); title.textColor = AppColor.text
        let subtitle = UILabel(); subtitle.text = "填写入睡和醒来的实际时间"; subtitle.font = .systemFont(ofSize: 14); subtitle.textColor = .secondaryLabel
        let close = UIButton(type: .system); close.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal); close.tintColor = .tertiaryLabel; close.addTarget(self, action: #selector(closeSheet), for: .touchUpInside)
        [bedtimePicker, wakeTimePicker].forEach { picker in
            picker.datePickerMode = .dateAndTime
            picker.locale = Locale(identifier: "zh_CN")
            picker.preferredDatePickerStyle = .compact
        }
        bedtimePicker.date = Calendar.current.date(byAdding: .hour, value: -8, to: .now) ?? .now
        let sleepRow = timeRow(title: "入睡时间", picker: bedtimePicker)
        let wakeRow = timeRow(title: "醒来时间", picker: wakeTimePicker)
        let card = UIView(); card.backgroundColor = AppColor.background.withAlphaComponent(0.7); card.layer.cornerRadius = 18
        let rows = UIStackView(arrangedSubviews: [sleepRow, divider(), wakeRow]); rows.axis = .vertical
        card.addSubview(rows); rows.snp.makeConstraints { $0.edges.equalToSuperview().inset(16) }
        errorLabel.font = .systemFont(ofSize: 13); errorLabel.textColor = .systemRed; errorLabel.textAlignment = .center
        let save = PrimaryButton(title: "保存睡眠记录"); save.addTarget(self, action: #selector(saveRecord), for: .touchUpInside)
        [title, subtitle, close, card, errorLabel, save].forEach(view.addSubview)
        title.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide).offset(18); $0.leading.equalToSuperview().inset(24) }
        subtitle.snp.makeConstraints { $0.top.equalTo(title.snp.bottom).offset(6); $0.leading.trailing.equalToSuperview().inset(24) }
        close.snp.makeConstraints { $0.trailing.equalToSuperview().inset(22); $0.centerY.equalTo(title); $0.width.height.equalTo(28) }
        card.snp.makeConstraints { $0.top.equalTo(subtitle.snp.bottom).offset(28); $0.leading.trailing.equalToSuperview().inset(24) }
        errorLabel.snp.makeConstraints { $0.top.equalTo(card.snp.bottom).offset(12); $0.leading.trailing.equalToSuperview().inset(24) }
        save.snp.makeConstraints { $0.leading.trailing.equalToSuperview().inset(24); $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(18); $0.height.equalTo(54) }
    }

    private func timeRow(title: String, picker: UIDatePicker) -> UIView {
        let row = UIView(); let label = UILabel(); label.text = title; label.font = .systemFont(ofSize: 16, weight: .medium)
        row.addSubview(label); row.addSubview(picker)
        label.snp.makeConstraints { $0.leading.equalToSuperview(); $0.centerY.equalToSuperview() }
        picker.snp.makeConstraints { $0.trailing.equalToSuperview(); $0.centerY.equalToSuperview() }
        row.snp.makeConstraints { $0.height.equalTo(52) }
        return row
    }

    private func divider() -> UIView { let line = UIView(); line.backgroundColor = .white; line.snp.makeConstraints { $0.height.equalTo(1) }; return line }
    @objc private func closeSheet() { dismiss(animated: true) }

    @objc private func saveRecord() {
        guard wakeTimePicker.date > bedtimePicker.date else {
            errorLabel.text = "醒来时间需要晚于入睡时间。"
            return
        }
        onSave?(SleepRecord(id: UUID(), bedtime: bedtimePicker.date, wakeTime: wakeTimePicker.date))
        dismiss(animated: true)
    }
}

@MainActor
private final class AmbientSoundPlayer {
    static let shared = AmbientSoundPlayer()

    private var player: AVAudioPlayer?
    private(set) var activeSound: AmbientSound?

    private init() {}

    func toggle(_ sound: AmbientSound) throws {
        if activeSound == sound {
            stop()
        } else {
            try start(sound)
        }
    }

    private func start(_ sound: AmbientSound) throws {
        guard let url = Bundle.main.url(forResource: sound.resourceName, withExtension: "mp3") else {
            throw WhiteNoisePlaybackError.resourceUnavailable
        }
        player?.stop()
        let session = AVAudioSession.sharedInstance()
        // `.playback` already supports Bluetooth playback and AirPlay. Adding route options
        // here causes OSStatus -50 on some device/route combinations.
        try session.setCategory(.playback, mode: .default)
        try session.setActive(true)
        let player = try AVAudioPlayer(contentsOf: url, fileTypeHint: AVFileType.mp3.rawValue)
        player.numberOfLoops = -1
        player.volume = 0.75
        guard player.prepareToPlay(), player.play() else {
            throw WhiteNoisePlaybackError.couldNotStart
        }
        self.player = player
        activeSound = sound
    }

    private func stop() {
        player?.stop()
        player = nil
        activeSound = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}

private enum AmbientSound {
    case whiteNoise
    case rain

    var resourceName: String {
        switch self {
        case .whiteNoise: "white_noise"
        case .rain: "rain"
        }
    }
}

private enum WhiteNoisePlaybackError: Error {
    case resourceUnavailable
    case couldNotStart
}
