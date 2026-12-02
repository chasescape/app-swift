import Flutter
import MMkBaseSDK
import UIKit

/// iOS 13+ 原生 Scene 启动方式支持。
///
/// 说明：
/// - 继承自 `FlutterSceneDelegate`，FlutterViewController / FlutterEngine 以及插件的
///   Scene 生命周期事件转发全部交由 Flutter 处理，行为与未接入 Scene 时保持一致。
/// - 原本在 AppDelegate 中处理的「应用激活 / 打开 URL / Universal Link」回调，
///   按相同的调用顺序与参数转给 `SouvlakiaSubordinationWaving`，不改变原有业务语义。
/// - 窗口就绪后回填给 AppDelegate（`attachSceneWindow`），
///   让原本依赖 `window` 的业务逻辑继续可用。
@objc class SceneDelegate: FlutterSceneDelegate {

    /// Scene 连接（含冷启动）
    override func scene(_ scene: UIScene,
                        willConnectTo session: UISceneSession,
                        options connectionOptions: UIScene.ConnectionOptions) {
        // 先交给 Flutter 完成引擎 / 插件的 Scene 生命周期接入
        super.scene(scene, willConnectTo: session, options: connectionOptions)

        // 窗口就绪后回填给 AppDelegate，补做原本在 didFinishLaunching 中依赖 window 的初始化
        attachWindowIfNeeded()

        // 冷启动携带的 URL / Universal Link，等价于 AppDelegate 中对应的打开回调
        for context in connectionOptions.urlContexts {
            handleOpenURL(context.url)
        }
        for activity in connectionOptions.userActivities {
            handleContinueUserActivity(activity)
        }
    }

    // MARK: - 打开 URL

    override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        // 保持与 AppDelegate.application(_:open:options:) 一致的调用顺序：
        // 先处理业务逻辑，再交给 Flutter / 插件
        for context in URLContexts {
            handleOpenURL(context.url)
        }

        super.scene(scene, openURLContexts: URLContexts)
    }

    // MARK: - Universal Links / Deep Links

    override func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        // 保持与 AppDelegate.application(_:continue:restorationHandler:) 一致的调用顺序
        handleContinueUserActivity(userActivity)

        super.scene(scene, continue: userActivity)
    }

    // MARK: - 应用激活

    override func sceneDidBecomeActive(_ scene: UIScene) {
        // 保持与 AppDelegate.applicationDidBecomeActive(_:) 一致的调用顺序
        SouvlakiaSubordinationWaving.lenneselfGetoutCornhusk()

        super.sceneDidBecomeActive(scene)

        // 兜底：若 willConnect 阶段窗口尚未就绪，此处在激活时再补一次
        attachWindowIfNeeded()
    }

    // MARK: - 私有

    private func handleOpenURL(_ url: URL) {
        SouvlakiaSubordinationWaving.stanchSympathizeOrnithosisHypsometry(url)
    }

    private func handleContinueUserActivity(_ userActivity: NSUserActivity) {
        SouvlakiaSubordinationWaving.pressureFieldwormwoodHemlock(userActivity)
    }

    private func attachWindowIfNeeded() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        appDelegate.attachSceneWindow(window)
    }
}
