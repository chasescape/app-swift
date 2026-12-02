import UIKit

final class PreferenceSelectionViewController: BaseViewController {
    var onSelect: ((UserPreferenceKind, String) -> Void)?

    private let backgroundGradient = CAGradientLayer()
    private let kinds = UserPreferenceKind.allCases
    private let iconNames = ["raw_02", "raw_05", "raw_04", "raw_03"]

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
            "activity_name": "新人流程",
            "activity_state": "展示"
        ])
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradient.frame = view.bounds
    }

    override func setupUI() {
        view.backgroundColor = .white
        backgroundGradient.colors = [UIColor(hex: 0xDFFAFF).cgColor, UIColor.white.cgColor]
        backgroundGradient.locations = [0, 0.88]
        view.layer.insertSublayer(backgroundGradient, at: 0)

        let questionSource = UIImage(named: "raw_01")
        let questionCrop = questionSource?.cgImage?.cropping(to: CGRect(x: 0, y: 0, width: 600, height: 600))
        let question = UIImageView(image: questionCrop.map { UIImage(cgImage: $0) } ?? questionSource)
        question.contentMode = .scaleAspectFit

        let title = UILabel()
        title.text = "告诉我你的偏好"
        title.font = UIFont(name: "PingFangSC-Semibold", size: 18) ?? .systemFont(ofSize: 18, weight: .semibold)
        title.textAlignment = .center
        let subtitle = UILabel()
        subtitle.text = "为你定制专属内容"
        subtitle.font = title.font
        subtitle.textAlignment = .center

        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        for (index, kind) in kinds.enumerated() {
            let button = makeOption(kind, index: index)
            stack.addArrangedSubview(button)
        }
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(stack)

        let skip = UIButton(type: .system)
        let skipParagraph = NSMutableParagraphStyle()
        skipParagraph.alignment = .center
        skipParagraph.minimumLineHeight = 21
        skipParagraph.maximumLineHeight = 21
        skip.setAttributedTitle(NSAttributedString(
            string: "跳过",
            attributes: [
                .font: UIFont(name: "PingFangSC-Regular", size: 14) ?? .systemFont(ofSize: 14, weight: .regular),
                .foregroundColor: UIColor(hex: 0x7C8991),
                .paragraphStyle: skipParagraph,
                .kern: 0
            ]
        ), for: .normal)
        skip.addTarget(self, action: #selector(didTapSkip), for: .touchUpInside)
        [question, title, subtitle, skip].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        NSLayoutConstraint.activate([
            question.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            question.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            question.widthAnchor.constraint(equalToConstant: 90),
            question.heightAnchor.constraint(equalToConstant: 90),
            title.topAnchor.constraint(equalTo: question.bottomAnchor, constant: 5),
            title.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            title.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            title.heightAnchor.constraint(equalToConstant: 32.4),
            subtitle.topAnchor.constraint(equalTo: title.bottomAnchor),
            subtitle.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            subtitle.heightAnchor.constraint(equalToConstant: 32.4),
            scrollView.topAnchor.constraint(equalTo: subtitle.bottomAnchor, constant: 33),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            scrollView.bottomAnchor.constraint(equalTo: skip.topAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            stack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            stack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            skip.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            skip.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -25),
            skip.widthAnchor.constraint(equalToConstant: 88),
            skip.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    private func makeOption(_ kind: UserPreferenceKind, index: Int) -> UIButton {
        let button = UIButton(type: .custom)
        button.tag = index
        button.backgroundColor = .white
        button.layer.cornerRadius = 20
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 90).isActive = true
        button.addTarget(self, action: #selector(didTapOption(_:)), for: .touchUpInside)

        let icon = UIImageView(image: UIImage(named: iconNames[index]))
        icon.contentMode = .scaleAspectFit
        let heading = UILabel()
        heading.text = kind.title
        heading.font = UIFont(name: "PingFangSC-Semibold", size: 15) ?? .systemFont(ofSize: 15, weight: .semibold)
        let detail = UILabel()
        let detailFont = UIFont(name: "PingFangSC-Regular", size: 13) ?? .systemFont(ofSize: 13, weight: .regular)
        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = 19.5
        paragraph.maximumLineHeight = 19.5
        detail.attributedText = NSAttributedString(
            string: kind.subtitle,
            attributes: [.font: detailFont, .paragraphStyle: paragraph, .kern: 0]
        )
        detail.textColor = UIColor(hex: 0x6F7B85)
        detail.numberOfLines = 2
        [icon, heading, detail].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            button.addSubview($0)
            $0.isUserInteractionEnabled = false
        }
        NSLayoutConstraint.activate([
            icon.leadingAnchor.constraint(equalTo: button.leadingAnchor, constant: 20),
            icon.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 52),
            icon.heightAnchor.constraint(equalToConstant: 52),
            heading.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 16),
            heading.topAnchor.constraint(equalTo: button.topAnchor, constant: 17),
            heading.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -12),
            heading.heightAnchor.constraint(equalToConstant: 27),
            detail.leadingAnchor.constraint(equalTo: heading.leadingAnchor),
            detail.topAnchor.constraint(equalTo: heading.bottomAnchor, constant: 4),
            detail.trailingAnchor.constraint(equalTo: heading.trailingAnchor),
            detail.bottomAnchor.constraint(lessThanOrEqualTo: button.bottomAnchor, constant: -12)
        ])
        button.accessibilityLabel = "\(kind.title)，\(kind.subtitle)"
        return button
    }

    @objc private func didTapOption(_ sender: UIButton) {
        let kind = kinds[sender.tag]
        let entry: String
        switch kind {
        case .entertainment: entry = "人格潜意识"
        case .emotionalHealing: entry = "情绪状态"
        case .mindTraining: entry = "脑力专注力"
        case .balanced: entry = "全部"
        }
        onSelect?(kind, entry)
    }

    @objc private func didTapSkip() {
        let confirmation = SkipConfirmationViewController()
        confirmation.onConfirm = { [weak self] in
            self?.onSelect?(.entertainment, "跳过")
        }
        confirmation.modalPresentationStyle = .overFullScreen
        confirmation.modalTransitionStyle = .crossDissolve
        present(confirmation, animated: true)
    }
}

