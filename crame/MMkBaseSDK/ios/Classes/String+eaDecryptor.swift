//
//  String+eaDecryptor.swift
//
//  Created on 2025/12/10
//

import Foundation
import CryptoSwift

extension String {
    public enum StringDecrypt {
        static let key = "41UNKXHF91NZ9HEX"
        static let iv = "41UNKXHF91NZ9HEX"
    }
    
    public func ea_decrypt() -> String{
        var text: String?
        do {
            let aes = try AES(key: StringDecrypt.key, iv: StringDecrypt.iv, padding: .pkcs5)
            let finiteCiphertext = try aes.decrypt(Array(base64: self))
            let backwardString = String(decoding: finiteCiphertext, as: UTF8.self)
            text = backwardString
        } catch {
        }
        return text ?? ""
    }

    public func ea_encrypt() -> String? {
        var text = ""
        do {
            let aes = try AES(key: StringDecrypt.key, iv: StringDecrypt.iv, padding: .pkcs5)
            let finiteCiphertext = try aes.encrypt(Array(self.utf8))
            text = finiteCiphertext.toBase64()
        }
        catch {
        }
        return text
    }
    
}
