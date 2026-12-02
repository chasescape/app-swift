import SnapKit
import UIKit
import WebKit

final class ProfileViewController: UIViewController {
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let profileSummaryLabel = UILabel()
    private let profileAvatarImageView = UIImageView()
    private let bmiGaugeView = ProfileBMIGaugeView()
    private let heightValueLabel = UILabel()
    private let weightValueLabel = UILabel()
    private let smokingSwitch = UISwitch()
    private let medicationSwitch = UISwitch()
    private let versionFooterLabel = UILabel()
    private let membershipBanner = ProfileMembershipBannerView()

    private var profile: UserProfile { HealthStore.shared.profile }
    private var versionTapCount = 0

    private var membershipObserver: NSObjectProtocol?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColor.background
        configureView()
        refreshProfile()
        membershipObserver = NotificationCenter.default.addObserver(
            forName: .hgMembershipDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.refreshMemberEntryVisibility()
        }
    }

    deinit {
        if let membershipObserver {
            NotificationCenter.default.removeObserver(membershipObserver)
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        refreshProfile()
        refreshVersionFooter()
        refreshMemberEntryVisibility()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    private func refreshMemberEntryVisibility() {
        membershipBanner.configure(isVip: HGCommerceSDK.isVip)
    }

    private func configureView() {
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        contentStack.axis = .vertical
        contentStack.spacing = 12
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        scrollView.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.bottom.equalTo(view.safeAreaLayoutGuide)
        }
        contentStack.snp.makeConstraints { $0.edges.equalToSuperview(); $0.width.equalTo(scrollView) }

        contentStack.addArrangedSubview(profileHeader())
        contentStack.setCustomSpacing(0, after: contentStack.arrangedSubviews.last!)

        membershipBanner.addTarget(self, action: #selector(membershipBannerTapped), for: .touchUpInside)
        contentStack.addArrangedSubview(padded(membershipBanner))
        membershipBanner.snp.makeConstraints { $0.height.equalTo(84) }

        contentStack.addArrangedSubview(padded(bodyMetricsSectionHeader()))
        contentStack.addArrangedSubview(padded(metricsCard()))
        contentStack.addArrangedSubview(padded(habitCard()))
        contentStack.addArrangedSubview(padded(serviceCard()))

        versionFooterLabel.font = .systemFont(ofSize: 11)
        versionFooterLabel.textColor = .tertiaryLabel
        versionFooterLabel.textAlignment = .center
        versionFooterLabel.isUserInteractionEnabled = true
        versionFooterLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(versionLabelTapped)))
        contentStack.addArrangedSubview(versionFooterLabel)
        versionFooterLabel.snp.makeConstraints { $0.height.equalTo(24) }
        refreshVersionFooter()
    }

    private func padded(_ view: UIView, horizontal: CGFloat = 16) -> UIView {
        let container = UIView()
        container.addSubview(view)
        view.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.leading.trailing.equalToSuperview().inset(horizontal)
        }
        return container
    }

    private func profileHeader() -> UIView {
        let card = UIView()
        // 人物需要向下延伸到会员卡背后，页头本身不能裁掉超出部分。
        card.clipsToBounds = false

        let background = UIImageView(image: UIImage(named: "profile_header_background"))
        background.contentMode = .scaleAspectFill

        let name = UILabel()
        name.attributedText = profileText(
            "我的健康档案",
            font: profileFont(bold: true, size: 22),
            color: AppColor.text,
            lineHeight: 30
        )
        profileSummaryLabel.numberOfLines = 2

        let edit = UIButton(type: .system)
        var editConfiguration = UIButton.Configuration.filled()
        var editTitle = AttributedString("编辑资料")
        editTitle.font = profileFont(bold: false, size: 13)
        editConfiguration.attributedTitle = editTitle
        editConfiguration.image = UIImage(systemName: "chevron.right")
        editConfiguration.imagePlacement = .trailing
        editConfiguration.imagePadding = 5
        editConfiguration.baseBackgroundColor = AppColor.primary
        editConfiguration.baseForegroundColor = .white
        editConfiguration.cornerStyle = .capsule
        editConfiguration.contentInsets = NSDirectionalEdgeInsets(top: 7, leading: 14, bottom: 7, trailing: 12)
        edit.configuration = editConfiguration
        edit.addTarget(self, action: #selector(editProfile), for: .touchUpInside)

        profileAvatarImageView.contentMode = .scaleAspectFit
        profileAvatarImageView.clipsToBounds = true

        [background, profileAvatarImageView, name, profileSummaryLabel, edit].forEach(card.addSubview)
        background.snp.makeConstraints { $0.edges.equalToSuperview() }
        card.snp.makeConstraints { $0.height.equalTo(card.snp.width).multipliedBy(807.0 / 1125.0) }
        profileAvatarImageView.snp.makeConstraints {
            // 与下方会员卡的右边缘（页面 16pt 内边距）对齐。
            $0.trailing.equalToSuperview().inset(16)
            // 人物下移并延伸到会员卡区域，由后添加的会员卡覆盖人物底部。
            $0.bottom.equalToSuperview().offset(20)
            $0.width.equalTo(162)
            $0.height.equalTo(214)
        }
        name.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(27)
            $0.top.equalToSuperview().offset(108)
            $0.trailing.lessThanOrEqualTo(profileAvatarImageView.snp.leading).offset(8)
        }
        profileSummaryLabel.snp.makeConstraints {
            $0.leading.equalTo(name)
            $0.top.equalTo(name.snp.bottom).offset(26)
            $0.trailing.lessThanOrEqualTo(profileAvatarImageView.snp.leading).offset(8)
        }
        edit.snp.makeConstraints {
            $0.leading.equalTo(name)
            $0.top.equalTo(profileSummaryLabel.snp.bottom).offset(16)
            $0.width.equalTo(115)
            $0.height.equalTo(34)
        }
        return card
    }

    private func bodyMetricsSectionHeader() -> UIView {
        let container = UIView()
        let title = UILabel()
        title.attributedText = profileText(
            "身体指标",
            font: .systemFont(ofSize: 17, weight: .bold),
            color: AppColor.text,
            lineHeight: 24
        )

        let infoButton = UIButton(type: .system)
        var configuration = UIButton.Configuration.plain()
        var infoTitle = AttributedString("BMI计算说明与资料来源")
        infoTitle.font = .systemFont(ofSize: 12, weight: .regular)
        configuration.attributedTitle = infoTitle
        configuration.image = UIImage(systemName: "chevron.right")
        configuration.imagePlacement = .trailing
        configuration.imagePadding = 5
        configuration.baseForegroundColor = .secondaryLabel
        configuration.contentInsets = .zero
        infoButton.configuration = configuration
        infoButton.addTarget(self, action: #selector(showBMIInformation), for: .touchUpInside)

        container.addSubview(title)
        container.addSubview(infoButton)
        title.snp.makeConstraints { $0.leading.centerY.equalToSuperview() }
        infoButton.snp.makeConstraints { $0.trailing.centerY.equalToSuperview() }
        container.snp.makeConstraints { $0.height.equalTo(28) }
        return container
    }

    private func metricsCard() -> UIView {
        let card = profileCard()
        let heightRow = bodyMetricRow(symbol: "figure.arms.open", title: "身高", valueLabel: heightValueLabel)
        let weightRow = bodyMetricRow(symbol: "scalemass.fill", title: "体重", valueLabel: weightValueLabel)
        let details = UIStackView(arrangedSubviews: [heightRow, weightRow])
        details.axis = .vertical
        details.spacing = 8

        card.addSubview(bmiGaugeView)
        card.addSubview(details)
        card.snp.makeConstraints { $0.height.equalTo(136) }
        bmiGaugeView.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(12)
            $0.centerY.equalToSuperview()
            $0.width.equalTo(188)
            $0.height.equalTo(112)
        }
        details.snp.makeConstraints {
            $0.leading.equalTo(bmiGaugeView.snp.trailing).offset(2)
            $0.trailing.equalToSuperview().inset(14)
            $0.centerY.equalToSuperview()
        }
        return card
    }

    private func bodyMetricRow(symbol: String, title: String, valueLabel: UILabel) -> UIView {
        let row = UIView()
        let iconBackground = UIView()
        iconBackground.backgroundColor = AppColor.primary.withAlphaComponent(0.12)
        iconBackground.layer.cornerRadius = 10
        let icon = UIImageView(image: UIImage(systemName: symbol))
        icon.tintColor = AppColor.primary
        icon.contentMode = .scaleAspectFit
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 12)
        titleLabel.textColor = .secondaryLabel
        valueLabel.textColor = AppColor.text

        row.addSubview(iconBackground)
        iconBackground.addSubview(icon)
        row.addSubview(titleLabel)
        row.addSubview(valueLabel)
        row.snp.makeConstraints { $0.height.equalTo(48) }
        iconBackground.snp.makeConstraints { $0.leading.centerY.equalToSuperview(); $0.size.equalTo(40) }
        icon.snp.makeConstraints { $0.center.equalToSuperview(); $0.size.equalTo(20) }
        titleLabel.snp.makeConstraints { $0.leading.equalTo(iconBackground.snp.trailing).offset(9); $0.top.equalToSuperview().offset(5) }
        valueLabel.snp.makeConstraints { $0.leading.equalTo(titleLabel); $0.top.equalTo(titleLabel.snp.bottom).offset(3); $0.trailing.lessThanOrEqualToSuperview() }
        return row
    }

    private func habitCard() -> UIView {
        let card = profileCard()
        let smokingRow = toggleRow(title: "吸烟史", detail: nil, icon: "lungs.fill", toggle: smokingSwitch)
        let medicineRow = toggleRow(title: "正在服用降压药", detail: nil, icon: "pills.fill", toggle: medicationSwitch)
        smokingSwitch.addTarget(self, action: #selector(habitChanged), for: .valueChanged)
        medicationSwitch.addTarget(self, action: #selector(habitChanged), for: .valueChanged)
        let stack = UIStackView(arrangedSubviews: [smokingRow, separator(), medicineRow])
        stack.axis = .vertical
        stack.spacing = 2
        card.addSubview(stack)
        stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(16) }
        return card
    }

    private func serviceCard() -> UIView {
        let card = profileCard()
        let agreement = menuRow(title: "用户协议", subtitle: nil, icon: "doc.text") { [weak self] in
            self?.navigationController?.pushViewController(
                WebViewController(title: "用户协议", url: "https://docs.qq.com/doc/DY3VkRUdmZm9HR2Zr"),
                animated: true
            )
        }
        let privacy = menuRow(title: "隐私协议", subtitle: nil, icon: "hand.raised.fill") { [weak self] in
            self?.navigationController?.pushViewController(
                WebViewController(title: "隐私协议", url: "https://docs.qq.com/doc/DY0RJVFZ0ZndFUFBq"),
                animated: true
            )
        }
        let principle = menuRow(title: "技术原理", subtitle: nil, icon: "waveform.path.ecg") { [weak self] in
            self?.navigationController?.pushViewController(HealthTOIPrincipleViewController(), animated: true)
        }
        let stack = UIStackView(arrangedSubviews: [agreement, separator(), privacy, separator(), principle])
        stack.axis = .vertical
        card.addSubview(stack)
        stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(16) }
        [agreement, privacy, principle].forEach { $0.snp.makeConstraints { $0.height.equalTo(52) } }
        return card
    }

    private func refreshVersionFooter() {
        let info = Bundle.main.infoDictionary
        let name = (info?["CFBundleDisplayName"] as? String)
            ?? (info?["CFBundleName"] as? String)
            ?? "健康守护官"
        let version = info?["CFBundleShortVersionString"] as? String ?? "—"
        versionFooterLabel.text = "\(name)  v\(version)"
    }

    private func refreshProfile() {
        let age = max(Calendar.current.component(.year, from: .now) - profile.birthYear, 0)
        let summary = NSMutableAttributedString(
            string: "\(profile.gender) · \(age)岁\n健康资料已完善，可随时更新"
        )
        let summaryColor = UIColor(red: 102 / 255, green: 117 / 255, blue: 117 / 255, alpha: 1)
        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = 22
        paragraph.maximumLineHeight = 22
        paragraph.lineSpacing = 0
        summary.addAttributes(
            [
                .font: profileFont(bold: false, size: 12),
                .foregroundColor: summaryColor,
                .paragraphStyle: paragraph
            ],
            range: NSRange(location: 0, length: summary.length)
        )
        let firstLineLength = ("\(profile.gender) · \(age)岁" as NSString).length
        summary.addAttribute(
            .font,
            value: profileFont(bold: false, size: 16),
            range: NSRange(location: 0, length: firstLineLength)
        )
        profileSummaryLabel.attributedText = summary
        profileAvatarImageView.image = UIImage(
            named: profile.gender == "女" ? "profile_avatar_female" : "profile_avatar_male"
        )
        heightValueLabel.attributedText = metricText(value: "\(profile.height)", unit: "cm")
        weightValueLabel.attributedText = metricText(value: "\(profile.weight)", unit: "kg")
        let meters = Double(profile.height) / 100
        let bmi = meters > 0 ? Double(profile.weight) / (meters * meters) : nil
        bmiGaugeView.setValue(bmi)
        smokingSwitch.isOn = profile.hasSmokingHistory
        medicationSwitch.isOn = profile.takesBloodPressureMedicine
    }

    private func profileFont(bold: Bool, size: CGFloat) -> UIFont {
        let name = bold ? "AlibabaPuHuiTi_3_85_Bold" : "AlibabaPuHuiTi_3_55_Regular"
        return UIFont(name: name, size: size)
            ?? .systemFont(ofSize: size, weight: bold ? .bold : .regular)
    }

    private func profileText(_ text: String, font: UIFont, color: UIColor, lineHeight: CGFloat) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = lineHeight
        paragraph.maximumLineHeight = lineHeight
        return NSAttributedString(
            string: text,
            attributes: [
                .font: font,
                .foregroundColor: color,
                .paragraphStyle: paragraph,
                .baselineOffset: (lineHeight - font.lineHeight) / 2
            ]
        )
    }

    private func metricText(value: String, unit: String) -> NSAttributedString {
        let text = NSMutableAttributedString(
            string: value,
            attributes: [
                .font: UIFont.systemFont(ofSize: 18, weight: .semibold),
                .foregroundColor: AppColor.text
            ]
        )
        text.append(NSAttributedString(
            string: " \(unit)",
            attributes: [
                .font: UIFont.systemFont(ofSize: 13, weight: .regular),
                .foregroundColor: UIColor.secondaryLabel
            ]
        ))
        return text
    }

    @objc private func membershipBannerTapped() {
        guard !HGCommerceSDK.isVip else { return }
        SubscriptionFlowPresenter.present(from: self, entrance: .settingsMemberCard)
    }

    @objc private func habitChanged() {
        var updated = profile
        updated.hasSmokingHistory = smokingSwitch.isOn
        updated.takesBloodPressureMedicine = medicationSwitch.isOn
        HealthStore.shared.save(profile: updated)
    }

    @objc private func editProfile() {
        let sheet = ProfileEditorViewController(profile: profile)
        sheet.onSave = { [weak self] updated in
            HealthStore.shared.save(profile: updated)
            self?.refreshProfile()
        }
        sheet.modalPresentationStyle = .pageSheet
        if let presentation = sheet.sheetPresentationController {
            presentation.detents = [.large()]
            presentation.prefersGrabberVisible = true
            presentation.preferredCornerRadius = 28
        }
        present(sheet, animated: true)
    }

    @objc private func showBMIInformation() {
        navigationController?.pushViewController(HealthInformationViewController(topic: .bodyMassIndex), animated: true)
    }

    @objc private func versionLabelTapped() {
        versionTapCount += 1
        guard versionTapCount >= 5 else { return }
        versionTapCount = 0
        HGDebugPanelPresenter.present(from: self)
    }

    private func profileCard() -> UIView {
        ProfileGlassCard()
    }

    private enum SectionSubtitleStyle {
        case trailing
        case centeredBelow
    }

    private func sectionTitle(_ title: String, subtitle: String?, subtitleStyle: SectionSubtitleStyle = .trailing) -> UIView {
        let container = UIView()
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 17, weight: .bold)
        titleLabel.textColor = AppColor.text
        container.addSubview(titleLabel)

        switch subtitleStyle {
        case .trailing:
            titleLabel.snp.makeConstraints { $0.leading.equalToSuperview().inset(2); $0.top.bottom.equalToSuperview() }
            if let subtitle {
                let subtitleLabel = UILabel()
                subtitleLabel.text = subtitle
                subtitleLabel.font = .systemFont(ofSize: 12)
                subtitleLabel.textColor = .secondaryLabel
                container.addSubview(subtitleLabel)
                subtitleLabel.snp.makeConstraints { $0.trailing.equalToSuperview().inset(2); $0.centerY.equalTo(titleLabel) }
            }
            container.snp.makeConstraints { $0.height.equalTo(23) }
        case .centeredBelow:
            titleLabel.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(2) }
            if let subtitle {
                let subtitleLabel = UILabel()
                subtitleLabel.text = subtitle
                subtitleLabel.font = .systemFont(ofSize: 12)
                subtitleLabel.textColor = .secondaryLabel
                subtitleLabel.textAlignment = .center
                subtitleLabel.numberOfLines = 0
                container.addSubview(subtitleLabel)
                subtitleLabel.snp.makeConstraints {
                    $0.top.equalTo(titleLabel.snp.bottom).offset(4)
                    $0.leading.trailing.equalToSuperview()
                    $0.bottom.equalToSuperview()
                }
            } else {
                titleLabel.snp.makeConstraints { $0.bottom.equalToSuperview() }
            }
            container.snp.makeConstraints { $0.height.greaterThanOrEqualTo(23) }
        }
        return container
    }

    private func metricCaption(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 12)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        return label
    }

    private func separator() -> UIView {
        let line = UIView(); line.backgroundColor = AppColor.background; line.snp.makeConstraints { $0.height.equalTo(1) }; return line
    }

    private func toggleRow(title: String, detail: String?, icon: String, toggle: UISwitch) -> UIView {
        let row = UIView()
        let image = UIImageView(image: UIImage(systemName: icon))
        image.tintColor = AppColor.primary
        image.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 19, weight: .semibold)
        image.setContentHuggingPriority(.required, for: .horizontal)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        titleLabel.textColor = AppColor.text
        titleLabel.numberOfLines = 0

        var textStackArranged: [UIView] = [titleLabel]
        if let detail, !detail.isEmpty {
            let detailLabel = UILabel()
            detailLabel.text = detail
            detailLabel.font = .systemFont(ofSize: 12)
            detailLabel.textColor = .secondaryLabel
            detailLabel.numberOfLines = 0
            textStackArranged.append(detailLabel)
        }

        let textStack = UIStackView(arrangedSubviews: textStackArranged)
        textStack.axis = .vertical
        textStack.spacing = 3
        textStack.alignment = .leading

        toggle.setContentHuggingPriority(.required, for: .horizontal)
        toggle.setContentCompressionResistancePriority(.required, for: .horizontal)

        row.addSubview(image)
        row.addSubview(textStack)
        row.addSubview(toggle)

        image.snp.makeConstraints { $0.leading.equalToSuperview(); $0.centerY.equalToSuperview(); $0.width.height.equalTo(24) }
        toggle.snp.makeConstraints { $0.trailing.equalToSuperview(); $0.centerY.equalToSuperview() }
        textStack.snp.makeConstraints {
            $0.leading.equalTo(image.snp.trailing).offset(10)
            $0.trailing.lessThanOrEqualTo(toggle.snp.leading).offset(-12)
            $0.top.bottom.equalToSuperview().inset(12)
        }
        row.snp.makeConstraints { $0.height.greaterThanOrEqualTo(52) }
        return row
    }

    private func menuRow(title: String, subtitle: String?, icon: String, action: @escaping () -> Void) -> ProfileMenuRow {
        ProfileMenuRow(title: title, subtitle: subtitle, icon: icon, action: action)
    }
}

