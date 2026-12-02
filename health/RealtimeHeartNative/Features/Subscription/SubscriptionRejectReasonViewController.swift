import SnapKit
import UIKit

/// 关闭订阅后的拒绝原因反馈（Figma `1642:16332`）
final class SubscriptionRejectReasonViewController: UIViewController {
    var onStartupFlowFinished: (() -> Void)?

    private let styleVariant = HGCommerceSDK.subscriptionStyleVariant
    private var usesBStyle: Bool { styleVariant == .B }
    private var selectedReason: SubscriptionRejectReason = .wantTrialFirst
    private var askAgain = SubscriptionRetentionPreferences.shouldAskOnReject
    private var optionButtons: [SubscriptionRejectReason: UIButton] = [:]
    private var radioViews: [SubscriptionRejectReason: UIView] = [:]
    private let askSwitch = UISwitch()
    private let bBackgroundGradient = CAGradientLayer()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColor.background
        if usesBStyle {
            configureBStyle()
        } else {
            configureBanner()
            configureCard()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        SubscriptionFlowPresenter.guardSubscriptionFunnelForVip(from: self, onStartupFlowFinished: onStartupFlowFinished)
        HGAnalytics.SubscriptionRetention.track(HGAnalyticsState.Retention.feedbackShow)
    }

    private func configureBanner() {
        let banner = UIImageView(image: UIImage(named: "retention_reason_banner"))
        banner.contentMode = .scaleAspectFill
        banner.clipsToBounds = true
        view.addSubview(banner)
        banner.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(view.snp.width).multipliedBy(238.0 / 375.0)
        }

        let back = UIButton(type: .system)
        back.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        back.tintColor = AppColor.text
        back.addTarget(self, action: #selector(closeToHome), for: .touchUpInside)
        view.addSubview(back)
        back.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(6)
            $0.leading.equalToSuperview().offset(16)
            $0.size.equalTo(32)
        }

        let title = UILabel()
        title.text = "反馈您的拒绝原因"
        title.font = .systemFont(ofSize: 24, weight: .bold)
        title.textColor = UIColor(red: 46 / 255, green: 81 / 255, blue: 92 / 255, alpha: 1)

        let subtitle = UILabel()
        subtitle.text = "您的反馈帮助我们改进"
        subtitle.font = .systemFont(ofSize: 15)
        subtitle.textColor = UIColor(red: 46 / 255, green: 81 / 255, blue: 92 / 255, alpha: 0.8)

