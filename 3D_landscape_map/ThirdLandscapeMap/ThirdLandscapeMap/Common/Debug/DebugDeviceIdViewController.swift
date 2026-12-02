//
//  DebugDeviceIdViewController.swift
//  ThirdLandscapeMap
//
//  参考 TVControl `TVDebugDeviceIdViewController`：修改设备号并重走冷启动。
//

#if DEBUG
import UIKit
import SnapKit

final class DebugDeviceIdViewController: UIViewController {

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Debug Device ID"
        label.font = .systemFont(ofSize: 20, weight: .bold)
        label.textColor = .label
        return label
    }()

    private lazy var textField: UITextField = {
        let field = UITextField()
        field.borderStyle = .roundedRect
        field.placeholder = "输入设备号"
        field.autocapitalizationType = .none
        field.autocorrectionType = .no
        field.clearButtonMode = .whileEditing
        field.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        return field
    }()

    private lazy var attributionTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "设备 / 归因"
        label.font = .systemFont(ofSize: 17, weight: .semibold)
        label.textColor = .label
        return label
    }()

    private lazy var attributionTextView: UITextView = {
        let view = UITextView()
        view.isEditable = false
        view.isSelectable = true
        view.alwaysBounceVertical = true
        view.backgroundColor = .secondarySystemBackground
        view.textColor = .label
        view.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        view.textContainerInset = UIEdgeInsets(top: 10, left: 12, bottom: 10, right: 12)
        view.layer.cornerRadius = 10
        view.layer.masksToBounds = true
        return view
    }()

    private lazy var saveButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("保存并重启", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        return button
    }()

    private lazy var cancelButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("取消", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .regular)
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        textField.text = DebugSettingsManager.shared.currentDeviceId
        setupLayout()
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        refreshAttributionText()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshAttributionText()
    }

    private func setupLayout() {
        let buttonStack = UIStackView(arrangedSubviews: [cancelButton, saveButton])
        buttonStack.axis = .horizontal
        buttonStack.distribution = .fillEqually
        buttonStack.spacing = 12

        let stack = UIStackView(arrangedSubviews: [
            titleLabel, textField, attributionTitleLabel, attributionTextView, buttonStack
        ])
        stack.axis = .vertical
        stack.spacing = 16
        view.addSubview(stack)

        stack.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.centerY.equalToSuperview()
            $0.top.greaterThanOrEqualTo(view.safeAreaLayoutGuide).offset(20)
            $0.bottom.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-20)
        }

        textField.snp.makeConstraints { $0.height.equalTo(44) }
        attributionTextView.snp.makeConstraints { $0.height.greaterThanOrEqualTo(160) }
        buttonStack.snp.makeConstraints { $0.height.equalTo(44) }
    }

    @objc private func saveTapped() {
        let input = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !input.isEmpty else { return }

        DebugSettingsManager.shared.applyDeviceIdForRestart(input)
        ToastView.show("设备号已保存，App 即将重启")
        DebugSettingsManager.shared.scheduleAppRestart()
    }

    @objc private func cancelTapped() {
        dismiss(animated: true)
    }

    private func refreshAttributionText() {
        let manager = DebugSettingsManager.shared
        let info = manager.attributionInfo
        let userId = info["user_id"] ?? "—"
        let isNewUser = info["is_new_user"] ?? "—"
        let channel = info["channel"] ?? "—"
        let isNature = info["isNature_Channel"] ?? "—"

        attributionTextView.text = """
        prdId: \(SDKCore.shared.productId())
        deviceId（当前）: \(manager.currentDeviceId)
        deviceId（原始）: \(manager.originalDeviceId)
        userId: \(userId)
        is_new_user: \(isNewUser)
        channel: \(channel)
        isNature_Channel: \(isNature)
        IDFA: \(manager.idfaValue)
        IDFV: \(manager.idfvValue)
        """
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        view.endEditing(true)
    }
}
#endif
