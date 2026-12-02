import UIKit
import SnapKit
import WebKit

final class SettingsViewController: BaseScrollViewController {
    private let distanceDetail = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "设置"
        view.backgroundColor = AppColor.surface
        contentStack.spacing = 12
        configureNavigationBar()

        contentStack.addArrangedSubview(vehicleSummary())
        contentStack.addArrangedSubview(sectionTitle("车辆偏好"))
        contentStack.addArrangedSubview(preferencesCard())
        contentStack.addArrangedSubview(sectionTitle("提醒"))
        contentStack.addArrangedSubview(remindersCard())
        contentStack.addArrangedSubview(sectionTitle("数据管理"))
        contentStack.addArrangedSubview(dataManagementCard())
        contentStack.addArrangedSubview(sectionTitle("法律与关于"))
        contentStack.addArrangedSubview(legalCard())
        contentStack.addArrangedSubview(footer())
    }

    private func configureNavigationBar() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "xmark"),
            primaryAction: UIAction { [weak self] _ in self?.dismiss(animated: true) }
        )
        navigationItem.rightBarButtonItem?.accessibilityLabel = "关闭设置"
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.titleTextAttributes = [.foregroundColor: AppColor.ink]
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
    }

    private func vehicleSummary() -> UIView {
        let card = GradientView(colors: [.white, UIColor(hex: 0xEAF3FF)])
        card.layer.cornerRadius = 22
        card.layer.borderWidth = 1
        card.layer.borderColor = AppColor.line.cgColor
        let badge = IconBadgeView(symbol: "car.side.fill", tint: AppColor.navy, background: .white, size: 46)
        let title = makeLabel(VehicleStore.currentName, size: 17, weight: .bold)
        let subtitle = makeLabel(VehicleStore.current?.detailLine ?? "暂无车辆数据", size: 10, color: AppColor.muted)
        let status = InsetLabel()
        status.text = "当前车辆"
        status.font = .onward(9, weight: .bold)
        status.textColor = AppColor.green
        status.backgroundColor = UIColor(hex: 0xE6F8F1)
        status.layer.cornerRadius = 11
        status.clipsToBounds = true
        card.addSubview(badge)
        card.addSubview(title)
        card.addSubview(subtitle)
        card.addSubview(status)
        badge.snp.makeConstraints { make in make.leading.equalToSuperview().offset(16); make.centerY.equalToSuperview() }
        title.snp.makeConstraints { make in make.leading.equalTo(badge.snp.trailing).offset(12); make.top.equalToSuperview().offset(18) }
        subtitle.snp.makeConstraints { make in make.leading.equalTo(title); make.top.equalTo(title.snp.bottom).offset(5) }
        status.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(15); make.centerY.equalToSuperview() }
        card.snp.makeConstraints { $0.height.equalTo(82) }
        return card
    }

    private func sectionTitle(_ text: String) -> UIView {
        let container = UIView()
        let label = makeLabel(text, size: 12, weight: .bold, color: UIColor(hex: 0x667386))
        container.addSubview(label)
        label.snp.makeConstraints { make in make.leading.equalToSuperview().offset(4); make.bottom.equalToSuperview().inset(2) }
        container.snp.makeConstraints { $0.height.equalTo(28) }
        return container
    }

    private func preferencesCard() -> UIView {
        distanceDetail.text = "公里"
        distanceDetail.font = .onward(11, weight: .semibold)
        distanceDetail.textColor = AppColor.muted

        let units = settingsRow(symbol: "ruler", title: "距离单位", detailLabel: distanceDetail)
        units.menu = distanceMenu(selected: "公里")
        units.showsMenuAsPrimaryAction = true

        let export = settingsRow(symbol: "square.and.arrow.up", title: "数据与车况档案", detail: "导出") { [weak self] in
            guard let self,
                  let presenter = navigationController?.presentingViewController as? OnwardTabBarController else { return }
            dismiss(animated: true) { presenter.presentExport() }
        }
        return settingsCard([units, export])
    }

    private func distanceMenu(selected: String) -> UIMenu {
        let options = ["公里", "英里"].map { [weak self] unit in
            UIAction(title: unit, state: unit == selected ? .on : .off) { [weak self] _ in
                self?.distanceDetail.text = unit
                guard let row = self?.distanceDetail.superview as? UIButton else { return }
                row.menu = self?.distanceMenu(selected: unit)
            }
        }
        return UIMenu(title: "距离单位", children: options)
    }

    private func remindersCard() -> UIView {
        let maintenance = switchRow(
            symbol: "bell.badge",
            title: "保养与证件到期提醒",
            key: "settings.reminder.maintenance",
            defaultValue: true
        )
        let report = switchRow(
            symbol: "chart.bar.doc.horizontal",
            title: "每月费用报告",
            key: "settings.reminder.monthlyReport",
            defaultValue: true
        )
        return settingsCard([maintenance, report])
    }

    private func dataManagementCard() -> UIView {
        settingsCard([
            settingsRow(symbol: "trash", title: "清除所有数据", detail: "不可撤销") { [weak self] in
                self?.confirmClearData()
            }
        ])
    }

    private func confirmClearData() {
        let alert = UIAlertController(
            title: "清除所有数据？",
            message: "车辆档案、用车记录、事故取证记录和偏好设置都会被删除。完成后将返回车辆信息录入页。",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "清除", style: .destructive) { [weak self] _ in
            self?.clearAllData()
        })
        present(alert, animated: true)
    }

    private func clearAllData() {
        let defaults = UserDefaults.standard
        VehicleRecordStore.clear()
        VehicleTodoStore.clear()
        VehicleStore.clear()
        [
            "accidentEvidence.records",
            "settings.reminder.maintenance",
            "settings.reminder.monthlyReport"
        ].forEach(defaults.removeObject(forKey:))

        guard let sceneDelegate = view.window?.windowScene?.delegate as? SceneDelegate else { return }
        dismiss(animated: true) {
            sceneDelegate.showInitialFlow(animated: true)
        }
    }

    private func legalCard() -> UIView {
        let agreement = settingsRow(symbol: "doc.text", title: "用户协议") { [weak self] in
            self?.showLegalDocument(.userAgreement)
        }
        let privacy = settingsRow(symbol: "hand.raised", title: "隐私政策") { [weak self] in
            self?.showLegalDocument(.privacyPolicy)
        }
        let feedback = settingsRow(symbol: "bubble.left.and.text.bubble.right", title: "意见反馈") { [weak self] in
            self?.showLegalDocument(.feedback)
        }
        let about = settingsRow(symbol: "info.circle", title: "关于一路向前", detail: "版本 1.0.0") { [weak self] in
            let alert = UIAlertController(
                title: "一路向前 1.0.0",
                message: "专注于车辆全周期事务管理。",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "知道了", style: .default))
            self?.present(alert, animated: true)
        }
        return settingsCard([agreement, privacy, feedback, about])
    }

    private func showLegalDocument(_ document: LegalDocument) {
        let controller = LegalWebViewController(document: document)
        let navigationController = UINavigationController(rootViewController: controller)
        navigationController.modalPresentationStyle = .fullScreen
        present(navigationController, animated: true)
    }

    private func settingsCard(_ rows: [UIView]) -> UIView {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.backgroundColor = .white
        stack.layer.cornerRadius = 18
        stack.clipsToBounds = true
        stack.applyCardShadow(opacity: 0.04, radius: 12, y: 5)
        rows.enumerated().forEach { index, row in
            stack.addArrangedSubview(row)
            if index < rows.count - 1 {
                let separator = UIView()
                separator.backgroundColor = AppColor.line
                separator.snp.makeConstraints { $0.height.equalTo(1) }
                stack.addArrangedSubview(separator)
                separator.layoutMargins = UIEdgeInsets(top: 0, left: 56, bottom: 0, right: 0)
            }
        }
        return stack
    }

    private func settingsRow(
        symbol: String,
        title: String,
        detail: String? = nil,
        detailLabel: UILabel? = nil,
        action: (() -> Void)? = nil
    ) -> UIButton {
        let button = UIButton(type: .custom)
        button.backgroundColor = .white
        button.accessibilityLabel = title
        let badge = IconBadgeView(symbol: symbol, tint: UIColor(hex: 0x315F88), background: AppColor.ice, size: 34)
        let titleLabel = makeLabel(title, size: 13, weight: .semibold)
        let rightLabel = detailLabel ?? makeLabel(detail ?? "", size: 11, weight: .semibold, color: AppColor.muted)
        let arrow = UIImageView(image: UIImage(systemName: "chevron.right"))
        arrow.tintColor = UIColor(hex: 0xA5ADBA)
        arrow.contentMode = .scaleAspectFit
        [badge, titleLabel, rightLabel, arrow].forEach { $0.isUserInteractionEnabled = false }
        button.addSubview(badge)
        button.addSubview(titleLabel)
        button.addSubview(rightLabel)
        button.addSubview(arrow)
        badge.snp.makeConstraints { make in make.leading.equalToSuperview().offset(13); make.centerY.equalToSuperview() }
        titleLabel.snp.makeConstraints { make in make.leading.equalTo(badge.snp.trailing).offset(10); make.centerY.equalToSuperview() }
        arrow.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(15); make.centerY.equalToSuperview(); make.width.equalTo(7) }
        rightLabel.snp.makeConstraints { make in make.trailing.equalTo(arrow.snp.leading).offset(-9); make.centerY.equalToSuperview() }
        button.snp.makeConstraints { $0.height.equalTo(58) }
        if let action { button.addAction(UIAction { _ in action() }, for: .touchUpInside) }
        return button
    }

    private func switchRow(symbol: String, title: String, key: String, defaultValue: Bool) -> UIView {
        let row = UIView()
        row.backgroundColor = .white
        let badge = IconBadgeView(symbol: symbol, tint: UIColor(hex: 0x315F88), background: AppColor.ice, size: 34)
        let titleLabel = makeLabel(title, size: 13, weight: .semibold)
        let toggle = UISwitch()
        let defaults = UserDefaults.standard
        if defaults.object(forKey: key) == nil { defaults.set(defaultValue, forKey: key) }
        toggle.isOn = defaults.bool(forKey: key)
        toggle.onTintColor = AppColor.blue
        toggle.accessibilityLabel = title
        toggle.addAction(UIAction { [weak toggle] _ in
            guard let toggle else { return }
            defaults.set(toggle.isOn, forKey: key)
        }, for: .valueChanged)
        row.addSubview(badge)
        row.addSubview(titleLabel)
        row.addSubview(toggle)
        badge.snp.makeConstraints { make in make.leading.equalToSuperview().offset(13); make.centerY.equalToSuperview() }
        titleLabel.snp.makeConstraints { make in make.leading.equalTo(badge.snp.trailing).offset(10); make.centerY.equalToSuperview() }
        toggle.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(14); make.centerY.equalToSuperview() }
        row.snp.makeConstraints { $0.height.equalTo(58) }
        return row
    }

    private func footer() -> UIView {
        let label = makeLabel("使用一路向前即表示你同意用户协议与隐私政策", size: 9, color: AppColor.muted, lines: 0)
        label.textAlignment = .center
        label.snp.makeConstraints { $0.height.greaterThanOrEqualTo(34) }
        return label
    }
}