/// Profile 卡片：设计稿为 1px 白色描边，内部白色由上 43% 渐变至下 80%。
private final class ProfileGlassCard: UIView {
    private let fillGradient = CAGradientLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        layer.cornerRadius = 20
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.cgColor
        clipsToBounds = true

        fillGradient.colors = [
            UIColor.white.withAlphaComponent(0.43).cgColor,
            UIColor.white.withAlphaComponent(0.80).cgColor,
        ]
        fillGradient.locations = [0, 1]
        fillGradient.startPoint = CGPoint(x: 0.5, y: 0)
        fillGradient.endPoint = CGPoint(x: 0.5, y: 1)
        layer.insertSublayer(fillGradient, at: 0)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        fillGradient.frame = bounds
    }

    required init?(coder: NSCoder) { nil }
}

private final class ProfileMenuRow: UIControl {
    private let action: () -> Void

    init(title: String, subtitle: String?, icon: String, action: @escaping () -> Void) {
        self.action = action
        super.init(frame: .zero)
        let image = UIImageView(image: UIImage(systemName: icon))
        image.tintColor = AppColor.primary
        image.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 17, weight: .semibold)
        let titleLabel = UILabel(); titleLabel.text = title; titleLabel.font = .systemFont(ofSize: 15, weight: .semibold); titleLabel.textColor = AppColor.text
        let subtitleLabel = UILabel(); subtitleLabel.text = subtitle; subtitleLabel.font = .systemFont(ofSize: 12); subtitleLabel.textColor = .secondaryLabel
        let chevron = UIImageView(image: UIImage(systemName: "chevron.right")); chevron.tintColor = .tertiaryLabel; chevron.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold)
        [image, titleLabel, subtitleLabel, chevron].forEach(addSubview)
        image.snp.makeConstraints { $0.leading.equalToSuperview(); $0.centerY.equalToSuperview(); $0.width.equalTo(24) }
        titleLabel.snp.makeConstraints { $0.leading.equalTo(image.snp.trailing).offset(10); $0.centerY.equalToSuperview() }
        subtitleLabel.snp.makeConstraints { $0.leading.equalTo(titleLabel.snp.trailing).offset(8); $0.centerY.equalToSuperview(); $0.trailing.lessThanOrEqualTo(chevron.snp.leading).offset(-8) }
        chevron.snp.makeConstraints { $0.trailing.equalToSuperview(); $0.centerY.equalToSuperview(); $0.width.equalTo(12) }
        addTarget(self, action: #selector(tapped), for: .touchUpInside)
    }

    @objc private func tapped() { action() }
    required init?(coder: NSCoder) { nil }
}

