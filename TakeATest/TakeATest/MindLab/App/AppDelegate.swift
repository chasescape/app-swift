//
//  AppDelegate.swift
//  MindLab
//

import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    //广点通
    static var pa_hasGdt:Bool = false
    static var pa_openAppUrl:String?
    
    var launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        self.launchOptions = launchOptions
        
        return true
    }

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {}
}
