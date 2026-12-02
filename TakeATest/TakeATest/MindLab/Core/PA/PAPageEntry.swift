//
//  PAPageEntry.swift
//  MindLab
//
//  Created by kkkkkramel on 2026/9/24.
//

import UIKit

class PAPageEntry: NSObject {
    private var launchCompletion: (() -> Void)?

    private var gdtBootstrapper:PAGDTBootstrapper {
        return PAGDTBootstrapper()
    }


    private lazy var launchCoordinator = PAAppLaunchCoordinator { [weak self] in
        guard let `self` = self else {
            return
        }

        appLaunchCoordinator()
    }

    private let splashCoordinator = PASplashCoordinator()

    private static var manager = PAPageEntry()

    public class func `default`() -> PAPageEntry {
        PAPageEntry.manager
    }

    func pa_homeDidAppear(_ viewController: UIViewController) {
        splashCoordinator.pa_homeDidAppear(viewController)
    }

    func pa_homeWillDisappear(_ viewController: UIViewController) {
        splashCoordinator.pa_homeWillDisappear(viewController)
    }






    public func begin(with launchOptions: [UIApplication.LaunchOptionsKey: Any]?, window: UIWindow?, completion: @escaping () -> Void){
        launchCompletion = completion

        launchCoordinator.pa_start(launchOptions: launchOptions, window: window)
    }

    private func appLaunchCoordinator(){

        //广点通-->归因-->
        gdtBootstrapper.pa_requestConfiguration {[weak self] sourceId, secret in
            guard let `self` = self else {
                return
            }

            self.gdtBootstrapper.pa_start(sourceId: sourceId, secret: secret)

            let group = DispatchGroup()
            group.enter()
            PAClientManager.default().pa_loadAttribution {
                //事件
                PABuryEventManager.shared.pa_beginHeartbeat()
                PABuryReporter.pa_register()
                group.leave()
            }

            group.enter()
            self.pa_registerGM {
                group.leave()
            }

            group.notify(queue: .main) { [weak self] in
                self?.splashCoordinator.pa_startColdSplash { [weak self] in
                    guard let self = self else { return }
                    let completion = self.launchCompletion
                    self.launchCompletion = nil
                    completion?()
                    self.pa_registerGT()
                }
            }
        }
    }
}
extension PAPageEntry {
    //GM
    private func pa_registerGM(complete:(()->Void)?){

        let configs = PAGMConfiguration()
        configs.deviceID = PAClientManager.default().params?.deviceId
        configs.productID = PAClientManager.default().params?.prdId
        configs.applicationID = PAConfiguration.gmid
        configs.placementNames = PAConfiguration.gmADMap

        PAGMManager.shared.eventHandler = {
            PABuryEventManager.shared.pa_recordPoint(name: $0.trackingName, params: $1)
        }

        PAGMManager.shared.start(with: configs) { res, err in
            DispatchQueue.main.async {
                complete?()
            }
        }
    }
    
    //个推
    private func pa_registerGT() {
        PAPushService.shared.start(launchOptions: PARuntimeContext.pa_appLaunchOptions)
    }
}


