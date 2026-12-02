//
//  StorageService.swift
//  MindLab
//

import Foundation

protocol StorageServiceProtocol {
    func set<T: Encodable>(_ value: T, forKey key: String) throws
    func get<T: Decodable>(_ type: T.Type, forKey key: String) throws -> T?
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
            AppConstants.StorageKey.userCategories,
            AppConstants.StorageKey.homeStyle,
            AppConstants.StorageKey.userNickname,
            AppConstants.StorageKey.historyRecords,
            AppConstants.StorageKey.schulteTimingRecords
        ].forEach(remove)
    }
}
