//
//  LaunchViewController.swift
//  MoodKit
//

import UIKit

final class LaunchViewController: BaseViewController {
    var onFinished: (() -> Void)?

    private let viewModel: LaunchViewModel
    private let logoLabel = UILabel()
    private let taglineLabel = UILabel()

    init(viewModel: LaunchViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func setupUI() {
        view.backgroundColor = AppTheme.Color.background
        logoLabel.text = "MoodKit"
        logoLabel.font = AppTheme.Font.hero(34)
        logoLabel.textColor = AppTheme.Color.ink
        logoLabel.textAlignment = .center

        taglineLabel.text = "UIKit 模版工程"
        taglineLabel.font = AppTheme.Font.caption(15)
        taglineLabel.textColor = AppTheme.Color.secondaryText
        taglineLabel.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [logoLabel, taglineLabel])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            self?.onFinished?()
        }
    }
}
