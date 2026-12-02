//
//  SpeechToTextAppBridge.swift
//  BoardKeyMainKit
//
//  Created by morse on 2026/08/03.
//

import AVFoundation
import BoardCoreKit
import Foundation
import Speech
import UIKit

/// Coordinates speech recognition between the keyboard extension and its containing app.
///
/// A Darwin notification cannot cold-launch the containing app, so starting recognition is
/// always driven by a deep link. Darwin notifications are only used after launch to stop the
/// active session and to deliver lightweight status/result change signals.
public final class SpeechToTextAppBridge: NSObject {
    public static let shared = SpeechToTextAppBridge()

    public static var appGroupSuite: String {
        BoardConstants.appGrouKye1pName
    }
    public static let textUpdatedDarwinNotification = "com.veryfriendboard.speech.text_updated" as CFString
    public static let statusChangedDarwinNotification = "com.veryfriendboard.speech.status_changed" as CFString
    public static let stopDarwinNotification = "com.veryfriendboard.speech.stop" as CFString

    public static let launchingStatus = "launching"
    public static let listeningStatus = "listening"
    public static let stoppedStatus = "stopped"

    public var onTextUpdatedInKeyboard: ((String) -> Void)?
    public var onStatusChangedInKeyboard: ((String) -> Void)?

    /// Called in the containing app after the audio engine has successfully started.
    /// The app uses this callback to return to the previously active input app.
    public var onMainAppRecordingReady: (() -> Void)?

    private static let deepLinkScheme = "goodBoard"
    private static let deepLinkHost = "speech_recording"
    private static let requestIDKey = "shared_speech_request_id"
    private static let requestLocaleKey = "shared_speech_request_locale"
    private static let requestCreatedAtKey = "shared_speech_request_created_at"
    private static let textKey = "shared_speech_text"
    private static let textIsFinalKey = "shared_speech_is_final"
    private static let statusKey = "shared_speech_status"
    public static let isRecordingActiveKey = "shared_speech_is_recording_active"
    private static let requestValidityInterval: TimeInterval = 30

    public var isRecordingActive: Bool {
        get {
            sharedDefaults?.bool(forKey: Self.isRecordingActiveKey) ?? false
        }
        set {
            sharedDefaults?.set(newValue, forKey: Self.isRecordingActiveKey)
            sharedDefaults?.synchronize()
        }
    }

    private var isMainAppBridgeSetup = false
    private var isKeyboardBridgeSetup = false
    private var activeRequestID: String?

    private var sharedDefaults: UserDefaults? {
        UserDefaults.hamster
    }

    private override init() {
        super.init()
    }

    // MARK: - Main App Side

    public func setupMainAppBridge() {
        guard !isMainAppBridgeSetup else { return }
        isMainAppBridgeSetup = true
        registerDarwinObserver(name: Self.stopDarwinNotification)
        print("【SpeechToTextAppBridge】Main App 侧 Bridge 已注册")
    }

    public var isHandlingSpeechLaunch = false

    public func stopMainAppListeningIfNeeded() {
        // 跳转到主应用开启录音后保持运行，不自动关闭，除非用户手动点击停止
    }

    private static let openSettingsHost = "open_settings"

    public static func isSpeechRecordingURL(_ url: URL) -> Bool {
        url.scheme?.lowercased() == deepLinkScheme.lowercased() &&
        url.host?.lowercased() == deepLinkHost
    }

    public static func isOpenSettingsURL(_ url: URL) -> Bool {
        url.scheme?.lowercased() == deepLinkScheme.lowercased() &&
        url.host?.lowercased() == openSettingsHost
    }

