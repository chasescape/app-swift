import UIKit
import UserNotifications
import GTSDK
import Alamofire
import HandyJSON

final class PAPushService: NSObject, GeTuiSdkDelegate {
    static let shared = PAPushService()

    private var isStarted = false
    private var pendingSceneOptions: UIScene.ConnectionOptions?

    func captureSceneConnection(_ options: UIScene.ConnectionOptions) {
        if isStarted {
            GeTuiSdk.handleSceneWillConnect(with: options)
        } else {
            pendingSceneOptions = options
        }
    }

    func start(launchOptions: [UIApplication.LaunchOptionsKey: Any]?) {
        guard !isStarted else { return }
        isStarted = true
        GeTuiSdk.start(withAppId: PAConfiguration.PAGTCenter.appId,
                       appKey: PAConfiguration.PAGTCenter.appKey,
                       appSecret: PAConfiguration.PAGTCenter.appSecret,
                       delegate: self,
                       launchingOptions: launchOptions)
        if let options = pendingSceneOptions {
            pendingSceneOptions = nil
            GeTuiSdk.handleSceneWillConnect(with: options)
        }
        GeTuiSdk.registerRemoteNotification([.sound, .alert, .badge])
    }

    func clearNotifications() {
        GeTuiSdk.clearAllNotificationForNotificationBar()
    }

    func geTuiSdkNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .list, .badge])
    }

    func geTuiSdkDidReceiveNotification(_ userInfo: [AnyHashable: Any], notificationCenter center: UNUserNotificationCenter?, response: UNNotificationResponse?, fetchCompletionHandler completionHandler: ((UIBackgroundFetchResult) -> Void)? = nil) {
        defer { completionHandler?(.noData) }
        guard let model = notificationContent(from: userInfo) else { return }
        PABuryEventManager.shared.pa_recordPoint(name: "Timed_push", params: [
            "push_state": "通知栏点击",
            "push_title": model.content
        ])
    }

    func geTuiSdkDidReceiveSlience(_ userInfo: [AnyHashable: Any], fromGetui: Bool, offLine: Bool, appId: String?, taskId: String?, msgId: String?, fetchCompletionHandler completionHandler: ((UIBackgroundFetchResult) -> Void)? = nil) {
        defer { completionHandler?(.noData) }
        guard let payload = userInfo["payload"] as? String,
              let data = payload.data(using: .utf8),
              let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
              let object = PAPushPayload.deserialize(from: json) else { return }

        let content = UNMutableNotificationContent()
        content.userInfo = userInfo
        content.body = object.content ?? ""
        content.title = object.title ?? ""
        content.sound = .default
        content.badge = 1

        if let model = notificationContent(from: userInfo) {
            PABuryEventManager.shared.pa_recordPoint(name: "Timed_push", params: [
                "push_state": "通知栏展示推送",
                "push_title": model.content
            ])
            if model.responseParams?.contains("webUrl") == true {
                PABuryEventManager.shared.pa_recordPoint(name: "Timed_push", params: [
                    "push_state": "通知栏展示推送",
                    "push_title": "客诉通知栏"
                ])
            }
        }

        guard !offLine else { return }
        let identifier = object.pushId.flatMap { $0 > 0 ? String($0) : nil }
            ?? String(Date().timeIntervalSince1970)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    func geTuiSdkDidRegisterClient(_ clientId: String) {
        let params = ["pushId": clientId, "type": "1"]
        PANetworkClient().pa_sendRequest(PACommonGateway.uploadPushIdPath, method: .post, params: ["data": params]) { _ in
        } failure: { _, _ in
        }
    }

    private func notificationContent(from userInfo: [AnyHashable: Any]) -> PAPushContent? {
        let payload = (userInfo["payload"] as? String) ?? (userInfo.values.first as? String)
        guard let payload = payload,
              let dictionary = Dictionary<String, Any>.pa_dictionaryFromJSON(json: payload) else { return nil }
        return PAPushContent.deserialize(from: dictionary)
    }
}
