import UIKit
import SnapKit

extension GamePlayViewController {
    func showMemoryPreview(_ config: ColorBlockMemoryConfig) {
        stage = .memoryPreview
        countdownRingView = nil
        selectedMemoryIndexes.removeAll()
        levelLabel.text = levelTitle(for: level.level)
        setScrollBottomInset(82)
        bottomButton.isHidden = true

        let instruction = promptLabel("请记住紫色方块的位置")
        let grid = MemoryGridView(config: config) { [weak self] indexes in
            guard let self else { return }
            self.selectedMemoryIndexes = indexes
            let targetCount = Set(config.highlightIndexes + config.extraHighlightIndexes).count
            let ready = indexes.count == targetCount
            self.bottomButton.isEnabled = ready
            self.bottomButton.configuration?.baseBackgroundColor = ready ? .black : UIColor.black.withAlphaComponent(0.35)
        }
        replaceContent {
            let centeredContent = UIStackView(arrangedSubviews: [grid, instruction])
            centeredContent.axis = .vertical
            centeredContent.alignment = .fill
            centeredContent.spacing = 18

            let wrapper = UIView()
            wrapper.addSubview(centeredContent)
            centeredContent.snp.makeConstraints { make in
                make.centerY.equalToSuperview()
                make.left.right.equalToSuperview()
            }
            contentStack.addArrangedSubview(wrapper)
            wrapper.snp.makeConstraints { make in
                make.height.equalTo(scrollView.frameLayoutGuide).offset(-32)
            }
        }

        countdownTimer?.invalidate()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: max(0.5, config.showSeconds), repeats: false) { [weak self] _ in
            guard let self, case .memoryPreview = self.stage else { return }
            grid.beginAnswering()
            instruction.text = "请点击刚才出现的紫色方块"
            self.stage = .playing
            self.levelStartDate = Date()
            self.bottomButton.setTitle("确定", for: .normal)
            self.bottomButton.configuration?.baseBackgroundColor = UIColor.black.withAlphaComponent(0.35)
            self.bottomButton.isEnabled = false
            self.bottomButton.isHidden = false
        }
    }
}
