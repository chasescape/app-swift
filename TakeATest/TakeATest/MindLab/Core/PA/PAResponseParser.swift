import Alamofire
import CryptoSwift
import Foundation

enum PAParsedResponse {
    case success(Any)
    case failure(code: Int?, message: String)
}

final class PAResponseParser {
    func pa_parse(_ response: AFDataResponse<String>) -> PAParsedResponse {
        switch response.result {
        case .success(let value):
            return pa_parseSuccess(value)
        case .failure(let error):
            let statusCode = response.response?.statusCode ?? 1000
            let message = "[-Error] \(statusCode), \(error.localizedDescription)"
            debugPrint(message)
            return .failure(code: statusCode, message: message)
        }
    }

    private func pa_parseSuccess(_ value: String) -> PAParsedResponse {
        let dictionary = value.pa_dictionaryFromJSON()
        let code = dictionary["code"] as? Int
        let message = dictionary["msg"] as? String ?? ""

        guard code == 0 else {
            return .failure(code: code, message: message)
        }

        if let dataString = dictionary["data"] as? String {
            guard let decryptedData = pa_unsealAESString(base64String: dataString) else {
                return .failure(code: code, message: "解密失败")
            }
            if decryptedData.hasPrefix("{") || decryptedData.hasSuffix("}") {
                return .success(decryptedData.pa_dictionaryFromJSON())
            }
            return .success(decryptedData)
        }

        if let dataDictionary = dictionary["data"] as? [String: Any] {
            return .success(["mainKey": dataDictionary])
        }
        return .success([:])
    }

    private func pa_unsealAESString(base64String: String) -> String? {
        do {
            let aes = try AES(
                key: PACoreConstants.pa_secondaryAESKey,
                iv: PACoreConstants.pa_secondaryAESIV,
                padding: .pkcs5
            )
            let ciphertext = try aes.decrypt(Array(base64: base64String))
            return String(decoding: ciphertext, as: UTF8.self)
        } catch {
            debugPrint("[-Error]", error)
            return nil
        }
    }
}
