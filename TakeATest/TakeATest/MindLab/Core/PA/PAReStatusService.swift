//
//  XYReviewStatusService.swift
//  MindLab
//
//  Created by kkkkkramel on 2026/9/24.
//

import UIKit
import BDASignalSDK
import Alamofire

class PAReStatusService: NSObject {
    func pa_requestReStatus(completion: @escaping (String?) -> Void) {
        BDASignalManager.register(withOptionalData: [
            kBDADSignalSDKUserUniqueId: PAUserDefaultsStore.pa_deviceIdentifier
        ])
        BDASignalManager.didFinishLaunching(
            options: PARuntimeContext.pa_appLaunchOptions,
            connect: nil
        )

        PANetworkClient().pa_sendRequest(
            PACommonGateway.reviewEndpoint,
            method: .get,
            params: ["data": [:]],
            isHiddenPath: true
        ) { result in
            completion(result as? String)
        } failure: { _, _ in
        }
    }
}