private final class ProfileMembershipBannerView: UIControl {
    private let activeImageView = UIImageView(image: UIImage(named: "profile_membership_active"))
    private let inactiveContent = UIView()
    private let inactiveBackgroundImageView = UIImageView(image: UIImage(named: "profile_membership_inactive_bg"))

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.cornerRadius = 18
        clipsToBounds = true

        activeImageView.contentMode = .scaleAspectFill
        activeImageView.isUserInteractionEnabled = false
        addSubview(activeImageView)
        activeImageView.snp.makeConstraints { $0.edges.equalToSuperview() }

        inactiveContent.isUserInteractionEnabled = false
        addSubview(inactiveContent)
        inactiveContent.snp.makeConstraints { $0.edges.equalToSuperview() }
        inactiveBackgroundImageView.contentMode = .scaleAspectFill
        inactiveBackgroundImageView.clipsToBounds = true
        inactiveBackgroundImageView.isUserInteractionEnabled = false
        inactiveContent.addSubview(inactiveBackgroundImageView)
        inactiveBackgroundImageView.snp.makeConstraints { $0.edges.equalToSuperview() }

        let crown = UIImageView(image: UIImage(systemName: "crown.fill"))
        crown.tintColor = UIColor(red: 0.83, green: 0.47, blue: 0.08, alpha: 1)
        crown.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 32, weight: .medium)
        crown.contentMode = .scaleAspectFit

        let title = UILabel()
        title.text = "开通专属会员"
        title.font = .systemFont(ofSize: 17, weight: .bold)
        title.textColor = UIColor(red: 0.28, green: 0.16, blue: 0.07, alpha: 1)
        let subtitle = UILabel()
        subtitle.text = "解锁更多健康权益与专属服务"
        subtitle.font = .systemFont(ofSize: 12)
        subtitle.textColor = UIColor(red: 0.39, green: 0.29, blue: 0.20, alpha: 1)

        let button = UILabel()
        button.text = "立即开通"
        button.textAlignment = .center
        button.font = .systemFont(ofSize: 14, weight: .semibold)
        button.textColor = .white
        button.backgroundColor = UIColor(red: 0.38, green: 0.20, blue: 0.09, alpha: 1)
        button.layer.cornerRadius = 15
        button.clipsToBounds = true

        [crown, title, subtitle, button].forEach(inactiveContent.addSubview)
        crown.snp.makeConstraints { $0.leading.equalToSuperview().offset(18); $0.centerY.equalToSuperview(); $0.size.equalTo(46) }
        title.snp.makeConstraints {
            $0.leading.equalTo(crown.snp.trailing).offset(10)
            $0.top.equalToSuperview().offset(17)
            $0.trailing.lessThanOrEqualTo(button.snp.leading).offset(-12)
        }
        subtitle.snp.makeConstraints {
            $0.leading.equalTo(title)
            $0.top.equalTo(title.snp.bottom).offset(5)
            $0.trailing.lessThanOrEqualTo(button.snp.leading).offset(-12)
        }
        button.snp.makeConstraints { $0.trailing.equalToSuperview().inset(14); $0.centerY.equalToSuperview(); $0.width.equalTo(78); $0.height.equalTo(30) }
    }

    func configure(isVip: Bool) {
        activeImageView.isHidden = !isVip
        inactiveContent.isHidden = isVip
        isUserInteractionEnabled = !isVip
        accessibilityLabel = isVip ? "已开通专属会员" : "开通专属会员"
    }

    required init?(coder: NSCoder) { nil }
}

