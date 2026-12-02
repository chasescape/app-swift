import SnapKit
import UIKit

/// 检测前必读（Figma `1618:52594`）
final class HealthGuideViewController: UIViewController {
    private let usesLocalTrialReport: Bool
    private let gradientLayer = CAGradientLayer()
    private let skipNextCheckbox = UIButton(type: .custom)
    private var skipNextChecked = true
    private var bottomPin: Constraint?

    init(usesLocalTrialReport: Bool = false) {
        self.usesLocalTrialReport = usesLocalTrialReport
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "检测前必读"
        view.backgroundColor = AppColor.background
        navigationItem.largeTitleDisplayMode = .never
        // 返回键在 push 前装好，避免 willShow 才替换时的玻璃散开动画
        HealthNavigationController.installPlainBackButton(
            on: self,
            target: self,
            action: #selector(popBack)
        )
        // 设计稿仅为文字 Label，关掉 iOS 26 系统玻璃底板
        let skip = UIButton(type: .system)
        skip.setTitle("暂不使用", for: .normal)
        skip.setTitleColor(UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1), for: .normal)
        skip.titleLabel?.font = .systemFont(ofSize: 14)
        skip.backgroundColor = .clear
        skip.addTarget(self, action: #selector(skipForNow), for: .touchUpInside)
        skip.sizeToFit()
        let skipItem = UIBarButtonItem(customView: skip)
        if #available(iOS 26.0, *) {
            skipItem.hidesSharedBackground = true
        }
        navigationItem.rightBarButtonItem = skipItem
        configureBackground()
        configureContent()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.navigationBar.tintColor = AppColor.text
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
        navigationController?.interactivePopGestureRecognizer?.delegate = nil
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if usesLocalTrialReport {
            HGAnalytics.FakeTrial.track(HGAnalyticsState.FakeTrial.preReadShow)
        } else {
            HGAnalytics.BloodPressureTab.track(HGAnalyticsState.BloodTab.preReadShow)
        }
    }

    @objc private func popBack() {
        navigationController?.popViewController(animated: true)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
        let home = view.window?.safeAreaInsets.bottom ?? 0
        bottomPin?.update(offset: -home)
    }

    private func configureBackground() {
        gradientLayer.colors = [
            UIColor(red: 203 / 255, green: 231 / 255, blue: 234 / 255, alpha: 1).cgColor,
            UIColor(red: 232 / 255, green: 238 / 255, blue: 238 / 255, alpha: 1).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(gradientLayer, at: 0)
    }

    private func configureContent() {
        let scroll = UIScrollView()
        scroll.alwaysBounceVertical = true
        scroll.showsVerticalScrollIndicator = false
        scroll.backgroundColor = .clear
        view.addSubview(scroll)

        let content = UIStackView()
        content.axis = .vertical
        content.alignment = .center
        content.spacing = 0
        scroll.addSubview(content)

        let shield = UIImageView(image: UIImage(named: "health_home_shield"))
        shield.contentMode = .scaleAspectFit
        content.addArrangedSubview(shield)
        shield.snp.makeConstraints { $0.width.equalTo(83); $0.height.equalTo(95) }

        let title = UILabel()
        title.text = "健康检测说明"
        title.font = .systemFont(ofSize: 18, weight: .semibold)
        title.textColor = AppColor.text
        title.textAlignment = .center
        content.addArrangedSubview(title)
        content.setCustomSpacing(16, after: shield)
        content.setCustomSpacing(12, after: title)

        let subtitle = UILabel()
        subtitle.text = "本次检测约需 30s  请正对镜头"
        subtitle.font = .systemFont(ofSize: 12)
        subtitle.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        subtitle.textAlignment = .center
        content.addArrangedSubview(subtitle)
        content.setCustomSpacing(24, after: subtitle)

        let card = makeInfoCard()
        content.addArrangedSubview(card)
        card.snp.makeConstraints { $0.leading.trailing.equalTo(content) }

        let bottom = UIView()
        view.addSubview(bottom)

        let agree = PrimaryButton(title: "同意并继续")
        agree.configuration?.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = .systemFont(ofSize: 16, weight: .semibold)
            return outgoing
        }
        agree.addTarget(self, action: #selector(agreeAndContinue), for: .touchUpInside)
        bottom.addSubview(agree)

        skipNextCheckbox.setImage(checkedImage(), for: .normal)
        skipNextCheckbox.addTarget(self, action: #selector(toggleSkipNext), for: .touchUpInside)
        bottom.addSubview(skipNextCheckbox)

        let skipLabel = UILabel()
        skipLabel.text = "下次不再提醒"
        skipLabel.font = .systemFont(ofSize: 12)
        skipLabel.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        bottom.addSubview(skipLabel)

        let skipTap = UITapGestureRecognizer(target: self, action: #selector(toggleSkipNext))
        skipLabel.isUserInteractionEnabled = true
        skipLabel.addGestureRecognizer(skipTap)

        bottom.snp.makeConstraints {
            $0.leading.trailing.equalTo(view)
            bottomPin = $0.bottom.equalTo(view.snp.bottom).constraint
        }
        agree.snp.makeConstraints {
            $0.leading.trailing.equalTo(view).inset(16)
            $0.height.equalTo(48)
            $0.bottom.equalTo(skipNextCheckbox.snp.top).offset(-12)
            $0.top.equalTo(bottom)
        }
        skipNextCheckbox.snp.makeConstraints {
            $0.centerX.equalToSuperview().offset(-40)
            $0.size.equalTo(20)
            $0.bottom.equalToSuperview()
        }
        skipLabel.snp.makeConstraints {
            $0.centerY.equalTo(skipNextCheckbox)
            $0.leading.equalTo(skipNextCheckbox.snp.trailing).offset(4)
        }

        scroll.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide)
            $0.leading.trailing.equalTo(view)
            $0.bottom.equalTo(agree.snp.top).offset(-16)
        }
        content.snp.makeConstraints {
            $0.top.equalTo(scroll.contentLayoutGuide).offset(12)
            $0.bottom.equalTo(scroll.contentLayoutGuide).inset(16)
            $0.leading.equalTo(scroll.frameLayoutGuide).offset(16)
            $0.trailing.equalTo(scroll.frameLayoutGuide).offset(-16)
        }
    }

    private func makeInfoCard() -> UIView {
        let card = UIView()
        card.backgroundColor = UIColor.white.withAlphaComponent(0.72)
        card.layer.cornerRadius = 20
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor.white.cgColor

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 20
        card.addSubview(stack)
        stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(16) }

        let items: [(String, String)] = [
            ("1、仅用于健康参考", "所有结果均为基于面部血流特征的估算值，用于帮助你了解身体的长期变化趋势，不代表医学检验结果。"),
            ("2、不用于医疗诊断", "本功能不适用于任何疾病的诊断、治疗、监测或医疗决策，不能替代医生与专业医疗设备。如有健康疑问，请咨询执业医师。"),
            ("3、隐私与数据安全", "面部图像仅在本机用于提取血流特征，原始视频不会上传。我们仅上传加密后的特征数据，不进行存储或用于其他用途。")
        ]
        items.forEach { stack.addArrangedSubview(makeSection(title: $0.0, body: $0.1)) }
        return card
    }

    private func makeSection(title: String, body: String) -> UIView {
        let wrap = UIStackView()
        wrap.axis = .vertical
        wrap.spacing = 8

        let t = UILabel()
        t.text = title
        t.font = .systemFont(ofSize: 16, weight: .semibold)
        t.textColor = AppColor.text

        let b = UILabel()
        b.text = body
        b.font = .systemFont(ofSize: 14)
        b.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        b.numberOfLines = 0
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineHeightMultiple = 1.5
        b.attributedText = NSAttributedString(
            string: body,
            attributes: [
                .font: UIFont.systemFont(ofSize: 14),
                .foregroundColor: UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1),
                .paragraphStyle: paragraph
            ]
        )

        wrap.addArrangedSubview(t)
        wrap.addArrangedSubview(b)
        return wrap
    }

    private func uncheckedImage() -> UIImage? {
        checkboxImage(named: "health_home_checkbox_unselected")
    }

    private func checkedImage() -> UIImage? {
        checkboxImage(named: "health_home_checkbox_selected")
    }

    private func checkboxImage(named name: String) -> UIImage? {
        guard let raw = UIImage(named: name), let cg = raw.cgImage else { return nil }
        // Downloads @3x → 20×20pt
        return UIImage(cgImage: cg, scale: 3, orientation: .up)
    }

    @objc private func toggleSkipNext() {
        skipNextChecked.toggle()
        skipNextCheckbox.setImage(skipNextChecked ? checkedImage() : uncheckedImage(), for: .normal)
    }

    @objc private func skipForNow() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func agreeAndContinue() {
        if usesLocalTrialReport {
            HGAnalytics.FakeTrial.track(HGAnalyticsState.FakeTrial.preReadAgree)
        } else {
            HGAnalytics.BloodPressureTab.track(HGAnalyticsState.BloodTab.preReadAgree)
        }
        if skipNextChecked {
            StartupStore.shared.skipHealthGuideNextTime()
        }
        StartupStore.shared.completeFirstMeasurementGuide()
        let destination = HealthMeasuringViewController(
            usesLocalTrialReport: usesLocalTrialReport
        )
        destination.hidesBottomBarWhenPushed = true
        var stack = navigationController?.viewControllers ?? []
        stack.removeAll { $0 === self }
        stack.append(destination)
        navigationController?.setViewControllers(stack, animated: true)
    }
}
