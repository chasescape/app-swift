//
//  openAnimationViewController.swift
//  Demo
//
//  Created by xmiles on 13/7/2026.
//

import AVFoundation
import CoreText
import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

final class openAnimationViewController: UIViewController {
    private static var isTitleFontRegistered = false
    private static var titleFontDescriptor: CTFontDescriptor?

    private let backgroundView: UIView = {
        let view = UIView()
        view.clipsToBounds = true
        view.backgroundColor = UIColor.hex("DFE1F8")
        return view
    }()

    private let closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.8)
        button.layer.cornerRadius = adaptView(adapt: 8)
        button.tintColor = UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt())
        button.setImage(UIImage(systemName: /* xmark */ "NVP7CGcDjoSNZB4jM9p4fg==".qr_decrypt()), for: .normal)
        button.hitFWWWEdgeInsets = UIEdgeInsets(top: -10, left: -10, bottom: -10, right: -10)
//        button.isHidden = true
        return button
    }()

    private let openButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt())
        button.layer.cornerRadius = adaptView(adapt: 22.5)
        button.setTitle(/* 去开启 */ "ttsDK0/SscX8ZI0K1P+azw==".qr_decrypt(), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .semibold)
        return button
    }()

    // MARK: - Troubleshoot Popup Views
    private let troubleshootDimmingView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        view.isHidden = true
        view.alpha = 0
        return view
    }()

    private let troubleshootPopupView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = adaptView(adapt: 20)
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.clipsToBounds = true
        view.isHidden = true
        return view
    }()

    private let troubleshootTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "没有找到键盘？"
        label.font = .systemFont(ofSize: adaptView(adapt: 18), weight: .bold)
        label.textColor = UIColor(hex: "222222")
        label.textAlignment = .center
        return label
    }()

    private let troubleshootContentLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.textAlignment = .left
        return label
    }()

    private let troubleshootDismissButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor(hex: "4FA5FF")
        button.layer.cornerRadius = adaptView(adapt: 22.5)
        button.setTitle("知道了", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .medium)
        return button
    }()

    private var player: AVQueuePlayer?
    private var playerLooper: AVPlayerLooper?
    private var playerLayer: AVPlayerLayer?
    private var hasTrackedShown = false
    private var hasEnteredBackground = false
    private var hasLeftToSettings = false

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        if !Self.isTitleFontRegistered,
           let dataAsset = NSDataAsset(name: /* TBMCYXT */ "PWmsxdaSV1Q26qBInjv0KA==".qr_decrypt()),
           let descriptors = CTFontManagerCreateFontDescriptorsFromData(dataAsset.data as CFData) as? [CTFontDescriptor],
           let descriptor = descriptors.first {
            Self.titleFontDescriptor = descriptor
            Self.isTitleFontRegistered = true
        }

        view.addSubview(backgroundView)
        view.addSubview(closeButton)
        view.addSubview(openButton)
        view.addSubview(troubleshootDimmingView)
        view.addSubview(troubleshootPopupView)

        troubleshootPopupView.addSubview(troubleshootTitleLabel)
        troubleshootPopupView.addSubview(troubleshootContentLabel)
        troubleshootPopupView.addSubview(troubleshootDismissButton)

        setupTroubleshootContent()
        setupConstraints()
        setupVideoPlayer()
        setupNotifications()

        closeButton.addTarget(self, action: #selector(handleCloseTap), for: .touchUpInside)
        openButton.addTarget(self, action: #selector(handleOpenTap), for: .touchUpInside)
        troubleshootDismissButton.addTarget(self, action: #selector(handleTroubleshootDismissTap), for: .touchUpInside)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        player?.play()
        trackShownIfNeeded()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        player?.pause()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = backgroundView.bounds
    }

    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAppDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleDidEnterBackground),
            name: UIApplication.didEnterBackgroundNotification,
            object: nil
        )
    }

    private func setupTroubleshootContent() {
        let appName = BoardRuntimePalette.visibleTitle
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = adaptView(adapt: 6)
        paragraphStyle.paragraphSpacing = adaptView(adapt: 12)

        let content = """
        1.请切换至多任务界面，找到「设置」app并上滑退出
          - 点击知道了关闭弹框，再次点击去开启，或者直接执行第二步
        2.重新打开「设置」app，找到「\(appName)」app，进入后再次点击「键盘」
        3.启用\(appName)
        """

        let attributedString = NSAttributedString(
            string: content,
            attributes: [
                .font: UIFont.systemFont(ofSize: adaptView(adapt: 14), weight: .regular),
                .foregroundColor: UIColor(hex: "333333"),
                .paragraphStyle: paragraphStyle
            ]
        )
        troubleshootContentLabel.attributedText = attributedString
    }

    private func setupConstraints() {
        backgroundView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        closeButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(adaptView(adapt: 4))
            make.size.equalTo(CGSize(width: adaptView(adapt: 35), height: adaptView(adapt: 35)))
        }

        openButton.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(adaptView(adapt: 16))
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-adaptView(adapt: 14))
            make.height.equalTo(adaptView(adapt: 45))
        }

        troubleshootDimmingView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        troubleshootPopupView.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
        }

        troubleshootTitleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 24))
            make.left.right.equalToSuperview().inset(adaptView(adapt: 20))
        }

        troubleshootContentLabel.snp.makeConstraints { make in
            make.top.equalTo(troubleshootTitleLabel.snp.bottom).offset(adaptView(adapt: 18))
            make.left.right.equalToSuperview().inset(adaptView(adapt: 24))
        }

        troubleshootDismissButton.snp.makeConstraints { make in
            make.top.equalTo(troubleshootContentLabel.snp.bottom).offset(adaptView(adapt: 24))
            make.left.right.equalToSuperview().inset(adaptView(adapt: 20))
            make.height.equalTo(adaptView(adapt: 45))
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-adaptView(adapt: 14))
        }
    }

    private func showTroubleshootPopup(animated: Bool = true) {
        player?.play()
        guard troubleshootPopupView.isHidden || troubleshootDimmingView.alpha == 0 else { return }

        view.bringSubviewToFront(troubleshootDimmingView)
        view.bringSubviewToFront(troubleshootPopupView)

        troubleshootDimmingView.isHidden = false
        troubleshootPopupView.isHidden = false
        troubleshootPopupView.transform = CGAffineTransform(translationX: 0, y: 500)
        troubleshootDimmingView.alpha = 0

        let animations = {
            self.troubleshootDimmingView.alpha = 1.0
            self.troubleshootPopupView.transform = .identity
        }

        if animated {
            UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut, animations: animations)
        } else {
            animations()
        }
    }

    private func hideTroubleshootPopup(animated: Bool = true) {
        let animations = {
            self.troubleshootDimmingView.alpha = 0
            self.troubleshootPopupView.transform = CGAffineTransform(translationX: 0, y: 500)
        }
        let completion: (Bool) -> Void = { _ in
            self.troubleshootDimmingView.isHidden = true
            self.troubleshootPopupView.isHidden = true
        }

        if animated {
            UIView.animate(withDuration: 0.25, delay: 0, options: .curveEaseIn, animations: animations, completion: completion)
        } else {
            animations()
            completion(true)
        }
    }

    private func setupVideoPlayer() {
        guard let url = Bundle.main.url(forResource: "open_animation", withExtension: "mp4") else {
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

    private func trackShownIfNeeded() {
        guard !hasTrackedShown else { return }
        hasTrackedShown = true
        BuryUploadUtil.keyboardPermissionGuideActivity(activityState: "展示")
    }

    private func navigateToTabBar() {
        BuryUploadUtil.keyboardPermissionGuideActivity(activityState: "跳过")
        guard let window = view.window ?? UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap(\.windows)
            .first(where: \.isKeyWindow) else {
            return
        }
        window.rootViewController = TabBarViewController()
        UIView.transition(
            with: window,
            duration: 0.25,
            options: .transitionCrossDissolve,
            animations: nil
        )
    }

    @objc
    private func handleCloseTap() {
        navigateToTabBar()
    }

    @objc
    private func handleOpenTap() {
        BuryUploadUtil.keyboardPermissionGuideActivity(activityState: "去开启")
        hasLeftToSettings = true
        guard let url = URL(string: UIApplication.openSettingsURLString),
              UIApplication.shared.canOpenURL(url) else {
            return
        }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }

    @objc
    private func handleTroubleshootDismissTap() {
        hideTroubleshootPopup(animated: true)
    }

    @objc
    private func handleDidEnterBackground() {
        hasEnteredBackground = true
    }

    @objc
    private func handleAppDidBecomeActive() {
        player?.play()
        let status = BoardDebugVC.checkKeyboardStatus()
        if status.isAdded {
            navigateToTabBar()
        } else if hasEnteredBackground || hasLeftToSettings {
            showTroubleshootPopup(animated: true)
        }
    }
}
