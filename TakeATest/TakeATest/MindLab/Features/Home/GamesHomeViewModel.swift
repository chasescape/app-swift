//
//  GamesHomeViewModel.swift
//  MindLab
//

import Foundation
import Combine
import UIKit

final class GamesHomeViewModel: BaseViewModel {
    private let userSession: UserSessionServiceProtocol
    private let repository: GameRepositoryProtocol

    @Published private(set) var nickname: String = ""
    @Published private(set) var headline: String = ""
    @Published private(set) var banners: [BannerItem] = []
    @Published private(set) var categories: [HomeCategoryItem] = []
    @Published private(set) var recommended: [GameItem] = []
    @Published private(set) var selectedCategoryId: String = "all"

    init(userSession: UserSessionServiceProtocol, repository: GameRepositoryProtocol) {
        self.userSession = userSession
        self.repository = repository
        super.init()
        nickname = userSession.profile.nickname
        headline = "准备好热热脑了吗？"
        recommended = orderedGameCards(DemoContent.games)
    }

    @MainActor
    func load() async {
        banners = DemoContent.banners.filter {
            if case .gameDetail = $0.destination { return true }
            return false
        }
        categories = DemoContent.gameCategories.map {
            HomeCategoryItem(id: $0.id, name: $0.name, emoji: $0.emoji, color: $0.color)
        }
        if let remoteBanners = try? await repository.fetchBanners(), !remoteBanners.isEmpty {
            banners = remoteBanners
        }
        recommended = orderedGameCards(
            (try? await repository.fetchGames(categoryId: nil)) ?? DemoContent.games
        )
        viewState = .loaded
    }

    @MainActor
    func selectCategory(_ id: String) async {
        selectedCategoryId = id
        recommended = orderedGameCards(
            (try? await repository.fetchGames(categoryId: id == "all" ? nil : id))
                ?? DemoContent.games
        )
    }

    private func orderedGameCards(_ games: [GameItem]) -> [GameItem] {
        let order: [MindGameType] = [
            .ballTracking, .colorBlockMemory, .schulteGrid,
            .stroop, .pathMemory, .spotDifference
        ]
        return games.sorted { lhs, rhs in
            let lhsType = MindGameType.resolve(gameId: lhs.id, title: lhs.title)
            let rhsType = MindGameType.resolve(gameId: rhs.id, title: rhs.title)
            return (lhsType.flatMap(order.firstIndex) ?? order.count)
                < (rhsType.flatMap(order.firstIndex) ?? order.count)
        }
    }

}
