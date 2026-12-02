//
//  GameDetailViewModel.swift
//  MindLab
//

import Foundation
import Combine

final class GameDetailViewModel: BaseViewModel {
    private let gameId: String
    private let repository: GameRepositoryProtocol
    private let localGame: GameItem?
    @Published private(set) var game: GameItem?

    init(gameId: String, repository: GameRepositoryProtocol, localGame: GameItem? = nil) {
        self.gameId = gameId
        self.repository = repository
        self.localGame = localGame
    }

    @MainActor
    func load() async {
        viewState = .loading
        if let localGame {
            game = localGame
            viewState = .loaded
            return
        }
        do {
            game = try await repository.fetchGameDetail(id: gameId)
            viewState = .loaded
        } catch {
            viewState = .failed(error.localizedDescription)
        }
    }
}
