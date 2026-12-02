import UIKit

final class GameExitConfirmationViewController: UIViewController {
    var onCancel: (() -> Void)?
    var onConfirm: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        modalPresentationStyle = .overFullScreen
        view.backgroundColor = UIColor.black.withAlphaComponent(0.55)

        let card = UIView()
        card.backgroundColor = .white
        card.layer.cornerRadius = 16
        view.addSubview(card)
        card.translatesAutoresizingMaskIntoConstraints = false

        let title = UILabel()
        title.text = "确定退出吗？"
        title.font = UIFont(name: "PingFangSC-Semibold", size: 18) ?? .systemFont(ofSize: 18, weight: .semibold)
        title.textColor = UIColor(hex: 0x151515)
        title.textAlignment = .center

        let message = UILabel()
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = 3
        message.attributedText = NSAttributedString(
            string: "退出后将丢失游戏进度，重新打开将重新开始游戏哦",
            attributes: [
                .font: UIFont(name: "PingFangSC-Regular", size: 15) ?? .systemFont(ofSize: 15),
                .foregroundColor: UIColor(hex: 0x777777),
                .paragraphStyle: paragraph
            ]
        )
        message.numberOfLines = 0

        let cancelButton = makeButton(title: "取消", foreground: UIColor(hex: 0x151515), background: UIColor(hex: 0xF5F5F5))
        cancelButton.addTarget(self, action: #selector(didTapCancel), for: .touchUpInside)
        let confirmButton = makeButton(title: "确定", foreground: .white, background: UIColor(hex: 0x16B8FF))
        confirmButton.addTarget(self, action: #selector(didTapConfirm), for: .touchUpInside)
        let actions = UIStackView(arrangedSubviews: [cancelButton, confirmButton])
        actions.axis = .horizontal
        actions.spacing = 12
        actions.distribution = .fillEqually

        [title, message, actions].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        let preferredWidth = card.widthAnchor.constraint(equalToConstant: 320)
        preferredWidth.priority = .defaultHigh
        NSLayoutConstraint.activate([
            card.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            card.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            card.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24),
            card.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -24),
            preferredWidth,

            title.topAnchor.constraint(equalTo: card.topAnchor, constant: 24),
            title.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            title.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),

            message.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 12),
            message.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 24),
            message.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -24),

            actions.topAnchor.constraint(equalTo: message.bottomAnchor, constant: 24),
            actions.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 24),
            actions.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -24),
            actions.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20),
            actions.heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    private func makeButton(title: String, foreground: UIColor, background: UIColor) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(foreground, for: .normal)
        button.titleLabel?.font = UIFont(name: "PingFangSC-Semibold", size: 18) ?? .systemFont(ofSize: 18, weight: .semibold)
        button.backgroundColor = background
        button.layer.cornerRadius = 24
        return button
    }

    @objc private func didTapCancel() {
        let action = onCancel
        dismiss(animated: true) { action?() }
    }

    @objc private func didTapConfirm() {
        let action = onConfirm
        dismiss(animated: true) { action?() }
    }
}
