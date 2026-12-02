import Foundation
import UIKit
import BoardCoreKit

public class BoardNetWorkConfig {
    public static let shared = BoardNetWorkConfig()
    
    /// 请求域名 (通过 BoardManager 动态读取/更新)
    public var requestDomain: String {
        get {
            let domain = BoardManager.shared.getGateway()
            print("🌐 [BoardNetWorkConfig] 获取请求域名: \(domain)")
            return domain
        }
        set {
            BoardManager.shared.setGateway(newValue)
        }
    }
    
    /// 产品ID (通过 BoardManager 动态读取/更新)
    public var prdId: String {
        get {
            let prd = BoardManager.shared.getProductCode()
            print("📦 [BoardNetWorkConfig] 获取产品ID: \(prd)")
            return prd
        }
        set {
            BoardManager.shared.setProductCode(newValue)
        }
    }
    
    /// 渠道码
    public var channel: String = /* 61 */ "AhJIWQNC7hU127CMyIBSuQ==".qr_decrypt()
    
    /// 设备ID (通过 BoardManager 动态读取/更新)
    public var deviceId: String {
        get {
            let result = BoardManager.shared.getDeviceId()
            print("📱 [BoardNetWorkConfig] 获取设备ID: \(result)")
            return result
        }
        set {
            BoardManager.shared.setDeviceId(newValue)
        }
    }
    
    /// App Identifier
    public var appIdentifier: String = /* VeryFriendBoard */ "T3JyhdxkF2xGlYXn+bNaPg==".qr_decrypt()
    
    private init() {}
}
