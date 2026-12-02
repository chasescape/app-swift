//
//  UserSessionService.swift
//  MoodKit
//

import Foundation

protocol UserSessionServiceProtocol {
    var hasLaunchedBefore: Bool { get }
    func markLaunched()
    var profile: UserProfile { get }
    func updateNickname(_ nickname: String)
    func updateAvatarPath(_ path: String?)
    func clearLocalUserData()
}

final class UserSessionService: UserSessionServiceProtocol {
    private let storage: StorageServiceProtocol

    init(storage: StorageServiceProtocol) {
        self.storage = storage
    }

    var hasLaunchedBefore: Bool {
        storage.bool(forKey: AppConstants.StorageKey.hasLaunchedBefore)
    }

    func markLaunched() {
        storage.setBool(true, forKey: AppConstants.StorageKey.hasLaunchedBefore)
    }

    var profile: UserProfile {
        let nickname = storage.string(forKey: AppConstants.StorageKey.userNickname) ?? UserProfile.default.nickname
        let avatar = storage.string(forKey: AppConstants.StorageKey.userAvatarPath)
        return UserProfile(nickname: nickname, avatarPath: avatar)
    }

    func updateNickname(_ nickname: String) {
        storage.setString(nickname, forKey: AppConstants.StorageKey.userNickname)
    }

    func updateAvatarPath(_ path: String?) {
        storage.setString(path, forKey: AppConstants.StorageKey.userAvatarPath)
    }

    func clearLocalUserData() {
        storage.removeAllAppData()
    }
}