enum LegalDocument {
    case userAgreement
    case privacyPolicy
    case feedback

    var title: String {
        switch self {
        case .userAgreement: "用户协议"
        case .privacyPolicy: "隐私政策"
        case .feedback: "意见反馈"
        }
    }

    var url: URL {
        // Temporary placeholder. Replace each case with the production agreement URL later.
        URL(string: "https://www.baidu.com")!
    }

    var htmlContent: String? {
        let heading: String
        let sections: [(String, String)]
        switch self {
        case .userAgreement:
            heading = "一路向前用户协议"
            sections = [
                ("一、服务说明", "一路向前用于帮助你在本机记录车辆档案、费用、保养及相关事务。请确保录入信息真实、合法，并妥善保管你的设备。"),
                ("二、用户责任", "你应对自己录入、导出和分享的数据负责，不得利用本应用存储或传播违法、有害或侵犯他人权益的内容。"),
                ("三、数据与备份", "应用数据默认保存在当前设备。卸载应用、清除数据或设备损坏可能造成数据丢失，请在需要时及时导出备份。"),
                ("四、服务变更", "我们可能为改善体验而更新功能或调整服务内容，重要变化会通过适当方式提示。")
            ]
        case .privacyPolicy:
            heading = "一路向前隐私政策"
            sections = [
                ("一、我们处理的信息", "你主动填写的车辆名称、车牌、年份、里程、费用和保养记录用于在应用内展示与统计。"),
                ("二、数据存储", "车辆数据默认保存在你的设备本地，不会因为使用基础功能而自动上传。你可以在设置中随时清除全部数据。"),
                ("三、设备权限", "当你主动添加照片或导出文件时，应用可能请求相册或文件访问权限；拒绝权限不会影响其他基础功能。"),
                ("四、你的权利", "你可以查看、修改、导出或删除自己的车辆数据。清除操作不可撤销，请谨慎确认。")
            ]
        case .feedback:
            return nil
        }
        let body = sections.map { "<h2>\($0.0)</h2><p>\($0.1)</p>" }.joined()
        return """
        <!doctype html><html><head><meta name="viewport" content="width=device-width, initial-scale=1">
        <style>body{font-family:-apple-system;color:#101725;padding:20px 18px 48px;line-height:1.75;background:#fff}h1{font-size:26px;margin:8px 0 6px}h2{font-size:17px;margin:26px 0 8px}p{font-size:14px;color:#526071;margin:0}.meta{font-size:12px;color:#8b95a3}</style>
        </head><body><h1>\(heading)</h1><div class="meta">更新日期：2026年10月16日</div>\(body)</body></html>
        """
    }
}

final class LegalWebViewController: UIViewController, WKNavigationDelegate {
    private let document: LegalDocument
    private let webView = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())

    init(document: LegalDocument) {
        self.document = document
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = document.title
        view.backgroundColor = .white
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "chevron.left"),
            primaryAction: UIAction { [weak self] _ in self?.dismiss(animated: true) }
        )
        navigationItem.leftBarButtonItem?.accessibilityLabel = "关闭\(document.title)"

        webView.navigationDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = .white
        webView.scrollView.showsVerticalScrollIndicator = false
        view.addSubview(webView)
        webView.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }
        if let htmlContent = document.htmlContent {
            webView.loadHTMLString(htmlContent, baseURL: nil)
        } else {
            webView.load(URLRequest(url: document.url))
        }
    }
}
