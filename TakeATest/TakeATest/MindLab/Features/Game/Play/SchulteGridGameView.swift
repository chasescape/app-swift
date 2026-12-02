//
//  GameLevelViews.swift
//  MindLab
//

import UIKit
import SnapKit

final class SchulteGridGameView: UIView, GameLevelView {
    var onFinish: ((GameLevelResult) -> Void)?

    private var level: GameLevelDTO?
    private var config: SchulteGridConfig?
    private var nextNumber = 1
    private var wrongCount = 0
    private var startDate: Date?
    private let mediaView = GameMediaView()
    private let grid = UIStackView()
    private let finishButton = PrimaryButton(title: "结束")

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(level: GameLevelDTO) {
        self.level = level
        guard case .schulteGrid(let config) = level.config else { return }
        self.config = config
        mediaView.configure(media: level.media)
        buildGrid(config)
    }

    func start() {
        nextNumber = 1
        wrongCount = 0
        startDate = Date()
        mediaView.play()
    }

    func stop() {
        mediaView.stop()
    }

    private func setupUI() {
        grid.axis = .vertical
        grid.spacing = 8
        grid.distribution = .fillEqually
        finishButton.addTarget(self, action: #selector(finish), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [mediaView, grid, finishButton])
        stack.axis = .vertical
        stack.spacing = 16
        addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        mediaView.snp.makeConstraints { make in
            make.height.equalToSuperview().multipliedBy(0.32)
        }
    }

    private func buildGrid(_ config: SchulteGridConfig) {
        grid.arrangedSubviews.forEach { $0.removeFromSuperview() }
        var index = 0
        for _ in 0..<config.rows {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 8
            row.distribution = .fillEqually
            for _ in 0..<config.columns {
                let button = UIButton(type: .system)
                let number = config.numbers.indices.contains(index) ? config.numbers[index] : index + 1
                button.setTitle("\(number)", for: .normal)
                button.titleLabel?.font = AppTheme.Font.title(24)
                button.backgroundColor = .systemBackground
                button.layer.cornerRadius = 8
                button.layer.borderWidth = 1
                button.layer.borderColor = AppTheme.Color.cardBorder.cgColor
                button.tag = number
                button.addTarget(self, action: #selector(tapNumber(_:)), for: .touchUpInside)
                row.addArrangedSubview(button)
                index += 1
            }
            grid.addArrangedSubview(row)
        }
    }

    @objc private func tapNumber(_ sender: UIButton) {
        guard startDate != nil else { return }
        if sender.tag == nextNumber {
            sender.backgroundColor = AppTheme.Color.softGreen
            sender.isEnabled = false
            nextNumber += 1
            if nextNumber > (config?.numbers.count ?? 0) {
                finish()
            }
        } else {
            wrongCount += 1
            sender.backgroundColor = AppTheme.Color.softCoral
        }
    }

    @objc private func finish() {
        guard let level else { return }
        let elapsed = Date().timeIntervalSince(startDate ?? Date())
        onFinish?(GameLevelResult(
            levelId: level.levelId,
            score: max(0, 100 - wrongCount * 5),
            correctCount: max(0, nextNumber - 1),
            wrongCount: wrongCount,
            elapsedSeconds: elapsed,
            payload: [:]
        ))
    }
}
