//
//  NetworkService.swift
//  MoodKit
//

import Foundation
import Network

protocol NetworkServiceProtocol {
    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T
}

protocol NetworkMonitorProtocol: AnyObject {
    var isConnected: Bool { get }
    func start()
    func stop()
}

/// Extend with your API routes when wiring a real backend.
enum APIEndpoint {
    case sample
}

enum NetworkError: Error {
    case offline
    case invalidResponse
    case decodingFailed
    case server(status: Int)
}

final class APIClient: NetworkServiceProtocol {
    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        // Placeholder: replace with real HTTP when API is ready.
        throw NetworkError.invalidResponse
    }
}

final class NetworkMonitor: NetworkMonitorProtocol {
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    private(set) var isConnected = true

    func start() {
        monitor.pathUpdateHandler = { [weak self] path in
            self?.isConnected = path.status == .satisfied
        }
        monitor.start(queue: queue)
    }

    func stop() {
        monitor.cancel()
    }
}
