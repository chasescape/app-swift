import UIKit
import BUAdSDK

class PAGMManager: NSObject {
    static let shared = PAGMManager()

    public var configuration:PAGMConfiguration?


    public var eventHandler:((PAGMEvent,[String:Any])->Void)?

    public func start(with params:PAGMConfiguration?, completion:((Bool,Error?)->Void)?){
        guard let params = params else {
            return
        }
        self.configuration = params

        let configuration = BUAdSDKConfiguration()
        configuration.appID = params.applicationID
        configuration.debugLog = 1

        configuration.useMediation = true

        BUAdSDKManager.start(asyncCompletionHandler: { value, error in

            completion?(value,error)

        })
    }
}
