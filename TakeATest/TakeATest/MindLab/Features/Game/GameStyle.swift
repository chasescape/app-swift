import UIKit

struct GameStyle {
    let color: UIColor
    let iconName: String
    let coverName: String
    let playBackgroundName: String
    let countdownHint: String

    static func style(for game: GameItem) -> GameStyle {
        style(for: game.id, title: game.title)
    }

    static func style(for gameId: String, title: String? = nil) -> GameStyle {
        switch MindGameType.resolve(gameId: gameId, title: title) {
        case .ballTracking:
            return GameStyle(
                color: UIColor(hex: 0x15C891),
                iconName: "ThinkTracking",
                coverName: "ThinkTrackingCover",
                playBackgroundName: "ThinkTrackingBg",
                countdownHint: "请盯住画圈的小球"
            )
        case .colorBlockMemory:
            return GameStyle(
                color: UIColor(hex: 0x8C6AEF),
                iconName: "ThinkMemory",
                coverName: "ThinkMemoryCover",
                playBackgroundName: "ThinkMemoryBg",
                countdownHint: "请记住紫色方块的位置"
            )
        case .schulteGrid:
            return GameStyle(
                color: UIColor(hex: 0xEFAF6A),
                iconName: "ThinkSchulte",
                coverName: "ThinkSchulteCover",
                playBackgroundName: "ThinkSchulteBg",
                countdownHint: "请按顺序点击数字"
            )
        case .stroop:
            return GameStyle(
                color: UIColor(hex: 0x10A3DD),
                iconName: "ThinkStroop",
                coverName: "ThinkStroopCover",
                playBackgroundName: "ThinkStroopBg",
                countdownHint: "请判断文字的颜色"
            )
        case .spotDifference:
            return GameStyle(
                color: UIColor(hex: 0xF05D8D),
                iconName: "ThinkDifference",
                coverName: "ThinkDifferenceCover",
                playBackgroundName: "ThinkDifferenceBg",
                countdownHint: "请找出两张图的不同"
            )
        case .pathMemory:
            return GameStyle(
                color: UIColor(hex: 0xF7755E),
                iconName: "ThinkPath",
                coverName: "ThinkPathCover",
                playBackgroundName: "ThinkPathBg",
                countdownHint: "请记住屏幕上的内容"
            )
        case nil:
            return GameStyle.style(for: "g1")
        }
    }

    static func cardIndex(for game: GameItem) -> Int {
        switch MindGameType.resolve(gameId: game.id, title: game.title) {
        case .ballTracking: return 0
        case .colorBlockMemory: return 1
        case .schulteGrid: return 2
        case .stroop: return 3
        case .spotDifference: return 4
        case .pathMemory: return 5
        case nil: return 0
        }
    }
}
