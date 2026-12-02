//
//  UserPreferenceService.swift
//  MindLab
//

import Foundation

protocol UserPreferenceServiceProtocol {
    var classification: UserCategorySelection? { get }
    var homeStyle: HomeStyle { get }
    func saveClassification(_ selection: UserCategorySelection) throws
    func clearClassification()
}

final class UserPreferenceService: UserPreferenceServiceProtocol {
    private let storage: StorageServiceProtocol

    init(storage: StorageServiceProtocol) {
        self.storage = storage
    }

    var classification: UserCategorySelection? {
        try? storage.get(UserCategorySelection.self, forKey: AppConstants.StorageKey.userCategories)
    }

    var homeStyle: HomeStyle {
        if let raw = storage.string(forKey: AppConstants.StorageKey.homeStyle),
           let style = HomeStyle(rawValue: raw) {
            return style
        }
        return classification?.resolvedHomeStyle ?? .psychologicalTest
    }

    func saveClassification(_ selection: UserCategorySelection) throws {
        try storage.set(selection, forKey: AppConstants.StorageKey.userCategories)
        let style = selection.resolvedHomeStyle
        storage.setString(style.rawValue, forKey: AppConstants.StorageKey.homeStyle)
    }

    func clearClassification() {
        storage.remove(forKey: AppConstants.StorageKey.userCategories)
        storage.remove(forKey: AppConstants.StorageKey.homeStyle)
    }
}
