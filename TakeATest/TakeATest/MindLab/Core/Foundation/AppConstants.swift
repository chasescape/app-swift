//
//  AppConstants.swift
//  MindLab
//

import Foundation

enum AppConstants {
    enum StorageKey {
        static let userCategories = "user.categories"
        static let homeStyle = "user.homeStyle"
        static let userNickname = "user.nickname"
        static let historyRecords = "user.historyRecords"
        static let schulteTimingRecords = "game.schulteTimingRecords"
    }

    enum Tab: Int {
        case home = 0
        case profile = 1
    }
}
