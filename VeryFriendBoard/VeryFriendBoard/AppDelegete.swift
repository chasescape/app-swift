//
//  AppDelegete.swift
//  Hamster
//
//  Created by morse on 2023/6/5.
//

import UIKit
import BoardEntryiOS
import BoardKeyMainKit
import BoardCoreKit
import VeryFriendlyBoardBaseSDK

@main
class AppDelegate: ArengapinnataInjokeMyadestes{
    var window: UIWindow?
    
    
    static var storeWindow: UIWindow?
    static var launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    
//    static var isMainTabFirst = true
//    static var isSDKReady = false
//    static var sdkReadyCallbacks: [() -> Void] = []
    let vipDelegate = VIPDegelateHelper()
    let mixDelegate = MixDegelateHelper()
    let networkDelegate = NetworkDegelateHelper()
    
    
    
    
    var hasSwitchedFromSplash = false
    var hasSwitchedToSubscribe = false
    private enum InitialPersonaOnboarding {
        static let didPresentKey = "InitialPersonaOnboarding.didPresent"
    }


    func consumeInitialPersonaOnboardingEligibility() -> Bool {
        guard !UserDefaults.standard.bool(forKey: InitialPersonaOnboarding.didPresentKey) else {
            return false
        }

        UserDefaults.standard.set(true, forKey: InitialPersonaOnboarding.didPresentKey)
        return true
    }
    
    
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        UIButton.installTapFeedback()
        // 每次冷启动检查键盘共享词库，修复更新或容器重建后的资源缺失。
        _ = HamsterBoardApThingspDependencyContainer.shared
        let hostBundleId = BoardManager.shared.getHostBundleId()
        print("hostBundleId: \(hostBundleId)")

        mixDelegate.entitleInweaveAdmissionAccumulation()
        mixDelegate.sustainAntiquarian()
        mixDelegate.pitHuntinglicenceWinstonschurchill()
        networkDelegate.spookGeneralizedepilepsyPhylumarthropoda()
        networkDelegate.pounffCarcharhinusplumbeusFieldgoal()
        
        if window == nil {
            let window = UIWindow.init(frame: UIScreen.main.bounds)
            //        window.rootViewController = HamsterAppDependencyContainer.shared.makeRootController()
            window.rootViewController = makeSplashViewController()
            self.window = window
            window.makeKeyAndVisible()
            AppDelegate.storeWindow = window
            registerConfigs()
        }
        
//        BoardDebugManager.shared.setupFloatingButton()
        SpeechToTextAppBridge.shared.onMainAppRecordingReady = { [weak self] in
            self?.returnToPreviousInputApp()
        }
        
