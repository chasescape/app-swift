//
//  PAAppLaunchCoordinator.swift
//  MindLab
//
//  Created by kkkkkramel on 2026/9/24.
//

import UIKit

final class PAAppLaunchCoordinator {

    private lazy var statusService = PAReStatusService()
    
    private let complete: () -> Void
    
    
    init(
        complete: @escaping () -> Void
    ) {
        
        self.complete = complete
    }
    
    func pa_start(
        launchOptions: [UIApplication.LaunchOptionsKey: Any]?,
        window: UIWindow?
    ) {
        PARuntimeContext.pa_appLaunchOptions = launchOptions
        PARuntimeContext.pa_appWindow = window

        window?.isUserInteractionEnabled = true

        pa_handleNetworkAvailable()
    }

    func pa_handleNetworkAvailable() {
        statusService.pa_requestReStatus {[weak self] status in
            guard let `self` = self else {
                self?.complete()
                return
            }
            if let status {
                PARuntimeContext.default().pa_isUnder = status == "true"
            }
            
            self.complete()
            
        }
    }
    
}
