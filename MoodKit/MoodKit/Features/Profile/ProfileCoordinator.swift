//
//  ProfileCoordinator.swift
//  MoodKit
//

import UIKit

final class ProfileCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []

    private let navigationController: UINavigationController
    private let container: DependencyContainer

    init(navigationController: UINavigationController, container: DependencyContainer) {
        self.navigationController = navigationController
        self.container = container
    }

    func start() {
        let vm = ProfileViewModel(
            userSession: container.userSession,
            permission: container.permission
        )
        let vc = ProfileViewController(viewModel: vm)
        vc.onOpenHistory = { [weak self] in self?.openHistory() }
        vc.onEditNickname = { [weak self] in self?.openEditNickname() }
        vc.onOpenAbout = { [weak self] in
            let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
            self?.openWeb(title: "关于我们", body: "MoodKit\n版本 \(version)")
        }
        vc.onOpenPrivacy = { [weak self] in
            self?.openWeb(title: "隐私政策", body: "隐私政策内容占位，后续替换为正式文案或 Web。")
        }
        vc.onOpenTerms = { [weak self] in
            self?.openWeb(title: "用户协议", body: "用户协议内容占位，后续替换为正式文案或 Web。")
        }
        vc.onClearData = { [weak self] in
            self?.container.userSession.clearLocalUserData()
            self?.navigationController.popToRootViewController(animated: true)
        }
        navigationController.setViewControllers([vc], animated: false)
    }

    private func openHistory() {
        let vm = HistoryViewModel(repository: container.historyRepository)
        let vc = HistoryListViewController(viewModel: vm)
        vc.onSelectRecord = { [weak self] record in
            let detail = HistoryDetailViewController(record: record)
            self?.navigationController.pushViewController(detail, animated: true)
        }
        navigationController.pushViewController(vc, animated: true)
    }

    private func openEditNickname() {
        let vc = EditNicknameViewController(current: container.userSession.profile.nickname)
        vc.onSave = { [weak self] name in
            self?.container.userSession.updateNickname(name)
            self?.navigationController.popViewController(animated: true)
        }
        navigationController.pushViewController(vc, animated: true)
    }

    private func openWeb(title: String, body: String) {
        let vc = WebContentViewController(pageTitle: title, body: body)
        navigationController.pushViewController(vc, animated: true)
    }
}
