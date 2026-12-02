//
//  ProfileCoordinator.swift
//  MindLab
//

import UIKit

final class ProfileCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []

    private let navigationController: UINavigationController
    private let container: DependencyContainer
    private let onOpenPsych: (() -> Void)?
    private let onOpenGames: (() -> Void)?

    init(
        navigationController: UINavigationController,
        container: DependencyContainer,
        onOpenPsych: (() -> Void)? = nil,
        onOpenGames: (() -> Void)? = nil
    ) {
        self.navigationController = navigationController
        self.container = container
        self.onOpenPsych = onOpenPsych
        self.onOpenGames = onOpenGames
    }

    func start() {
        let vm = ProfileViewModel(
            userSession: container.userSession,
            permission: container.permission
        )
        let vc = ProfileViewController(viewModel: vm)
        vc.onOpenHistory = { [weak self] in self?.openHistory() }
        vc.onOpenFeedback = { [weak self] in
            self?.openWeb(title: "意见反馈", urlString: PAConfiguration.customerUrl)
        }
        vc.onOpenAbout = { [weak self] in
            self?.openWeb(title: "关于我们", urlString: "https://docs.google.com/document/d/13oKcnAwBB9f02gBFOrFiyAnfyh-OF8l5s-G0NaaaDYw/edit?usp=sharing")
        }
        vc.onOpenTerms = { [weak self] in
            self?.openWeb(title: "用户服务协议", urlString: "https://docs.google.com/document/d/1FsXlGCThKgfmQQNdatPNXTOrgbZf1OR2Ietc1vyDWfU/edit?usp=sharing")
        }
        vc.onOpenPrivacy = { [weak self] in
            self?.openWeb(title: "隐私政策", urlString: "https://docs.google.com/document/d/1z4EmsKKdIGhkmUc8PKuCHirCU7nVWsZzj0cEEg4zQoc/edit?usp=sharing")
        }
        vc.onOpenHome = { [weak self] in
            self?.navigationController.popToRootViewController(animated: true)
        }
        vc.onOpenDiscover = { [weak self] in
            self?.navigationController.popToRootViewController(animated: true)
        }
        vc.onOpenPsych = { [weak self] in self?.onOpenPsych?() }
        vc.onOpenGames = { [weak self] in self?.onOpenGames?() }
        navigationController.pushViewController(vc, animated: true)
    }

    func openHistory() {
        let vm = HistoryViewModel(repository: container.historyRepository)
        let vc = HistoryListViewController(viewModel: vm)
        vc.onSelectRecord = { [weak self] record in
            self?.openHistoryRecord(record)
        }
        navigationController.pushViewController(vc, animated: true)
    }

    private func openHistoryRecord(_ record: HistoryRecord) {
        guard let result = record.testResult else { return }
        let vm = TestResultViewModel(result: result, repository: container.testRepository)
        let vc = TestResultViewController(viewModel: vm, mode: .history)
        vc.onBackHome = { [weak self] in
            self?.navigationController.popViewController(animated: true)
        }
        vc.onRetake = { [weak self] in
            self?.openTestDetail(id: result.testId)
        }
        vc.onOpenRecommended = { [weak self] id in
            self?.openTestDetail(id: id)
        }
        navigationController.pushViewController(vc, animated: true)
    }

    private func openTestDetail(id: String) {
        let child = TestCoordinator(navigationController: navigationController, container: container)
        addChild(child)
        child.startDetail(testId: id)
    }

    private func openGameDetail(id: String) {
        let child = GameCoordinator(navigationController: navigationController, container: container)
        addChild(child)
        child.startDetail(gameId: id)
    }

    private func openWeb(title: String, body: String) {
        let vc = WebContentViewController(pageTitle: title, body: body)
        navigationController.pushViewController(vc, animated: true)
    }

    private func openWeb(title: String, urlString: String) {
        guard let url = URL(string: urlString) else { return }
        let vc = WebContentViewController(pageTitle: title, url: url)
        navigationController.pushViewController(vc, animated: true)
    }
}
