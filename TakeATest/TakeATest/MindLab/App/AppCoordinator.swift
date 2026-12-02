//
//  AppCoordinator.swift
//  MindLab
//
//  Root flow: System launch screen → Home
//

import UIKit

final class AppCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []

    private let window: UIWindow
    private let container: DependencyContainer
    private var homeCoordinator: HomeCoordinator?

    init(window: UIWindow, container: DependencyContainer = .shared) {
        self.window = window
        self.container = container
    }

    func start() {
        container.networkMonitor.start()
        showInitialPage()
        window.makeKeyAndVisible()
    }

    private func showInitialPage() {
        guard container.userPreference.classification == nil else {
            showMain()
            return
        }
        let onboarding = PreferenceSelectionViewController()
        onboarding.onSelect = { [weak self] kind, entry in
            guard let self else { return }
            let selection = UserCategorySelection(
                optionIds: [], selectedAt: Date(), preferenceKind: kind
            )
            do {
                try self.container.userPreference.saveClassification(selection)
                PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
                    "activity_name": "新人流程",
                    "activity_state": "点击",
                    "activity_entry": entry
                ])
                self.showMain()
            } catch {
                onboarding.showError(title: "保存失败", message: "请重试")
            }
        }
        UIView.transition(with: window, duration: 0.25, options: .transitionCrossDissolve) {
            self.window.rootViewController = onboarding
        }
    }

    private func showMain() {
        let navigationController = BaseNavigationController()
        let home = HomeCoordinator(navigationController: navigationController, container: container)
        home.start()
        homeCoordinator = home
        UIView.transition(with: window, duration: 0.42, options: [.transitionCrossDissolve, .allowAnimatedContent]) {
            self.window.rootViewController = navigationController
        }
    }
}
