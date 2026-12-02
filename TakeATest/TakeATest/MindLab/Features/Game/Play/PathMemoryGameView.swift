import UIKit
import SnapKit

final class PathMemoryGameView: UIView, GameLevelView {
    var onFinish: ((GameLevelResult) -> Void)?

    private var level: GameLevelDTO?
    private var config: PathMemoryConfig?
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
        guard case .pathMemory(let config) = level.config else { return }
        self.config = config
        questionLabel.text = config.question
        mediaView.configure(media: level.media)
        mediaView.onVideoEnded = { [weak self] in self?.showOptions() }
        buildOptions(config)
        questionLabel.isHidden = true
        optionsStack.isHidden = true
    }

    func start() {
        startDate = Date()
        questionLabel.isHidden = true
        optionsStack.isHidden = true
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
            make.height.equalToSuperview().multipliedBy(0.56)
        }
    }

    private func buildOptions(_ config: PathMemoryConfig) {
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
        let selectedId = sender.accessibilityIdentifier ?? ""
        let isCorrect = selectedId == config.answerId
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
