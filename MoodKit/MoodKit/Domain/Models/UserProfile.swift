//
//  UserProfile.swift
//  MoodKit
//

import Foundation

struct UserProfile: Codable, Equatable {
    var nickname: String
    var avatarPath: String?

    static let `default` = UserProfile(nickname: "用户", avatarPath: nil)
}
