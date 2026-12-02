import HelaGuadSDK
import SnapKit
import SVProgressHUD
import UIKit

/// 商业化调试面板（设备 UUID / 会员快照 / 网关配置），对齐 DailyCamera `DebugViewController`。
final class HGDebugPanelViewController: UIViewController {
    private let scrollView = UIScrollView()
    private let stack = UIStackView()
    private let deviceField = UITextField()
    private let vipLabel = UILabel()
    private let expiryLabel = UILabel()
    private let deviceIdLabel = UILabel()
    private let abRawLabel = UILabel()
    private let abVariantLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "开发者调试"
        view.backgroundColor = UIColor(red: 0.08, green: 0.08, blue: 0.10, alpha: 1)
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "chevron.left"),
            style: .plain,
            target: self,
            action: #selector(closeTapped)
        )
        navigationItem.leftBarButtonItem?.tintColor = .white
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "刷新会员",
            style: .plain,
            target: self,
            action: #selector(refreshMembershipTapped)
        )
        navigationItem.rightBarButtonItem?.tintColor = UIColor(red: 0.95, green: 0.78, blue: 0.45, alpha: 1)

        stack.axis = .vertical
        stack.spacing = 12
        view.addSubview(scrollView)
        scrollView.addSubview(stack)
        scrollView.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }
        stack.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(16)
            $0.width.equalTo(scrollView.frameLayoutGuide).offset(-32)
        }

        stack.addArrangedSubview(makeCard(title: "设备号 (DeviceId)", content: deviceSection()))
        stack.addArrangedSubview(makeCard(title: "会员状态", content: statusSection()))
        stack.addArrangedSubview(makeCard(title: "SDK 配置", content: configSection()))
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadSnapshot()
    }

    @objc private func closeTapped() {
        if navigationController?.viewControllers.count ?? 0 > 1 {
            navigationController?.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }

    @objc private func refreshMembershipTapped() {
        guard HGCommerceSDK.isConfigured else {
            SVProgressHUD.showError(withStatus: "SDK 未就绪")
            return
        }
        SVProgressHUD.show(withStatus: "刷新会员与 A/B…")
        HGCommerceSDK.refreshMemberStatus { _ in
            Task { @MainActor in
                await HGCommerceSDK.refreshSubscriptionStyleVariant()
                await SVProgressHUD.dismiss()
                self.reloadSnapshot()
            }
        }
    }

    @objc private func saveDeviceTapped() {
        view.endEditing(true)
        guard let text = deviceField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else {
            SVProgressHUD.showError(withStatus: "设备号不能为空")
            return
        }
        SVProgressHUD.show(withStatus: "切换设备并查询会员…")
        HGCommerceDebugIdentity.applyDeviceId(text) { _ in
            SVProgressHUD.showSuccess(withStatus: "已切换，重走启动流程")
            self.reloadSnapshot()
            HGDebugPanelPresenter.relaunchColdStartAfterDeviceIdChange(from: self)
        }
    }

    @objc private func copyDeviceTapped() {
        UIPasteboard.general.string = deviceField.text
        SVProgressHUD.showSuccess(withStatus: "已复制")
    }

    @objc private func resetDeviceTapped() {
        view.endEditing(true)
        SVProgressHUD.show(withStatus: "重置为 IDFV…")
        HGCommerceDebugIdentity.resetToVendorUUID { _ in
            SVProgressHUD.showSuccess(withStatus: "已重置，重走启动流程")
            self.reloadSnapshot()
            HGDebugPanelPresenter.relaunchColdStartAfterDeviceIdChange(from: self)
        }
    }

    private func reloadSnapshot() {
        deviceField.text = HGCommerceDebugIdentity.currentDeviceId
        deviceIdLabel.text = HGCommerceDebugIdentity.currentDeviceId
        let isVip = HGMemberCenter.shared.isVip
        vipLabel.text = isVip ? "已开通 VIP" : "未开通"
        vipLabel.textColor = isVip ? UIColor(red: 0.3, green: 0.85, blue: 0.5, alpha: 1) : UIColor(white: 1, alpha: 0.6)
        if let expires = HGMemberCenter.shared.expiresAt {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
            expiryLabel.text = formatter.string(from: expires)
        } else {
            expiryLabel.text = HGCommerceSDK.vipExpireDescription.isEmpty ? "—" : HGCommerceSDK.vipExpireDescription
        }
        configureInfoLine(
            abRawLabel,
            title: "订阅 AB 原始值",
            value: HGCommerceSDK.subscriptionStyleRawValue ?? "nil"
        )
        configureInfoLine(
            abVariantLabel,
            title: "订阅页面样式",
            value: HGCommerceSDK.subscriptionStyleVariant == .B ? "B" : "A"
        )
    }

    private func deviceSection() -> UIView {
        deviceField.backgroundColor = UIColor(white: 1, alpha: 0.06)
        deviceField.textColor = .white
        deviceField.font = .monospacedSystemFont(ofSize: 13, weight: .medium)
        deviceField.layer.cornerRadius = 8
        deviceField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 40))
        deviceField.leftViewMode = .always
        deviceField.autocapitalizationType = .none
        deviceField.autocorrectionType = .no
        deviceField.snp.makeConstraints { $0.height.equalTo(42) }

        let row = UIStackView(arrangedSubviews: [
            actionButton("保存并查会员", primary: true, action: #selector(saveDeviceTapped)),
            actionButton("复制", primary: false, action: #selector(copyDeviceTapped)),
            actionButton("重置 IDFV", primary: false, action: #selector(resetDeviceTapped))
        ])
        row.axis = .horizontal
        row.spacing = 8
        row.distribution = .fillEqually

        let wrap = UIStackView(arrangedSubviews: [deviceField, row])
        wrap.axis = .vertical
        wrap.spacing = 10
        return wrap
    }

    private func statusSection() -> UIView {
        styleInfo(vipLabel, title: "会员")
        styleInfo(expiryLabel, title: "到期")
        styleInfo(deviceIdLabel, title: "当前 DeviceId")
        let wrap = UIStackView(arrangedSubviews: [vipLabel, expiryLabel, deviceIdLabel])
        wrap.axis = .vertical
        wrap.spacing = 8
        return wrap
    }

    private func configSection() -> UIView {
        let env = infoLine("环境", HGCommerceConfig.isStaging ? "测试 (STAGING)" : "正式")
        let product = infoLine("产品号", HGCommerceConfig.productIdentifier)
        let domain = infoLine("网关", HGCommerceConfig.gatewayHost)
        let abCode = infoLine("订阅 AB Code", "\(HGCommerceConfig.subscriptionStyleABCode)")
        configureInfoLine(
            abRawLabel,
            title: "订阅 AB 原始值",
            value: HGCommerceSDK.subscriptionStyleRawValue ?? "nil"
        )
        configureInfoLine(
            abVariantLabel,
            title: "订阅页面样式",
            value: HGCommerceSDK.subscriptionStyleVariant == .B ? "B" : "A"
        )
        let sdkReady = infoLine("SDK", HGCommerceSDK.isConfigured ? "已就绪" : "未就绪")
        let wrap = UIStackView(arrangedSubviews: [
            env, product, domain, abCode, abRawLabel, abVariantLabel, sdkReady
        ])
        wrap.axis = .vertical
        wrap.spacing = 8
        return wrap
    }

    private func makeCard(title: String, content: UIView) -> UIView {
        let card = UIView()
        card.backgroundColor = UIColor(red: 0.14, green: 0.14, blue: 0.17, alpha: 1)
        card.layer.cornerRadius = 14
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 15, weight: .bold)
        titleLabel.textColor = UIColor(red: 0.95, green: 0.78, blue: 0.45, alpha: 1)
        card.addSubview(titleLabel)
        card.addSubview(content)
        titleLabel.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview().inset(14)
        }
        content.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(10)
            $0.leading.trailing.bottom.equalToSuperview().inset(14)
        }
        return card
    }

    private func actionButton(_ title: String, primary: Bool, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 12, weight: .semibold)
        button.layer.cornerRadius = 8
        button.addTarget(self, action: action, for: .touchUpInside)
        if primary {
            button.backgroundColor = UIColor(red: 0.95, green: 0.75, blue: 0.35, alpha: 1)
            button.setTitleColor(UIColor(red: 0.12, green: 0.12, blue: 0.15, alpha: 1), for: .normal)
        } else {
            button.backgroundColor = UIColor(white: 1, alpha: 0.08)
            button.setTitleColor(.white, for: .normal)
        }
        button.snp.makeConstraints { $0.height.equalTo(36) }
        return button
    }

    private func styleInfo(_ label: UILabel, title: String) {
        label.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        label.textColor = .white
        label.numberOfLines = 0
    }

    private func infoLine(_ title: String, _ value: String) -> UILabel {
        let label = UILabel()
        configureInfoLine(label, title: title, value: value)
        return label
    }

    private func configureInfoLine(_ label: UILabel, title: String, value: String) {
        label.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        label.textColor = UIColor(white: 1, alpha: 0.85)
        label.numberOfLines = 0
        label.text = "\(title)：\(value)"
    }
}

enum HGDebugPanelPresenter {
    static func present(from presenter: UIViewController) {
        let panel = HGDebugPanelViewController()
        let nav = UINavigationController(rootViewController: panel)
        nav.modalPresentationStyle = .fullScreen
        presenter.present(nav, animated: true)
    }

    /// 关闭调试层并回到自定义启动页（套餐预热后再进免责/引导/订阅）。
    @MainActor
    static func relaunchColdStartAfterDeviceIdChange(from panel: UIViewController) {
        let window = panel.view.window ?? (UIApplication.shared.delegate as? AppDelegate)?.window
        guard let window else { return }

        let dismissHost = panel.navigationController ?? panel
        dismissHost.dismiss(animated: false) {
            HGColdStartLaunch.begin(window: window)
        }
    }
}
