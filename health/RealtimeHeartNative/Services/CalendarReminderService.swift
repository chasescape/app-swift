import Foundation
import UserNotifications

/// Keeps the original service name so existing reminder records continue to work,
/// but schedules notifications locally instead of writing events to Calendar.
@MainActor
final class CalendarReminderService {
    static let shared = CalendarReminderService()

    private let notificationCenter = UNUserNotificationCenter.current()

    private init() {}

    func sync(_ reminder: CalendarReminder) async -> CalendarReminder {
        let identifier = notificationIdentifier(for: reminder)
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [identifier])

        guard reminder.isEnabled, await requestAuthorization() else { return reminder }

        let content = UNMutableNotificationContent()
        content.title = "健康备忘录"
        content.body = reminder.title
        content.sound = .default
        content.categoryIdentifier = "health-reminder"
        content.userInfo = ["reminderID": reminder.id.uuidString]

        var date = DateComponents()
        date.hour = reminder.hour
        date.minute = reminder.minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        try? await notificationCenter.add(request)

        var scheduledReminder = reminder
        scheduledReminder.eventIdentifier = nil
        scheduledReminder.calendarIdentifier = nil
        return scheduledReminder
    }

    func deleteEvent(for reminder: CalendarReminder) {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [notificationIdentifier(for: reminder)])
        notificationCenter.removeDeliveredNotifications(withIdentifiers: [notificationIdentifier(for: reminder)])
    }

    private func notificationIdentifier(for reminder: CalendarReminder) -> String {
        "health-reminder.\(reminder.id.uuidString)"
    }

    private func requestAuthorization() async -> Bool {
        await HealthNotificationPermission.authorizationForScheduling()
    }
}
