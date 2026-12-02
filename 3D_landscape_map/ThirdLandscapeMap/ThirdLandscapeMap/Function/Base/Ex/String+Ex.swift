//
//  String+Ex.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/9/26.
//

import Foundation
import CryptoSwift

extension String{
    func isImageURL() -> Bool {
        let imageExtensions = ["jpg", "jpeg", "png", "gif", "bmp", "webp", "tiff", "svg"]
        
        guard let url = URL(string: self) else {
            return false
        }
        
        // 获取路径扩展名并转换为小写
        let pathExtension = url.pathExtension.lowercased()
        return imageExtensions.contains(pathExtension)
    }
}

extension String {
    struct StringDecrypt {
        static let key = "rQQbLLlfr244L81O"
        static let iv = "rQQbLLlfr244L81O"
    }
    
    func dm_decrypt() -> String{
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

    func dm_encrypt() -> String? {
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

extension String {
    struct ZFStringDecrypt {
        static let key = "VpxKQ7GV9cXcWze7"
        static let iv = "VpxKQ7GV9cXcWze7"
    }
    
    func zf_decrypt() -> String{
        var text: String?
        do {
            let aes = try AES(key: ZFStringDecrypt.key, iv: ZFStringDecrypt.iv, padding: .pkcs5)
            let finiteCiphertext = try aes.decrypt(Array(base64: self))
            let backwardString = String(decoding: finiteCiphertext, as: UTF8.self)
            text = backwardString
        } catch {
        }
        return text ?? ""
    }

    func zf_encrypt() -> String? {
        var text = ""
        do {
            let aes = try AES(key: ZFStringDecrypt.key, iv: ZFStringDecrypt.iv, padding: .pkcs5)
            let finiteCiphertext = try aes.encrypt(Array(self.utf8))
            text = finiteCiphertext.toBase64()
        }
        catch {
        }
        return text
    }
    
}
