//
//  StorageService.swift
//  MoodKit
//

import Foundation

protocol StorageServiceProtocol {
    func set<T: Encodable>(_ value: T, forKey key: String) throws
    func get<T: Decodable>(_ type: T.Type, forKey key: String) throws -> T?
    func setBool(_ value: Bool, forKey key: String)
    func bool(forKey key: String) -> Bool
    func setString(_ value: String?, forKey key: String)
    func string(forKey key: String) -> String?
    func remove(forKey key: String)
    func removeAllAppData()
}

final class UserDefaultsStorage: StorageServiceProtocol {
    private let defaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func set<T: Encodable>(_ value: T, forKey key: String) throws {
        let data = try encoder.encode(value)
        defaults.set(data, forKey: key)
    }

    func get<T: Decodable>(_ type: T.Type, forKey key: String) throws -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try decoder.decode(type, from: data)
    }

    func setBool(_ value: Bool, forKey key: String) {
        defaults.set(value, forKey: key)
    }

    func bool(forKey key: String) -> Bool {
        defaults.bool(forKey: key)
    }

    func setString(_ value: String?, forKey key: String) {
        defaults.set(value, forKey: key)
    }

    func string(forKey key: String) -> String? {
        defaults.string(forKey: key)
    }

    func remove(forKey key: String) {
        defaults.removeObject(forKey: key)
    }

    func removeAllAppData() {
        [
            AppConstants.StorageKey.hasLaunchedBefore,
            AppConstants.StorageKey.userNickname,
            AppConstants.StorageKey.userAvatarPath,
            AppConstants.StorageKey.historyRecords
        ].forEach(remove)
    }
}
