import Foundation

class PAHeaderHelper: NSObject {
    static func pa_packParamsAsBase64(data: [String: Any]?) -> String {
        PAPayloadCipher().pa_seal(parameters: data)
    }
    
    static func pa_serializeArray(arrayData:[Any]) ->String{
        PAPayloadCipher().pa_serializeArray(arrayData)
    }

    static func pa_loadHeaderData(){
        let params = ["data" : [:]]
        let base64Params = PAHeaderHelper.pa_packParamsAsBase64(data: params)
        let requestData = PAHeaderHelper.pa_buildAuthorizationPayload(with: base64Params)
        
        var newParams = requestData.pa_originalParameters ?? [String:Any]()
        newParams["prdid"] = PAClientManager.default().params?.prdId ?? ""
    }

    static func pa_buildAuthorizationPayload(with base64Params: String, apiPath: String? = nil) -> PARequestPayload {
        PARequestAuthenticator().pa_createRequestData(base64Params: base64Params, apiPath: apiPath)
    }

    static func pa_signRequest(dataBase64: String?, timestamp: String?, uuid: String?) -> String {
        PARequestAuthenticator().pa_signRequest(
            dataBase64: dataBase64,
            timestamp: timestamp,
            uuid: uuid
        )
    }
}
