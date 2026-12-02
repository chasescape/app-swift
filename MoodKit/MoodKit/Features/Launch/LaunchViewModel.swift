//
//  LaunchViewModel.swift
//  MoodKit
//

import Foundation

final class LaunchViewModel: BaseViewModel {
    private let userSession: UserSessionServiceProtocol

    init(userSession: UserSessionServiceProtocol) {
        self.userSession = userSession
    }

    var hasLaunchedBefore: Bool {
        userSession.hasLaunchedBefore
    }
}
