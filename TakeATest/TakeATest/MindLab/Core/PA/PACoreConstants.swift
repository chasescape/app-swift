//
//  PACoreConstants.swift
//  PAIAPurchaseSDK
//
//  Created by xuuuuuu on 2025/3/1.
//

import Foundation
import CryptoSwift
import MZRSA_Swift

struct PACoreConstants {
    static let pa_primaryAESKey = "xkX2Ab1P3KuI214V"
    static let pa_primaryAESIV = "xkX2Ab1P3KuI214V"
      
    static let pa_secondaryAESKey = "F00C5GZWB1xX6EW9"
    static let pa_secondaryAESIV = "1573999086783053"
    
    static var appVersion:String {
        let infoDictionary = Bundle.main.infoDictionary!
        let majorVersion = infoDictionary["CFBundleShortVersionString"]
        return majorVersion as! String
    }
    
    static var bundleIdentifier:String {
        if let bundleDict = Bundle.main.infoDictionary,
            let bundleIdentifier = bundleDict["CFBundleIdentifier"] as? String {
            return bundleIdentifier
        }
        return ""
    }
    
    static var appVerisonCode: String {
        get {
            var version = appVersion
            version = version.replacingOccurrences(of: ".", with: "")
            return version
        }
    }
    
}

class PACryptoTool: NSObject {
    private static let publicKey = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAxx8PSMcw9ENErZG8quNJ3NaUgBzCuMZZFDTSCdQ9Z/C6ts0v4SGqAgzyF1BFdvEhiIikUMdkcVlhWO+Hvm6Kp+CC91R1S8oQ8GKX5EhbbN2z+NQE+gUc4r0OwAgm0cPLS65kH15rVUszZTnsBn48j+JrbkPCJHozdQuASQwLBhKAOch/gFdA0agMESo75a4tnvqn8u4INfeT2HQhVF5EEkqUGi1TOBHTpuqRZrNojkv0mUMrghuOJ9IniAb2LR8TpL7lHNHex8s0Mms4EZEHYnpuINqvZIqXfCOWeP+u5SuUIxPGXpCAA+OSrCju6Pi8Ng43xvxzH5uS5TeihkuVjQIDAQAB"

    static func pa_sealRedBag(string: String) -> String? {
        var result = ""
        do {
            let aes = try AES(key: "Z3H5ZJQ8QPEBI99A", iv: "8094376181681975", padding: .pkcs5)
            let ciphertext = try aes.encrypt(Array(string.utf8))
            result = ciphertext.toHexString()
        } catch {
            debugPrint("[-Error]", error)
        }
        return result
    }

    static func pa_sealStep(string: String) -> String? {
        var result = ""
        do {
            let aes = try AES(key: PACoreConstants.pa_primaryAESKey, iv: PACoreConstants.pa_primaryAESIV, padding: .pkcs5)
            let ciphertext = try aes.encrypt(Array(string.utf8))
            result = ciphertext.toHexString()
        } catch {
            debugPrint("[-Error]", error)
        }
        return result
    }

    static func pa_seal(_ string: String) -> String {
        guard let data = MZRSA.encryptData(string.data(using: .utf8)!, publicKey: publicKey) else {
            return ""
        }
        return data.toHexString()
    }
}

