import AVFoundation
import UIKit

/// 订阅相关页顶区 / 背景：播放后台 `pageMaterialUrl`（一般为 mp4），静音循环。
final class HGSubscriptionPageVideoView: UIView {
    private static var preparedPlayer: (url: URL, player: AVPlayer)?
    private static var prerollStatusObserver: NSKeyValueObservation?

    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private var endObserver: NSObjectProtocol?
    private var firstFrameObserver: NSKeyValueObservation?
    private var loadedURL: URL?
    private var loops = true
    private var onPlaybackEnded: (() -> Void)?

    var videoGravity: AVLayerVideoGravity = .resizeAspectFill {
        didSet { playerLayer?.videoGravity = videoGravity }
    }

    override class var layerClass: AnyClass { AVPlayerLayer.self }

    deinit {
        tearDownPlayer()
    }

    /// 策略一返回就缓冲首帧，页面创建时直接接管已预热的 player。
    @MainActor
    static func preloadRemoteURL(_ url: URL?) {
        guard let url, preparedPlayer?.url != url else { return }
        prerollStatusObserver = nil
        let item = AVPlayerItem(url: url)
        item.preferredForwardBufferDuration = 2
        let player = AVPlayer(playerItem: item)
        player.isMuted = true
        preparedPlayer = (url, player)
        // AVPlayer 创建后仍是 unknown；只有 readyToPlay 才能调用 preroll。
        if player.status == .readyToPlay {
            player.preroll(atRate: 1, completionHandler: { _ in })
        } else {
            let playerID = ObjectIdentifier(player)
            prerollStatusObserver = player.observe(\.status, options: [.initial, .new]) { _, _ in
                DispatchQueue.main.async {
                    guard let player = preparedPlayer?.player,
                          ObjectIdentifier(player) == playerID else { return }
                    switch player.status {
                    case .readyToPlay:
                        prerollStatusObserver = nil
                        player.preroll(atRate: 1, completionHandler: { _ in })
                    case .failed:
                        prerollStatusObserver = nil
                    default:
                        break
                    }
                }
            }
        }
    }

    func loadRemoteURL(_ url: URL?) {
        guard url != loadedURL else { return }
        Self.preloadRemoteURL(url)
        let prepared = Self.takePreparedPlayer(for: url)
        loadFileURL(url, loops: true, onPlaybackEnded: nil, waitForFirstFrame: true, preparedPlayer: prepared)
    }

    @MainActor
    private static func takePreparedPlayer(for url: URL?) -> AVPlayer? {
        guard let url, preparedPlayer?.url == url else { return nil }
        prerollStatusObserver = nil
        let player = preparedPlayer?.player
        preparedPlayer = nil
        return player
    }

    /// 本地或远程文件；`loops == false` 时播完回调 `onPlaybackEnded`（仍发系统 end 通知）。
    func loadFileURL(
        _ url: URL?,
        loops: Bool = true,
        onPlaybackEnded: (() -> Void)? = nil,
        waitForFirstFrame: Bool = false,
        preparedPlayer: AVPlayer? = nil
    ) {
        guard url != loadedURL else { return }
        tearDownPlayer()
        loadedURL = url
        self.loops = loops
        self.onPlaybackEnded = onPlaybackEnded
        guard let url else { return }

        let item = preparedPlayer?.currentItem ?? AVPlayerItem(url: url)
        item.preferredForwardBufferDuration = 2
        let player = preparedPlayer ?? AVPlayer(playerItem: item)
        player.isMuted = true
        self.player = player

        let layer = layer as! AVPlayerLayer
        layer.player = player
        layer.videoGravity = videoGravity
        layer.opacity = waitForFirstFrame ? 0 : 1
        playerLayer = layer

        if waitForFirstFrame {
            firstFrameObserver = layer.observe(\.isReadyForDisplay, options: [.initial, .new]) { [weak self] layer, _ in
                guard layer.isReadyForDisplay else { return }
                DispatchQueue.main.async { [weak self] in
                    guard let self, self.loadedURL == url, self.playerLayer === layer else { return }
                    self.firstFrameObserver = nil
                    let fade = CABasicAnimation(keyPath: "opacity")
                    fade.fromValue = 0
                    fade.toValue = 1
                    fade.duration = 0.25
                    layer.add(fade, forKey: "firstFrameReveal")
                    layer.opacity = 1
                }
            }
        }

        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self, weak player] _ in
            guard let self else { return }
            if self.loops {
                player?.seek(to: .zero)
                player?.play()
            } else {
                self.onPlaybackEnded?()
            }
        }
    }

    func play() {
        player?.play()
    }

    func pause() {
        player?.pause()
    }

    private func tearDownPlayer() {
        pause()
        firstFrameObserver = nil
        if let endObserver {
            NotificationCenter.default.removeObserver(endObserver)
            self.endObserver = nil
        }
        onPlaybackEnded = nil
        player = nil
        (layer as? AVPlayerLayer)?.player = nil
        (layer as? AVPlayerLayer)?.removeAnimation(forKey: "firstFrameReveal")
        playerLayer = nil
    }
}
