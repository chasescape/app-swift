//
//  DemoGameLevelFactory.swift
//  MindLab
//

import Foundation

enum DemoGameLevelFactory {
    static func levels(for game: GameItem) -> [GameLevelDTO] {
        switch MindGameType.resolve(gameId: game.id, title: game.title) {
        case .ballTracking:
            return choiceVideoLevels(gameId: game.id)
        case .colorBlockMemory:
            return colorBlockMemoryLevels(gameId: game.id)
        case .schulteGrid:
            return schulteLevels(gameId: game.id)
        case .stroop:
            return stroopLevels(gameId: game.id)
        case .spotDifference:
            return spotDifferenceLevels(gameId: game.id)
        case .pathMemory:
            return []
        case nil:
            return schulteLevels(gameId: game.id)
        }
    }

    private static func schulteLevels(gameId: String) -> [GameLevelDTO] {
        (1...10).map { level in
            let side = level < 4 ? 3 : (level < 8 ? 4 : 5)
            let numbers = Array(1...(side * side)).shuffled()
            return GameLevelDTO(
                levelId: "\(gameId)_schulte_\(level)",
                level: level,
                type: .schulteGrid,
                title: "舒尔特方格 \(level)",
                durationSeconds: nil,
                media: nil,
                config: .schulteGrid(SchulteGridConfig(rows: side, columns: side, numbers: numbers))
            )
        }
    }

    private static func colorBlockMemoryLevels(gameId: String) -> [GameLevelDTO] {
        let presets: [(rows: Int, columns: Int, highlights: Int, extras: Int)] = [
            (3, 3, 1, 0),
            (4, 4, 2, 0),
            (5, 5, 7, 0),
            (5, 5, 8, 0),
            (5, 5, 9, 0),
            (5, 5, 9, 2),
            (6, 6, 10, 0),
            (6, 6, 11, 0),
            (6, 6, 11, 2),
            (6, 6, 12, 2)
        ]

        return presets.enumerated().map { index, preset in
            let count = preset.rows * preset.columns
            let indexes = Array(0..<count).shuffled()
            return GameLevelDTO(
                levelId: "\(gameId)_memory_\(index + 1)",
                level: index + 1,
                type: .colorBlockMemory,
                title: "短时色块记忆 \(index + 1)",
                durationSeconds: 3,
                media: nil,
                config: .colorBlockMemory(ColorBlockMemoryConfig(
                    gridRows: preset.rows,
                    gridColumns: preset.columns,
                    highlightIndexes: Array(indexes.prefix(preset.highlights)),
                    extraHighlightIndexes: Array(indexes.dropFirst(preset.highlights).prefix(preset.extras)),
                    showSeconds: 1.5
                ))
            )
        }
    }

    private static func choiceVideoLevels(gameId: String) -> [GameLevelDTO] {
        [GameLevelDTO(
            levelId: "\(gameId)_choice_1",
            level: 1,
            type: .ballTracking,
            title: "动态小球追踪 1",
            durationSeconds: 5,
            media: nil,
            config: .ballTracking(ChoiceVideoConfig(
                question: "请选择最开始画圈标记的2个小球的序号",
                options: (1...10).map { GameOption(id: "\($0)", text: "\($0)", imageURL: nil) },
                answerId: "2",
                answerIds: ["2", "7"]
            ))
        )]
    }

    private static func spotDifferenceLevels(gameId: String) -> [GameLevelDTO] {
        var levels: [GameLevelDTO] = []
        levels.reserveCapacity(10)

        for level in 1...10 {
            let differenceCount = spotDifferenceCount(for: level)
            var points: [NormalizedPoint] = []
            points.reserveCapacity(differenceCount)

            for index in 0..<differenceCount {
                let column = index % 4
                let row = index / 4
                let x = CGFloat(0.18) + CGFloat(column) * CGFloat(0.2)
                let y = CGFloat(0.22) + CGFloat(row) * CGFloat(0.24)
                let point = NormalizedPoint(
                    id: "d\(index + 1)",
                    x: x,
                    y: y,
                    radius: CGFloat(0.045)
                )
                points.append(point)
            }

            let levelDTO = GameLevelDTO(
                levelId: "\(gameId)_difference_\(level)",
                level: level,
                type: .spotDifference,
                title: "高清找不同 \(level)",
                durationSeconds: nil,
                media: nil,
                config: .spotDifference(SpotDifferenceConfig(
                    leftImageURL: nil,
                    rightImageURL: nil,
                    differences: points
                ))
            )
            levels.append(levelDTO)
        }

        return levels
    }

    private static func spotDifferenceCount(for level: Int) -> Int {
        if level <= 2 { return 3 }
        if level <= 4 { return 5 }
        if level <= 8 { return 8 }
        return 10
    }

    private static func stroopLevels(gameId: String) -> [GameLevelDTO] {
        let words = ["黄", "红", "蓝", "绿", "黑"]
        let colors = ["红", "蓝", "绿", "黄", "黑"]
        let hexes = ["#EF2424", "#169FE2", "#21B65B", "#F4C500", "#161616"]
        let counts = [5, 6, 9, 16, 25, 5, 9, 16, 25, 20]
        let durations: [Int?] = [15, 10, 15, 25, 40, 25, 15, 25, 40, nil]
        return (1...10).map { level in
            let count = counts[level - 1]
            let items = (0..<count).map { index in
                let colorIndex = (index + level - 1) % colors.count
                return StroopItem(id: "\(index)", text: words[index % words.count], displayColorHex: hexes[colorIndex], correctColorName: colors[colorIndex])
            }
            return GameLevelDTO(levelId: "\(gameId)_stroop_\(level)", level: level,
                type: .stroop, title: "颜色干扰 \(level)", durationSeconds: durations[level - 1], media: nil,
                config: .stroop(StroopConfig(items: items, recordsAudio: level != 10)))
        }
    }

}
