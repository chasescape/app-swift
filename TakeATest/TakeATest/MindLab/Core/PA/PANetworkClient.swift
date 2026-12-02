import Foundation
import Alamofire

final class PARequestRegistry {
    static let shared = PARequestRegistry()

    private let pa_mutex = NSLock()
    private var pa_pendingRequests: [PANetworkClient] = []

    private init() {}

    var requests: [PANetworkClient] {
        get {
            pa_mutex.lock()
            defer { pa_mutex.unlock() }
            return pa_pendingRequests
        }
        set {
            pa_mutex.lock()
            pa_pendingRequests = newValue
            pa_mutex.unlock()
        }
    }

    func pa_hold(_ request: PANetworkClient) {
        pa_mutex.lock()
        pa_pendingRequests.append(request)
        pa_mutex.unlock()
    }

    func pa_drop(_ request: PANetworkClient) {
        pa_mutex.lock()
        if let index = pa_pendingRequests.firstIndex(of: request) {
            pa_pendingRequests.remove(at: index)
        }
        pa_mutex.unlock()
    }
}

class PANetworkClient:NSObject {
    static var requestList: [PANetworkClient] {
        get { PARequestRegistry.shared.requests }
        set { PARequestRegistry.shared.requests = newValue }
    }

    private let pa_requestComposer = PARequestComposer()
    private let pa_requestTransport: any PARequestTransport = PAAlamofireClient()

    func pa_sendRequest(_ api: String,
                 method:Alamofire.HTTPMethod = .post,
                 params:[String:Any]? = nil,
                 isHiddenPath:Bool = false,
                 isRequestApiEncode:Bool = true,
                success: @escaping ((Any) -> Void),
                 failure: ((Int?, String) -> Void)?) {
        let networkRequest = PARequestDescriptor(
            pa_endpoint: api,
            pa_httpMethod: method,
            pa_payload: params,
            pa_usesPrivatePath: isHiddenPath,
            pa_packsPayload: isRequestApiEncode
        )
        let url = pa_requestComposer.pa_composeURL(for: networkRequest)

        debugPrint("[-NetRequest] \(url)")

        PARequestRegistry.shared.pa_hold(self)

        let preparedRequest = pa_requestComposer.pa_stage(networkRequest, url: url)
        pa_requestTransport.pa_dispatch(preparedRequest) { [weak self] response in
            self?.pa_processResponse(response, success: success, failure: failure)
        }
    }
}

extension PANetworkClient {
    func pa_composeRequestURL(api: String, isHiddenPath: Bool) -> String {
        PAURLComposer().pa_compose(api: api, isHiddenPath: isHiddenPath)
    }

    func pa_composeParameters(method: Alamofire.HTTPMethod,
                            params: [String: Any]?,
                            isRequestApiEncode: Bool,
                            base64Params: String,
                            requestData: PARequestPayload) -> [String: Any]? {
        PAParameterComposer().pa_compose(
            method: method,
            params: params,
            isRequestApiEncode: isRequestApiEncode,
            base64Params: base64Params,
            requestData: requestData
        )
    }

    func pa_composeHeaders(requestData: PARequestPayload) -> HTTPHeaders {
        PAHeaderComposer().pa_compose(requestData: requestData)
    }

    /// 处理网络响应
    func pa_processResponse(_ response: AFDataResponse<String>,
                           success: @escaping ((Any) -> Void),
                           failure: ((Int?, String) -> Void)?) {
        let decodedResponse = PAResponseParser().pa_parse(response)
        switch decodedResponse {
        case .success(let value):
            DispatchQueue.main.async {
                success(value)
            }
        case .failure(let code, let message):
            DispatchQueue.main.async {
                failure?(code, message)
            }
        }

        PARequestRegistry.shared.pa_drop(self)
    }
}
