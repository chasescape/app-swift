//
//  TestScoringService.swift
//  MindLab
//

import Foundation

protocol TestScoringServiceProtocol {
    func score(test: TestItem, questions: [TestQuestion], answers: [TestAnswer]) -> TestResult
}

final class TestScoringService: TestScoringServiceProtocol {
    private let scoringVersion = "local-v1"

    func score(test: TestItem, questions: [TestQuestion], answers: [TestAnswer]) -> TestResult {
        let answerMap = Dictionary(uniqueKeysWithValues: answers.map { ($0.questionId, $0) })
        var total = 0
        var resultVotes: [String: Int] = [:]
        var dimensionTotals: [String: Int] = [:]
        for question in questions {
            guard let answer = answerMap[question.id] else { continue }
            for (index, option) in question.options.enumerated() where answer.optionIds.contains(option.id) {
                let mappedScore = mappedValue(in: test.matchRule?.optionScoreMap, option: option, index: index)
                total += mappedScore ?? option.score
                let mappedResultId = mappedValue(in: test.matchRule?.optionResultMap, option: option, index: index)
                let resultId = mappedResultId ?? option.resultId
                if let resultId, !resultId.isEmpty {
                    resultVotes[resultId, default: 0] += 1
                }
                for (dimension, score) in option.dimensionScores {
                    dimensionTotals[dimension, default: 0] += score
                }
            }
        }

        let votedResultId = resultVotes.max { $0.value < $1.value }?.key
        let strongestDimension = dimensionTotals.max { $0.value < $1.value }?.key
        let outcome = test.results.first { $0.id == votedResultId }
            ?? test.results.first {
                $0.matches(dimensionId: strongestDimension)
                    && total >= $0.rangeMin && total <= $0.rangeMax
            }
            ?? test.results.first { total >= $0.rangeMin && total <= $0.rangeMax }

        return TestResult(
            id: UUID().uuidString,
            testId: test.id,
            testTitle: test.title,
            score: total,
            summary: outcome?.title ?? "测试完成",
            detailAnalysis: outcome?.detail ?? "详细分析将根据题目得分区间生成。",
            recommendedTestIds: [],
            finishedAt: Date(),
            testVersion: test.version,
            scoringVersion: test.matchRule?.type ?? scoringVersion,
            answers: answers
        )
    }

    /// CMS 的统一选项配置以 A/B/C/D 为键；同时兼容选项 id 和数字序号，
    /// 避免新旧数据切换期间因键格式不同导致无法计分。
    private func mappedValue<Value>(
        in map: [String: Value]?,
        option: TestOption,
        index: Int
    ) -> Value? {
        guard let map, !map.isEmpty else { return nil }
        let letter = index < 26
            ? String(UnicodeScalar(65 + index)!)
            : String(index + 1)
        let candidates = [option.id, letter, letter.lowercased(), String(index), String(index + 1)]
        for key in candidates {
            if let value = map[key] { return value }
        }
        return nil
    }
}