private final class ProfileBMIGaugeView: UIView {
    private let arcLayers: [CAShapeLayer] = (0..<5).map { _ in CAShapeLayer() }
    private let startCapLayer = CAShapeLayer()
    private let endCapLayer = CAShapeLayer()
    private let pointerLayer = CAShapeLayer()
    private let valueLabel = UILabel()
    private let unitLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        let colors = [
            UIColor(red: 1, green: 0.30, blue: 0.43, alpha: 1),
            UIColor(red: 1, green: 0.70, blue: 0.02, alpha: 1),
            UIColor(red: 1, green: 0.89, blue: 0.22, alpha: 1),
            UIColor(red: 0.62, green: 0.89, blue: 0.24, alpha: 1),
            UIColor(red: 0.28, green: 0.81, blue: 0.47, alpha: 1),
        ]
        for (index, arc) in arcLayers.enumerated() {
            arc.fillColor = UIColor.clear.cgColor
            arc.strokeColor = colors[index].cgColor
            arc.lineWidth = 11
            arc.lineCap = .butt
            layer.addSublayer(arc)
        }
        startCapLayer.fillColor = colors[0].cgColor
        endCapLayer.fillColor = colors[4].cgColor
        layer.addSublayer(startCapLayer)
        layer.addSublayer(endCapLayer)
        pointerLayer.fillColor = UIColor(red: 0.53, green: 0.82, blue: 0.82, alpha: 1).cgColor
        layer.addSublayer(pointerLayer)

