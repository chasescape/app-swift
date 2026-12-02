//
//  GameModels.swift
//  MindLab
//

import Foundation

struct GameCategory: Codable, Equatable, Identifiable, CategoryItem {
    let id: String
    let name: String
}

struct GameItem: Codable, Equatable, Identifiable, ContentDetailable {
    let id: String
    let title: String
    let subtitle: String?
    let coverURL: URL?
    let categoryIds: [String]
    let estimatedMinutes: Int?
    let descriptionText: String
    let difficulty: String?
    let itemCount: Int?
    let rules: String
}

struct GameResult: Codable, Equatable, Identifiable {
    let id: String
    let gameId: String
    let gameTitle: String
    let score: Int
    let accuracy: Double?
    let speed: Double?
    let analysis: String?
    let finishedAt: Date
}

struct GameDetailDTO: Decodable {
    let coverImage: String?
    let description: String?
    let id: Int
    let levels: [RemoteGameLevelDTO]
    let redirectType: String?
    let slogan: String?
    let sortOrder: Int?
    let title: String
    let tutorialVideo: String?

    private enum CodingKeys: String, CodingKey {
        case coverImage
        case description
        case id
        case levels
        case redirectType
        case slogan
        case sortOrder
        case title
        case tutorialVideo
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        coverImage = try container.decodeIfPresent(String.self, forKey: .coverImage)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        if let numericId = try? container.decode(Int.self, forKey: .id) {
            id = numericId
        } else if let stringId = try? container.decode(String.self, forKey: .id),
                  let numericId = Int(stringId) {
            id = numericId
        } else {
            id = 0
        }
        // game/list 的实际响应是精简模型，可能不返回 levels；
        // game/detail 才返回完整关卡，因此这里不能把 levels 设为必填。
        levels = try container.decodeIfPresent([RemoteGameLevelDTO].self, forKey: .levels) ?? []
        redirectType = try container.decodeIfPresent(String.self, forKey: .redirectType)
        slogan = try container.decodeIfPresent(String.self, forKey: .slogan)
        sortOrder = try container.decodeIfPresent(Int.self, forKey: .sortOrder)
        title = try container.decodeIfPresent(String.self, forKey: .title) ?? ""
        tutorialVideo = try container.decodeIfPresent(String.self, forKey: .tutorialVideo)
    }

    func item(requestedId: String) -> GameItem {
        GameItem(
            id: requestedId,
            title: title,
            subtitle: slogan,
            coverURL: coverImage.flatMap(URL.init(string:)),
            categoryIds: [],
            estimatedMinutes: nil,
            descriptionText: description ?? "",
            difficulty: nil,
            itemCount: levels.count,
            rules: description ?? ""
        )
    }
}

struct RemoteGameLevelDTO: Decodable {
    let id: String
    let resultPage: RemoteGameResultPageDTO?
    let stages: [RemoteGameStageDTO]
    let title: String

    private enum CodingKeys: String, CodingKey {
        case id, resultPage, stages, title
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = container.decodeFlexibleString(forKey: .id) ?? ""
        resultPage = try? container.decode(RemoteGameResultPageDTO.self, forKey: .resultPage)
        stages = (try? container.decode([RemoteGameStageDTO].self, forKey: .stages)) ?? []
        title = container.decodeFlexibleString(forKey: .title) ?? ""
    }
}

struct RemoteGameResultPageDTO: Decodable {
    let levelTitle: String?
    let media: String?
    let mediaType: String?
    let mode: String?
    let rightText: String?
    let text: String?
    let tips: String?
    let wrongText: String?
}

struct RemoteGameStageDTO: Decodable {
    let answerType: String?
    let correctAnswer: String?
    let id: String
    let mediaList: [RemoteGameMediaDTO]
    let options: [RemoteGameOptionDTO]
    let question: String?
    let title: String?

    private enum CodingKeys: String, CodingKey {
        case answerType, correctAnswer, id, mediaList, options, question, title
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        answerType = container.decodeFlexibleString(forKey: .answerType)
        if let answers = try? container.decode([String].self, forKey: .correctAnswer) {
            correctAnswer = answers.joined(separator: "|")
        } else if let answers = try? container.decode([Int].self, forKey: .correctAnswer) {
            correctAnswer = answers.map(String.init).joined(separator: "|")
        } else {
            correctAnswer = container.decodeFlexibleString(forKey: .correctAnswer)
        }
        id = container.decodeFlexibleString(forKey: .id) ?? ""
        mediaList = (try? container.decode([RemoteGameMediaDTO].self, forKey: .mediaList)) ?? []
        options = (try? container.decode([RemoteGameOptionDTO].self, forKey: .options)) ?? []
        question = container.decodeFlexibleString(forKey: .question)
        title = container.decodeFlexibleString(forKey: .title)
    }
}

struct RemoteGameMediaDTO: Decodable {
    let id: String?
    let playMode: String?
    let seconds: Int?
    let type: String?
    let url: String?

    private enum CodingKeys: String, CodingKey {
        case id, playMode, seconds, type, url
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = container.decodeFlexibleString(forKey: .id)
        playMode = container.decodeFlexibleString(forKey: .playMode)
        seconds = container.decodeFlexibleInt(forKey: .seconds)
        type = container.decodeFlexibleString(forKey: .type)
        url = container.decodeFlexibleString(forKey: .url)
    }
}

struct RemoteGameOptionDTO: Decodable {
    let id: String
    let text: String?

    private enum CodingKeys: String, CodingKey {
        case id, text
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = container.decodeFlexibleString(forKey: .id) ?? ""
        text = container.decodeFlexibleString(forKey: .text)
    }
}

private extension KeyedDecodingContainer {
    func decodeFlexibleString(forKey key: Key) -> String? {
        if let value = try? decode(String.self, forKey: key) { return value }
        if let value = try? decode(Int.self, forKey: key) { return String(value) }
        if let value = try? decode(Double.self, forKey: key) { return String(value) }
        if let value = try? decode(Bool.self, forKey: key) { return String(value) }
        return nil
    }

    func decodeFlexibleInt(forKey key: Key) -> Int? {
        if let value = try? decode(Int.self, forKey: key) { return value }
        if let value = try? decode(Double.self, forKey: key) { return Int(value) }
        if let value = try? decode(String.self, forKey: key) {
            return Int(value) ?? Double(value).map(Int.init)
        }
        return nil
    }
}
