import UIKit
import SnapKit

extension GamePlayViewController {
    func showTrackingVideo() {
        stage = .trackingVideo
        levelLabel.text = levelTitle(for: level.level)
        setScrollBottomInset(16)
        bottomButton.isHidden = true

        let preview: UIView
        if case .video(let url, _) = level.media {
            let mediaView = GameMediaView()
            trackingMediaView = mediaView
            mediaView.onVideoEnded = { [weak self] in
                guard let self, case .trackingVideo = self.stage else { return }
                self.showPlaying()
            }
            mediaView.configure(media: .video(url: url, loop: false))
            preview = mediaView
        } else {
            preview = TrackingBoardView()
        }

        replaceContent {
            let card = UIView()
            card.backgroundColor = .white
            card.layer.cornerRadius = 14
            card.clipsToBounds = true
            let darkPanel = UIView()
            darkPanel.backgroundColor = UIColor(hex: 0x050B15)
            darkPanel.layer.cornerRadius = 10
            darkPanel.clipsToBounds = true
            card.addSubview(darkPanel)
            darkPanel.snp.makeConstraints { $0.edges.equalToSuperview().inset(8) }

            let heading = UILabel()
            heading.text = "今天做视觉追踪"
            heading.font = UIFont(name: "PingFangSC-Semibold", size: 18) ?? .systemFont(ofSize: 18, weight: .semibold)
            heading.textColor = UIColor(hex: 0xD8F6FF)
            heading.textAlignment = .center
            heading.layer.shadowColor = UIColor(hex: 0x20BFFF).cgColor
            heading.layer.shadowOpacity = 0.9
            heading.layer.shadowRadius = 8
            darkPanel.addSubview(heading)
            darkPanel.addSubview(preview)
            heading.snp.makeConstraints { make in
                make.top.equalToSuperview().offset(8)
                make.left.right.equalToSuperview().inset(12)
            }
            preview.snp.remakeConstraints { make in
                make.top.equalTo(heading.snp.bottom).offset(24)
                make.left.right.equalToSuperview().inset(18)
                make.bottom.equalToSuperview().inset(12)
            }
            preview.backgroundColor = UIColor(hex: 0x071A32)
            preview.layer.cornerRadius = 10
            preview.layer.borderWidth = 1
            preview.layer.borderColor = UIColor(hex: 0x49BFFF).cgColor
            preview.clipsToBounds = true

            if trackingMediaView == nil {
                let playIcon = UIImageView(image: UIImage(systemName: "play.fill"))
                playIcon.tintColor = UIColor.white.withAlphaComponent(0.8)
                playIcon.contentMode = .scaleAspectFit
                darkPanel.addSubview(playIcon)
                playIcon.snp.makeConstraints { make in
                    make.center.equalTo(preview)
                    make.size.equalTo(22)
                }
            }
            let cardWrapper = UIView()
            cardWrapper.addSubview(card)
            card.snp.makeConstraints { make in
                make.top.bottom.equalToSuperview()
                make.centerX.equalToSuperview()
                make.width.equalTo(319).priority(.high)
                make.left.greaterThanOrEqualToSuperview()
                make.right.lessThanOrEqualToSuperview()
                make.height.equalTo(card.snp.width).multipliedBy(364.0 / 319.0)
            }
            contentStack.addArrangedSubview(cardWrapper)
            let instruction = promptLabel("请盯住画圈的小球")
            instruction.font = UIFont(name: "PingFangSC-Semibold", size: 15) ?? .systemFont(ofSize: 15, weight: .semibold)
            trackingInstructionLabel = instruction
            contentStack.addArrangedSubview(instruction)
        }
        trackingMediaView?.play()
        if trackingMediaView == nil {
            countdownTimer?.invalidate()
            countdownTimer = Timer.scheduledTimer(withTimeInterval: 3, repeats: false) { [weak self] _ in
                guard let self, case .trackingVideo = self.stage else { return }
                self.showPlaying()
            }
        }
    }
}
