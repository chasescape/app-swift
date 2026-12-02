
import Foundation

final class PAGDTBootstrapper {
    func pa_requestConfiguration(completion: ((String?, String?) -> Void)?) {
        PANetworkClient().pa_sendRequest(
            PACommonGateway.gdtConfigs,
            params: ["data": [:]]
        ) { result in
            guard let result = result as? [String: Any] else {
                completion?(nil, nil)
                return
            }

            if let secret = result["secret"] as? String,
               let sourceId = result["sourceId"] as? String {
                completion?(sourceId, secret)
            } else {
                completion?(nil, nil)
            }
        } failure: { _, _ in
            completion?(nil, nil)
        }
    }

    func pa_start(sourceId: String?, secret: String?) {
        if sourceId?.isEmpty == false, secret?.isEmpty == false {
            GDTAction.`init`(sourceId, secretKey: secret)
            
            
            GDTAction.start()
            AppDelegate.pa_hasGdt = true
            GDTAction.logAction("START_APP", actionParam: [:])
            
            if let url = AppDelegate.pa_openAppUrl {
                GDTAction.logAction("START_APP", actionParam: ["open_url": url])
            }
        }
    }
}
