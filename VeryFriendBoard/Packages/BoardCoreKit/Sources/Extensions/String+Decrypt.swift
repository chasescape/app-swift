import Foundation
import CommonCrypto

extension String {
    @_disfavoredOverload
    public func qr_decrypt() -> String {
        guard let data = Data(base64Encoded: self) else { return "" }
        let keyBytes = Array("13JKD6TPZIIAUJ2Z".utf8)
        let ivBytes = Array("13JKD6TPZIIAUJ2Z".utf8)

        let bufferSize = data.count + kCCBlockSizeAES128
        var buffer = Data(count: bufferSize)
        var numBytesDecrypted: size_t = 0

        let cryptStatus = buffer.withUnsafeMutableBytes { bufferBytes in
            data.withUnsafeBytes { dataBytes in
                CCCrypt(
                    CCOperation(kCCDecrypt),
                    CCAlgorithm(kCCAlgorithmAES),
                    CCOptions(kCCOptionPKCS7Padding),
                    keyBytes, keyBytes.count,
                    ivBytes,
                    dataBytes.baseAddress, data.count,
                    bufferBytes.baseAddress, bufferSize,
                    &numBytesDecrypted
                )
            }
        }

        if cryptStatus == kCCSuccess {
            buffer.removeSubrange(numBytesDecrypted..<buffer.count)
            return String(data: buffer, encoding: .utf8) ?? ""
        }
        return ""
    }

    @_disfavoredOverload
    public func qr_encrypt() -> String? {
        let keyBytes = Array("13JKD6TPZIIAUJ2Z".utf8)
        let ivBytes = Array("13JKD6TPZIIAUJ2Z".utf8)
        let data = Data(self.utf8)

        let bufferSize = data.count + kCCBlockSizeAES128
        var buffer = Data(count: bufferSize)
        var numBytesEncrypted: size_t = 0

        let cryptStatus = buffer.withUnsafeMutableBytes { bufferBytes in
            data.withUnsafeBytes { dataBytes in
                CCCrypt(
                    CCOperation(kCCEncrypt),
                    CCAlgorithm(kCCAlgorithmAES),
                    CCOptions(kCCOptionPKCS7Padding),
                    keyBytes, keyBytes.count,
                    ivBytes,
                    dataBytes.baseAddress, data.count,
                    bufferBytes.baseAddress, bufferSize,
                    &numBytesEncrypted
                )
            }
        }

        if cryptStatus == kCCSuccess {
            buffer.removeSubrange(numBytesEncrypted..<buffer.count)
            return buffer.base64EncodedString()
        }
        return nil
    }
}
