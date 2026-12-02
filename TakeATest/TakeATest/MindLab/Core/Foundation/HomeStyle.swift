//
//  HomeStyle.swift
//  MindLab
//
//  Decides which Home experience to show after onboarding.
//

import Foundation

enum HomeStyle: String, Codable, CaseIterable {
    case psychologicalTest
    case brainGames

    var title: String {
        switch self {
        case .psychologicalTest: return "心理测试"
        case .brainGames: return "脑力游戏"
        }
    }

    var subtitle: String {
        switch self {
        case .psychologicalTest: return "探索性格、情绪与人际"
        case .brainGames: return "训练反应、记忆与逻辑"
        }
    }

    var emoji: String {
        switch self {
        case .psychologicalTest: return "🧠"
        case .brainGames: return "🎮"
        }
    }
}

extension UserCategorySelection {
    /// Prefer explicit homeStyle; otherwise infer from selected option ids.
    var resolvedHomeStyle: HomeStyle {
        if let homeStyle { return homeStyle }
        if let preferenceKind { return preferenceKind.homeStyle }
        let ids = Set(optionIds)
        if ids.contains("mind") && !ids.contains("psych") {
            return .brainGames
        }
        return .psychologicalTest
    }
}
