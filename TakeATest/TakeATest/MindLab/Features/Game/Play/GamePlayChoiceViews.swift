import UIKit
import SnapKit

extension GamePlayViewController {
    func choiceGrid(_ config: ChoiceVideoConfig) -> UIView {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        for rowIndex in 0..<2 {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 8
            row.distribution = .fillEqually
            config.options.dropFirst(rowIndex * 5).prefix(5).forEach { option in
                let button = UIButton(type: .system)
                button.setTitle(option.text ?? option.id, for: .normal)
                button.titleLabel?.font = .systemFont(ofSize: 15, weight: .heavy)
                button.setTitleColor(UIColor(hex: 0x101010), for: .normal)
                button.backgroundColor = .white
                button.layer.cornerRadius = 12
                button.tag = Int(option.id) ?? 0
                button.accessibilityIdentifier = option.id
                button.snp.makeConstraints { $0.height.equalTo(42) }
                button.addTarget(self, action: #selector(didChooseOption(_:)), for: .touchUpInside)
                row.addArrangedSubview(button)
            }
            stack.addArrangedSubview(row)
        }
        return stack
    }

    func showSchulteGrid(_ config: SchulteGridConfig) {
        bottomButton.isHidden = true
        let board = SchulteTargetView(numbers: config.numbers) { [weak self] number in
            guard let self else { return }
            if number == self.nextSchulteNumber {
                self.nextSchulteNumber += 1
                if self.nextSchulteNumber > config.numbers.count { self.submitCurrentLevel() }
            } else {
                self.schulteMistakes += 1
            }
        }
        contentStack.addArrangedSubview(board)
        contentStack.addArrangedSubview(promptLabel("从 1 开始，依次找到所有数字"))
    }

}
