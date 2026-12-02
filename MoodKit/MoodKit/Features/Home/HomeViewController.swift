//
//  HomeViewController.swift
//  MoodKit
//
//  Placeholder home — replace with your feature when cloning this template.
//

import UIKit

final class HomeViewController: BaseViewController {

    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()

    override func setupUI() {
        title = "首页"
        navigationController?.setNavigationBarHidden(false, animated: false)

        titleLabel.text = "MoodKit"
        titleLabel.font = AppTheme.Font.hero(28)
        titleLabel.textColor = AppTheme.Color.ink
        titleLabel.textAlignment = .center

        subtitleLabel.text = "模版首页占位\n在 Features/Home 替换为你的业务"
        subtitleLabel.font = AppTheme.Font.caption(15)
        subtitleLabel.textColor = AppTheme.Color.secondaryText
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: AppTheme.Spacing.page),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -AppTheme.Spacing.page)
        ])
    }
}
