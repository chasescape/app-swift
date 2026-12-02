//
//  PAString.swift
//  PAIAPurchaseSDK
//
//  Created by xuuuuuu on 2025/3/1.
//

import Foundation
import CryptoSwift

extension String {
    func pa_md5Digest(_ string: String) -> String {
        var allowedQueryParamAndKey = NSCharacterSet.urlQueryAllowed
        allowedQueryParamAndKey.remove(charactersIn: "!*'\"();:@&=+$,/?%#[]% ")
        return (string.addingPercentEncoding(withAllowedCharacters: allowedQueryParamAndKey) ?? string).md5()
    }
    
    func pa_dictionaryFromJSON() -> NSDictionary {
        guard let jsonData = self.data(using: .utf8) else {
            return NSDictionary()
        }
        let dict = try? JSONSerialization.jsonObject(with: jsonData, options: .mutableContainers)
        if let dict1 = dict as? NSDictionary {
            return dict1
        }
        if let array = dict as? NSArray {
            let tem = NSDictionary(object: array, forKey: "mainKey" as NSCopying)
            return tem
        }
        return NSDictionary()
    }
}

extension String {
    func pa_aesData() -> String? {
        let data = self.data(using: String.Encoding(rawValue: NSUTF8StringEncoding))
        if let encryptedData = data?.pa_aes128Seal(withKey: PACoreConstants.pa_primaryAESKey, gIv: PACoreConstants.pa_primaryAESIV), let newData = PABase64Codec.pa_base64EncodeData(encryptedData) {
            return String.init(data: newData, encoding: String.Encoding(rawValue: NSUTF8StringEncoding))
        }
        return nil
    }
}
