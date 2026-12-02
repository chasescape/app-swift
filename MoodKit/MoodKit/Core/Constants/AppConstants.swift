//
//  AppConstants.swift
//  MoodKit
//

import Foundation

enum AppConstants {
    enum StorageKey {
        static let hasLaunchedBefore = "user.hasLaunchedBefore"
        static let userNickname = "user.nickname"
        static let userAvatarPath = "user.avatarPath"
        static let historyRecords = "user.historyRecords"
    }

    enum Tab: Int {
        case home = 0
        case profile = 1
    }
}