private final class SkipConfirmationViewController: UIViewController {
    var onConfirm: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.72)

        let card = UIView()
        card.backgroundColor = .white
        card.layer.cornerRadius = 30
        card.layer.cornerCurve = .continuous
        card.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(card)

        let title = UILabel()
        title.attributedText = styledText("你真的要狠心跳过吗", size: 18, semibold: true, lineHeight: 21.6, color: .black)
        title.textAlignment = .center
        title.numberOfLines = 0

        let message = UILabel()
        message.attributedText = styledText("为你量身定制的测试内容正在等你哦", size: 15, semibold: false, lineHeight: 22.5, color: UIColor(hex: 0x7E7E7E))
        message.textAlignment = .center
        message.numberOfLines = 0

        let skip = UIButton(type: .system)
        skip.backgroundColor = UIColor(hex: 0xF4F4F6)
        skip.layer.cornerRadius = 25
        skip.setAttributedTitle(styledText("跳过", size: 18, semibold: true, lineHeight: 21.6, color: .black), for: .normal)
        skip.addTarget(self, action: #selector(confirmSkip), for: .touchUpInside)

        let stay = UIButton(type: .system)
        stay.backgroundColor = UIColor(hex: 0x079EF4)
        stay.layer.cornerRadius = 25
        stay.setAttributedTitle(styledText("留在这里", size: 18, semibold: true, lineHeight: 21.6, color: .white), for: .normal)
        stay.addTarget(self, action: #selector(dismissConfirmation), for: .touchUpInside)

        let buttons = UIStackView(arrangedSubviews: [skip, stay])
        buttons.axis = .horizontal
        buttons.spacing = 12
        buttons.distribution = .fillEqually

        [title, message, buttons].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview($0)
        }

        let availableWidth = card.widthAnchor.constraint(equalTo: view.widthAnchor, constant: -48)
        availableWidth.priority = .defaultHigh
        NSLayoutConstraint.activate([
            card.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            card.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            card.widthAnchor.constraint(lessThanOrEqualToConstant: 320),
            availableWidth,
            card.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24),
            card.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -24),
            title.topAnchor.constraint(equalTo: card.topAnchor, constant: 25),
            title.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 18),
            title.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -18),
            message.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 9),
            message.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 18),
            message.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -18),
            buttons.topAnchor.constraint(equalTo: message.bottomAnchor, constant: 23),
            buttons.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            buttons.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            buttons.heightAnchor.constraint(equalToConstant: 52),
            buttons.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20)
        ])

        card.accessibilityViewIsModal = true
    }

    private func styledText(_ string: String, size: CGFloat, semibold: Bool, lineHeight: CGFloat, color: UIColor) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        paragraph.minimumLineHeight = lineHeight
        paragraph.maximumLineHeight = lineHeight
        let name = semibold ? "PingFangSC-Semibold" : "PingFangSC-Regular"
        let fallback: UIFont.Weight = semibold ? .semibold : .regular
        return NSAttributedString(string: string, attributes: [
            .font: UIFont(name: name, size: size) ?? .systemFont(ofSize: size, weight: fallback),
            .foregroundColor: color,
            .paragraphStyle: paragraph,
            .kern: 0
        ])
    }

    @objc private func confirmSkip() {
        dismiss(animated: true) { [weak self] in self?.onConfirm?() }
    }

    @objc private func dismissConfirmation() {
        dismiss(animated: true)
    }
}
