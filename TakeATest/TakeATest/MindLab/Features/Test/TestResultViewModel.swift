//
//  TestResultViewModel.swift
//  MindLab
//

import Foundation
import Combine

final class TestResultViewModel: BaseViewModel {
    let result: TestResult
    private let repository: TestRepositoryProtocol
    @Published private(set) var recommendations: [TestItem] = []

    init(result: TestResult, repository: TestRepositoryProtocol) {
        self.result = result
        self.repository = repository
    }

    @MainActor
    func loadRecommendations() async {
        do {
            recommendations = try await repository.fetchRecommended(for: result)
        } catch {
            recommendations = []
        }
    }
}
