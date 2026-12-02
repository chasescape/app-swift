//
//  StateContainerView.swift
//  MindLab
//
//  Reusable empty / loading / error overlay used by every feature page.
//

import UIKit

enum PageDisplayState {
    case content
    case loading(message: String?)
    case empty(title: String, message: String?, actionTitle: String?, action: (() -> Void)?)
    case error(
        title: String,
        message: String?,
        actionTitle: String?,
        action: (() -> Void)?,
        secondaryTitle: String?,
        secondaryAction: (() -> Void)?
    )
}

final class StateContainerView: UIView {

    private let stack = UIStackView()
    private let indicator = UIActivityIndicatorView(style: .large)
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    private let actionButton = PrimaryButton()
    private let secondaryButton = UIButton(type: .system)
    private var actionHandler: (() -> Void)?
    private var secondaryActionHandler: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func show(_ state: PageDisplayState) {
        switch state {
        case .content:
            isHidden = true
            indicator.stopAnimating()
        case .loading(let message):
            isHidden = false
            indicator.startAnimating()
            titleLabel.isHidden = true
            messageLabel.text = message
            messageLabel.isHidden = message == nil
            actionButton.isHidden = true
            secondaryButton.isHidden = true
        case .empty(let title, let message, let actionTitle, let action):
            isHidden = false
            indicator.stopAnimating()
            titleLabel.isHidden = false
            titleLabel.text = title
            messageLabel.text = message
            messageLabel.isHidden = message == nil
            actionButton.isHidden = actionTitle == nil
            actionButton.setTitle(actionTitle, for: .normal)
            actionHandler = action
            secondaryButton.isHidden = true
            secondaryActionHandler = nil
        case .error(let title, let message, let actionTitle, let action, let secondaryTitle, let secondaryAction):
            isHidden = false
            indicator.stopAnimating()
            titleLabel.isHidden = false
            titleLabel.text = title
            messageLabel.text = message
            messageLabel.isHidden = message == nil
            actionButton.isHidden = actionTitle == nil
            actionButton.setTitle(actionTitle, for: .normal)
            actionHandler = action
            secondaryButton.isHidden = secondaryTitle == nil
            secondaryButton.setTitle(secondaryTitle, for: .normal)
            secondaryActionHandler = secondaryAction
        }
    }

    private func setup() {
        backgroundColor = .systemBackground
        isHidden = true

        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0

        messageLabel.font = .preferredFont(forTextStyle: .subheadline)
        messageLabel.textColor = .secondaryLabel
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        actionButton.addTarget(self, action: #selector(didTapAction), for: .touchUpInside)
        secondaryButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        secondaryButton.setTitleColor(.secondaryLabel, for: .normal)
        secondaryButton.addTarget(self, action: #selector(didTapSecondaryAction), for: .touchUpInside)

        [indicator, titleLabel, messageLabel, actionButton, secondaryButton].forEach {
            stack.addArrangedSubview($0)
        }

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -24)
        ])
    }

    @objc private func didTapAction() {
        actionHandler?()
    }

    @objc private func didTapSecondaryAction() {
        secondaryActionHandler?()
    }
}
