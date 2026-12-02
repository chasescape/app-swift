import SnapKit
import UIKit

enum SubscriptionAgreementSheetOutcome {
    case agreed
    case declined
}

/// 未勾选协议时底部同意 Sheet（交互对齐 TVControl `SubscriptionAgreementSheet`，色值用本 App 主题）。
final class SubscriptionAgreementSheet: UIViewController {
    struct Configuration {
        var prefix = "请阅读并同意"
        var serviceTitle = "《服务协议》"
        var conjunction = "和"
        var renewTitle = "《自动续期服务协议》"
        var agreeButtonTitle = "同意并继续"
        var declineTitle = "不同意"
        var serviceDocumentURL = "https://docs.qq.com/doc/DY3VkRUdmZm9HR2Zr"
        var renewDocumentURL = "https://docs.qq.com/doc/DY0RJVFZ0ZndFUFBq"

        static let standard = Configuration()

        /// 与 `standard` 文案一致；保留别名供挽留等场景引用。
        static let trial = standard
    }

    private enum Tokens {
        static let sheetCornerRadius: CGFloat = 16
        static let dimmingAlpha: CGFloat = 0.45
        static let sheetBackground = UIColor.white
        static let agreeButtonHeight = ShineContinueButtonLayout.height
        static let agreeButtonHorizontalInset = ShineContinueButtonLayout.horizontalInset
        static let horizontalInset: CGFloat = 24
        static let messageTop: CGFloat = 24
        static let messageToButtonSpacing: CGFloat = 20
        static let buttonToDeclineSpacing: CGFloat = 18
        static let declineBottomInset: CGFloat = 18
        static let messageFontSize: CGFloat = 14
        static let messageTextColor = AppColor.text
        static let linkColor = AppColor.primary
        static let declineTextColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        static let declineFontSize: CGFloat = 14
        static let grabberColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.12)
    }

    private let configuration: Configuration
    private var didFinish = false
    private var didAnimateIn = false
    private let onFinish: (SubscriptionAgreementSheetOutcome) -> Void

    private let dimmingView = UIView()
    private let panelView = UIView()
    private let grabberView = UIView()
    private let messageLabel = UILabel()
    private let agreeButton = ShineContinueButton()
    private let declineButton = UIButton(type: .system)

    init(
        configuration: Configuration = .standard,
        onFinish: @escaping (SubscriptionAgreementSheetOutcome) -> Void
    ) {
        self.configuration = configuration
        self.onFinish = onFinish
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        dimmingView.backgroundColor = UIColor.black.withAlphaComponent(Tokens.dimmingAlpha)
        dimmingView.alpha = 0
        dimmingView.addGestureRecognizer(
            UITapGestureRecognizer(target: self, action: #selector(declineTapped))
        )

        panelView.backgroundColor = Tokens.sheetBackground
        panelView.layer.cornerCurve = .continuous
        panelView.layer.cornerRadius = Tokens.sheetCornerRadius
        panelView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        panelView.clipsToBounds = true

        grabberView.backgroundColor = Tokens.grabberColor
        grabberView.layer.cornerRadius = 2

        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center
        messageLabel.isUserInteractionEnabled = true
        messageLabel.attributedText = makeMessageText()
        messageLabel.addGestureRecognizer(
            UITapGestureRecognizer(target: self, action: #selector(messageLinkTapped(_:)))
        )

        agreeButton.title = configuration.agreeButtonTitle
        agreeButton.addTarget(self, action: #selector(agreeTapped), for: .touchUpInside)

        declineButton.setTitle(configuration.declineTitle, for: .normal)
        declineButton.setTitleColor(Tokens.declineTextColor, for: .normal)
        declineButton.titleLabel?.font = .systemFont(ofSize: Tokens.declineFontSize)
        declineButton.addTarget(self, action: #selector(declineTapped), for: .touchUpInside)

        view.addSubview(dimmingView)
        view.addSubview(panelView)
        panelView.addSubview(grabberView)
        panelView.addSubview(messageLabel)
        panelView.addSubview(agreeButton)
        panelView.addSubview(declineButton)

        dimmingView.snp.makeConstraints { $0.edges.equalToSuperview() }
        panelView.snp.makeConstraints {
            $0.leading.trailing.bottom.equalToSuperview()
        }
        grabberView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(8)
            $0.centerX.equalToSuperview()
            $0.width.equalTo(36)
            $0.height.equalTo(4)
        }
        messageLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(Tokens.messageTop)
            $0.leading.trailing.equalToSuperview().inset(Tokens.horizontalInset)
        }
        agreeButton.snp.makeConstraints {
            $0.top.equalTo(messageLabel.snp.bottom).offset(Tokens.messageToButtonSpacing)
            $0.leading.trailing.equalToSuperview().inset(Tokens.agreeButtonHorizontalInset)
            $0.height.equalTo(Tokens.agreeButtonHeight)
        }
        declineButton.snp.makeConstraints {
            $0.top.equalTo(agreeButton.snp.bottom).offset(Tokens.buttonToDeclineSpacing)
            $0.centerX.equalToSuperview()
            $0.bottom.equalTo(panelView.safeAreaLayoutGuide).offset(-Tokens.declineBottomInset)
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let width = max(0, view.bounds.width - Tokens.horizontalInset * 2)
        messageLabel.preferredMaxLayoutWidth = width
        guard !didAnimateIn else { return }
        panelView.transform = CGAffineTransform(translationX: 0, y: panelView.bounds.height)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !didAnimateIn else { return }
        didAnimateIn = true
        UIView.animate(
            withDuration: 0.32,
            delay: 0,
            usingSpringWithDamping: 0.92,
            initialSpringVelocity: 0.4
        ) {
            self.dimmingView.alpha = 1
            self.panelView.transform = .identity
        }
    }

    @objc private func agreeTapped() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        finish(.agreed)
    }

    @objc private func declineTapped() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        finish(.declined)
    }

    @objc private func messageLinkTapped(_ gesture: UITapGestureRecognizer) {
        guard let label = gesture.view as? UILabel,
              let full = label.attributedText?.string else { return }
        let point = gesture.location(in: label)
        guard let index = label.agreementLinkCharacterIndex(at: point), index < full.count else { return }
        let ns = full as NSString
        let service = ns.range(of: configuration.serviceTitle)
        let renew = ns.range(of: configuration.renewTitle)
        if service.location != NSNotFound, NSLocationInRange(index, service) {
            openAgreement(pageTitle: configuration.serviceTitle, url: configuration.serviceDocumentURL)
        } else if renew.location != NSNotFound, NSLocationInRange(index, renew) {
            openAgreement(pageTitle: configuration.renewTitle, url: configuration.renewDocumentURL)
        }
    }

    private func openAgreement(pageTitle: String, url: String) {
        let title = pageTitle
            .replacingOccurrences(of: "《", with: "")
            .replacingOccurrences(of: "》", with: "")
        let web = WebViewController(title: title, url: url)
        let nav = UINavigationController(rootViewController: web)
        nav.modalPresentationStyle = .fullScreen
        HealthNavigationController.installPlainBackButton(on: web, target: self, action: #selector(dismissAgreementWeb))
        present(nav, animated: true)
    }

    @objc private func dismissAgreementWeb() {
        dismiss(animated: true)
    }

    private func finish(_ outcome: SubscriptionAgreementSheetOutcome) {
        guard !didFinish else { return }
        didFinish = true
        UIView.animate(
            withDuration: 0.22,
            animations: {
                self.dimmingView.alpha = 0
                self.panelView.transform = CGAffineTransform(translationX: 0, y: self.panelView.bounds.height)
            },
            completion: { [weak self] _ in
                guard let self else { return }
                let onFinish = self.onFinish
                self.dismiss(animated: false) {
                    onFinish(outcome)
                }
            }
        )
    }

    private func makeMessageText() -> NSAttributedString {
        let font = UIFont.systemFont(ofSize: Tokens.messageFontSize)
        let body = NSMutableAttributedString(
            string: configuration.prefix,
            attributes: [.font: font, .foregroundColor: Tokens.messageTextColor]
        )
        body.append(NSAttributedString(
            string: configuration.serviceTitle,
            attributes: [.font: font, .foregroundColor: Tokens.linkColor]
        ))
        body.append(NSAttributedString(
            string: configuration.conjunction,
            attributes: [.font: font, .foregroundColor: Tokens.messageTextColor]
        ))
        body.append(NSAttributedString(
            string: configuration.renewTitle,
            attributes: [.font: font, .foregroundColor: Tokens.linkColor]
        ))
        return body
    }
}
