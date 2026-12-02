import UIKit
import SnapKit

final class StroopGameView: UIView, GameLevelView {
    var onFinish: ((GameLevelResult) -> Void)?

    private var level: GameLevelDTO?
    private var startDate: Date?
    private let grid = UIStackView()
    private let finishButton = PrimaryButton(title: "结束")

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(level: GameLevelDTO) {
        self.level = level
        guard case .stroop(let config) = level.config else { return }
        buildGrid(config)
    }

    func start() {
        startDate = Date()
    }

    private func setupUI() {
        grid.axis = .vertical
        grid.spacing = 8
        grid.distribution = .fillEqually
        finishButton.addTarget(self, action: #selector(finish), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [grid, finishButton])
        stack.axis = .vertical
        stack.spacing = 16
        addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func buildGrid(_ config: StroopConfig) {
        grid.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let columnCount = Int(ceil(sqrt(Double(max(config.items.count, 1)))))
        var index = 0
        while index < config.items.count {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 8
            row.distribution = .fillEqually
            for _ in 0..<columnCount {
                guard index < config.items.count else {
                    row.addArrangedSubview(UIView())
                    continue
                }
                let item = config.items[index]
                let label = UILabel()
                label.text = item.text
                label.textAlignment = .center
                label.font = AppTheme.Font.title(22)
                label.textColor = UIColor(hexString: item.displayColorHex)
                label.backgroundColor = .secondarySystemBackground
                label.layer.cornerRadius = 8
                label.clipsToBounds = true
                row.addArrangedSubview(label)
                index += 1
            }
            grid.addArrangedSubview(row)
        }
    }

    @objc private func finish() {
        guard let level else { return }
        onFinish?(GameLevelResult(
            levelId: level.levelId,
            score: 100,
            correctCount: 0,
            wrongCount: 0,
            elapsedSeconds: Date().timeIntervalSince(startDate ?? Date()),
            payload: [:]
        ))
    }
}
