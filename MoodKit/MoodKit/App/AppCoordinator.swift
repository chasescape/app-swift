//
//  AppCoordinator.swift
//  MoodKit
//
//  Root flow: Launch → MainTab
//

import UIKit

final class AppCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []

    private let window: UIWindow
    private let container: DependencyContainer

    init(window: UIWindow, container: DependencyContainer = .shared) {
        self.window = window
        self.container = container
    }

    func start() {
        container.networkMonitor.start()
        showLaunch()
    }

    private func showLaunch() {
        let viewModel = LaunchViewModel(userSession: container.userSession)
        let vc = LaunchViewController(viewModel: viewModel)
        vc.onFinished = { [weak self] in
            self?.container.userSession.markLaunched()
            self?.showMain()
        }
        window.rootViewController = vc
        window.makeKeyAndVisible()
    }

    private func showMain() {
        let tab = MainTabBarController(container: container)
        window.rootViewController = tab
    }
}
