import AVFoundation
import SnapKit
import UIKit

/// 反馈已收到过渡页：播放包内 `retention_feedback_received.mp4`（文案在片内），**播完立即**进试用方案页
final class SubscriptionFeedbackReceivedViewController: UIViewController {
    var onStartupFlowFinished: (() -> Void)?

    private let videoView = HGSubscriptionPageVideoView()
    private var safetyTimer: Timer?
    private var didAdvance = false

    private var feedbackVideoURL: URL? {
        Bundle.main.url(forResource: "retention_feedback_received", withExtension: "mp4")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 220 / 255, green: 241 / 255, blue: 243 / 255, alpha: 1)

        videoView.videoGravity = .resizeAspectFill
        view.addSubview(videoView)
        videoView.snp.makeConstraints { $0.edges.equalToSuperview() }

        guard let url = feedbackVideoURL else {
            #if DEBUG
            print("[Subscription] retention_feedback_received.mp4 missing in bundle")
            #endif
            return
        }
        videoView.loadFileURL(url, loops: false) { [weak self] in
            self?.advanceToTrialOffer()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        SubscriptionFlowPresenter.guardSubscriptionFunnelForVip(from: self, onStartupFlowFinished: onStartupFlowFinished)
        guard let url = feedbackVideoURL else {
            scheduleSafetyAdvance(after: 1.6)
            return
        }
        videoView.play()
        scheduleSafetyAdvance(after: Self.expectedPlaybackSeconds(for: url) + 0.25)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        videoView.pause()
        safetyTimer?.invalidate()
    }

    /// 仅防 `DidPlayToEnd` 未回调；正常路径播完 **0 秒** 额外停留即跳转
    private func scheduleSafetyAdvance(after interval: TimeInterval) {
        safetyTimer?.invalidate()
        safetyTimer = Timer.scheduledTimer(withTimeInterval: max(interval, 0.5), repeats: false) { [weak self] _ in
            self?.advanceToTrialOffer()
        }
    }

    private static func expectedPlaybackSeconds(for url: URL) -> TimeInterval {
        let asset = AVURLAsset(url: url)
        let seconds = CMTimeGetSeconds(asset.duration)
        return seconds.isFinite && seconds > 0 ? seconds : 2
    }

    private func advanceToTrialOffer() {
        guard !didAdvance else { return }
        didAdvance = true
        safetyTimer?.invalidate()

        let offer = SubscriptionTrialOfferViewController()
        offer.onStartupFlowFinished = onStartupFlowFinished
        navigationController?.setViewControllers([offer], animated: true)
    }
}
