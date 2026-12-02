//
//  GameLevelModels.swift
//  MindLab
//

import CoreGraphics
import Foundation

enum MindGameType: String, Codable, CaseIterable, Hashable {
    case schulteGrid
    case ballTracking
    case colorBlockMemory
    case stroop
    case pathMemory
    case spotDifference

    var activityEntry: String {
        switch self {
        case .ballTracking: return "动态小球"
        case .colorBlockMemory: return "短时记忆"
        case .schulteGrid: return "舒尔特方格"
        case .stroop: return "颜色干扰"
        case .pathMemory: return "轨迹记忆"
        case .spotDifference: return "找不同"
        }
    }

    static func resolve(gameId: String? = nil, title: String? = nil, redirectType: String? = nil) -> MindGameType? {
        let source = [gameId, title, redirectType].compactMap { $0 }.joined(separator: " ")
        let normalized = source.lowercased()
            .replacingOccurrences(of: "_", with: "")
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: " ", with: "")

        if normalized.contains("schulte") || normalized.contains("舒尔特") || gameId == "g3" { return .schulteGrid }
        if normalized.contains("balltracking") || normalized.contains("dynamictracking")
            || normalized.contains("动态追踪") || normalized.contains("动态跟踪")
            || normalized.contains("动态小球") || gameId == "g1" { return .ballTracking }
        if normalized.contains("colorblockmemory") || normalized.contains("短时记忆") || gameId == "g2" { return .colorBlockMemory }
        if normalized.contains("stroop") || normalized.contains("颜色干扰") || gameId == "g4" { return .stroop }
        if normalized.contains("spotdifference") || normalized.contains("找不同") || gameId == "g5" { return .spotDifference }
        if normalized.contains("pathmemory") || normalized.contains("轨迹记忆") || gameId == "g6" { return .pathMemory }
        return allCases.first { normalized.contains($0.rawValue.lowercased()) }
    }
}

struct GameLevelDTO: Codable, Equatable, Identifiable {
    var id: String { levelId }

    let levelId: String
    let level: Int
    let type: MindGameType
    let title: String
    let intro: String?
    let durationSeconds: Int?
    let media: GameMediaDTO?
    let config: GameConfigDTO

    enum CodingKeys: String, CodingKey {
        case levelId
        case level
        case type
        case title
        case intro
        case durationSeconds
        case media
        case config
    }

    init(
        levelId: String,
        level: Int,
        type: MindGameType,
        title: String,
        intro: String? = nil,
        durationSeconds: Int? = nil,
        media: GameMediaDTO? = nil,
        config: GameConfigDTO
    ) {
        self.levelId = levelId
        self.level = level
        self.type = type
        self.title = title
        self.intro = intro
        self.durationSeconds = durationSeconds
        self.media = media
        self.config = config
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(MindGameType.self, forKey: .type)

        self.levelId = try container.decode(String.self, forKey: .levelId)
        self.level = try container.decode(Int.self, forKey: .level)
        self.type = type
        self.title = try container.decode(String.self, forKey: .title)
        self.intro = try container.decodeIfPresent(String.self, forKey: .intro)
        self.durationSeconds = try container.decodeIfPresent(Int.self, forKey: .durationSeconds)
        self.media = try container.decodeIfPresent(GameMediaDTO.self, forKey: .media)

        switch type {
        case .schulteGrid:
            config = .schulteGrid(try container.decode(SchulteGridConfig.self, forKey: .config))
        case .ballTracking:
            config = .ballTracking(try container.decode(ChoiceVideoConfig.self, forKey: .config))
        case .colorBlockMemory:
            config = .colorBlockMemory(try container.decode(ColorBlockMemoryConfig.self, forKey: .config))
        case .stroop:
            config = .stroop(try container.decode(StroopConfig.self, forKey: .config))
        case .pathMemory:
            config = .pathMemory(try container.decode(PathMemoryConfig.self, forKey: .config))
        case .spotDifference:
            config = .spotDifference(try container.decode(SpotDifferenceConfig.self, forKey: .config))
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(levelId, forKey: .levelId)
        try container.encode(level, forKey: .level)
        try container.encode(type, forKey: .type)
        try container.encode(title, forKey: .title)
        try container.encodeIfPresent(intro, forKey: .intro)
        try container.encodeIfPresent(durationSeconds, forKey: .durationSeconds)
        try container.encodeIfPresent(media, forKey: .media)

        switch config {
        case .schulteGrid(let value):
            try container.encode(value, forKey: .config)
        case .ballTracking(let value):
            try container.encode(value, forKey: .config)
        case .colorBlockMemory(let value):
            try container.encode(value, forKey: .config)
        case .stroop(let value):
            try container.encode(value, forKey: .config)
        case .pathMemory(let value):
            try container.encode(value, forKey: .config)
        case .spotDifference(let value):
            try container.encode(value, forKey: .config)
        }
    }
}

enum GameMediaDTO: Codable, Equatable {
    case image(url: URL)
    case video(url: URL, loop: Bool)

