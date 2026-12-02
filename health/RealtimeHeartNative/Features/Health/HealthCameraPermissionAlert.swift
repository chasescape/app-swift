import AVFoundation
import SnapKit
import UIKit

/// 相机被拒绝后的二次引导弹窗（产品文案：设置 → App 名称 → 相机）
enum HealthCameraPermission {
    static var appDisplayName: String {
        if let name = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String, !name.isEmpty {
            return name
        }
        if let name = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String, !name.isEmpty {
            return name
        }
        return "本应用"
    }

    static var settingsGuideMessage: String {
        "健康追踪管家需要您的相机权限用于面部检测和分析。在【设置】-【\(appDisplayName)】-【相机】中打开权限。"
    }

    static func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    /// 需要相机时：未决定则走系统授权；已拒绝则弹自定义窗
    static func ensureVideoAccess(
        from host: UIViewController,
        onGranted: @escaping () -> Void,
        onDenied: (() -> Void)? = nil
    ) {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            onGranted()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if granted {
                        onGranted()
                    } else {
                        presentDeniedAlert(from: host, onCancel: onDenied)
                    }
                }
            }
        default:
            presentDeniedAlert(from: host, onCancel: onDenied)
        }
    }

    static func presentDeniedAlert(from host: UIViewController, onCancel: (() -> Void)? = nil) {
        if host.presentedViewController is HealthCameraPermissionAlertViewController { return }
        let alert = HealthCameraPermissionAlertViewController()
        alert.modalPresentationStyle = .overFullScreen
        alert.modalTransitionStyle = .crossDissolve
        alert.onSettings = { openAppSettings() }
        alert.onCancel = onCancel
        host.present(alert, animated: true)
    }
}

final class HealthCameraPermissionAlertViewController: UIViewController {
    var onSettings: (() -> Void)?
    var onCancel: (() -> Void)?

    private let dimView = UIView()
    private let cardView = UIView()
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    private let settingsButton = UIButton(type: .system)
    private let cancelButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        configure()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard cardView.alpha < 0.1 else { return }
        cardView.transform = CGAffineTransform(scaleX: 0.94, y: 0.94)
        cardView.alpha = 0
        dimView.alpha = 0
        UIView.animate(withDuration: 0.25, delay: 0, options: [.curveEaseOut]) {
            self.dimView.alpha = 1
            self.cardView.alpha = 1
            self.cardView.transform = .identity
        }
    }

    private func configure() {
        dimView.backgroundColor = UIColor.black.withAlphaComponent(0.45)
        view.addSubview(dimView)
        dimView.snp.makeConstraints { $0.edges.equalToSuperview() }

        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 16
        cardView.clipsToBounds = true
        view.addSubview(cardView)
        cardView.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.leading.trailing.equalToSuperview().inset(40)
        }

        titleLabel.text = "相机权限未开启"
        titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        titleLabel.textColor = AppColor.text
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        cardView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(24)
            $0.leading.trailing.equalToSuperview().inset(20)
        }

        messageLabel.text = HealthCameraPermission.settingsGuideMessage
        messageLabel.font = .systemFont(ofSize: 15)
        messageLabel.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        messageLabel.textAlignment = .left
        messageLabel.numberOfLines = 0
        cardView.addSubview(messageLabel)
        messageLabel.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(20)
        }

        settingsButton.setTitle("设置", for: .normal)
        settingsButton.setTitleColor(.white, for: .normal)
        settingsButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        settingsButton.backgroundColor = AppColor.primary
        settingsButton.layer.cornerRadius = 22
        settingsButton.addTarget(self, action: #selector(settingsTapped), for: .touchUpInside)
        cardView.addSubview(settingsButton)
        settingsButton.snp.makeConstraints {
            $0.top.equalTo(messageLabel.snp.bottom).offset(20)
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.height.equalTo(44)
        }

        cancelButton.setTitle("取消", for: .normal)
        cancelButton.setTitleColor(AppColor.text.withAlphaComponent(0.55), for: .normal)
        cancelButton.titleLabel?.font = .systemFont(ofSize: 15)
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        cardView.addSubview(cancelButton)
        cancelButton.snp.makeConstraints {
            $0.top.equalTo(settingsButton.snp.bottom).offset(8)
            $0.centerX.equalToSuperview()
            $0.bottom.equalToSuperview().inset(16)
            $0.height.equalTo(36)
        }
    }

    @objc private func settingsTapped() {
        dismiss(animated: true) { [onSettings] in onSettings?() }
    }

    @objc private func cancelTapped() {
        dismiss(animated: true) { [onCancel] in onCancel?() }
    }
}
