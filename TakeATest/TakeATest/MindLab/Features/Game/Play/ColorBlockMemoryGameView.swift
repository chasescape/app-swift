import UIKit
import SnapKit

final class ColorBlockMemoryGameView: UIView, GameLevelView {
    var onFinish: ((GameLevelResult) -> Void)?

    private var level: GameLevelDTO?
    private var config: ColorBlockMemoryConfig?
    private var selectedIndexes = Set<Int>()
    private var startDate: Date?
    private let grid = UIStackView()
    private let submitButton = PrimaryButton(title: "确认")

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(level: GameLevelDTO) {
        self.level = level
        guard case .colorBlockMemory(let config) = level.config else { return }
        self.config = config
        buildGrid(config)
    }

    func start() {
        selectedIndexes.removeAll()
        startDate = Date()
        setGridEnabled(false)
        showHighlights()
        DispatchQueue.main.asyncAfter(deadline: .now() + (config?.showSeconds ?? 1.5)) { [weak self] in
            self?.hideHighlights()
            self?.setGridEnabled(true)
        }
    }

    private func setupUI() {
        grid.axis = .vertical
        grid.spacing = 8
        grid.distribution = .fillEqually
        submitButton.addTarget(self, action: #selector(finish), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [grid, submitButton])
        stack.axis = .vertical
        stack.spacing = 16
        addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func buildGrid(_ config: ColorBlockMemoryConfig) {
        grid.arrangedSubviews.forEach { $0.removeFromSuperview() }
        var index = 0
        for _ in 0..<config.gridRows {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 8
            row.distribution = .fillEqually
            for _ in 0..<config.gridColumns {
                let button = UIButton(type: .custom)
                button.backgroundColor = .secondarySystemBackground
                button.layer.cornerRadius = 8
                button.tag = index
                button.addTarget(self, action: #selector(tapCell(_:)), for: .touchUpInside)
                row.addArrangedSubview(button)
                index += 1
            }
            grid.addArrangedSubview(row)
        }
    }

    private func showHighlights() {
        let highlighted = Set((config?.highlightIndexes ?? []) + (config?.extraHighlightIndexes ?? []))
        buttons().forEach { button in
            button.backgroundColor = highlighted.contains(button.tag) ? AppTheme.Color.primary : .secondarySystemBackground
        }
    }

    private func hideHighlights() {
        buttons().forEach { $0.backgroundColor = .secondarySystemBackground }
    }

    private func setGridEnabled(_ enabled: Bool) {
        buttons().forEach { $0.isEnabled = enabled }
    }

    private func buttons() -> [UIButton] {
        grid.arrangedSubviews
            .compactMap { $0 as? UIStackView }
            .flatMap { $0.arrangedSubviews }
            .compactMap { $0 as? UIButton }
    }

    @objc private func tapCell(_ sender: UIButton) {
        if selectedIndexes.contains(sender.tag) {
            selectedIndexes.remove(sender.tag)
            sender.backgroundColor = .secondarySystemBackground
        } else {
            selectedIndexes.insert(sender.tag)
            sender.backgroundColor = AppTheme.Color.softBlue
        }
    }

    @objc private func finish() {
        guard let level, let config else { return }
        let expected = Set(config.highlightIndexes + config.extraHighlightIndexes)
        let correct = selectedIndexes.intersection(expected).count
        let wrong = selectedIndexes.subtracting(expected).count + expected.subtracting(selectedIndexes).count
        onFinish?(GameLevelResult(
            levelId: level.levelId,
            score: max(0, correct * 20 - wrong * 5),
            correctCount: correct,
            wrongCount: wrong,
            elapsedSeconds: Date().timeIntervalSince(startDate ?? Date()),
            payload: ["selected": selectedIndexes.sorted().map(String.init).joined(separator: ",")]
        ))
    }
}
