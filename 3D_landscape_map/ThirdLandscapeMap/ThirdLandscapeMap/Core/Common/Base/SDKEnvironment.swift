//
//  SDKEnvironment.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation
import Alamofire
import CoreTelephony

/// SDK环境配置管理器
class SDKEnvironment {
    
    // MARK: - 加密配置
    
    /// AES加密密钥
    static var encryptionKey: String {
        return /*xkX2Ab1P3KuI214V*/"B0sZjxACBXtOSMWm06dgZAr0zSgKqHqHlHWHvFaQEjM=".dm_decrypt()
    }
    
    /// AES加密初始化向量
    static var encryptionIV: String {
        return /*xkX2Ab1P3KuI214V*/"B0sZjxACBXtOSMWm06dgZAr0zSgKqHqHlHWHvFaQEjM=".dm_decrypt()
    }
    
    /// 签名加密密钥
    static var signatureKey: String {
        return /*F00C5GZWB1xX6EW9*/"RlrSZ4/Q8MtMNeOs7cWvAfcgaRaBGjKX6/A3R/MPHp4=".dm_decrypt()
    }
    
    /// 签名加密初始化向量
    static var signatureIV: String {
        return /*1573999086783053*/"zaDsvsICJ8Ki5h+e3guCAe++2IHmkAtCHfZzBveoXYI=".dm_decrypt()
    }
    
    // MARK: - 设备信息
    
    /// 获取设备型号标识符
    static var deviceIdentifier: String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let mirror = Mirror(reflecting: systemInfo.machine)
        let identifier = mirror.children.reduce("") { result, element in
            guard let value = element.value as? Int8, value != 0 else { return result }
            return result + String(UnicodeScalar(UInt8(value)))
        }
        return identifier
    }
    
    /// 获取设备型号名称
    static var deviceModelName: String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let identifier = withUnsafePointer(to: &systemInfo.machine) { pointer in
            return String(cString: UnsafeRawPointer(pointer).assumingMemoryBound(to: CChar.self))
        }
        return identifier
    }
    
    // MARK: - 应用信息
    
    /// 应用版本号字符串（如：1.0.0）
    static var appVersion: String {
        let infoDict = Bundle.main.infoDictionary!
        let version = infoDict["CFBundleShortVersionString"] as! String
        return version
    }
    
    /// 应用版本代码（如：100）
    static var appVersionCode: String {
        let version = appVersion
        let code = version.replacingOccurrences(of: ".", with: "")
        return code
    }
    
    /// 应用构建号（如：9）
    static var appBuildNumber: String {
        return Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""
    }
    
    /// 应用包标识符
    static var bundleIdentifier: String {
        return Bundle.main.bundleIdentifier ?? ""
    }
    
    // MARK: - 广告追踪标识
    
    /// IDFA标识符
    static var advertisingIdentifier: String {
        return AttributionHelper.shared.advertisingId
    }
    
    /// 数盟标识符
    static var digitalUnionId: String {
        return AttributionHelper.shared.digitalUnionId
    }
    
    // MARK: - 用户偏好设置
    
    /// 是否已执行延迟
    static var hasExecutedDelay: Bool {
        set {
            var dict = (UserDefaults.standard.object(forKey: "sdk_delay_executed") as? [String: Bool]) ?? [:]
            dict[SDKCore.shared.uniqueDeviceId()] = newValue
            UserDefaults.standard.set(dict, forKey: "sdk_delay_executed")
        }
        get {
            let dict = (UserDefaults.standard.object(forKey: "sdk_delay_executed") as? [String: Bool]) ?? [:]
            return dict[SDKCore.shared.uniqueDeviceId()] ?? false
        }
    }
    
    // MARK: - 网络状态
    
    /// 获取网络类型名称
    static func currentNetworkType() -> String {
        let manager = NetworkReachabilityManager()
        let status = manager?.status
        
        switch status {
        case .notReachable:
            return "无网络"
        case .unknown:
            return "未知网络"
        case .reachable(.ethernetOrWiFi):
            return /*WiFi*/"DaXr4KXT7Zw9bkF7zMZmTQ==".dm_decrypt()
        case .reachable(.cellular):
            return detectCellularType()
        default:
            return "未知网络"
        }
    }
    
    /// 检测是否为WiFi网络
    static var isWiFiConnected: Bool {
        let manager = NetworkReachabilityManager()
        let status = manager?.status
        return status == .reachable(.ethernetOrWiFi)
    }
    
    // MARK: - 私有方法
    
    /// 检测蜂窝网络类型
    private static func detectCellularType() -> String {
        let networkInfo = CTTelephonyNetworkInfo()
        let radioType = networkInfo.serviceCurrentRadioAccessTechnology?.values.first ?? networkInfo.currentRadioAccessTechnology
        
        switch radioType {
        case CTRadioAccessTechnologyWCDMA, CTRadioAccessTechnologyHSDPA, CTRadioAccessTechnologyHSUPA,
             CTRadioAccessTechnologyCDMAEVDORev0, CTRadioAccessTechnologyCDMAEVDORevA,
             CTRadioAccessTechnologyCDMAEVDORevB, CTRadioAccessTechnologyeHRPD:
            return "3G"
        case CTRadioAccessTechnologyGPRS, CTRadioAccessTechnologyEdge, CTRadioAccessTechnologyCDMA1x:
            return "2G"
        case CTRadioAccessTechnologyNRNSA, CTRadioAccessTechnologyNR:
            return "5G"
        case CTRadioAccessTechnologyLTE:
            return "4G"
        default:
            return /*蜂窝网络*/"eGzg94QYrqGeD4tRmKapyA==".dm_decrypt()
        }
    }
}

