//
//  QuizViewModel.swift
//  MindLab
//

import Foundation

final class QuizViewModel: BaseViewModel, SessionEngine {
    private let test: TestItem
    private let repository: TestRepositoryProtocol
    private let scoring: TestScoringServiceProtocol
    private let history: HistoryRepositoryProtocol

    private(set) var questions: [TestQuestion] = []
    private var answers: [String: [String]] = [:]
    private var index = 0
    private var isLoadingQuestions = false

    private(set) var phase: SessionPhase = .idle
    var testTitle: String { test.title }
    var loadedQuestionCount: Int { questions.count }

    var canGoPrevious: Bool { index > 0 }
    var canGoNext: Bool {
        guard currentQuestion != nil else { return false }
        return !(answers[currentQuestion!.id] ?? []).isEmpty
    }

    var currentQuestion: TestQuestion? {
        guard questions.indices.contains(index) else { return nil }
        return questions[index]
    }

    var currentQuestionNumber: Int { index + 1 }

    var progress: Float {
        guard !questions.isEmpty else { return 0 }
        return Float(index + 1) / Float(questions.count)
    }

    var progressText: String {
        "\(index + 1) / \(questions.count)"
    }

    init(
        test: TestItem,
        repository: TestRepositoryProtocol,
        scoring: TestScoringServiceProtocol,
        history: HistoryRepositoryProtocol
    ) {
        self.test = test
        self.repository = repository
        self.scoring = scoring
        self.history = history
    }

    @MainActor
    func loadAndStart() async {
        guard questions.isEmpty, !isLoadingQuestions else {
            if !questions.isEmpty, viewState != .loaded { viewState = .loaded }
            return
        }
        isLoadingQuestions = true
        viewState = .loading
        do {
            questions = try await repository.fetchQuestions(testId: test.id)
            start()
            isLoadingQuestions = false
            viewState = .loaded
        } catch {
            isLoadingQuestions = false
            viewState = .failed(error.localizedDescription)
        }
    }

    func start() {
        index = 0
        answers.removeAll()
        phase = .inProgress(current: 1, total: questions.count)
    }

    func selectOption(at optionIndex: Int) {
        guard let question = currentQuestion,
              question.options.indices.contains(optionIndex) else { return }
        let optionId = question.options[optionIndex].id
        if question.isMultipleChoice {
            var set = Set(answers[question.id] ?? [])
            if set.contains(optionId) { set.remove(optionId) } else { set.insert(optionId) }
            answers[question.id] = Array(set)
        } else {
            answers[question.id] = [optionId]
        }
    }

    func isOptionSelected(_ optionId: String) -> Bool {
        answers[currentQuestion?.id ?? ""]?.contains(optionId) == true
    }

    func goNext() {
        guard canGoNext else { return }
        if index >= questions.count - 1 {
            phase = .finished
        } else {
            index += 1
            phase = .inProgress(current: index + 1, total: questions.count)
        }
    }

    func goPrevious() {
        guard canGoPrevious else { return }
        index -= 1
        phase = .inProgress(current: index + 1, total: questions.count)
    }

    func reset() {
        start()
    }

    func submit() throws -> TestResult {
        let mapped = answers.map { TestAnswer(questionId: $0.key, optionIds: $0.value) }
        let result = scoring.score(test: test, questions: questions, answers: mapped)
        let record = HistoryRecord(
            id: result.id,
            kind: .test,
            contentId: result.testId,
            title: result.testTitle,
            resultSummary: result.summary,
            score: result.score,
            finishedAt: result.finishedAt,
            payload: .test(result)
        )
        try history.save(record)
        return result
    }
}
