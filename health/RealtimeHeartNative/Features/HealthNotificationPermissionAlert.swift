import SnapKit
import UIKit
import UserNotifications

/// 通知被拒绝后的二次引导弹窗（设置 → App 名称 → 通知）
enum HealthNotificationPermission {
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
        "健康守护官需要通知权限，才能在约定时间提醒你测量或服药。请在【设置】-【\(appDisplayName)】-【通知】中打开权限。"
    }

    static func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    /// 未决定则走系统授权；已拒绝或用户拒绝系统弹窗则弹自定义引导
    @MainActor
    static func ensureAccess(from host: UIViewController) async -> Bool {
        if await authorizationForScheduling() { return true }
        presentDeniedAlert(from: host)
        return false
    }

    @MainActor
    static func authorizationForScheduling() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .notDetermined:
            return await withCheckedContinuation { continuation in
                center.requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
                    continuation.resume(returning: granted)
                }
            }
        case .denied:
            return false
        @unknown default:
            return false
        }
    }

    @MainActor
    static func presentDeniedAlert(from host: UIViewController, onCancel: (() -> Void)? = nil) {
        if host.presentedViewController is HealthNotificationPermissionAlertViewController { return }
        let alert = HealthNotificationPermissionAlertViewController()
        alert.modalPresentationStyle = .overFullScreen
        alert.modalTransitionStyle = .crossDissolve
        alert.onSettings = { openAppSettings() }
        alert.onCancel = onCancel
        host.present(alert, animated: true)
    }
}

final class HealthNotificationPermissionAlertViewController: UIViewController {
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

        titleLabel.text = "通知权限未开启"
        titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        titleLabel.textColor = AppColor.text
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        cardView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(24)
            $0.leading.trailing.equalToSuperview().inset(20)
        }

        messageLabel.text = HealthNotificationPermission.settingsGuideMessage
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
