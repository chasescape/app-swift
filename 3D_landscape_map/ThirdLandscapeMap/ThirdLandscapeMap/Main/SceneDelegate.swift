//
//  SceneDelegate.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/29/25.
//

import UIKit
import AMapNaviKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private var isShowHome = false
    private var hasCallStartLaunchProcess = false

#if DEBUG
    private lazy var debugEntryTapGesture: UITapGestureRecognizer = {
        let tap = UITapGestureRecognizer(target: self, action: #selector(showDebugPanel))
        tap.numberOfTouchesRequired = 4
        tap.numberOfTapsRequired = 1
        tap.cancelsTouchesInView = false
        return tap
    }()
#endif

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        SDKCore.shared.sceneWillConnect(scene, willConnectTo: session, options: connectionOptions)
        guard let windowScene = (scene as? UIWindowScene) else { return }
        startShowLaunch(windowScene)
    }
    
    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        SDKCore.shared.sceneUserActivity(scene, continue: userActivity)
    }
    
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        SDKCore.shared.sceneOpenURLContexts(scene, openURLContexts: URLContexts)
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        if let windowScene = scene as? UIWindowScene{
            startHandleLaunchProcess(windowScene)
        }
    }
}

extension SceneDelegate{
    func startHandleLaunchProcess(_ scene: UIWindowScene){
        guard !hasCallStartLaunchProcess else { return }
        hasCallStartLaunchProcess = true
        Task{
            await SDKCore.shared.launch()
            await fetchOther()
            await MainActor.run {
                if MemberManager.shared.isMember{
                    startShowHome(scene)
                }else{
                    startShowMemberPage(scene)
                }
            }
        }
    }
    
    func startShowLaunch(_ scene: UIWindowScene) {
        let window = UIWindow(windowScene: scene)
        let splashVC = UIViewController()
        let imageView = UIImageView(image: UIImage(named: "shanshui_launch"))
        imageView.contentMode = .scaleToFill
        imageView.frame = splashVC.view.bounds
        imageView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        splashVC.view.addSubview(imageView)
        window.rootViewController = splashVC
        window.backgroundColor = .white
        window.makeKeyAndVisible()
        self.window = window
#if DEBUG
        window.addGestureRecognizer(debugEntryTapGesture)
#endif
        AnalyticsManager.track { builder in
            builder.withActivityTitle(/*启动流程*/"hAI7UpMnqRP9dPiOmizoZw==".dm_decrypt())
            builder.withActivityStatus(/*启动页展示*/"4PT/ZlpyRZ8CrL9OsitxVA==".dm_decrypt())
        }
    }
    
    func startShowHome(_ scene: UIWindowScene) {
        guard !isShowHome else { return }
        isShowHome = true
        
        AMapServices.shared().apiKey = Constant.amapSecretKey
        MAMapView.updatePrivacyAgree(.didAgree)
        MAMapView.updatePrivacyShow(.didShow, privacyInfo: .didContain)
        
        let homeVc = HomeViewController()
        let nav = BaseNavigationController(rootViewController: homeVc)
        let tpWindow = UIWindow(windowScene: scene)
        tpWindow.rootViewController = nav
        tpWindow.backgroundColor = .white
        tpWindow.makeKeyAndVisible()
#if DEBUG
        tpWindow.addGestureRecognizer(debugEntryTapGesture)
#endif
        DispatchQueue.main.asyncAfter(deadline: .now()+0.5) {
            self.window = tpWindow
        }
    }
    
    //返回是否展示订阅页（不受 reviewStatus 约束）
    @MainActor
    func startShowPreguide(_ scene: UIWindowScene) async -> Bool{
        if BaseConfig.getSubGuideHaveShow(){
            return true
        }
        
        let preVc = GuideViewController()
        let nav = BaseNavigationController(rootViewController: preVc)
        let tpWindow = UIWindow(windowScene: scene)
        tpWindow.rootViewController = nav
        tpWindow.backgroundColor = .white
        tpWindow.makeKeyAndVisible()
#if DEBUG
        tpWindow.addGestureRecognizer(debugEntryTapGesture)
#endif
        self.window = tpWindow
        BaseConfig.cacheSubGuideHaveShow()
        
        return await withCheckedContinuation { continutation in
            preVc.onTapLastPage = {
                continutation.resume(returning: true)
            }
        }
    }
    
    func startShowMemberPage(_ scene: UIWindowScene){
        Task{
            let isShowSun = await startShowPreguide(scene)
            await MainActor.run {
                if isShowSun{
                    NotificationCenter.default.addObserver(forName: .memberClose, object: nil, queue: .main) { [weak self] _ in
                        self?.startShowHome(scene)
                    }
                    let isFirstLaunch = BaseConfig.getLaunchCount() <= 1
                    let memberVc = MemberViewController(viewModel: MemberViewModel(showFromType: isFirstLaunch ? .launchFirst : .launchNoFirst))
                    let nav = BaseNavigationController(rootViewController: memberVc)
                    let tpWindow = UIWindow(windowScene: scene)
                    tpWindow.rootViewController = nav
                    tpWindow.backgroundColor = .white
                    tpWindow.makeKeyAndVisible()
#if DEBUG
                    tpWindow.addGestureRecognizer(self.debugEntryTapGesture)
#endif
                    self.window = tpWindow
                }else{
                    self.startShowHome(scene)
                }
            }
        }
    }
    
    private func fetchOther() async{
        CityManager.shared.preloadData()
        return await withTaskGroup { task in
            task.addTask {
                let model = await SDKCoreService<NavMapKeyFromServerModel>.request(path: .requestPath(.tdtFetchCanUseMapKey), parameters: [:])
                await BaseConfig.cacheServerMapKey(model?.canUsedKey ?? "")
            }
            
            task.addTask {
                await RateHelper.shared.fetchConfig()
            }
            
            task.addTask {
                await ZKLimitHelper.shared.fetchConfig()
            }
            
            task.addTask {
                await ZKLimitHelper.shared.fetchZKLimitCount()
            }
        }
        
    }

#if DEBUG
    @objc private func showDebugPanel() {
        guard let root = window?.rootViewController else { return }
        let presenter = root.presentedViewController ?? root
        guard !(presenter.presentedViewController is DebugPanelViewController) else { return }

        let vc = DebugPanelViewController()
        vc.modalPresentationStyle = .pageSheet
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = false
        }
        presenter.present(vc, animated: true)
    }
#endif
}