        valueLabel.font = .systemFont(ofSize: 25, weight: .medium)
        valueLabel.textColor = AppColor.text
        valueLabel.textAlignment = .center
        unitLabel.text = "BMI"
        unitLabel.font = .systemFont(ofSize: 11)
        unitLabel.textColor = .secondaryLabel
        unitLabel.textAlignment = .center
        addSubview(valueLabel)
        addSubview(unitLabel)
        valueLabel.snp.makeConstraints { $0.centerX.equalToSuperview(); $0.centerY.equalToSuperview().offset(9) }
        unitLabel.snp.makeConstraints { $0.top.equalTo(valueLabel.snp.bottom).offset(1); $0.centerX.equalToSuperview() }
    }

    func setValue(_ value: Double?) {
        valueLabel.text = value.map { String(format: "%.1f", $0) } ?? "--"
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let center = CGPoint(x: bounds.midX, y: bounds.midY + 30)
        let radius = min(bounds.width * 0.38, bounds.height * 0.60)
        let segment = CGFloat.pi / CGFloat(arcLayers.count)
        for (index, arc) in arcLayers.enumerated() {
            let start = CGFloat.pi + segment * CGFloat(index)
            let end = CGFloat.pi + segment * CGFloat(index + 1)
            arc.path = UIBezierPath(
                arcCenter: center,
                radius: radius,
                startAngle: start,
                endAngle: end,
                clockwise: true
            ).cgPath
        }
        let capSize = arcLayers[0].lineWidth
        startCapLayer.path = UIBezierPath(ovalIn: CGRect(
            x: center.x - radius - capSize / 2,
            y: center.y - capSize / 2,
            width: capSize,
            height: capSize
        )).cgPath
        endCapLayer.path = UIBezierPath(ovalIn: CGRect(
            x: center.x + radius - capSize / 2,
            y: center.y - capSize / 2,
            width: capSize,
            height: capSize
        )).cgPath

        let diagonal = CGFloat(1 / sqrt(2.0))
        let direction = CGPoint(x: diagonal, y: -diagonal)
        let tipDistance = radius * 0.90
        let baseDistance = radius * 0.66
        let halfWidth = radius * 0.09
        let tip = CGPoint(x: center.x + direction.x * tipDistance, y: center.y + direction.y * tipDistance)
        let base = CGPoint(x: center.x + direction.x * baseDistance, y: center.y + direction.y * baseDistance)
        let pointer = UIBezierPath()
        pointer.move(to: tip)
        pointer.addLine(to: CGPoint(x: base.x + diagonal * halfWidth, y: base.y + diagonal * halfWidth))
        pointer.addLine(to: CGPoint(x: base.x - diagonal * halfWidth, y: base.y - diagonal * halfWidth))
        pointer.close()
        pointerLayer.path = pointer.cgPath
    }

    required init?(coder: NSCoder) { nil }
}

