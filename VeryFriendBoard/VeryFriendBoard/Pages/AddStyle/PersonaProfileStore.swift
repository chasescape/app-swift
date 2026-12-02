//
//  PersonaProfileStore.swift
//  VeryFriendBoard
//
//  Created by xmiles on 11/9/2026.
//

import Foundation
import UIKit

/// A self-contained persona record.  Keeping the choices together makes the
/// current onboarding flow and a future multi-persona UI use the same data.
struct PersonaProfile: Codable, Identifiable, Equatable {
    enum Gender: String, Codable, CaseIterable {
        case male
        case female
    }

    let id: UUID
    var avatarFilename: String?
    var nickname: String
    var gender: Gender
    var age: Int?
    var hobbies: [String]
    var places: [String]
    var chatStyles: [String]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        avatarFilename: String? = nil,
        nickname: String = "",
        gender: Gender = .male,
        age: Int? = nil,
        hobbies: [String] = [],
        places: [String] = [],
        chatStyles: [String] = [],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.avatarFilename = avatarFilename
        self.nickname = nickname
        self.gender = gender
        self.age = age
        self.hobbies = hobbies
        self.places = places
        self.chatStyles = chatStyles
        self.createdAt = createdAt
    }
}

/// Persistence boundary for persona groups.  Callers save an entire profile,
/// never independent fields, preventing selections from different personas
/// from being mixed when multi-persona support is added.
final class PersonaProfileStore {
    static let shared = PersonaProfileStore()

    private let defaultsKey = "veryFriendBoard.personaProfiles.v1"
    private let currentProfileIDKey = "veryFriendBoard.currentPersonaProfileID.v1"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private init() {}

    var profiles: [PersonaProfile] {
        guard let data = UserDefaults.standard.data(forKey: defaultsKey),
              let profiles = try? decoder.decode([PersonaProfile].self, from: data) else {
            return []
        }
        return profiles
    }

    /// The persona selected on the AI reply page. The lookup guards against a
    /// stale preference when a profile has later been deleted.
    var currentProfile: PersonaProfile? {
        guard let rawValue = UserDefaults.standard.string(forKey: currentProfileIDKey),
              let id = UUID(uuidString: rawValue) else {
            return nil
        }
        return profiles.first(where: { $0.id == id })
    }

    func setCurrentProfile(_ profile: PersonaProfile) {
        guard profiles.contains(where: { $0.id == profile.id }) else { return }
        UserDefaults.standard.set(profile.id.uuidString, forKey: currentProfileIDKey)
    }

    func restoreCurrentProfileIfNeeded() {
        guard currentProfile == nil, let firstProfile = profiles.first else { return }
        setCurrentProfile(firstProfile)
    }

    func save(_ profile: PersonaProfile) {
        var values = profiles
        let isFirstProfile = values.isEmpty
        if let index = values.firstIndex(where: { $0.id == profile.id }) {
            values[index] = profile
        } else {
            values.append(profile)
        }
        guard let data = try? encoder.encode(values) else { return }
        UserDefaults.standard.set(data, forKey: defaultsKey)
        if isFirstProfile {
            setCurrentProfile(profile)
        }
    }

    /// Persists the ordering chosen in the persona manager. Profiles omitted
    /// from `orderedIDs` are retained at the end so a stale UI cannot drop
    /// records that were added elsewhere.
    func reorderProfiles(by orderedIDs: [UUID]) {
        let values = profiles
        var orderedIDSet = Set<UUID>()
        let orderedProfiles = orderedIDs.compactMap { id -> PersonaProfile? in
            guard orderedIDSet.insert(id).inserted else { return nil }
            return values.first { $0.id == id }
        }
        let remainingProfiles = values.filter { !orderedIDSet.contains($0.id) }
        let reorderedProfiles = orderedProfiles + remainingProfiles

        guard reorderedProfiles.map(\.id) != values.map(\.id),
              let data = try? encoder.encode(reorderedProfiles) else { return }
        UserDefaults.standard.set(data, forKey: defaultsKey)
    }

    func delete(_ profile: PersonaProfile) {
        let isCurrentProfile = currentProfile?.id == profile.id
        let values = profiles.filter { $0.id != profile.id }
        guard let data = try? encoder.encode(values) else { return }
        UserDefaults.standard.set(data, forKey: defaultsKey)

        if isCurrentProfile {
            UserDefaults.standard.removeObject(forKey: currentProfileIDKey)
        }

        if let filename = profile.avatarFilename {
            try? FileManager.default.removeItem(at: avatarDirectory.appendingPathComponent(filename))
        }
    }

    func image(for profile: PersonaProfile) -> UIImage? {
        guard let filename = profile.avatarFilename else { return nil }
        return UIImage(contentsOfFile: avatarDirectory.appendingPathComponent(filename).path)
    }

    /// Display-only fallback. Keep `image(for:)` specific to uploaded photos so
    /// editing a profile never saves generated default artwork as a user photo.
    func displayImage(for profile: PersonaProfile, tiltedDefault: Bool = false) -> UIImage? {
        if let uploaded = image(for: profile) { return uploaded }
        let style = profile.chatStyles.first { name in
            FBPersonaArtwork.styles.contains { $0.name == name && $0.portraitImageName != nil }
        }
        return FBPersonaArtwork.cardImage(for: style, tilted: tiltedDefault)
    }

    func saveAvatar(_ image: UIImage, for profileID: UUID) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.88) else { return nil }
        let directory = avatarDirectory
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let filename = "\(profileID.uuidString).jpg"
        let url = directory.appendingPathComponent(filename)
        do {
            try data.write(to: url, options: .atomic)
            return filename
        } catch {
            return nil
        }
    }

    private var avatarDirectory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("PersonaAvatars", isDirectory: true)
    }
}
