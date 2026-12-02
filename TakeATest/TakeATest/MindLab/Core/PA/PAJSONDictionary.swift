//
//  PADictionary.swift
//  PAIAPurchaseSDK
//
//  Created by xuuuuuu on 2025/3/1.
//

import Foundation

extension Dictionary {
    func pa_jsonText(prettify: Bool = false) -> String? {
        guard JSONSerialization.isValidJSONObject(self) else { return nil }
        let options = (prettify == true) ? JSONSerialization.WritingOptions.prettyPrinted : JSONSerialization
            .WritingOptions()
        guard let jsonData = try? JSONSerialization.data(withJSONObject: self, options: options) else { return nil }
        return String(data: jsonData, encoding: .utf8)
    }
    
    static func pa_dictionaryFromJSON(json: String) -> Dictionary<String, Any>? {
        guard let data = json.data(using: String.Encoding.utf8, allowLossyConversion: true) else {
            return nil
        }
        return (try? JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions.mutableContainers)) as? Dictionary<String, Any>
    }
}

