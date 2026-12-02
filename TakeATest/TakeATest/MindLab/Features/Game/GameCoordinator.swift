//
//  GameCoordinator.swift
//  MindLab
//

import UIKit

final class GameCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []

    private let navigationController: UINavigationController
    private let container: DependencyContainer
    private let onBackHome: (() -> Void)?

    init(
        navigationController: UINavigationController,
        container: DependencyContainer,
        onBackHome: (() -> Void)? = nil
    ) {
        self.navigationController = navigationController
        self.container = container
        self.onBackHome = onBackHome
    }

    func start() {
        startList()
    }

    func startList() {
        let vm = GameListViewModel(repository: container.gameRepository)
        let vc = GameListViewController(viewModel: vm)
        vc.onSelectGame = { [weak self] id in self?.startDetail(gameId: id) }
        navigationController.pushViewController(vc, animated: true)
    }

    func startDetail(gameId: String, source: FileOpenSource? = nil) {
        let vm = GameDetailViewModel(gameId: gameId, repository: container.gameRepository)
        let vc = GameDetailViewController(viewModel: vm)
        vc.fileOpenSource = source
        vc.onStart = { [weak self] game in self?.startPlay(game: game) }
        navigationController.pushViewController(vc, animated: true)
    }

    func startLocalDetail(game: GameItem, source: FileOpenSource? = nil) {
        let vm = GameDetailViewModel(gameId: game.id, repository: container.gameRepository, localGame: game)
        let vc = GameDetailViewController(viewModel: vm)
        vc.fileOpenSource = source
        vc.onStart = { [weak self] game in self?.startPlay(game: game, usesLocalLevels: true) }
        navigationController.pushViewController(vc, animated: true)
    }

    func startPlay(game: GameItem, usesLocalLevels: Bool = false) {
        Task { [weak self] in
            guard let self else { return }
            let levels: [GameLevelDTO]
            if usesLocalLevels {
                levels = DemoGameLevelFactory.levels(for: game)
            } else {
                levels = (try? await container.gameRepository.fetchGameLevels(game: game))
                    ?? DemoGameLevelFactory.levels(for: game)
            }
            let vm = GamePlayViewModel(
                game: game,
                levels: levels,
                storage: container.storage
            )
            let vc = GamePlayViewController(viewModel: vm)
            vc.onFinished = { [weak self] result in
                self?.showResult(result, game: game, usesLocalLevels: usesLocalLevels)
            }
            vc.onExit = { [weak self] in
                self?.returnToGamesHome()
            }
            navigationController.pushViewController(vc, animated: true)
        }
    }

    func showResult(_ result: GameResult, game: GameItem, usesLocalLevels: Bool = false) {
        let vc = GameResultViewController(result: result)
        vc.onRestart = { [weak self] in
            self?.startPlay(game: game, usesLocalLevels: usesLocalLevels)
        }
        vc.onBackHome = { [weak self] in
            self?.returnToGamesHome()
        }
        navigationController.pushViewController(vc, animated: true)
    }

    private func returnToGamesHome() {
        if let onBackHome {
            onBackHome()
        } else {
            navigationController.popToRootViewController(animated: true)
        }
    }
}
