import CryptoSwift
import Foundation
import UIKit

protocol PAAuthorizationCiphering {
    func pa_seal(_ authorization: String) -> String?
}

final class PAAuthorizationCipher: PAAuthorizationCiphering {
    func pa_seal(_ authorization: String) -> String? {
        var result = ""
        do {
            let aes = try AES(
                key: PACoreConstants.pa_primaryAESKey,
                iv: PACoreConstants.pa_primaryAESKey,
                padding: .pkcs5
            )
            let ciphertext = try aes.encrypt(Array(authorization.utf8))
            result = ciphertext.toBase64()
        } catch {
            debugPrint("[-Error]", error)
        }
        return result
    }
}

protocol PAPayloadCiphering {
    func pa_seal(parameters: [String: Any]?) -> String
    func pa_serializeArray(_ array: [Any]) -> String
}

final class PAPayloadCipher: PAPayloadCiphering {
    func pa_seal(parameters: [String: Any]?) -> String {
        var base64 = ""
        if let parameters,
           let dictionary = parameters["data"] as? [String: Any] {
            if let jsonString = dictionary.pa_jsonText() {
                do {
                    let aes = try AES(
                        key: PACoreConstants.pa_secondaryAESKey,
                        iv: PACoreConstants.pa_secondaryAESIV,
                        padding: .pkcs5
                    )
                    let ciphertext = try aes.encrypt(Array(jsonString.utf8))
                    base64 = ciphertext.toBase64()
                } catch {
                    debugPrint("[-Error]", error)
                }
            }
        } else if let parameters,
                  let array = parameters["data"] as? [Any] {
            let jsonString = pa_serializeArray(array)
            do {
                let aes = try AES(
                    key: PACoreConstants.pa_secondaryAESKey,
                    iv: PACoreConstants.pa_secondaryAESIV,
                    padding: .pkcs5
                )
                let ciphertext = try aes.encrypt(Array(jsonString.utf8))
                base64 = ciphertext.toBase64()
            } catch {
                debugPrint("[-Error]", error)
            }
        }
        return base64
    }

    func pa_serializeArray(_ array: [Any]) -> String {
        print("array转为Json字符串")
        guard let jsonData = try? JSONSerialization.data(withJSONObject: array, options: []) else {
            return ""
        }
        return String(data: jsonData, encoding: .utf8) ?? ""
    }
}

protocol PARequestAuthenticating {
    func pa_createRequestData(base64Params: String, apiPath: String?) -> PARequestPayload
    func pa_signRequest(dataBase64: String?, timestamp: String?, uuid: String?) -> String
}

final class PARequestAuthenticator: PARequestAuthenticating {
    func pa_createRequestData(base64Params: String, apiPath: String?) -> PARequestPayload {
        assert(
            PAClientManager.default().params?.prdId != nil &&
                !PAClientManager.default().params!.prdId!.isEmpty,
            "[-Error] prdId is not allow nil"
        )
        assert(
            PAClientManager.default().params?.deviceId != nil &&
                !PAClientManager.default().params!.deviceId!.isEmpty,
            "[-Error] deviceId is not allow nil"
        )

        let milliStamp = Date().pa_millisecondText
        let currentUUID = UUID().uuidString.replacingOccurrences(of: "-", with: "")
        var parameters = pa_baseHeaderFields(
            milliStamp: milliStamp,
            currentUUID: currentUUID,
            apiPath: apiPath
        )

        var encodeString = ""
        encodeString += "prdId" + "=" + (PAClientManager.default().params?.prdId ?? "")
        encodeString += "&" + "deviceId" + "=" + (PAClientManager.default().params?.deviceId ?? "")
        encodeString += "&" + "timestamp" + "=" + milliStamp
        encodeString += "&" + "key" + "=" + PACoreConstants.pa_primaryAESKey
        parameters["signature"] = encodeString.pa_md5Digest(encodeString)

        let requestSign = pa_signRequest(
            dataBase64: base64Params,
            timestamp: milliStamp,
            uuid: currentUUID
        )

        var dataModel = PARequestPayload()
        dataModel.pa_millisecondText = milliStamp
        dataModel.pa_requestID = currentUUID
        dataModel.pa_headerJSON = parameters.pa_jsonText()
        dataModel.pa_encodedParameters = requestSign
        dataModel.pa_originalParameters = parameters
        return dataModel
    }

    func pa_signRequest(dataBase64: String?, timestamp: String?, uuid: String?) -> String {
        let result = dataBase64 ?? ""
        var encodeString = ""
        encodeString += "deviceId" + "=" + (PAClientManager.default().params?.deviceId ?? "")
        encodeString += "&" + "prdId" + "=" + (PAClientManager.default().params?.prdId ?? "")
        encodeString += "&" + "timestamp" + "=" + (timestamp ?? "")
        encodeString += "&" + "uuid" + "=" + (uuid ?? "")
        encodeString += "&" + "ver" + "=" + "1"
        encodeString += "&" + "data" + "=" + result

        var dataMD5 = ""
        do {
            let aes = try AES(
                key: PACoreConstants.pa_secondaryAESKey,
                iv: PACoreConstants.pa_secondaryAESIV,
                padding: .pkcs5
            )
            let ciphertext = try aes.encrypt(Array(encodeString.utf8))
            dataMD5 = ciphertext.md5().toHexString()
        } catch {
            debugPrint("[-Error]", error)
        }
        return dataMD5
    }

    private func pa_baseHeaderFields(
        milliStamp: String,
        currentUUID: String,
        apiPath: String?
    ) -> [String: Any] {
        var parameters = [String: Any]()
        parameters["cversionname"] = PACoreConstants.appVersion
        parameters["cversion"] = Int(PACoreConstants.appVerisonCode) ?? 201
        parameters["access_token"] = ""
        parameters["prdid"] = PAClientManager.default().params?.prdId ?? ""
        parameters["prdId"] = PAClientManager.default().params?.prdId ?? ""
        parameters["deviceId"] = PAClientManager.default().params?.deviceId ?? ""
        parameters["phoneid"] = PAClientManager.default().params?.deviceId ?? ""
        parameters["version"] = PACoreConstants.appVersion
        parameters["sysVersion"] = UIDevice.current.systemVersion
        parameters["phoneType"] = UIDevice().pa_deviceModel()
        parameters["brand"] = "iPhone"
        parameters["qaid"] = PAClientOptions().qaid ?? ""
        parameters["activityChannel"] = PAClientManager.default().params?.activityChannel ?? "61"
        parameters["currentChannel"] = PAClientManager.default().params?.currentChannel ?? "61"
        parameters["startFrom"] = "index"
        parameters["appVersionCode"] = pa_versionCode()
        parameters["versionCode"] = "201"
        parameters["platform"] = "ios"
        parameters["service"] = currentUUID
        parameters["timestamp"] = milliStamp
        parameters["appVersion"] = PACoreConstants.appVersion
        parameters["packageName"] = PACoreConstants.bundleIdentifier
        parameters["unimportantId"] = PAClientOptions().unimportantId
        if let apiPath {
            parameters["requestPath"] = apiPath
        }
        return parameters
    }

    private func pa_versionCode() -> String {
        let infoDictionary = Bundle.main.infoDictionary!
        let majorVersion = infoDictionary["CFBundleShortVersionString"] as! String
        return majorVersion.components(separatedBy: ".").joined()
    }
}
