//
//  TestDetailViewModel.swift
//  MindLab
//

import Foundation
import Combine

final class TestDetailViewModel: BaseViewModel {
    private let testId: String
    private let repository: TestRepositoryProtocol
    @Published private(set) var test: TestItem?
    private(set) var loadedQuestionCount: Int?

    init(testId: String, repository: TestRepositoryProtocol) {
        self.testId = testId
        self.repository = repository
    }

    @MainActor
    func load() async {
        viewState = .loading
        do {
            async let detailRequest = repository.fetchTestDetail(id: testId)
            async let questionsRequest = repository.fetchQuestions(testId: testId)
            let (detail, questions) = try await (detailRequest, questionsRequest)
            loadedQuestionCount = questions.count
            test = detail
            viewState = .loaded
        } catch {
            viewState = .failed(error.localizedDescription)
        }
    }
}