        view.addSubview(title)
        view.addSubview(subtitle)
        title.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(21)
            $0.top.equalTo(back.snp.bottom).offset(18)
        }
        subtitle.snp.makeConstraints {
            $0.leading.equalTo(title)
            $0.top.equalTo(title.snp.bottom).offset(8)
        }
    }

    private func configureCard() {
        let card = UIView()
        card.layer.cornerRadius = 20
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor.white.cgColor
        card.clipsToBounds = true
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor.white.withAlphaComponent(0.43).cgColor,
            UIColor.white.withAlphaComponent(0.8).cgColor
        ]
        gradient.name = "cardGradient"
        card.layer.insertSublayer(gradient, at: 0)
        view.addSubview(card)
        card.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(162)
            $0.bottom.lessThanOrEqualTo(view.safeAreaLayoutGuide).inset(16)
        }
        self.cardView = card
        self.cardGradient = gradient

        let guide = UILabel()
        guide.numberOfLines = 0
        guide.font = .systemFont(ofSize: 16, weight: .medium)
        guide.textColor = AppColor.text
        guide.text = "选择最接近的原因反馈，您的意见将帮助我们改进"

        let optionsStack = UIStackView()
        optionsStack.axis = .vertical
        optionsStack.spacing = 12
        for reason in SubscriptionRejectReason.allCases {
            optionsStack.addArrangedSubview(makeOptionRow(reason))
        }

        let askRow = makeAskAgainRow()

        let submit = UIButton(type: .system)
        submit.setTitle("提交反馈", for: .normal)
        submit.setTitleColor(.white, for: .normal)
        submit.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        submit.backgroundColor = AppColor.primary
        submit.layer.cornerRadius = 24
        submit.addTarget(self, action: #selector(submitTapped), for: .touchUpInside)

        card.addSubview(guide)
        card.addSubview(optionsStack)
        card.addSubview(askRow)
        card.addSubview(submit)

        guide.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview().inset(20)
        }
        optionsStack.snp.makeConstraints {
            $0.top.equalTo(guide.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview().inset(16)
        }
        askRow.snp.makeConstraints {
            $0.top.equalTo(optionsStack.snp.bottom).offset(24)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(44)
        }
        submit.snp.makeConstraints {
            $0.top.equalTo(askRow.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(48)
            $0.bottom.equalToSuperview().inset(24)
        }

        refreshSelection()
    }

    private weak var cardView: UIView?
    private weak var cardGradient: CAGradientLayer?

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        cardGradient?.frame = cardView?.bounds ?? .zero
        bBackgroundGradient.frame = view.bounds
    }

    private func configureBStyle() {
        bBackgroundGradient.colors = [
            UIColor(red: 0.91, green: 0.99, blue: 1.0, alpha: 1).cgColor,
            UIColor(red: 0.90, green: 0.97, blue: 0.97, alpha: 1).cgColor
        ]
        bBackgroundGradient.startPoint = CGPoint(x: 0.5, y: 0)
        bBackgroundGradient.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(bBackgroundGradient, at: 0)

        let banner = UIImageView(image: UIImage(named: "retention_reason_banner"))
        banner.contentMode = .scaleAspectFill
        banner.clipsToBounds = true

        let titleColor = UIColor(red: 46 / 255, green: 81 / 255, blue: 92 / 255, alpha: 1)
        let subtitleColor = UIColor(red: 46 / 255, green: 81 / 255, blue: 92 / 255, alpha: 204 / 255)
        let titleFont = puhuiFont(bold: true, size: 24)
        let subtitleFont = puhuiFont(bold: false, size: 15)

        let title = UILabel()
        title.attributedText = singleLineText("反馈您的拒绝原因", font: titleFont, color: titleColor, lineHeight: 24, kern: -1)

        let subtitle = UILabel()
        subtitle.attributedText = singleLineText("您的反馈帮助我们改进", font: subtitleFont, color: subtitleColor, lineHeight: 22.5)

        view.addSubview(banner)
        view.addSubview(title)
        view.addSubview(subtitle)

        // 头图下移，让右侧插画避开灵动岛；卡片同步下移，避免挡住对勾
        let bannerDrop: CGFloat = 32
        banner.snp.makeConstraints {
            $0.top.equalToSuperview().offset(bannerDrop)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(view.snp.width).multipliedBy(238.0 / 375.0)
        }
        title.snp.makeConstraints {
            $0.top.equalToSuperview().offset(103)
            $0.leading.equalToSuperview().offset(21)
            $0.height.equalTo(30)
        }
        subtitle.snp.makeConstraints {
            $0.top.equalToSuperview().offset(136)
            $0.leading.equalToSuperview().offset(45)
            $0.height.equalTo(23)
        }

        let card = UIView()
        card.backgroundColor = UIColor.white.withAlphaComponent(0.88)
        card.layer.cornerRadius = 20
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor.white.cgColor
        view.addSubview(card)
        card.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(157 + bannerDrop)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.bottom.lessThanOrEqualTo(view.safeAreaLayoutGuide).inset(12)
        }

        let guide = UILabel()
        guide.numberOfLines = 0
        guide.textColor = AppColor.text
        let guideFont = UIFont(name: "PingFangSC-Medium", size: 16) ?? .systemFont(ofSize: 16, weight: .medium)
        let guideParagraph = NSMutableParagraphStyle()
        guideParagraph.minimumLineHeight = 24
        guideParagraph.maximumLineHeight = 24
        guide.attributedText = NSAttributedString(
            string: "选择最接近的原因反馈，您的意见将帮助我\n们改进",
            attributes: [
                .font: guideFont,
                .foregroundColor: AppColor.text,
                .paragraphStyle: guideParagraph
            ]
        )

        let optionsStack = UIStackView()
        optionsStack.axis = .vertical
        optionsStack.spacing = 12
        for reason in SubscriptionRejectReason.allCases {
            optionsStack.addArrangedSubview(makeBOptionRow(reason))
        }
        card.addSubview(guide)
        card.addSubview(optionsStack)
        guide.snp.makeConstraints {
            $0.top.equalToSuperview().offset(20)
            $0.leading.equalToSuperview().offset(20)
            $0.width.equalTo(304)
            $0.height.equalTo(48)
        }
        optionsStack.snp.makeConstraints {
            $0.top.equalTo(guide.snp.bottom).offset(14)
            $0.leading.trailing.equalToSuperview().inset(16)
        }

        let askRow = makeBAskAgainRow()
        card.addSubview(askRow)
        askRow.snp.makeConstraints {
            $0.top.equalTo(optionsStack.snp.bottom).offset(12)
            $0.leading.trailing.equalTo(optionsStack)
            $0.height.equalTo(44)
            $0.bottom.equalToSuperview().inset(20)
        }

        let submit = UIButton(type: .system)
        submit.setTitle("提交反馈", for: .normal)
        submit.setTitleColor(.white, for: .normal)
        submit.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        submit.backgroundColor = UIColor(red: 0.34, green: 0.68, blue: 0.71, alpha: 1)
        submit.layer.cornerRadius = 24
        submit.addTarget(self, action: #selector(submitTapped), for: .touchUpInside)

        let notNow = UIButton(type: .system)
        notNow.setTitle("暂不需要", for: .normal)
        notNow.setTitleColor(UIColor(red: 102/255, green: 102/255, blue: 102/255, alpha: 1), for: .normal)
        notNow.titleLabel?.font = .systemFont(ofSize: 12)
        notNow.addTarget(self, action: #selector(notNowTapped), for: .touchUpInside)

        // B 版的两个操作按钮独立于白色卡片，始终贴住页面底部安全区。
        view.addSubview(submit)
        view.addSubview(notNow)
        notNow.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(32)
            $0.height.equalTo(32)
            $0.bottom.equalTo(view.safeAreaLayoutGuide)
        }
        submit.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(32)
            $0.height.equalTo(48)
            $0.bottom.equalTo(notNow.snp.top).offset(-4)
        }
        card.snp.makeConstraints {
            $0.bottom.lessThanOrEqualTo(submit.snp.top).offset(-12)
        }

        view.bringSubviewToFront(submit)
        view.bringSubviewToFront(notNow)

        refreshSelection()
    }

    /// 包内字体只裁了页头两行用到的字，不要拿去排其他文案。
    private func puhuiFont(bold: Bool, size: CGFloat) -> UIFont {
        let names = bold
            ? ["AlibabaPuHuiTi_3_85_Bold", "AlibabaPuHuiTi-3-85-Bold", "AlibabaPuHuiTi-Bold"]
            : ["AlibabaPuHuiTi_3_55_Regular", "AlibabaPuHuiTi-3-55-Regular", "AlibabaPuHuiTi-Regular"]
        for name in names {
            if let font = UIFont(name: name, size: size) { return font }
        }
        return .systemFont(ofSize: size, weight: bold ? .bold : .regular)
    }

    /// 行高按标注锁定。行框矮于字体 lineHeight 时用 baseline 把字形收进框内。
    private func singleLineText(_ text: String, font: UIFont, color: UIColor, lineHeight: CGFloat, kern: CGFloat = 0) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = lineHeight
        paragraph.maximumLineHeight = lineHeight
        paragraph.lineBreakMode = .byTruncatingTail
        return NSAttributedString(
            string: text,
            attributes: [
                .font: font,
                .foregroundColor: color,
                .paragraphStyle: paragraph,
                .baselineOffset: (lineHeight - font.lineHeight) / 2,
                .kern: kern
            ]
        )
    }

    private func makeBOptionRow(_ reason: SubscriptionRejectReason) -> UIButton {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor(red: 227 / 255, green: 241 / 255, blue: 243 / 255, alpha: 1)
        button.layer.cornerRadius = 16
        button.tag = reason.rawValue
        button.addTarget(self, action: #selector(optionTapped(_:)), for: .touchUpInside)

        let titleFont = UIFont(name: "PingFangSC-Medium", size: 14) ?? .systemFont(ofSize: 14, weight: .medium)
        let subtitleFont = UIFont(name: "PingFangSC-Regular", size: 12) ?? .systemFont(ofSize: 12, weight: .regular)
        let subtitleColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)

        let title = UILabel()
        title.attributedText = singleLineText(reason.title, font: titleFont, color: AppColor.text, lineHeight: 14)
        title.isUserInteractionEnabled = false

        let subtitle = UILabel()
        subtitle.attributedText = singleLineText(reason.subtitle, font: subtitleFont, color: subtitleColor, lineHeight: 12)
        subtitle.isUserInteractionEnabled = false

        let radio = UIView()
        radio.isUserInteractionEnabled = false
        radio.layer.cornerRadius = 8
        radio.layer.borderWidth = 1

        button.addSubview(title)
        button.addSubview(subtitle)
        button.addSubview(radio)

        // 标题 top 20 / 高 14，副标题 top 42 / 高 12，底部留与顶部对称的 20
        button.snp.makeConstraints { $0.height.equalTo(74) }
        title.snp.makeConstraints {
            $0.top.equalToSuperview().offset(20)
            $0.leading.equalToSuperview().offset(16)
            $0.height.equalTo(14)
            $0.trailing.lessThanOrEqualTo(radio.snp.leading).offset(-10)
        }
        subtitle.snp.makeConstraints {
            $0.top.equalToSuperview().offset(42)
            $0.leading.equalTo(title)
            $0.height.equalTo(12)
            $0.trailing.lessThanOrEqualTo(radio.snp.leading).offset(-10)
        }
        radio.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(16)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(16)
        }
        optionButtons[reason] = button
        radioViews[reason] = radio
        return button
    }

    private func makeBAskAgainRow() -> UIView {
        let row = UIView()
        row.backgroundColor = UIColor(red: 227 / 255, green: 241 / 255, blue: 243 / 255, alpha: 1)
        row.layer.cornerRadius = 22

        let label = UILabel()
        label.text = "下次拒绝时依旧询问我"
        label.font = .systemFont(ofSize: 14)
        label.textColor = AppColor.text

        askSwitch.onTintColor = UIColor(red: 0.34, green: 0.66, blue: 0.69, alpha: 1)
        askSwitch.isOn = askAgain
        askSwitch.transform = CGAffineTransform(scaleX: 0.72, y: 0.72)
        askSwitch.addTarget(self, action: #selector(askSwitchChanged), for: .valueChanged)

        row.addSubview(label)
        row.addSubview(askSwitch)
        label.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(14)
            $0.centerY.equalToSuperview()
        }
        askSwitch.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(5)
            $0.centerY.equalToSuperview()
        }
        return row
    }

    private func makeOptionRow(_ reason: SubscriptionRejectReason) -> UIButton {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor(red: 227 / 255, green: 241 / 255, blue: 243 / 255, alpha: 1)
        button.layer.cornerRadius = 16
        button.tag = reason.rawValue
        button.addTarget(self, action: #selector(optionTapped(_:)), for: .touchUpInside)

        let title = UILabel()
        title.text = reason.title
        title.font = .systemFont(ofSize: 14, weight: .medium)
        title.textColor = AppColor.text
        title.isUserInteractionEnabled = false
        title.setContentCompressionResistancePriority(.required, for: .vertical)

        let subtitle = UILabel()
        subtitle.text = reason.subtitle
        subtitle.font = .systemFont(ofSize: 12)
        subtitle.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        subtitle.isUserInteractionEnabled = false
        subtitle.numberOfLines = 0
        subtitle.setContentCompressionResistancePriority(.required, for: .vertical)

        let textStack = UIStackView(arrangedSubviews: [title, subtitle])
        textStack.axis = .vertical
        textStack.alignment = .leading
        textStack.spacing = 8
        textStack.isUserInteractionEnabled = false

        let radio = UIView()
        radio.isUserInteractionEnabled = false
        radio.layer.cornerRadius = 8
        radio.layer.borderWidth = 1
        radio.backgroundColor = .clear

        button.addSubview(textStack)
        button.addSubview(radio)
        textStack.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(16)
            $0.trailing.lessThanOrEqualTo(radio.snp.leading).offset(-8)
            $0.top.equalToSuperview().offset(16)
            $0.bottom.equalToSuperview().offset(-16)
        }
        radio.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(16)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(16)
        }
        // 由文案撑高，避免固定高度把副标题竖向压扁
        button.snp.makeConstraints { $0.height.greaterThanOrEqualTo(74) }

        optionButtons[reason] = button
        radioViews[reason] = radio
        return button
    }

    private func makeAskAgainRow() -> UIView {
        let row = UIView()
        row.backgroundColor = UIColor(red: 227 / 255, green: 241 / 255, blue: 243 / 255, alpha: 1)
        row.layer.cornerRadius = 22

        let label = UILabel()
        label.text = "下次拒绝时依旧询问我"
        label.font = .systemFont(ofSize: 14)
        label.textColor = AppColor.text

        askSwitch.onTintColor = AppColor.primary
        askSwitch.isOn = askAgain
        askSwitch.addTarget(self, action: #selector(askSwitchChanged), for: .valueChanged)

        row.addSubview(label)
        row.addSubview(askSwitch)
        label.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(16)
            $0.centerY.equalToSuperview()
        }
        askSwitch.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(12)
            $0.centerY.equalToSuperview()
        }
        return row
    }

    private func refreshSelection() {
        for reason in SubscriptionRejectReason.allCases {
            let selected = reason == selectedReason
            let radio = radioViews[reason]
            radio?.layer.borderColor = (selected ? AppColor.primary : UIColor(red: 181 / 255, green: 181 / 255, blue: 181 / 255, alpha: 1)).cgColor
            radio?.backgroundColor = selected ? AppColor.primary : .clear
            radio?.subviews.forEach { $0.removeFromSuperview() }
            if selected {
                let dot = UIView()
                dot.backgroundColor = .white
                dot.layer.cornerRadius = 3
                radio?.addSubview(dot)
                dot.snp.makeConstraints {
                    $0.center.equalToSuperview()
                    $0.size.equalTo(6)
                }
            }
        }
    }

    @objc private func optionTapped(_ sender: UIButton) {
        guard let reason = SubscriptionRejectReason(rawValue: sender.tag) else { return }
        selectedReason = reason
        refreshSelection()
        HGAnalytics.SubscriptionRetention.track(HGAnalyticsState.Retention.feedbackSwitchReason)
    }

    @objc private func askSwitchChanged() {
        askAgain = askSwitch.isOn
        HGAnalytics.SubscriptionRetention.track(
            askAgain ? HGAnalyticsState.Retention.feedbackCheckRemind : HGAnalyticsState.Retention.feedbackUncheckRemind
        )
    }

    @objc private func submitTapped() {
        HGAnalytics.SubscriptionRetention.track(HGAnalyticsState.Retention.feedbackSubmit)
        SubscriptionRetentionPreferences.shouldAskOnReject = askAgain
        if selectedReason.shouldShowOffer {
            let received = SubscriptionFeedbackReceivedViewController()
            received.onStartupFlowFinished = onStartupFlowFinished
            navigationController?.setViewControllers([received], animated: true)
        } else {
            finishFlow()
        }
    }

    @objc private func closeToHome() {
        HGAnalytics.SubscriptionRetention.track(HGAnalyticsState.Retention.feedbackClose)
        finishFlow()
    }

    @objc private func notNowTapped() {
        HGAnalytics.SubscriptionRetention.track(HGAnalyticsState.Retention.feedbackNotNow)
        closeToHome()
    }

    private func finishFlow() {
        if let onStartupFlowFinished {
            onStartupFlowFinished()
            return
        }
        dismiss(animated: true)
    }
}
