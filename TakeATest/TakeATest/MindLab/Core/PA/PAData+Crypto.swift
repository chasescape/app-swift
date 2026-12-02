//
//  Data+Encryption.swift
//  Gromore-WebContainer
//
//  Created by xuuuuuu on 2025/8/18.
//  Converted to Swift
//

import Foundation
import CommonCrypto

// MARK: - Data Encryption Extension
extension Data {
    /// AES128 加/解密核心实现
    private func pa_aes128Transform(operation: CCOperation, withKey key: String, gIv iv: String) -> Data? {
        guard let keyData = key.data(using: .utf8),
              let ivData = iv.data(using: .utf8) else {
            return nil
        }
        
        let keySize = kCCKeySizeAES128
        let blockSize = kCCBlockSizeAES128
        var keyBytes = [UInt8](repeating: 0, count: keySize)
        keyData.copyBytes(to: &keyBytes, count: Swift.min(keyData.count, keySize))
        
        var ivBytes = [UInt8](repeating: 0, count: blockSize)
        ivData.copyBytes(to: &ivBytes, count: Swift.min(ivData.count, blockSize))
        
        let dataLength = self.count
        let bufferSize = dataLength + blockSize
        var buffer = [UInt8](repeating: 0, count: bufferSize)
        var numBytesCrypted: size_t = 0
        
        let cryptStatus = CCCrypt(
            operation,
            CCAlgorithm(kCCAlgorithmAES128),
            CCOptions(kCCOptionPKCS7Padding),
            keyBytes,
            keySize,
            ivBytes,
            self.withUnsafeBytes { $0.bindMemory(to: UInt8.self).baseAddress! },
            dataLength,
            &buffer,
            bufferSize,
            &numBytesCrypted
        )
        
        guard cryptStatus == kCCSuccess else {
            return nil
        }
        return Data(bytes: buffer, count: numBytesCrypted)
    }
    
    // MARK: - New naming
    func pa_aes128Seal(withKey key: String, gIv iv: String) -> Data? {
        pa_aes128Transform(operation: CCOperation(kCCEncrypt), withKey: key, gIv: iv)
    }
    
    func pa_aes128Open(withKey key: String, gIv iv: String) -> Data? {
        pa_aes128Transform(operation: CCOperation(kCCDecrypt), withKey: key, gIv: iv)
    }
}

// MARK: - Convenience Methods
extension Data {
    
    /// Convenience method to encrypt data with a key and IV, returning a base64 encoded string
    /// - Parameters:
    ///   - key: The encryption key
    ///   - iv: The initialization vector
    /// - Returns: Base64 encoded encrypted string, or nil if encryption fails
    func pa_aes128SealBase64(withKey key: String, gIv iv: String) -> String? {
        guard let encryptedData = pa_aes128Seal(withKey: key, gIv: iv) else {
            return nil
        }
        return encryptedData.base64EncodedString()
    }
    
    /// Convenience method to decrypt data from a base64 encoded string
    /// - Parameters:
    ///   - base64String: The base64 encoded encrypted string
    ///   - key: The decryption key
    ///   - iv: The initialization vector
    /// - Returns: The decrypted data, or nil if decryption fails
    static func pa_aes128OpenBase64(_ base64String: String, withKey key: String, gIv iv: String) -> Data? {
        guard let encryptedData = Data(base64Encoded: base64String) else {
            return nil
        }
        return encryptedData.pa_aes128Open(withKey: key, gIv: iv)
    }
}
