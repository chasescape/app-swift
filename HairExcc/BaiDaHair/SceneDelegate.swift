import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene else { return }
    let window = UIWindow(windowScene: windowScene)
    let root = HairRootController()
    let navigation = UINavigationController(rootViewController: root)
    navigation.setNavigationBarHidden(true, animated: false)
    window.rootViewController = navigation
    #if DEBUG
      // Keep a mixed tall/short works fixture so the masonry feed is easy to check.
      HairStore.shared.seedDemo()
      if let flag = ProcessInfo.processInfo.arguments.firstIndex(of: "-hair-screen"),
        ProcessInfo.processInfo.arguments.count > flag + 1
      {
        let screen = ProcessInfo.processInfo.arguments[flag + 1]
        switch screen {
        case "running", "failed", "video-running", "video-failed":
          let draft = CreationDraft(style: HairStyle.samples[0])
          draft.photo = InputPhoto(id: "progress-preview", asset: "detailimgRectangle15")
          draft.video = screen.hasPrefix("video-")
          let id = HairStore.shared.submit(draft, demoDelay: 120)
          if screen == "failed" || screen == "video-failed" {
            HairStore.shared.finish(id, outcome: .failure)
          }
          navigation.pushViewController(HairProgressController(taskID: id), animated: false)
        case "works": root.showPage(1, animated: false)
        case "compare":
          navigation.pushViewController(
            HairComparisonController(
              ids: Array(HairStore.shared.works.filter { $0.format == .image }.prefix(2)).map(\.id)),
            animated: false)
        case "card":
          if let work = HairStore.shared.works.first {
            navigation.pushViewController(HairCardController(work: work), animated: false)
          }
        case "video":
          if var work = HairStore.shared.works.first {
            work.format = .video
            navigation.pushViewController(HairResultController(work: work), animated: false)
          }
        case "color":
          navigation.pushViewController(HairOptionsController(mode: .color), animated: false)
        case "bangs":
          navigation.pushViewController(HairLibraryController(function: .bangs), animated: false)
        case "length":
          navigation.pushViewController(HairOptionsController(mode: .volume), animated: false)
        default: break
        }
      }
    #endif
    window.overrideUserInterfaceStyle = .light
    window.makeKeyAndVisible()
    self.window = window
    HairSDKService.shared.startIfNeeded()
    for context in connectionOptions.urlContexts { HairSDKService.shared.open(context.url) }
    for activity in connectionOptions.userActivities { HairSDKService.shared.continueActivity(activity) }
  }

  func sceneDidBecomeActive(_ scene: UIScene) {
    HairSDKService.shared.startIfNeeded()
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    for context in URLContexts { HairSDKService.shared.open(context.url) }
  }

  func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    HairSDKService.shared.continueActivity(userActivity)
  }
}
