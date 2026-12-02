//
//  GameListViewModel.swift
//  MindLab
//

import Foundation
import Combine

final class GameListViewModel: BaseViewModel {
    private let repository: GameRepositoryProtocol
    @Published private(set) var categories: [GameCategory] = []
    @Published private(set) var items: [GameItem] = []
    private var selectedCategoryId: String?

    init(repository: GameRepositoryProtocol) {
        self.repository = repository
    }

    @MainActor
    func load() async {
        viewState = .loading
        do {
            async let cats = repository.fetchCategories()
            async let list = repository.fetchGames(categoryId: selectedCategoryId)
            categories = try await cats
            items = try await list
            viewState = items.isEmpty ? .empty : .loaded
        } catch {
            viewState = .failed(error.localizedDescription)
        }
    }

    @MainActor
    func selectCategory(_ id: String?) async {
        selectedCategoryId = id
        await load()
    }
}
