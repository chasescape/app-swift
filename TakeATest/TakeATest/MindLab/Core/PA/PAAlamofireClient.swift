import Alamofire
import Foundation

protocol PARequestTransport {
    func pa_dispatch(
        _ request: PARequestPlan,
        completion: @escaping (AFDataResponse<String>) -> Void
    )
}

final class PAAlamofireClient: PARequestTransport {
    func pa_dispatch(
        _ request: PARequestPlan,
        completion: @escaping (AFDataResponse<String>) -> Void
    ) {
        AF.request(
            request.pa_endpointURL,
            method: request.pa_httpMethod,
            parameters: request.pa_payload,
            encoding: JSONEncoding.default,
            headers: request.pa_httpHeaders,
            requestModifier: { urlRequest in
                print(urlRequest.timeoutInterval)
            }
        )
        .responseString(encoding: .utf8, completionHandler: completion)
    }
}
