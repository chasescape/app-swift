//
//  UserCategory.swift
//  MindLab
//

import Foundation

enum UserPreferenceKind: String, Codable, CaseIterable {
    case entertainment
    case emotionalHealing
    case mindTraining
    case balanced

    var title: String {
        switch self {
        case .entertainment:
            return "人格潜意识探索"
        case .emotionalHealing:
            return "情绪状态自测"
        case .mindTraining:
            return "脑力专注力训练"
        case .balanced:
            return "全部想要，随机推荐"
        }
    }

    var subtitle: String {
        switch self {
        case .entertainment:
            return "喜欢趣味性格、情感、潜意识测试，探索真实的自己"
        case .emotionalHealing:
            return "想了解当下心态、内耗程度、情绪状态，治愈解压、缓解焦虑"
        case .mindTraining:
            return "喜欢短时思维小游戏，专注力、记忆力训练，自我提升"
        case .balanced:
            return "不限内容，推荐热门测试与小游戏"
        }
    }

    var homeStyle: HomeStyle {
        switch self {
        case .mindTraining, .balanced:
            return .brainGames
        case .entertainment, .emotionalHealing:
            return .psychologicalTest
        }
    }
}

struct UserCategorySelection: Codable, Equatable {
    let optionIds: [String]
    let selectedAt: Date
    /// Primary home experience chosen during onboarding.
    let homeStyle: HomeStyle?
    let preferenceKind: UserPreferenceKind?

    init(
        optionIds: [String],
        selectedAt: Date,
        homeStyle: HomeStyle? = nil,
        preferenceKind: UserPreferenceKind? = nil
    ) {
        self.optionIds = optionIds
        self.selectedAt = selectedAt
        self.homeStyle = homeStyle
        self.preferenceKind = preferenceKind
    }
}
