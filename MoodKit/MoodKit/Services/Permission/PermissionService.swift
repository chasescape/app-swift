//
//  PermissionService.swift
//  MoodKit
//

import Foundation
import Photos
import UserNotifications

protocol PermissionServiceProtocol {
    func requestPhotoLibraryAccess() async -> Bool
    func requestNotificationAccess() async -> Bool
}

final class PermissionService: PermissionServiceProtocol {
    func requestPhotoLibraryAccess() async -> Bool {
        await withCheckedContinuation { continuation in
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { status in
                continuation.resume(returning: status == .authorized || status == .limited)
            }
        }
    }

    func requestNotificationAccess() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            return false
        }
    }
}
