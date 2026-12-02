//
//  UserSessionService.swift
//  MindLab
//

import Foundation

protocol UserSessionServiceProtocol {
    var profile: UserProfile { get }
    func clearLocalUserData()
}

final class UserSessionService: UserSessionServiceProtocol {
    private let storage: StorageServiceProtocol

    init(storage: StorageServiceProtocol) {
        self.storage = storage
    }

    var profile: UserProfile {
        let nickname = storage.string(forKey: AppConstants.StorageKey.userNickname) ?? UserProfile.default.nickname
        return UserProfile(nickname: nickname)
    }

    func clearLocalUserData() {
        storage.removeAllAppData()
    }
}
