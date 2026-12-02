import Foundation
import UserNotifications

final class ReminderService {
    static let shared = ReminderService()

    private init() {}

    func requestAuthorizationIfNeeded(completion: @escaping (Bool) -> Void) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                DispatchQueue.main.async { completion(true) }
            case .denied:
                DispatchQueue.main.async { completion(false) }
            case .notDetermined:
                center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                    DispatchQueue.main.async { completion(granted) }
                }
            @unknown default:
                DispatchQueue.main.async { completion(false) }
            }
        }
    }

    func schedule(for deal: Deal, completion: @escaping (Result<Void, ReminderError>) -> Void) {
        requestAuthorizationIfNeeded { [weak self] granted in
            guard let self else { return }
            guard granted else {
                completion(.failure(.permissionDenied))
                return
            }

            let fireDate = deal.endsAt.addingTimeInterval(-2 * 3600)
            let earliest = Date().addingTimeInterval(60)
            let triggerDate = max(fireDate, earliest)

            guard triggerDate < deal.endsAt else {
                completion(.failure(.alreadyEnded))
                return
            }

            let content = UNMutableNotificationContent()
            content.title = "优惠即将结束"
            content.body = "\(deal.title) 将在 2 小时内结束，记得去官方渠道核对最新信息。"
            content.sound = .default

            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute, .second],
                from: triggerDate
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(
                identifier: self.identifier(for: deal.id),
                content: content,
                trigger: trigger
            )

            UNUserNotificationCenter.current().add(request) { error in
                DispatchQueue.main.async {
                    if let error {
                        completion(.failure(.system(error.localizedDescription)))
                    } else {
                        DealStore.shared.markReminder(deal)
                        completion(.success(()))
                    }
                }
            }
        }
    }

    func cancel(dealID: Int) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [identifier(for: dealID)]
        )
    }

    func cancelAll() {
        let ids = DealStore.shared.reminderIDs.map(identifier(for:))
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }

    private func identifier(for dealID: Int) -> String {
        "deal-reminder-\(dealID)"
    }
}

enum ReminderError: LocalizedError {
    case permissionDenied
    case alreadyEnded
    case system(String)

    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "未开启通知权限。可在系统设置中允许通知后重试。"
        case .alreadyEnded:
            return "该优惠即将结束或已结束，无法再设置提醒。"
        case .system(let message):
            return message
        }
    }
}
