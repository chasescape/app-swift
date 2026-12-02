import UIKit
import SnapKit

final class ChoiceVideoGameView: UIView, GameLevelView {
    var onFinish: ((GameLevelResult) -> Void)?

    private var level: GameLevelDTO?
    private var config: ChoiceVideoConfig?
    private var startDate: Date?
    private let mediaView = GameMediaView()
    private let questionLabel = UILabel()
    private let optionsStack = UIStackView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(level: GameLevelDTO) {
        self.level = level
        guard case .ballTracking(let config) = level.config else { return }
        self.config = config
        questionLabel.text = config.question
        mediaView.configure(media: level.media)
        mediaView.onVideoEnded = { [weak self] in self?.showOptions() }
        buildOptions(config)
        optionsStack.isHidden = true
        questionLabel.isHidden = true
    }

    func start() {
        startDate = Date()
        optionsStack.isHidden = true
        questionLabel.isHidden = true
        mediaView.play()
        if level?.media == nil {
            showOptions()
        }
    }

    func stop() {
        mediaView.stop()
    }

    private func setupUI() {
        questionLabel.font = AppTheme.Font.title(20)
        questionLabel.numberOfLines = 0
        questionLabel.textAlignment = .center
        optionsStack.axis = .vertical
        optionsStack.spacing = 10

        let stack = UIStackView(arrangedSubviews: [mediaView, questionLabel, optionsStack])
        stack.axis = .vertical
        stack.spacing = 16
        addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        mediaView.snp.makeConstraints { make in
            make.height.equalToSuperview().multipliedBy(0.62)
        }
    }

    private func buildOptions(_ config: ChoiceVideoConfig) {
        optionsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for option in config.options {
            let button = PrimaryButton(title: option.text ?? option.id)
            button.accessibilityIdentifier = option.id
            button.addTarget(self, action: #selector(selectOption(_:)), for: .touchUpInside)
            optionsStack.addArrangedSubview(button)
        }
    }

    private func showOptions() {
        questionLabel.isHidden = false
        optionsStack.isHidden = false
    }

    @objc private func selectOption(_ sender: UIButton) {
        guard let level, let config else { return }
        finish(level: level, answerId: config.answerId, selectedId: sender.accessibilityIdentifier ?? "")
    }

    private func finish(level: GameLevelDTO, answerId: String, selectedId: String) {
        let isCorrect = selectedId == answerId
        onFinish?(GameLevelResult(
            levelId: level.levelId,
            score: isCorrect ? 100 : 0,
            correctCount: isCorrect ? 1 : 0,
            wrongCount: isCorrect ? 0 : 1,
            elapsedSeconds: Date().timeIntervalSince(startDate ?? Date()),
            payload: ["selected": selectedId]
        ))
    }
}
