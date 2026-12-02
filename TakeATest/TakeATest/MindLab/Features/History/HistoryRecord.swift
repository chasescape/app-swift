//
//  HistoryRecord.swift
//  MindLab
//

import Foundation

enum HistoryKind: String, Codable {
    case test
    case game
}

enum HistoryResultPayload: Codable, Equatable {
    case test(TestResult)
    case game(GameResult)

    private enum CodingKeys: String, CodingKey {
        case kind
        case testResult
        case gameResult
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        switch try container.decode(HistoryKind.self, forKey: .kind) {
        case .test:
            self = .test(try container.decode(TestResult.self, forKey: .testResult))
        case .game:
            self = .game(try container.decode(GameResult.self, forKey: .gameResult))
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .test(let result):
            try container.encode(HistoryKind.test, forKey: .kind)
            try container.encode(result, forKey: .testResult)
        case .game(let result):
            try container.encode(HistoryKind.game, forKey: .kind)
            try container.encode(result, forKey: .gameResult)
        }
    }
}

struct HistoryRecord: Codable, Equatable, Identifiable {
    let id: String
    let kind: HistoryKind
    let contentId: String
    let title: String
    let resultSummary: String
    let score: Int
    let finishedAt: Date
    let payload: HistoryResultPayload?

    var testResult: TestResult? {
        if case .test(let result) = payload {
            return result
        }
        guard kind == .test else { return nil }

        let summary = resultSummary == "已完成"
            ? "你们现在是非常合适的状态"
            : resultSummary
        return TestResult(
            id: id,
            testId: contentId,
            testTitle: title,
            score: score,
            summary: summary,
            detailAnalysis: "从本次测试结果来看，你们目前的相处状态较为契合。可以继续保持坦诚沟通，在理解彼此需求的基础上，让关系更加稳定。",
            recommendedTestIds: [],
            finishedAt: finishedAt,
            testVersion: nil,
            scoringVersion: nil,
            answers: nil
        )
    }
}
