//
//  TestRepository.swift
//  MindLab
//

import Foundation

protocol TestRepositoryProtocol {
    func fetchBanners() async throws -> [BannerItem]
    func fetchCategories() async throws -> [TestCategory]
    func fetchTests(categoryId: String?) async throws -> [TestItem]
    func fetchTestDetail(id: String) async throws -> TestItem
    func fetchQuestions(testId: String) async throws -> [TestQuestion]
    func fetchRecommended(for result: TestResult) async throws -> [TestItem]
}

final class TestRepository: TestRepositoryProtocol {
    private let network: NetworkServiceProtocol
    private let questionCache = TestQuestionCache()

    init(network: NetworkServiceProtocol) {
        self.network = network
    }

    func fetchBanners() async throws -> [BannerItem] {
        let banners: [BannerDTO] = try await network.request(.banners)
        return banners
            .sorted { $0.sortOrder < $1.sortOrder }
            .filter { banner in
                if let group = banner.displayGroup { return group == .psychologicalTest }
                if case .testDetail = banner.item.destination { return true }
                return false
            }
            .map(\.item)
    }

    func fetchCategories() async throws -> [TestCategory] {
        if let remote: [TestCategoryDTO] = try? await network.request(.categories(kind: .test)),
           !remote.isEmpty {
            return remote
                .sorted { $0.sortOrder < $1.sortOrder }
                .map(\.category)
        }
        return DemoContent.psychCategories
            .filter { $0.id != "all" }
            .map { TestCategory(id: $0.id, name: $0.name) }
    }

    func fetchTests(categoryId: String?) async throws -> [TestItem] {
        if let remote: [PsychListItemDTO] = try? await network.request(.tests(categoryId: categoryId)),
           !remote.isEmpty {
            let sorted = remote.sorted { $0.sortOrder < $1.sortOrder }
            return sorted
                .filter { item in
                    guard let categoryId, categoryId != "all" else { return true }
                    return item.categoryIds.contains(categoryId)
                }
                .map(\.item)
        }
        guard let categoryId, categoryId != "all" else { return DemoContent.tests }
        return DemoContent.tests.filter { $0.categoryIds.contains(categoryId) }
    }

    func fetchTestDetail(id: String) async throws -> TestItem {
        if let remote: PsychDetailDTO = try? await network.request(.testDetail(id: id)) {
            return remote.item(requestedId: id)
        }
        guard let item = DemoContent.tests.first(where: { $0.id == id }) else {
            throw NetworkError.invalidResponse
        }
        return item
    }

    func fetchQuestions(testId: String) async throws -> [TestQuestion] {
        if let cached = await questionCache.questions(for: testId) {
            return cached
        }

        let questions: [TestQuestion]
        if let remote: PsychDetailDTO = try? await network.request(.testQuestions(id: testId)) {
            questions = remote.mappedQuestions
        } else {
            questions = DemoQuestions.questions(for: testId)
        }

        await questionCache.store(questions, for: testId)
        return questions
    }

    func fetchRecommended(for result: TestResult) async throws -> [TestItem] {
        let all = try await fetchTests(categoryId: nil)
            .filter { $0.id != result.testId }
        let matched = all.filter { result.recommendedTestIds.contains($0.id) }
        let candidates = matched.isEmpty ? all : matched
        return Array(candidates.shuffled().prefix(2))
    }
}

private actor TestQuestionCache {
    private var storage: [String: [TestQuestion]] = [:]

    func questions(for testId: String) -> [TestQuestion]? {
        storage[testId]
    }

    func store(_ questions: [TestQuestion], for testId: String) {
        storage[testId] = questions
    }
}

enum DemoQuestions {
    static func questions(for testId: String) -> [TestQuestion] {
        (1...4).map { index in
            let standardOptions = [
                TestOption(id: "\(testId)-q\(index)-a", text: "先冷静思考再行动", score: 3),
                TestOption(id: "\(testId)-q\(index)-b", text: "立刻找人倾诉", score: 2),
                TestOption(id: "\(testId)-q\(index)-c", text: "先忙别的事情分散注意", score: 1),
                TestOption(id: "\(testId)-q\(index)-d", text: "暂时什么都不做", score: 0)
            ]
            let scrollTestOptions = standardOptions + [
                TestOption(id: "\(testId)-q\(index)-e", text: "把自己的想法记录下来", score: 2),
                TestOption(id: "\(testId)-q\(index)-f", text: "出去走走，让自己放松一下", score: 2),
                TestOption(id: "\(testId)-q\(index)-g", text: "重新安排手上的事情", score: 1),
                TestOption(id: "\(testId)-q\(index)-h", text: "休息一会儿再处理", score: 1)
            ]
            return TestQuestion(
                id: "\(testId)-q\(index)",
                text: index == 1
                    ? "示例题目 1：当你同时面对工作、生活和人际关系带来的压力时，你通常会优先选择哪一种方式调整自己的状态？"
                    : "示例题目 \(index)：遇到压力时，你通常会？",
                options: index == 1 ? scrollTestOptions : standardOptions,
                isMultipleChoice: false
            )
        }
    }
}
