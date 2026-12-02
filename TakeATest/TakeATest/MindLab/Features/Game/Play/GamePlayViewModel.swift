//
//  GamePlayViewModel.swift
//  MindLab
//

import Foundation
import Combine

final class GamePlayViewModel: BaseViewModel {
    let game: GameItem
    private let storage: StorageServiceProtocol
    let levels: [GameLevelDTO]

    @Published private(set) var currentLevelIndex: Int = 0
    @Published private(set) var lastLevelResult: GameLevelResult?
    @Published private(set) var isFinished = false

    var currentLevel: GameLevelDTO { levels[currentLevelIndex] }
    var isLastLevel: Bool { currentLevelIndex == levels.count - 1 }
    var isLastStageInCurrentLevel: Bool {
        guard currentLevelIndex + 1 < levels.count else { return true }
        return levels[currentLevelIndex + 1].level != currentLevel.level
    }

    init(game: GameItem, levels: [GameLevelDTO], storage: StorageServiceProtocol) {
        self.game = game
        self.levels = levels
        self.storage = storage
    }

    func start() {
        currentLevelIndex = 0
        lastLevelResult = nil
        isFinished = false
    }

    func submit(levelResult: GameLevelResult) {
        lastLevelResult = levelResult
        if currentLevelIndex + 1 < levels.count {
            currentLevelIndex += 1
        } else {
            isFinished = true
        }
    }

    /// 同一关可能由多个 CMS 环节组成。答错重试时回到本关第一个环节，
    /// 而不是只重开当前环节。
    func restartCurrentLevel() {
        let levelNumber = currentLevel.level
        currentLevelIndex = levels.firstIndex { $0.level == levelNumber } ?? currentLevelIndex
    }

    func saveSchulteTiming(levelId: String, elapsedSeconds: TimeInterval) {
        let key = AppConstants.StorageKey.schulteTimingRecords
        var records = (try? storage.get([SchulteTimingRecord].self, forKey: key)) ?? []
        records.append(SchulteTimingRecord(
            gameId: game.id,
            levelId: levelId,
            elapsedSeconds: elapsedSeconds,
            finishedAt: Date()
        ))
        if records.count > 100 {
            records.removeFirst(records.count - 100)
        }
        try? storage.set(records, forKey: key)
    }

    func bestSchulteTiming(levelId: String) -> TimeInterval? {
        let records = (try? storage.get([SchulteTimingRecord].self, forKey: AppConstants.StorageKey.schulteTimingRecords)) ?? []
        return records
            .filter { $0.gameId == game.id && $0.levelId == levelId }
            .map(\.elapsedSeconds)
            .min()
    }

    func makeResult() throws -> GameResult {
        let finalScore = lastLevelResult?.score ?? 0
        let result = GameResult(
            id: UUID().uuidString,
            gameId: game.id,
            gameTitle: game.title,
            score: finalScore,
            accuracy: nil,
            speed: nil,
            analysis: "已完成 \(levels.count) 个关卡，最后一关得分 \(finalScore)。",
            finishedAt: Date()
        )
        return result
    }
}

private struct SchulteTimingRecord: Codable {
    let gameId: String
    let levelId: String
    let elapsedSeconds: TimeInterval
    let finishedAt: Date
}