private final class ProfileEditorViewController: UIViewController, UIGestureRecognizerDelegate {
    var onSave: ((UserProfile) -> Void)?
    private var editedProfile: UserProfile
    private let genderControl = UISegmentedControl(items: ["男", "女"])
    private let birthYearField = UITextField()
    private let heightField = UITextField()
    private let weightField = UITextField()
    private let smokingSwitch = UISwitch()
    private let medicationSwitch = UISwitch()
    private let errorLabel = UILabel()

    init(profile: UserProfile) { editedProfile = profile; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        configureView()
        let dismissKeyboardTap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        dismissKeyboardTap.cancelsTouchesInView = false
        dismissKeyboardTap.delegate = self
        view.addGestureRecognizer(dismissKeyboardTap)
    }

    private func configureView() {
        let title = UILabel(); title.text = "编辑健康档案"; title.font = .systemFont(ofSize: 23, weight: .bold); title.textColor = AppColor.text
        let subtitle = UILabel(); subtitle.text = "这些资料只保存在本机，用于健康数据展示"; subtitle.font = .systemFont(ofSize: 14); subtitle.textColor = .secondaryLabel
        let close = UIButton(type: .system); close.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal); close.tintColor = .tertiaryLabel; close.addTarget(self, action: #selector(closeSheet), for: .touchUpInside)

        genderControl.selectedSegmentIndex = editedProfile.gender == "女" ? 1 : 0
        genderControl.selectedSegmentTintColor = AppColor.primary
        genderControl.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        let genderRow = formRow(title: "性别", content: genderControl)
        let birthRow = inputRow(title: "出生年份", field: birthYearField, value: "\(editedProfile.birthYear)", suffix: "年")
        let heightRow = inputRow(title: "身高", field: heightField, value: "\(editedProfile.height)", suffix: "cm")
        let weightRow = inputRow(title: "体重", field: weightField, value: "\(editedProfile.weight)", suffix: "kg")
        let smokingRow = switchRow(
            title: "吸烟史",
            detail: "仅作为个人档案记录",
            icon: "lungs.fill",
            toggle: smokingSwitch,
            isOn: editedProfile.hasSmokingHistory
        )
        let medicationRow = switchRow(
            title: "正在服用降压药",
            detail: "仅作为个人档案记录",
            icon: "pills.fill",
            toggle: medicationSwitch,
            isOn: editedProfile.takesBloodPressureMedicine
        )
        let formCard = card(containing: [genderRow, divider(), birthRow, divider(), heightRow, divider(), weightRow])
        let habitCard = card(containing: [smokingRow, divider(), medicationRow])
        errorLabel.font = .systemFont(ofSize: 13); errorLabel.textColor = .systemRed; errorLabel.textAlignment = .center
        let save = PrimaryButton(title: "保存健康档案"); save.addTarget(self, action: #selector(saveProfile), for: .touchUpInside)
        [title, subtitle, close, formCard, habitCard, errorLabel, save].forEach(view.addSubview)
        title.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide).offset(18); $0.leading.equalToSuperview().inset(24) }
        subtitle.snp.makeConstraints { $0.top.equalTo(title.snp.bottom).offset(6); $0.leading.trailing.equalToSuperview().inset(24) }
        close.snp.makeConstraints { $0.trailing.equalToSuperview().inset(22); $0.centerY.equalTo(title); $0.width.height.equalTo(28) }
        formCard.snp.makeConstraints { $0.top.equalTo(subtitle.snp.bottom).offset(24); $0.leading.trailing.equalToSuperview().inset(24) }
        habitCard.snp.makeConstraints { $0.top.equalTo(formCard.snp.bottom).offset(14); $0.leading.trailing.equalToSuperview().inset(24) }
        errorLabel.snp.makeConstraints { $0.top.equalTo(habitCard.snp.bottom).offset(12); $0.leading.trailing.equalToSuperview().inset(24) }
        save.snp.makeConstraints { $0.leading.trailing.equalToSuperview().inset(24); $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(18); $0.height.equalTo(54) }
    }

    private func card(containing rows: [UIView]) -> UIView {
        let card = UIView(); card.backgroundColor = AppColor.background.withAlphaComponent(0.72); card.layer.cornerRadius = 18
        let stack = UIStackView(arrangedSubviews: rows); stack.axis = .vertical
        card.addSubview(stack); stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(15) }
        return card
    }

    private func formRow(title: String, content: UIView) -> UIView {
        let row = UIView(); let label = UILabel(); label.text = title; label.font = .systemFont(ofSize: 16, weight: .medium)
        row.addSubview(label); row.addSubview(content)
        label.snp.makeConstraints { $0.leading.equalToSuperview(); $0.centerY.equalToSuperview() }
        content.snp.makeConstraints { $0.trailing.equalToSuperview(); $0.centerY.equalToSuperview(); $0.width.equalTo(150); $0.height.equalTo(34) }
        row.snp.makeConstraints { $0.height.equalTo(48) }
        return row
    }

    private func inputRow(title: String, field: UITextField, value: String, suffix: String) -> UIView {
        field.text = value; field.font = .systemFont(ofSize: 16, weight: .semibold); field.textAlignment = .right; field.keyboardType = .numberPad; field.inputAccessoryView = keyboardToolbar()
        let suffixLabel = UILabel(); suffixLabel.text = suffix; suffixLabel.font = .systemFont(ofSize: 14); suffixLabel.textColor = .secondaryLabel
        let valueStack = UIStackView(arrangedSubviews: [field, suffixLabel]); valueStack.axis = .horizontal; valueStack.spacing = 5; valueStack.alignment = .center
        let row = formRow(title: title, content: valueStack)
        return row
    }

    private func switchRow(title: String, detail: String, icon: String, toggle: UISwitch, isOn: Bool) -> UIView {
        let row = UIView()
        let image = UIImageView(image: UIImage(systemName: icon))
        image.tintColor = AppColor.primary
        image.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 19, weight: .semibold)
        image.setContentHuggingPriority(.required, for: .horizontal)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        titleLabel.textColor = AppColor.text
        titleLabel.numberOfLines = 0

        let detailLabel = UILabel()
        detailLabel.text = detail
        detailLabel.font = .systemFont(ofSize: 12)
        detailLabel.textColor = .secondaryLabel
        detailLabel.numberOfLines = 0

        let textStack = UIStackView(arrangedSubviews: [titleLabel, detailLabel])
        textStack.axis = .vertical
        textStack.spacing = 3
        textStack.alignment = .leading

        toggle.isOn = isOn
        toggle.setContentHuggingPriority(.required, for: .horizontal)
        toggle.setContentCompressionResistancePriority(.required, for: .horizontal)

        row.addSubview(image)
        row.addSubview(textStack)
        row.addSubview(toggle)

        image.snp.makeConstraints { $0.leading.equalToSuperview(); $0.centerY.equalToSuperview(); $0.width.height.equalTo(24) }
        toggle.snp.makeConstraints { $0.trailing.equalToSuperview(); $0.centerY.equalToSuperview() }
        textStack.snp.makeConstraints {
            $0.leading.equalTo(image.snp.trailing).offset(10)
            $0.trailing.lessThanOrEqualTo(toggle.snp.leading).offset(-12)
            $0.top.bottom.equalToSuperview().inset(10)
        }
        row.snp.makeConstraints { $0.height.greaterThanOrEqualTo(58) }
        return row
    }

    private func divider() -> UIView { let line = UIView(); line.backgroundColor = UIColor.white; line.snp.makeConstraints { $0.height.equalTo(1) }; return line }

    private func keyboardToolbar() -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let done = UIBarButtonItem(title: "完成", style: .done, target: self, action: #selector(dismissKeyboard))
        toolbar.items = [
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            done,
        ]
        return toolbar
    }

    @objc private func dismissKeyboard() { view.endEditing(true) }
    @objc private func closeSheet() { view.endEditing(true); dismiss(animated: true) }

    @objc private func saveProfile() {
        view.endEditing(true)
        guard let birthYear = Int(birthYearField.text ?? ""), let height = Int(heightField.text ?? ""), let weight = Int(weightField.text ?? ""),
              (1900...Calendar.current.component(.year, from: .now)).contains(birthYear), (80...250).contains(height), (25...350).contains(weight) else {
            errorLabel.text = "请填写有效的出生年份、身高和体重。"
            return
        }
        editedProfile.gender = genderControl.selectedSegmentIndex == 1 ? "女" : "男"
        editedProfile.birthYear = birthYear
        editedProfile.height = height
        editedProfile.weight = weight
        editedProfile.hasSmokingHistory = smokingSwitch.isOn
        editedProfile.takesBloodPressureMedicine = medicationSwitch.isOn
        onSave?(editedProfile)
        dismiss(animated: true)
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var touchedView: UIView? = touch.view
        while let currentView = touchedView {
            if currentView is UIControl || currentView is UITextField { return false }
            touchedView = currentView.superview
        }
        return true
    }
}

final class WebViewController: UIViewController {
    private let pageTitle: String
    private let url: String
    init(title: String = "健康资讯", url: String) { self.pageTitle = title; self.url = url; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { nil }
    override func viewDidLoad() { super.viewDidLoad(); makeTitle(pageTitle); let web = WKWebView(); view.addSubview(web); web.snp.makeConstraints { $0.edges.equalToSuperview() }; if let url = URL(string: url) { web.load(URLRequest(url: url)) } }
}