    public func openAppSettings(openURL: (URL) -> Void) {
        if let url = URL(string: "\(Self.deepLinkScheme)://\(Self.openSettingsHost)") {
            openURL(url)
        } else if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
            openURL(settingsURL)
        }
    }

    /// Consumes a request previously written by the keyboard and starts recording in the app.
    /// Requiring the shared request ID prevents another app from triggering microphone capture
    /// by constructing our public URL scheme on its own.
    @discardableResult
    public func handleSpeechRecordingLaunch(url: URL) -> Bool {
        isHandlingSpeechLaunch = true
        guard Self.isSpeechRecordingURL(url),
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let requestID = components.queryItems?.first(where: { $0.name == "requestID" })?.value,
              let localeIdentifier = components.queryItems?.first(where: { $0.name == "locale" })?.value,
              let defaults = sharedDefaults,
              defaults.string(forKey: Self.requestIDKey) == requestID else {
            publishError("语音启动请求无效，请返回键盘重试")
            return false
        }

        let createdAt = defaults.double(forKey: Self.requestCreatedAtKey)
        guard createdAt > 0,
              Date().timeIntervalSince1970 - createdAt <= Self.requestValidityInterval else {
            publishError("语音启动请求已过期，请返回键盘重试")
            return false
        }

        print("【SpeechToTextAppBridge】Main App 处理 URL 唤醒录音: \(url.absoluteString)")
        prepareMainAppListening(requestID: requestID, localeIdentifier: localeIdentifier)
        return true
    }

    private func prepareMainAppListening(requestID: String, localeIdentifier: String) {
        let work = { [weak self] in
            guard let self else { return }

            let permissions = SpeechToTextManager.shared.checkPermissions()
            if permissions.speechAuth == .denied || permissions.speechAuth == .restricted {
                self.publishError("请在系统设置中开启「语音识别」权限以使用语音功能")
                self.onMainAppRecordingReady?()
                return
            }
            if permissions.micAuth == .denied {
                self.publishError("请在系统设置中开启「麦克风」权限以使用语音功能")
                self.onMainAppRecordingReady?()
                return
            }

            if permissions.speechAuth == .notDetermined || permissions.micAuth == .undetermined {
                SpeechToTextManager.shared.requestPermissions { [weak self] granted in
                    guard let self else { return }
                    if granted {
                        self.startMainAppListening(requestID: requestID, localeIdentifier: localeIdentifier)
                    } else {
                        let check = SpeechToTextManager.shared.checkPermissions()
                        if check.speechAuth == .denied || check.speechAuth == .restricted {
                            self.publishError("请在系统设置中开启「语音识别」权限以使用语音功能")
                        } else if check.micAuth == .denied {
                            self.publishError("请在系统设置中开启「麦克风」权限以使用语音功能")
                        } else {
                            self.publishError("请在系统设置中开启「语音识别」和「麦克风」权限以使用语音功能")
                        }
                        self.onMainAppRecordingReady?()
                    }
                }
                return
            }

            self.startMainAppListening(requestID: requestID, localeIdentifier: localeIdentifier)
        }

        if Thread.isMainThread {
            work()
        } else {
            DispatchQueue.main.async(execute: work)
        }
    }

    private func startMainAppListening(requestID: String, localeIdentifier: String) {
        // 每次重新发起录音请求，清空上次本地缓存的文本
        sharedDefaults?.set("", forKey: Self.textKey)
        sharedDefaults?.set(false, forKey: Self.textIsFinalKey)
        sharedDefaults?.synchronize()

        if SpeechToTextManager.shared.isListening {
            print("【SpeechToTextAppBridge】Main App 已在录音中，直接切回键盘")
            activeRequestID = requestID
            publishStatus(Self.listeningStatus)
            onMainAppRecordingReady?()
            return
        }

        activeRequestID = requestID
        configureMainAppCallbacks(requestID: requestID)

        let autoPunctuation: Bool
        if #available(iOS 16.0, *) {
            autoPunctuation = true
        } else {
            autoPunctuation = false
        }

        SpeechToTextManager.shared.startListening(
            localeIdentifier: localeIdentifier,
            onDevice: false,
            autoPunctuation: autoPunctuation
        ) { [weak self] success, errorMessage in
            guard let self, self.activeRequestID == requestID else { return }
            guard success else {
                self.activeRequestID = nil
                self.publishError(errorMessage ?? "语音识别启动失败")
                return
            }

            self.publishStatus(Self.listeningStatus)
            print("【SpeechToTextAppBridge】Main App 已启动录音，准备返回原输入 App")
            self.onMainAppRecordingReady?()
        }
    }

    private func configureMainAppCallbacks(requestID: String) {
        SpeechToTextManager.shared.onResult = { [weak self] text, isFinal in
            guard let self, self.activeRequestID == requestID else { return }
            print("【SpeechToTextAppBridge】Main App 识别文本: \(text)")
            self.sharedDefaults?.set(text, forKey: Self.textKey)
            self.sharedDefaults?.set(isFinal, forKey: Self.textIsFinalKey)
            self.sharedDefaults?.synchronize()
            Self.postDarwinNotification(name: Self.textUpdatedDarwinNotification)
        }

        SpeechToTextManager.shared.onError = { [weak self] error in
            guard let self, self.activeRequestID == requestID else { return }
            self.activeRequestID = nil
            print("【SpeechToTextAppBridge】Main App 识别错误: \(error)")
            self.publishError(error)
        }
    }

    // MARK: - Keyboard Extension Side

    public func setupKeyboardBridge() {
        if !isKeyboardBridgeSetup {
            isKeyboardBridgeSetup = true
            registerDarwinObserver(name: Self.textUpdatedDarwinNotification)
            registerDarwinObserver(name: Self.statusChangedDarwinNotification)
            print("【SpeechToTextAppBridge】Keyboard 侧 Bridge 已注册")
        }

        // The extension can be recreated while switching through the containing app. Replay the
        // shared state so the newly created keyboard immediately restores its recording UI.
        DispatchQueue.main.async { [weak self] in
            self?.replaySharedKeyboardState()
        }
    }

    public func sendStopToMainApp() {
        print("【SpeechToTextAppBridge】Keyboard 发送停止命令")
        isRecordingActive = false
        publishStatus(Self.stoppedStatus)
        sharedDefaults?.set("", forKey: Self.textKey)
        sharedDefaults?.set(false, forKey: Self.textIsFinalKey)
        sharedDefaults?.set(0, forKey: Self.requestCreatedAtKey)
        sharedDefaults?.synchronize()
        Self.postDarwinNotification(name: Self.stopDarwinNotification)
    }

    /// Creates a fresh request and opens the containing app on every invocation.
    ///
    /// `openURL` must be provided by the keyboard controller because an extension cannot use
    /// `UIApplication.shared` directly.
    public func sendStartToMainApp(
        localeIdentifier: String = "zh-CN",
        openURL: (URL) -> Void
    ) {
        let requestID = UUID().uuidString
        guard let url = makeSpeechRecordingURL(
            requestID: requestID,
            localeIdentifier: localeIdentifier
        ) else {
            publishError("无法创建主应用启动链接")
            return
        }

        isRecordingActive = true
        sharedDefaults?.set(requestID, forKey: Self.requestIDKey)
        sharedDefaults?.set(localeIdentifier, forKey: Self.requestLocaleKey)
        sharedDefaults?.set(Date().timeIntervalSince1970, forKey: Self.requestCreatedAtKey)
        sharedDefaults?.set("", forKey: Self.textKey)
        sharedDefaults?.set(false, forKey: Self.textIsFinalKey)
        sharedDefaults?.set(Self.launchingStatus, forKey: Self.statusKey)
        sharedDefaults?.synchronize()

        print("【SpeechToTextAppBridge】Keyboard 打开主应用，requestID: \(requestID)")
        Self.postDarwinNotification(name: Self.statusChangedDarwinNotification)
        openURL(url)
    }

    private func makeSpeechRecordingURL(requestID: String, localeIdentifier: String) -> URL? {
        var components = URLComponents()
        components.scheme = Self.deepLinkScheme
        components.host = Self.deepLinkHost
        components.path = "/start"
        components.queryItems = [
            URLQueryItem(name: "requestID", value: requestID),
            URLQueryItem(name: "locale", value: localeIdentifier),
        ]
        return components.url
    }

    private func replaySharedKeyboardState() {
        guard let defaults = sharedDefaults else { return }
        if let status = defaults.string(forKey: Self.statusKey) {
            onStatusChangedInKeyboard?(status)
        }
        if let text = defaults.string(forKey: Self.textKey), !text.isEmpty {
            onTextUpdatedInKeyboard?(text)
        }
    }

    // MARK: - Shared State

    private func publishStatus(_ status: String) {
        sharedDefaults?.set(status, forKey: Self.statusKey)
        sharedDefaults?.synchronize()
        Self.postDarwinNotification(name: Self.statusChangedDarwinNotification)
    }

    private func publishError(_ message: String) {
        isRecordingActive = false
        publishStatus("error:\(message)")
    }

    // MARK: - Darwin Notifications

    public static func postDarwinNotification(name: CFString) {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        CFNotificationCenterPostNotification(
            center,
            CFNotificationName(rawValue: name),
            nil,
            nil,
            true
        )
    }

    fileprivate func handleDarwinNotification(_ name: CFString) {
        if name == Self.stopDarwinNotification {
            let work = { [weak self] in
                guard let self else { return }
                print("【SpeechToTextAppBridge】Main App 收到键盘停止录音指令")
                self.activeRequestID = nil
                SpeechToTextManager.shared.stopListening()
                self.publishStatus(Self.stoppedStatus)
            }
            if Thread.isMainThread {
                work()
            } else {
                DispatchQueue.main.async(execute: work)
            }
        } else if name == Self.textUpdatedDarwinNotification {
            guard let text = sharedDefaults?.string(forKey: Self.textKey) else { return }
            DispatchQueue.main.async { [weak self] in
                self?.onTextUpdatedInKeyboard?(text)
            }
        } else if name == Self.statusChangedDarwinNotification {
            guard let status = sharedDefaults?.string(forKey: Self.statusKey) else { return }
            DispatchQueue.main.async { [weak self] in
                self?.onStatusChangedInKeyboard?(status)
            }
        }
    }

    private static let cDarwinCallback: CFNotificationCallback = { _, observer, name, _, _ in
        guard let observer, let name else { return }
        let bridge = Unmanaged<SpeechToTextAppBridge>.fromOpaque(observer).takeUnretainedValue()
        bridge.handleDarwinNotification(name.rawValue as CFString)
    }

    private func registerDarwinObserver(name: CFString) {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        let observer = Unmanaged.passUnretained(self).toOpaque()
        CFNotificationCenterAddObserver(
            center,
            observer,
            Self.cDarwinCallback,
            name,
            nil,
            .deliverImmediately
        )
    }
}
