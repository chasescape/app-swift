//
//  BaseViewController.swift
//  MindLab
//

import UIKit

class BaseViewController: UIViewController {

    private lazy var stateContainer = StateContainerView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.Color.background
        setupUI()
        bindViewModel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Feature pages show nav bar; Home variants hide it themselves.
        if !(self is PsychHomeViewController || self is GamesHomeViewController || self is ProfileViewController || self is HistoryListViewController) {
            navigationController?.setNavigationBarHidden(false, animated: animated)
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AppInteractionFeedback.install(in: view)
    }

    /// Override to build view hierarchy. Keep layout only — no business logic.
    func setupUI() {}

    /// Override to bind ViewModel outputs → UI.
    func bindViewModel() {}

    // MARK: - Reusable page states

    func showLoading(_ message: String? = nil) {
        installStateContainerIfNeeded()
        stateContainer.show(.loading(message: message))
    }

    func showEmpty(title: String, message: String? = nil, actionTitle: String? = nil, action: (() -> Void)? = nil) {
        installStateContainerIfNeeded()
        stateContainer.show(.empty(title: title, message: message, actionTitle: actionTitle, action: action))
    }

    func showError(
        title: String,
        message: String? = nil,
        secondaryTitle: String? = nil,
        secondaryAction: (() -> Void)? = nil,
        retryTitle: String = "重试",
        retry: (() -> Void)? = nil
    ) {
        installStateContainerIfNeeded()
        let isLoadingError = title == "加载失败"
        stateContainer.show(.error(
            title: isLoadingError ? "内容加载出错啦，请检查一下网络。" : title,
            message: isLoadingError ? "点击【重试】重新加载，或稍后重试。" : message,
            actionTitle: retryTitle,
            action: retry,
            secondaryTitle: secondaryTitle,
            secondaryAction: secondaryAction
        ))
    }

    func hideStateOverlay() {
        stateContainer.show(.content)
    }

    private func installStateContainerIfNeeded() {
        guard stateContainer.superview == nil else { return }
        stateContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stateContainer)
        NSLayoutConstraint.activate([
            stateContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            stateContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            stateContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stateContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}
