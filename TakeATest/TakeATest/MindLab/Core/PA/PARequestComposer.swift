import Alamofire
import Foundation

struct PARequestDescriptor {
    let pa_endpoint: String
    let pa_httpMethod: HTTPMethod
    let pa_payload: [String: Any]?
    let pa_usesPrivatePath: Bool
    let pa_packsPayload: Bool
}

struct PARequestPlan {
    let pa_endpointURL: String
    let pa_httpMethod: HTTPMethod
    let pa_payload: [String: Any]?
    let pa_httpHeaders: HTTPHeaders
}

final class PAURLComposer {
    func pa_compose(api: String, isHiddenPath: Bool) -> String {
        assert(
            !(PAClientManager.default().params?.requestDomin ?? "").isEmpty,
            "[-Error] requestDomin is not allow nil"
        )
        var url = PAClientManager.default().params?.requestDomin ?? ""
        if !isHiddenPath {
            url += api
        }
        return url
    }
}

final class PAParameterComposer {
    func pa_compose(
        method: HTTPMethod,
        params: [String: Any]?,
        isRequestApiEncode: Bool,
        base64Params: String,
        requestData: PARequestPayload
    ) -> [String: Any]? {
        if method == .get {
            return nil
        }

        if method == .post && isRequestApiEncode {
            return [
                "data": base64Params,
                "signature": requestData.pa_encodedParameters ?? "",
                "timestamp": requestData.pa_millisecondText ?? "",
                "uuid": requestData.pa_requestID ?? "",
                "ver": "1"
            ]
        }
        return params
    }
}

final class PAHeaderComposer {
    private let pa_authorizationCipher: any PAAuthorizationCiphering

    init(
        authorizationEncryptor: any PAAuthorizationCiphering = PAAuthorizationCipher()
    ) {
        pa_authorizationCipher = authorizationEncryptor
    }

    func pa_compose(requestData: PARequestPayload) -> HTTPHeaders {
        var headers: HTTPHeaders = [
            "content-type": "application/json",
            "type": "ios"
        ]

        if let authorization = requestData.pa_headerJSON {
            let bundleNames = PACoreConstants.bundleIdentifier.components(separatedBy: ".")
            var headerSuffix = PAConfiguration.productCode
            if bundleNames.count > 1 {
                headerSuffix = bundleNames[1]
            }
            headers["Tool-Auth-\(headerSuffix)"] = pa_authorizationCipher.pa_seal(authorization)
        }
        return headers
    }
}

final class PARequestComposer {
    private let pa_urlComposer: PAURLComposer
    private let pa_payloadCipher: any PAPayloadCiphering
    private let pa_authenticator: any PARequestAuthenticating
    private let pa_parameterComposer: PAParameterComposer
    private let pa_headerComposer: PAHeaderComposer

    init(
        urlBuilder: PAURLComposer = PAURLComposer(),
        payloadEncryptor: any PAPayloadCiphering = PAPayloadCipher(),
        requestSigner: any PARequestAuthenticating = PARequestAuthenticator(),
        parameterBuilder: PAParameterComposer = PAParameterComposer(),
        headerBuilder: PAHeaderComposer = PAHeaderComposer()
    ) {
        pa_urlComposer = urlBuilder
        pa_payloadCipher = payloadEncryptor
        pa_authenticator = requestSigner
        pa_parameterComposer = parameterBuilder
        pa_headerComposer = headerBuilder
    }

    func pa_composeURL(for request: PARequestDescriptor) -> String {
        pa_urlComposer.pa_compose(api: request.pa_endpoint, isHiddenPath: request.pa_usesPrivatePath)
    }

    func pa_stage(_ request: PARequestDescriptor, url: String) -> PARequestPlan {
        let base64Parameters = pa_payloadCipher.pa_seal(parameters: request.pa_payload)
        let requestData = pa_authenticator.pa_createRequestData(
            base64Params: base64Parameters,
            apiPath: request.pa_usesPrivatePath ? request.pa_endpoint : nil
        )
        let parameters = pa_parameterComposer.pa_compose(
            method: request.pa_httpMethod,
            params: request.pa_payload,
            isRequestApiEncode: request.pa_packsPayload,
            base64Params: base64Parameters,
            requestData: requestData
        )
        let headers = pa_headerComposer.pa_compose(requestData: requestData)

        return PARequestPlan(
            pa_endpointURL: url,
            pa_httpMethod: request.pa_httpMethod,
            pa_payload: parameters,
            pa_httpHeaders: headers
        )
    }
}