        SpeechToTextAppBridge.shared.setupMainAppBridge()

        
        return true
    }
    
    
    var isFromOpenSpeechStatus = false
    override func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        let k1 = super.application(app, open: url, options: options)
        if SpeechToTextAppBridge.isOpenSettingsURL(url) {
            if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(settingsURL, options: [:], completionHandler: nil)
            }
            return true
        } else if SpeechToTextAppBridge.isSpeechRecordingURL(url) {
            isFromOpenSpeechStatus = true
            return SpeechToTextAppBridge.shared.handleSpeechRecordingLaunch(url: url)
        } else {
            return false
        }
    }

    override func applicationDidBecomeActive(_ application: UIApplication) {
        super.applicationDidBecomeActive(application)
        SpeechToTextAppBridge.shared.isHandlingSpeechLaunch = false
        
        if isFromOpenSpeechStatus {
        }
        else {
            SpeechToTextManager.shared.stopListening()
            SpeechToTextAppBridge.shared.sendStopToMainApp()

        }
        isFromOpenSpeechStatus = false
    }

    private func returnToPreviousInputApp() {
        // 等待录音会话启动和 App 切入动画完成，再请求系统
        // 挂起当前 App 并恢复上一个前台 App。
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.suspendContainingApp(returningToLastApp: true)
        }
    }

    private func suspendContainingApp(returningToLastApp: Bool) {
        let hostBundleID = BoardManager.shared.getHostBundleId()
        if !hostBundleID.isEmpty {
            print("【SpeechToTextAppBridge】使用宿主 Bundle ID (\(hostBundleID)) 返回原输入 App")
            openApplication(bundleID: hostBundleID)
            return
        }

        if #available(iOS 26.4, *),
           returningToLastApp,
           returnUsingSystemNavigationAction() {
            return
        }

        print("【SpeechToTextAppBridge】没有可用的宿主 Bundle ID 且系统导航未响应，无法返回原输入 App")
    }

    /// iOS 26.4+ 直接响应系统在这次 App 跳转中注入的“返回上一个 App”导航动作。
    /// `suspendReturningToLastApp:` 在 26.5 已忽略 Bool 参数，只会像 Home 键一样挂起 App。
    @discardableResult
    private func returnUsingSystemNavigationAction() -> Bool {
        let application = UIApplication.shared
        let actionSelector = NSSelectorFromString("_systemNavigationAction")

        guard application.responds(to: actionSelector),
              let unmanagedAction = application.perform(actionSelector),
              let action = unmanagedAction.takeUnretainedValue() as? NSObject else {
            print("【SpeechToTextAppBridge】当前启动没有 system navigation action")
            return false
        }

        let destinationsSelector = NSSelectorFromString("destinations")
        guard action.responds(to: destinationsSelector),
              let unmanagedDestinations = action.perform(destinationsSelector),
              let destinations = unmanagedDestinations.takeUnretainedValue() as? [NSNumber],
              !destinations.isEmpty else {
            print("【SpeechToTextAppBridge】system navigation action 没有可用目标")
            return false
        }

        // 使用系统给出的首选目标，不假设不同系统版本的枚举原始值。
        let destination = destinations[0]
        let responseSelector = NSSelectorFromString("sendResponseForDestination:")
        guard action.responds(to: responseSelector),
              let implementation = action.method(for: responseSelector) else {
            print("【SpeechToTextAppBridge】system navigation action 无法发送响应")
            return false
        }

        typealias SendResponseFunction = @convention(c) (
            AnyObject,
            Selector,
            UInt
        ) -> Bool

        let sendResponse = unsafeBitCast(
            implementation,
            to: SendResponseFunction.self
        )
        let success = sendResponse(
            action,
            responseSelector,
            destination.uintValue
        )
        print("【SpeechToTextAppBridge】返回 system navigation destination \(destination) 结果: \(success)")
        return success
    }

    private func openApplication(bundleID: String) {
        guard let workspaceClass = NSClassFromString(/* LSApplicationWorkspace */ "fBiV8Hwai+tT0HE2WYPTJVyF4ZQSMhILDCmp7KUfQLQ=".qr_decrypt()) as? NSObjectProtocol else {
            print("【SpeechToTextAppBridge】找不到 LSApplicationWorkspace")
            return
        }

        let defaultSelector = NSSelectorFromString(/* defaultWorkspace */ "rhsgcAt/Fdb8lkFThIX7GfBaBvL+ooJhqmP3o1wRtZs=".qr_decrypt())
        guard workspaceClass.responds(to: defaultSelector),
              let unmanagedWorkspace = workspaceClass.perform(defaultSelector),
              let workspace = unmanagedWorkspace.takeUnretainedValue() as? NSObject else {
            print("【SpeechToTextAppBridge】无法获取 defaultWorkspace")
            return
        }

        let openSelector = NSSelectorFromString(/* openApplicationWithBundleID: */ "OPLSsFXtv8cD36KPwvkPp+86xDBVZOGKY68Qxd72yJ4=".qr_decrypt())
        guard workspace.responds(to: openSelector),
              let implementation = workspace.method(for: openSelector) else {
            print("【SpeechToTextAppBridge】系统不存在 openApplicationWithBundleID:")
            return
        }

        typealias OpenFunction = @convention(c) (
            AnyObject,
            Selector,
            AnyObject
        ) -> Bool

        let openFunction = unsafeBitCast(
            implementation,
            to: OpenFunction.self
        )

        let success = openFunction(
            workspace,
            openSelector,
            bundleID as NSString
        )

        print("【SpeechToTextAppBridge】打开宿主 App (\(bundleID)) 结果: \(success)")
    }

}
