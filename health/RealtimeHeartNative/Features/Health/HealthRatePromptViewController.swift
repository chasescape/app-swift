import SnapKit
import StoreKit
import UIKit

/// 好评引导弹窗（Figma `1713:39855`）
final class HealthRatePromptViewController: UIViewController {
    var onFiveStar: (() -> Void)?
    var onDismiss: (() -> Void)?

    private let dimView = UIView()
    private let cardView = UIView()
    private let heroView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let rateButton = UIButton(type: .system)
    private let notUsefulButton = UIButton(type: .system)
    private let closeButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        configure()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if cardView.alpha > 0.9, cardView.transform == .identity { return }
        cardView.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
        cardView.alpha = 0
        closeButton.alpha = 0
        dimView.alpha = 0
        UIView.animate(
            withDuration: 0.28,
            delay: 0,
            usingSpringWithDamping: 0.86,
            initialSpringVelocity: 0.6,
            options: [.curveEaseOut]
        ) {
            self.dimView.alpha = 1
            self.cardView.alpha = 1
            self.cardView.transform = .identity
            self.closeButton.alpha = 1
        }
    }

    private func configure() {
        dimView.backgroundColor = UIColor.black.withAlphaComponent(0.2)
        view.addSubview(dimView)
        dimView.snp.makeConstraints { $0.edges.equalToSuperview() }

        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 20
        cardView.clipsToBounds = true
        view.addSubview(cardView)
        cardView.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.centerY.equalToSuperview().offset(-24)
            $0.width.equalTo(271)
            $0.height.equalTo(291)
        }

        heroView.image = UIImage(named: "health_rate_prompt_hero")
        heroView.contentMode = .scaleAspectFit
        heroView.transform = CGAffineTransform(rotationAngle: -2.82 * .pi / 180)
        cardView.addSubview(heroView)
        heroView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(17)
            $0.centerX.equalToSuperview()
            $0.size.equalTo(111)
        }

        titleLabel.text = "我的表现怎么样?"
        titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        titleLabel.textColor = AppColor.text
        titleLabel.textAlignment = .center
        cardView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(136)
            $0.leading.trailing.equalToSuperview().inset(16)
        }

        subtitleLabel.text = "你的意见对我们十分重要"
        subtitleLabel.font = .systemFont(ofSize: 16)
        subtitleLabel.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        subtitleLabel.textAlignment = .center
        cardView.addSubview(subtitleLabel)
        subtitleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(166)
            $0.leading.trailing.equalToSuperview().inset(16)
        }

        rateButton.setTitle("五星好评", for: .normal)
        rateButton.setTitleColor(.white, for: .normal)
        rateButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        rateButton.backgroundColor = AppColor.primary
        rateButton.layer.cornerRadius = 22
        rateButton.addTarget(self, action: #selector(rateTapped), for: .touchUpInside)
        cardView.addSubview(rateButton)
        rateButton.snp.makeConstraints {
            $0.top.equalToSuperview().offset(206)
            $0.centerX.equalToSuperview()
            $0.width.equalTo(205)
            $0.height.equalTo(44)
        }

        notUsefulButton.setTitle("不好用", for: .normal)
        notUsefulButton.setTitleColor(UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1), for: .normal)
        notUsefulButton.titleLabel?.font = .systemFont(ofSize: 12)
        notUsefulButton.addTarget(self, action: #selector(dismissTapped), for: .touchUpInside)
        cardView.addSubview(notUsefulButton)
        notUsefulButton.snp.makeConstraints {
            $0.top.equalToSuperview().offset(256)
            $0.centerX.equalToSuperview()
            $0.height.equalTo(24)
        }

        var closeConfig = UIButton.Configuration.plain()
        closeConfig.image = UIImage(named: "health_rate_prompt_close")
        closeConfig.contentInsets = NSDirectionalEdgeInsets(top: 10.5, leading: 10.5, bottom: 10.5, trailing: 10.5)
        closeButton.configuration = closeConfig
        closeButton.addTarget(self, action: #selector(dismissTapped), for: .touchUpInside)
        view.addSubview(closeButton)
        closeButton.snp.makeConstraints {
            $0.top.equalTo(cardView.snp.bottom).offset(14.5)
            $0.centerX.equalToSuperview()
            $0.size.equalTo(44)
        }
    }

    @objc private func rateTapped() {
        onFiveStar?()
        // 须先完全关掉全屏自定义层再调起系统评分，否则透明遮罩会挡住系统弹窗的「提交」
        dismissAnimated { [weak self] in
            self?.requestSystemReviewAfterOverlayRemoved()
        }
    }

    @objc private func dismissTapped() {
        onDismiss?()
        dismissAnimated()
    }

    private func requestSystemReviewAfterOverlayRemoved() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            if #available(iOS 14.0, *) {
                let scene = UIApplication.shared.connectedScenes
                    .compactMap { $0 as? UIWindowScene }
                    .first { $0.activationState == .foregroundActive }
                if let scene {
                    SKStoreReviewController.requestReview(in: scene)
                    return
                }
            }
            SKStoreReviewController.requestReview()
        }
    }

    private func dismissAnimated(completion: (() -> Void)? = nil) {
        view.isUserInteractionEnabled = false
        UIView.animate(withDuration: 0.2, animations: {
            self.dimView.alpha = 0
            self.cardView.alpha = 0
            self.cardView.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
            self.closeButton.alpha = 0
        }, completion: { _ in
            self.dismiss(animated: false) {
                completion?()
            }
        })
    }
}

/// 进入主界面后弹出好评引导（仅本地「未弹过」门控；不读审核态、不读后台 CL_MARK）。
enum HealthRatePromptPresenter {
    private static let didPresentKey = "health.ratePrompt.didPresent"
    private static let legacyAttemptedKey = "health.ratePrompt.firstHomeAttempted"
    private static var isPresenting = false

    static func presentIfNeeded(from host: UIViewController) {
        migrateLegacyAttemptedFlagIfNeeded()
        guard !UserDefaults.standard.bool(forKey: didPresentKey) else { return }
        guard !isPresenting else { return }

        isPresenting = true
        Task { @MainActor in
            defer { isPresenting = false }
            await attemptPresentation(from: host, retry: 0)
        }
    }

    /// DEBUG：Scheme 参数 `-ResetHealthRatePrompt` 清空已弹标记
    static func resetForDebuggingIfNeeded() {
        #if DEBUG
        guard ProcessInfo.processInfo.arguments.contains("-ResetHealthRatePrompt") else { return }
        UserDefaults.standard.removeObject(forKey: didPresentKey)
        UserDefaults.standard.removeObject(forKey: legacyAttemptedKey)
        #endif
    }

    private static func migrateLegacyAttemptedFlagIfNeeded() {
        // 旧版在配置拉取失败时也会写 true，清掉以便按新逻辑重试
        guard UserDefaults.standard.object(forKey: legacyAttemptedKey) != nil else { return }
        UserDefaults.standard.removeObject(forKey: legacyAttemptedKey)
    }

    @MainActor
    private static func attemptPresentation(from host: UIViewController, retry: Int) async {
        guard host.view.window != nil else { return }
        if host.presentedViewController != nil {
            guard retry < 8 else { return }
            try? await Task.sleep(nanoseconds: 500_000_000)
            await attemptPresentation(from: host, retry: retry + 1)
            return
        }

        UserDefaults.standard.set(true, forKey: didPresentKey)
        let prompt = HealthRatePromptViewController()
        prompt.modalPresentationStyle = .overFullScreen
        prompt.modalTransitionStyle = .crossDissolve
        host.present(prompt, animated: false)
    }
}
