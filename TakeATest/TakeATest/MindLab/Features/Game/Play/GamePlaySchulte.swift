import UIKit
import SnapKit

extension GamePlayViewController {
    func showSchulteVideo() {
        stage = .trackingVideo
        levelStartDate = Date()
        levelLabel.text = levelTitle(for: level.level)
        setScrollBottomInset(82)
        bottomButton.setTitle("找完啦", for: .normal)
        bottomButton.configuration?.baseBackgroundColor = .black
        bottomButton.isEnabled = true
        bottomButton.isHidden = false

        let trainingView: UIView
        if case .video(let url, let shouldLoop) = level.media {
            let mediaView = GameMediaView()
            trackingMediaView = mediaView
            mediaView.configure(media: .video(url: url, loop: shouldLoop))
            mediaView.backgroundColor = UIColor(hex: 0x071A32)
            trainingView = mediaView
        } else {
            let placeholder = SchulteTargetView(numbers: Array(1...9).shuffled()) { _ in }
            placeholder.isUserInteractionEnabled = false
            trainingView = placeholder
        }
        trainingView.layer.cornerRadius = 12
        trainingView.layer.borderWidth = 8
        trainingView.layer.borderColor = UIColor.white.cgColor
        trainingView.clipsToBounds = true

        let elapsedLabel = UILabel()
        elapsedLabel.text = "当前用时：0分0秒"
        elapsedLabel.font = UIFont(name: "PingFangSC-Semibold", size: 16) ?? .systemFont(ofSize: 16, weight: .semibold)
        elapsedLabel.textColor = .white
        elapsedLabel.textAlignment = .center

        let trainingWrapper = UIView()
        trainingWrapper.addSubview(trainingView)
        trainingView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.centerX.equalToSuperview()
            make.width.equalTo(319).priority(.high)
            make.left.greaterThanOrEqualToSuperview()
            make.right.lessThanOrEqualToSuperview()
            make.height.equalTo(trainingView.snp.width).multipliedBy(364.0 / 319.0)
        }

        replaceContent {
            contentStack.addArrangedSubview(trainingWrapper)
            contentStack.addArrangedSubview(elapsedLabel)
        }
        trackingMediaView?.play()

        timer?.invalidate()
        updateSchulteElapsedLabel(elapsedLabel)
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self, weak elapsedLabel] _ in
            guard let self, let elapsedLabel, case .trackingVideo = self.stage else { return }
            self.updateSchulteElapsedLabel(elapsedLabel)
        }
    }

    private func updateSchulteElapsedLabel(_ label: UILabel) {
        let seconds = max(0, Int(Date().timeIntervalSince(levelStartDate ?? Date())))
        label.text = "当前用时：\(seconds / 60)分\(seconds % 60)秒"
    }
}
