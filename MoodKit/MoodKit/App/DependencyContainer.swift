//
//  DependencyContainer.swift
//  MoodKit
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
    let historyRepository: HistoryRepositoryProtocol
    let permission: PermissionServiceProtocol

    private init(
        storage: StorageServiceProtocol = UserDefaultsStorage(),
        network: NetworkServiceProtocol = APIClient(),
        networkMonitor: NetworkMonitorProtocol = NetworkMonitor(),
        permission: PermissionServiceProtocol = PermissionService()
    ) {
        self.storage = storage
        self.network = network
        self.networkMonitor = networkMonitor
        self.permission = permission
        self.userSession = UserSessionService(storage: storage)
        self.historyRepository = HistoryRepository(storage: storage)
    }
}
