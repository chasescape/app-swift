//
//  HomeHeaderView.swift
//  MindLab
//

import UIKit

final class HomeHeaderView: UIView {
    var onMenuTap: (() -> Void)?

    private let avatarView = UIView()
    private let avatarLabel = UILabel()
    private let welcomeLabel = UILabel()
    private let nameLabel = UILabel()
    private let menuButton = UIButton(type: .system)

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(nickname: String) {
        nameLabel.text = nickname
        avatarLabel.text = String(nickname.prefix(1))
    }

    private func setup() {
        avatarView.backgroundColor = AppTheme.Color.softCoral
        avatarView.layer.cornerRadius = 22
        avatarLabel.font = AppTheme.Font.body(16)
        avatarLabel.textAlignment = .center
        avatarLabel.textColor = AppTheme.Color.ink

        welcomeLabel.text = "Welcome back,"
        welcomeLabel.font = AppTheme.Font.caption(13)
        welcomeLabel.textColor = AppTheme.Color.secondaryText
        nameLabel.font = AppTheme.Font.body(16)
        nameLabel.textColor = AppTheme.Color.ink

        menuButton.setImage(UIImage(systemName: "line.3.horizontal"), for: .normal)
        menuButton.tintColor = AppTheme.Color.ink
        menuButton.addTarget(self, action: #selector(didTapMenu), for: .touchUpInside)

        let textStack = UIStackView(arrangedSubviews: [welcomeLabel, nameLabel])
        textStack.axis = .vertical
        textStack.spacing = 2

        let left = UIStackView(arrangedSubviews: [avatarView, textStack])
        left.axis = .horizontal
        left.alignment = .center
        left.spacing = 12

        let row = UIStackView(arrangedSubviews: [left, UIView(), menuButton])
        row.axis = .horizontal
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        addSubview(row)
        row.pinToEdges(of: self)

        avatarView.translatesAutoresizingMaskIntoConstraints = false
        avatarLabel.translatesAutoresizingMaskIntoConstraints = false
        avatarView.addSubview(avatarLabel)
        NSLayoutConstraint.activate([
            avatarView.widthAnchor.constraint(equalToConstant: 44),
            avatarView.heightAnchor.constraint(equalToConstant: 44),
            avatarLabel.centerXAnchor.constraint(equalTo: avatarView.centerXAnchor),
            avatarLabel.centerYAnchor.constraint(equalTo: avatarView.centerYAnchor),
            menuButton.widthAnchor.constraint(equalToConstant: 36),
            menuButton.heightAnchor.constraint(equalToConstant: 36)
        ])
    }

    @objc private func didTapMenu() { onMenuTap?() }
}
