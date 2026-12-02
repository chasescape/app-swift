//
//  UserProfile.swift
//  MindLab
//

import Foundation

struct UserProfile: Codable, Equatable {
    var nickname: String

    static let `default` = UserProfile(nickname: "测一测")
}
