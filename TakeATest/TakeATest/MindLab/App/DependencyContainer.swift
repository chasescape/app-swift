//
//  DependencyContainer.swift
//  MindLab
//
//  Composition root — Features depend on protocols, not concrete implementations.
//

import Foundation

final class DependencyContainer {
    static let shared = DependencyContainer()

    let storage: StorageServiceProtocol
    let network: NetworkServiceProtocol
    let networkMonitor: NetworkMonitorProtocol
    let userSession: UserSessionServiceProtocol
    let userPreference: UserPreferenceServiceProtocol
    let testRepository: TestRepositoryProtocol
    let testScoring: TestScoringServiceProtocol
    let gameRepository: GameRepositoryProtocol
    let historyRepository: HistoryRepositoryProtocol
    let permission: PermissionServiceProtocol

    private init(
        storage: StorageServiceProtocol = UserDefaultsStorage(),
        network: NetworkServiceProtocol = PAGatewayNetworkService(),
        networkMonitor: NetworkMonitorProtocol = NetworkMonitor(),
        permission: PermissionServiceProtocol = PermissionService()
    ) {
        self.storage = storage
        self.network = network
        self.networkMonitor = networkMonitor
        self.permission = permission
        self.userSession = UserSessionService(storage: storage)
        self.userPreference = UserPreferenceService(storage: storage)
        self.testRepository = TestRepository(network: network)
        self.testScoring = TestScoringService()
        self.gameRepository = GameRepository(network: network)
        self.historyRepository = HistoryRepository(storage: storage)
    }
}