    private enum CodingKeys: String, CodingKey {
        case kind
        case url
        case loop
    }

    private enum Kind: String, Codable {
        case image
        case video
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try container.decode(Kind.self, forKey: .kind)
        let url = try container.decode(URL.self, forKey: .url)
        switch kind {
        case .image:
            self = .image(url: url)
        case .video:
            self = .video(url: url, loop: try container.decodeIfPresent(Bool.self, forKey: .loop) ?? false)
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .image(let url):
            try container.encode(Kind.image, forKey: .kind)
            try container.encode(url, forKey: .url)
        case .video(let url, let loop):
            try container.encode(Kind.video, forKey: .kind)
            try container.encode(url, forKey: .url)
            try container.encode(loop, forKey: .loop)
        }
    }
}

enum GameConfigDTO: Equatable {
    case schulteGrid(SchulteGridConfig)
    case ballTracking(ChoiceVideoConfig)
    case colorBlockMemory(ColorBlockMemoryConfig)
    case stroop(StroopConfig)
    case pathMemory(PathMemoryConfig)
    case spotDifference(SpotDifferenceConfig)
}

struct GameLevelResult: Equatable {
    let levelId: String
    let score: Int
    let correctCount: Int
    let wrongCount: Int
    let elapsedSeconds: TimeInterval
    let payload: [String: String]
}

struct GameOption: Codable, Equatable, Identifiable {
    let id: String
    let text: String?
    let imageURL: URL?
}

struct NormalizedPoint: Codable, Equatable, Identifiable {
    let id: String
    let x: CGFloat
    let y: CGFloat
    let radius: CGFloat
}

struct SchulteGridConfig: Codable, Equatable {
    let rows: Int
    let columns: Int
    let numbers: [Int]
}

struct ChoiceVideoConfig: Codable, Equatable {
    let question: String
    let options: [GameOption]
    let answerId: String
    let answerIds: [String]

    var expectedAnswerIds: Set<String> {
        Set((answerIds.isEmpty ? answerId.components(separatedBy: ",") : answerIds)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty })
    }

    private enum CodingKeys: String, CodingKey {
        case question, options, answerId, answerIds
    }

    init(question: String, options: [GameOption], answerId: String, answerIds: [String] = []) {
        self.question = question
        self.options = options
        self.answerId = answerId
        self.answerIds = answerIds
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        question = try container.decode(String.self, forKey: .question)
        options = try container.decode([GameOption].self, forKey: .options)
        answerIds = try container.decodeIfPresent([String].self, forKey: .answerIds) ?? []
        answerId = try container.decodeIfPresent(String.self, forKey: .answerId) ?? answerIds.first ?? ""
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(question, forKey: .question)
        try container.encode(options, forKey: .options)
        try container.encode(answerId, forKey: .answerId)
        if !answerIds.isEmpty { try container.encode(answerIds, forKey: .answerIds) }
    }
}

struct ColorBlockMemoryConfig: Codable, Equatable {
    let gridRows: Int
    let gridColumns: Int
    let highlightIndexes: [Int]
    let extraHighlightIndexes: [Int]
    let showSeconds: TimeInterval
}

struct StroopConfig: Codable, Equatable {
    let items: [StroopItem]
    let recordsAudio: Bool
}

struct StroopItem: Codable, Equatable, Identifiable {
    let id: String
    let text: String
    let displayColorHex: String
    let correctColorName: String
}

struct PathMemoryConfig: Codable, Equatable {
    let question: String
    let options: [GameOption]
    let answerId: String
    let answerType: String?
    let displaySeconds: TimeInterval?
    let allowsMultipleSelection: Bool?
    let mediaImageURLs: [URL]
    let mediaDurations: [TimeInterval]

    var expectedAnswerIds: Set<String> {
        Set(answerId.components(separatedBy: CharacterSet(charactersIn: "|,，、;；"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty })
    }

    var requiredSelectionCount: Int {
        max(1, expectedAnswerIds.count)
    }

    var supportsMultipleSelection: Bool {
        allowsMultipleSelection == true || requiredSelectionCount > 1
    }

    init(
        question: String,
        options: [GameOption],
        answerId: String,
        answerType: String? = nil,
        displaySeconds: TimeInterval? = nil,
        allowsMultipleSelection: Bool? = nil,
        mediaImageURLs: [URL] = [],
        mediaDurations: [TimeInterval] = []
    ) {
        self.question = question
        self.options = options
        self.answerId = answerId
        self.answerType = answerType
        self.displaySeconds = displaySeconds
        self.allowsMultipleSelection = allowsMultipleSelection
        self.mediaImageURLs = mediaImageURLs
        self.mediaDurations = mediaDurations
    }
}

struct SpotDifferenceConfig: Codable, Equatable {
    let leftImageURL: URL?
    let rightImageURL: URL?
    let differences: [NormalizedPoint]
}
