//
//  AppDelegate.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/29/25.
//

import UIKit
import IQKeyboardManager
import Bugly

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Bugly.start(withAppId: "92f7854a8a")
        BaseConfig.addLaunchCount()
        IQKeyboardManager.shared().shouldResignOnTouchOutside = true
        IQKeyboardManager.shared().isEnabled = true
        
        SDKCore.shared.initialize(productId: BaseConfig.servicePrdId,
                                  domainName: BaseConfig.serviceDomainURLString,
                                  requestTag: BaseConfig.serviceRequestTag,
                                  delaySeconds: 2,
                                  gdtActionId: "1219707022",
                                  gdtSecretKey: "e98aef58547e8a5994e79ef01e720c99")
        
        DebugSettingsManager.shared.isMember = nil
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
}

