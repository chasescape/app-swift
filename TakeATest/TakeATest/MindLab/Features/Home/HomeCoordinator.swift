//
//  HomeCoordinator.swift
//  MindLab
//
//  Picks Psych / Games Home from onboarding HomeStyle.
//

import UIKit

final class HomeCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []

    private let navigationController: UINavigationController
    private let container: DependencyContainer
    private var currentStyle: HomeStyle
    private var psychHomeViewController: PsychHomeViewController?
    private var gamesHomeViewController: GamesHomeViewController?

    init(navigationController: UINavigationController, container: DependencyContainer) {
        self.navigationController = navigationController
        self.container = container
        self.currentStyle = container.userPreference.homeStyle
    }

    func start() {
        switch container.userPreference.homeStyle {
        case .psychologicalTest:
            showPsychHome(animated: false)
        case .brainGames:
            showGamesHome(animated: false)
        }
    }

    private func showPsychHome(animated: Bool = true) {
        currentStyle = .psychologicalTest
        if let vc = psychHomeViewController {
            navigateToHome(vc, style: .psychologicalTest, animated: animated)
            return
        }
        let vm = PsychHomeViewModel(userSession: container.userSession, preference: container.userPreference, repository: container.testRepository)
        let vc = PsychHomeViewController(viewModel: vm)
        vc.onBannerTap = { [weak self] destination, source in self?.handleBanner(destination, source: source) }
        vc.onOpenCategory = { [weak self] id in self?.openTestList(categoryId: id) }
        vc.onOpenAllTests = { [weak self] in self?.openTestList(categoryId: nil) }
        vc.onOpenTestDetail = { [weak self] id, source in self?.openTestDetail(id: id, source: source) }
        vc.onOpenProfile = { [weak self] in self?.openProfile() }
        vc.onOpenGames = { [weak self] in self?.showGamesHome() }
        psychHomeViewController = vc
        navigateToHome(vc, style: .psychologicalTest, animated: animated)
    }

    private func showGamesHome(animated: Bool = true) {
        currentStyle = .brainGames
        if let vc = gamesHomeViewController {
            navigateToHome(vc, style: .brainGames, animated: animated)
            return
        }
        let vm = GamesHomeViewModel(userSession: container.userSession, repository: container.gameRepository)
        let vc = GamesHomeViewController(viewModel: vm)
        vc.onBannerTap = { [weak self] destination, source in self?.handleBanner(destination, source: source) }
        vc.onOpenAllGames = { [weak self] in self?.openGameList() }
        vc.onOpenDailyChallenge = { [weak self] source in
            self?.openGameDetail(id: DemoContent.games.first?.id ?? "g1", source: source)
        }
        vc.onOpenCategory = { [weak self] _ in self?.openGameList() }
        vc.onOpenGameDetail = { [weak self] id, source in self?.openGameDetail(id: id, source: source) }
        vc.onOpenHistory = { [weak self] in self?.openHistory() }
        vc.onOpenProfile = { [weak self] in self?.openProfile() }
        vc.onOpenPsych = { [weak self] in self?.showPsychHome() }
        gamesHomeViewController = vc
        navigateToHome(vc, style: .brainGames, animated: animated)
    }

    private func handleBanner(_ destination: BannerDestination, source: FileOpenSource?) {
        switch destination {
        case .testDetail(let id): openTestDetail(id: id, source: source)
        case .gameDetail(let id): openGameDetail(id: id, source: source)
        case .localGame(let id): openLocalGameDetail(id: id, source: source)
        case .contentDetail(let id):
            switch currentStyle {
            case .psychologicalTest: openTestDetail(id: id, source: source)
            case .brainGames: openGameDetail(id: id, source: source)
            }
        case .web, .none: break
        }
    }

    private func openTestList(categoryId: String? = nil) {
        let child = TestCoordinator(navigationController: navigationController, container: container)
        addChild(child)
        child.startList(initialCategoryId: categoryId)
    }

    private func openTestDetail(id: String, source: FileOpenSource? = nil) {
        let child = TestCoordinator(navigationController: navigationController, container: container)
        addChild(child)
        child.startDetail(testId: id, source: source)
    }

    private func openGameList() {
        let child = makeGameCoordinator()
        addChild(child)
        child.startList()
    }

    private func openGameDetail(id: String, source: FileOpenSource? = nil) {
        let child = makeGameCoordinator()
        addChild(child)
        child.startDetail(gameId: id, source: source)
    }

    private func openLocalGameDetail(id: String, source: FileOpenSource? = nil) {
        guard let game = DemoContent.games.first(where: { $0.id == id }) else { return }
        let child = makeGameCoordinator()
        addChild(child)
        child.startLocalDetail(game: game, source: source)
    }

    private func makeGameCoordinator() -> GameCoordinator {
        GameCoordinator(
            navigationController: navigationController,
            container: container,
            onBackHome: { [weak self] in self?.showGamesHome() }
        )
    }

    private func openHistory() {
        let child = ProfileCoordinator(navigationController: navigationController, container: container)
        addChild(child)
        child.openHistory()
    }

    private func openProfile() {
        let child = ProfileCoordinator(
            navigationController: navigationController,
            container: container,
            onOpenPsych: { [weak self] in self?.showPsychHome() },
            onOpenGames: { [weak self] in self?.showGamesHome() }
        )
        addChild(child)
        child.start()
    }

    private func navigateToHome(
        _ viewController: UIViewController,
        style: HomeStyle,
        animated: Bool
    ) {
        guard navigationController.topViewController !== viewController else { return }

        // 已经在导航栈中的左侧页面直接 pop，和进入右侧页面时的 push 完全对称。
        if navigationController.viewControllers.contains(where: { $0 === viewController }) {
            navigationController.popToViewController(viewController, animated: animated)
            return
        }

        guard let current = navigationController.topViewController else {
            navigationController.setViewControllers([viewController], animated: false)
            return
        }

        let movingRight = style == .brainGames && current is PsychHomeViewController
        if movingRight {
            navigationController.pushViewController(viewController, animated: animated)
            return
        }

        // 目标在当前页面左侧但尚未入栈：先无动画放到当前页面下面，再系统 pop。
        // 个人页回首页、思维游戏首次回心理测试都走这里，不会出现黑色过渡帧。
        viewController.loadViewIfNeeded()
        viewController.view.layoutIfNeeded()
        UIView.performWithoutAnimation {
            navigationController.setViewControllers([viewController, current], animated: false)
        }
        DispatchQueue.main.async { [weak navigationController] in
            navigationController?.popViewController(animated: animated)
        }
    }
}
