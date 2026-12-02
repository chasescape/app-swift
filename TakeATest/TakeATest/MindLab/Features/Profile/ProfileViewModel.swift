//
//  ProfileViewModel.swift
//  MindLab
//

import Foundation
import Combine

final class ProfileViewModel: BaseViewModel {
    private let userSession: UserSessionServiceProtocol
    private let permission: PermissionServiceProtocol

    @Published private(set) var profile: UserProfile
    var versionText: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "版本 \(version) (\(build))"
    }

    init(userSession: UserSessionServiceProtocol, permission: PermissionServiceProtocol) {
        self.userSession = userSession
        self.permission = permission
        self.profile = userSession.profile
    }

    func reload() {
        profile = userSession.profile
    }

    @MainActor
    func requestAlbumPermission() async -> Bool {
        await permission.requestPhotoLibraryAccess()
    }
}
