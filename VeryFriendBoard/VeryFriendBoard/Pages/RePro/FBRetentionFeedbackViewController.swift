//
//  FBRetentionFeedbackViewController.swift
//  VeryFriendBoard
//
//  Created by xmiles on 23/7/2026.
//

import AVFoundation
import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

final class FBRetentionFeedbackViewController: UIViewController {
    var onAnimationFinished: (() -> Void)?

    private let backgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = /* 反馈已收到 */ "d02PQRz4RxYHFatme5LBGw==".qr_decrypt()
        label.textColor = UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
        label.font = .systemFont(ofSize: adaptView(adapt: 20), weight: .medium)
        label.textAlignment = .center
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = /* 我们将为您推荐更合适的方案 */ "3WNIN0gIuLOesxJ3+Dd34KEJlNWKq1XPzcCHjt2mRUWkhlmZZKTFtjVEfzPzsgJe".qr_decrypt()
        label.textColor = UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt())
        label.font = .systemFont(ofSize: adaptView(adapt: 18), weight: .regular)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private var player: AVQueuePlayer?
    private var playerLooper: AVPlayerLooper?
    private var playerLayer: AVPlayerLayer?
    private var hasTriggeredTransition = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.addSubview(backgroundView)
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        setupConstraints()
        setupVideoPlayer()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        player?.play()
        triggerTransitionIfNeeded()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        player?.pause()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = backgroundView.bounds
    }

    private func setupConstraints() {
        backgroundView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        titleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(adaptView(adapt: 404))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 24))
        }

        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(adaptView(adapt: 12))
            make.centerX.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 48))
        }
    }

    private func setupVideoPlayer() {
        guard let url = Bundle.main.url(forResource: /* survey_animation */ "DGiY30WGuFznkapi0ck8T4+0LKuZoecscJVTdfws7h4=".qr_decrypt(), withExtension: /* mp4 */ "7pryOSB93JfK+mD0qoZfrg==".qr_decrypt()) else {
            return
        }

        let item = AVPlayerItem(url: url)
        let queuePlayer = AVQueuePlayer(playerItem: item)
        queuePlayer.isMuted = true
        queuePlayer.actionAtItemEnd = .none

        let layer = AVPlayerLayer(player: queuePlayer)
        layer.videoGravity = .resizeAspectFill
        backgroundView.layer.addSublayer(layer)

        player = queuePlayer
        playerLayer = layer
        playerLooper = AVPlayerLooper(player: queuePlayer, templateItem: item)
    }

    private func triggerTransitionIfNeeded() {
        guard !hasTriggeredTransition else { return }
        hasTriggeredTransition = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { [weak self] in
            self?.onAnimationFinished?()
        }
    }
}
