//
//  DebugPanelViewController.swift
//  ThirdLandscapeMap
//

#if DEBUG
import UIKit
import SnapKit

final class DebugPanelViewController: UIViewController {

    // MARK: - UI

    private lazy var grabberView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(white: 0.5, alpha: 0.4)
        v.layer.cornerRadius = 2.5
        return v
    }()

    private lazy var titleLabel: UILabel = {
        let l = UILabel()
        l.text = "🔧 Debug Panel"
        l.font = .systemFont(ofSize: 18, weight: .bold)
        l.textColor = .label
        return l
    }()

    private lazy var closeButton: UIButton = {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        b.tintColor = .tertiaryLabel
        b.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        return b
    }()

    private lazy var scrollView = UIScrollView()
    private lazy var stackView: UIStackView = {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.spacing = 12
        sv.alignment = .fill
        return sv
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        setupLayout()
        buildSections()
    }

    // MARK: - Layout

    private func setupLayout() {
        view.addSubview(grabberView)
        view.addSubview(titleLabel)
        view.addSubview(closeButton)
        view.addSubview(scrollView)
        scrollView.addSubview(stackView)

        grabberView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(8)
            $0.centerX.equalToSuperview()
            $0.width.equalTo(40)
            $0.height.equalTo(5)
        }

        titleLabel.snp.makeConstraints {
            $0.top.equalTo(grabberView.snp.bottom).offset(12)
            $0.leading.equalToSuperview().offset(20)
        }

        closeButton.snp.makeConstraints {
            $0.centerY.equalTo(titleLabel)
            $0.trailing.equalToSuperview().offset(-20)
            $0.size.equalTo(28)
        }

        scrollView.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(12)
            $0.leading.trailing.bottom.equalToSuperview()
        }

        stackView.snp.makeConstraints {
            $0.top.bottom.equalToSuperview().inset(8)
            $0.leading.trailing.equalTo(view).inset(16)
        }
    }

    // MARK: - Sections

    private func buildSections() {
        // 暂时隐藏四指页会员状态调试入口，保留 DebugSettingsManager 能力便于后续恢复。
//        addSection(title: "会员状态", rows: [
//            makeRow(title: "模拟会员",
//                    subtitle: "设为 VIP（重启后失效）",
//                    icon: "crown.fill",
//                    tintHex: "#FFB800") { [weak self] in
//                DebugSettingsManager.shared.setAsMember()
//                MemberManager.shared.postNotificationMemberStatusChange()
//                self?.rebuildSections()
//                ToastView.show("已模拟为会员")
//            },
//            makeRow(title: "取消会员",
//                    subtitle: "清除 VIP 模拟",
//                    icon: "crown",
//                    tintHex: "#8E8E93") { [weak self] in
//                DebugSettingsManager.shared.removeMemberStatus()
//                MemberManager.shared.postNotificationMemberStatusChange()
//                self?.rebuildSections()
//                ToastView.show("已取消会员模拟")
//            }
//        ])

        addSection(title: "设备信息", rows: [
            makeInfoRow(title: "Device ID", value: DebugSettingsManager.shared.currentDeviceId),
            makeRow(title: "修改设备号",
                    subtitle: "保存后重启，重新走登录与归因",
                    icon: "iphone.and.arrow.forward",
                    tintHex: "#007AFF") { [weak self] in
                self?.presentDeviceIdEditor()
            },
            makeRow(title: "恢复原设备号",
                    subtitle: "恢复 FCUUID 原始值并重启",
                    icon: "arrow.uturn.backward",
                    tintHex: "#8E8E93") {
                DebugSettingsManager.shared.restoreOriginalDeviceIdForRestart()
                ToastView.show("已恢复原设备号，App 即将重启")
                DebugSettingsManager.shared.scheduleAppRestart()
            },
            makeInfoRow(title: "IDFV", value: DebugSettingsManager.shared.idfvValue)
        ])

        addSection(title: "首次启动", rows: [
            makeRow(title: "重置启动流程",
                    subtitle: "清除引导页 & 启动计数",
                    icon: "gobackward",
                    tintHex: "#5E5CE6") { [weak self] in
                DebugSettingsManager.shared.resetFirstLaunchFlow()
                self?.rebuildSections()
                ToastView.show("已重置启动流程，请重启 App")
            }
        ])
    }

    private func rebuildSections() {
        stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        buildSections()
    }

    // MARK: - Helpers

    private func addSection(title: String, rows: [UIView]) {
        let header = UILabel()
        header.text = title.uppercased()
        header.font = .systemFont(ofSize: 11, weight: .semibold)
        header.textColor = .secondaryLabel
        stackView.addArrangedSubview(header)

        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 12
        card.clipsToBounds = true

        let cardStack = UIStackView()
        cardStack.axis = .vertical
        card.addSubview(cardStack)
        cardStack.snp.makeConstraints { $0.edges.equalToSuperview() }

        rows.enumerated().forEach { idx, row in
            cardStack.addArrangedSubview(row)
            if idx < rows.count - 1 {
                let sep = UIView()
                sep.backgroundColor = .separator
                cardStack.addArrangedSubview(sep)
                sep.snp.makeConstraints { $0.height.equalTo(0.5) }
            }
        }

        stackView.addArrangedSubview(card)
        stackView.setCustomSpacing(4, after: header)
        stackView.setCustomSpacing(16, after: card)
    }

    private func makeRow(title: String, subtitle: String, icon: String, tintHex: String, action: @escaping () -> Void) -> UIView {
        let container = UIView()
        container.snp.makeConstraints { $0.height.greaterThanOrEqualTo(52) }

        let iconBg = UIView()
        iconBg.backgroundColor = UIColor(hexString: tintHex).withAlphaComponent(0.15)
        iconBg.layer.cornerRadius = 8
        container.addSubview(iconBg)
        iconBg.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(16)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(34)
        }

        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = UIColor(hexString: tintHex)
        iconView.contentMode = .scaleAspectFit
        iconBg.addSubview(iconView)
        iconView.snp.makeConstraints { $0.center.equalToSuperview(); $0.size.equalTo(16) }

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = .label

        let subtitleLabel = UILabel()
        subtitleLabel.text = subtitle
        subtitleLabel.font = .systemFont(ofSize: 11)
        subtitleLabel.textColor = .secondaryLabel

        let textStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        textStack.axis = .vertical
        textStack.spacing = 2
        container.addSubview(textStack)
        textStack.snp.makeConstraints {
            $0.leading.equalTo(iconBg.snp.trailing).offset(12)
            $0.centerY.equalToSuperview()
            $0.trailing.equalToSuperview().offset(-40)
        }

        let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))
        chevron.tintColor = .tertiaryLabel
        chevron.contentMode = .scaleAspectFit
        container.addSubview(chevron)
        chevron.snp.makeConstraints {
            $0.trailing.equalToSuperview().offset(-16)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(12)
        }

        let button = UIButton(type: .system)
        button.addAction(UIAction { _ in action() }, for: .touchUpInside)
        container.addSubview(button)
        button.snp.makeConstraints { $0.edges.equalToSuperview() }

        return container
    }

    private func makeInfoRow(title: String, value: String) -> UIView {
        let container = UIView()
        container.snp.makeConstraints { $0.height.greaterThanOrEqualTo(52) }

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 14, weight: .medium)
        titleLabel.textColor = .label
        container.addSubview(titleLabel)
        titleLabel.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(16)
            $0.centerY.equalToSuperview()
        }

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .monospacedSystemFont(ofSize: 11, weight: .regular)
        valueLabel.textColor = .secondaryLabel
        valueLabel.numberOfLines = 2
        valueLabel.textAlignment = .right
        container.addSubview(valueLabel)
        valueLabel.snp.makeConstraints {
            $0.trailing.equalToSuperview().offset(-16)
            $0.centerY.equalToSuperview()
            $0.leading.greaterThanOrEqualTo(titleLabel.snp.trailing).offset(8)
            $0.width.lessThanOrEqualTo(220)
        }

        return container
    }

    // MARK: - Actions

    private func presentDeviceIdEditor() {
        let vc = DebugDeviceIdViewController()
        vc.modalPresentationStyle = .pageSheet
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
        }
        present(vc, animated: true)
    }

    @objc private func closeTapped() {
        dismiss(animated: true)
    }
}
#endif
