//
//  GameMediaView.swift
//  MindLab
//

import AVFoundation
import UIKit
import SnapKit
import Kingfisher

final class GameMediaView: UIView {
    var onVideoEnded: (() -> Void)?

    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private let imageView = UIImageView()
    private var endObserver: NSObjectProtocol?
    private var statusObservation: NSKeyValueObservation?
    private var loop = false
    private var wantsToPlay = false
    private var didReachEnd = false
    private var isSeekingToStart = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        applyCardStyle(fill: .secondarySystemBackground, radius: AppTheme.Radius.small)
        imageView.contentMode = .scaleAspectFit
        addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer?.frame = bounds
    }

    func configure(media: GameMediaDTO?) {
        stop()
        imageView.image = nil
        guard let media else { return }

        switch media {
        case .image(let url):
            loadImage(from: url)
        case .video(let url, let loop):
            configureVideo(url: url, loop: loop)
        }
    }

    func play() {
        wantsToPlay = true
        guard let player else { return }
        didReachEnd = false
        isSeekingToStart = true
        player.seek(to: .zero, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self, weak player] finished in
            guard let self else { return }
            self.isSeekingToStart = false
            guard finished, self.wantsToPlay else { return }
            player?.play()
        }
    }

    func pause() {
        wantsToPlay = false
        player?.pause()
    }

    func resume() {
        wantsToPlay = true
        guard let player else { return }
        if didReachEnd {
            didReachEnd = false
            isSeekingToStart = true
            player.seek(to: .zero, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self, weak player] finished in
                guard let self else { return }
                self.isSeekingToStart = false
                guard finished, self.wantsToPlay else { return }
                player?.play()
            }
        } else {
            player.play()
        }
    }

    func stop() {
        if let endObserver {
            NotificationCenter.default.removeObserver(endObserver)
            self.endObserver = nil
        }
        wantsToPlay = false
        didReachEnd = false
        isSeekingToStart = false
        statusObservation?.invalidate()
        statusObservation = nil
        player?.pause()
        player = nil
        playerLayer?.removeFromSuperlayer()
        playerLayer = nil
    }

    private func configureVideo(url: URL, loop: Bool) {
        self.loop = loop
        let player = AVPlayer(url: url)
        guard let item = player.currentItem else { return }
        player.automaticallyWaitsToMinimizeStalling = true
        let layer = AVPlayerLayer(player: player)
        layer.videoGravity = .resizeAspect
        self.player = player
        self.playerLayer = layer
        self.layer.insertSublayer(layer, at: 0)

#if DEBUG
        debugPrint("[GameMedia] video URL:", url.absoluteString)
#endif
        statusObservation = item.observe(\.status, options: [.initial, .new]) { [weak self] item, _ in
            DispatchQueue.main.async {
                guard let self else { return }
                switch item.status {
                case .readyToPlay:
                    if self.wantsToPlay, !self.isSeekingToStart { self.player?.play() }
                case .failed:
                    debugPrint("[-GameMediaError]", url.absoluteString, item.error as Any)
                default:
                    break
                }
            }
        }

        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            if self.loop {
                self.didReachEnd = false
                self.isSeekingToStart = true
                self.player?.seek(to: .zero, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] finished in
                    guard let self else { return }
                    self.isSeekingToStart = false
                    guard finished, self.wantsToPlay else { return }
                    self.player?.play()
                }
            } else {
                self.didReachEnd = true
                self.onVideoEnded?()
            }
        }
    }

    private func loadImage(from url: URL) {
        imageView.kf.cancelDownloadTask()
        if url.isFileURL {
            imageView.image = UIImage(contentsOfFile: url.path)
            return
        }
        imageView.kf.setImage(with: url, options: [.transition(.fade(0.2)), .cacheOriginalImage])
    }
}
