//
//  DebugSettingsManager.swift
//  ThirdLandscapeMap
//
//  Created by Debug Team on 1/13/26.
//

import Foundation
import UIKit

/// Debug设置管理器
/// 管理所有Debug相关的设置和状态
class DebugSettingsManager {
    
    // MARK: - Singleton
    
    static let shared = DebugSettingsManager()
    
    private init() {}
    
    // MARK: - 设备号管理
    
    /// 获取当前使用的设备号
    var currentDeviceId: String {
        return SDKCore.shared.uniqueDeviceId()
    }
    
    
    /// 获取原始设备号
    var originalDeviceId: String {
        return SDKCore.shared.originUniqueDeviceId()
    }
    
    /// 设置自定义设备号
    func setCustomDeviceId(_ deviceId: String) {
        SDKCore.shared.setUniqueDeviceId(deviceId.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    /// 写入新设备号并清理启动/引导缓存，需重启 App 后重新走登录与归因。
    func applyDeviceIdForRestart(_ deviceId: String) {
        setCustomDeviceId(deviceId)
        prepareRestartAfterDeviceIdChange()
    }

    /// 恢复原设备号并清理启动/引导缓存，需重启 App 后重新走登录与归因。
    func restoreOriginalDeviceIdForRestart() {
        restoreOriginalDeviceId()
        prepareRestartAfterDeviceIdChange()
    }

    /// 延迟冷启动，使登录与归因链路重新执行。
    func scheduleAppRestart(delay: TimeInterval = 1) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            exit(0)
        }
    }

    private func prepareRestartAfterDeviceIdChange() {
        resetFirstLaunchFlow()
        isMember = nil
    }
    
    /// 恢复原设备号
    func restoreOriginalDeviceId() {
        SDKCore.shared.removeCacheUniqueDeviceId()
    }
    
    // MARK: - IDFA管理
    
    /// 获取IDFA值
    var idfaValue: String {
        return SDKCore.shared.idfaValue()
    }
    
    /// 获取IDFV值
    var idfvValue: String {
        return UIDevice.current.identifierForVendor?.uuidString ?? "无法获取"
    }
    
    /// 获取数盟ID
    var digitalUnionId: String {
        return SDKCore.shared.digitalUnitId()
    }
    
    // MARK: - 首次启动流程
    
    /// 恢复首次启动流程
    func resetFirstLaunchFlow() {
        // 清除启动次数
        UserDefaults.standard.removeObject(forKey: "LaunchCount")
        
        // 清除引导页显示标记
        UserDefaults.standard.removeObject(forKey: "SubGuideHaveShow")
        
        // 清除好评引导显示标记
        UserDefaults.standard.removeObject(forKey: "RateGoodHaveShow")
        
        UserDefaults.standard.synchronize()
    }
    
    // MARK: - 归因信息
    
    /// 获取归因信息
    var attributionInfo: [String: Any] {
        let attribution = AttributionHelper.shared
        
        return [
            /*IDFA*/"UkIUUGJzdZF+a8I310qBJQ==".dm_decrypt(): attribution.advertisingId,
            "IDFA来源": attribution.idfaSource.description,
            /*数盟ID*/"joSUNyrZMlM2w2lWjQX48Q==".dm_decrypt(): attribution.digitalUnionId,
            /*ATT状态*/"PDh+aWExUJ6JIZoc95nxtQ==".dm_decrypt(): "",
            "城市": attribution.attributionData?.cityNameStr ?? /*未知*/"CDWMtd40ByvKhI6RGEEa3Q==".dm_decrypt(),
            "channel": attribution.attributionData?.activityChannel ?? 0,
            "isNature_Channel": attribution.attributionData?.isNaturalChannel ?? false,
            "is_new_user": attribution.loginData?.isNewUser ?? false,
            "user_id": attribution.loginData?.userId ?? 0
        ]
    }
    
    // MARK: - App过审状态
    
    /// 是否处于审核状态
    var isAppInReview: Bool {
        return SDKCore.shared.reviewStatus()
    }
    
    /// Bundle ID
    var bundleIdentifier: String {
        return Bundle.main.bundleIdentifier ?? /*未知*/"CDWMtd40ByvKhI6RGEEa3Q==".dm_decrypt()
    }
    
    /// 是否为发布版本
    var isReleaseVersion: Bool {
        return Debug.isRelease
    }
    
    // MARK: - 会员状态
    
    /// 是否为会员（Debug模拟）
    var isMember: Bool?{
        didSet{
            if isMember == true{
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd"
                expireDateStr = formatter.string(from: Date())
            }else{
                expireDateStr = nil
            }
        }
    }
    
    var expireDateStr: String?
    
    /// 设置为会员
    func setAsMember() {
        isMember = true
    }
    
    /// 取消会员状态
    func removeMemberStatus() {
        isMember = nil
    }
    
    // MARK: - 地图Key管理
    
    /// 是否模拟MapKey受限
    var shouldSimulateMapKeyLimit: Bool = false
    
    /// 获取当前使用的MapKey
    var currentMapKey: String {
        if let serverKey = BaseConfig.getServerMapKey(), !serverKey.isEmpty {
            return serverKey
        }
        return Constant.amapSecretKey
    }
    
    /// 当前Key是否来自服务器
    var isUsingServerMapKey: Bool {
        let key = BaseConfig.getServerMapKey()
        return key != nil && key?.isEmpty == false
    }
    
    /// 清除服务器MapKey
    func clearServerMapKey() {
        UserDefaults.standard.removeObject(forKey: "ServerMapKey")
        UserDefaults.standard.synchronize()
    }
    
    // MARK: - 导航模拟
    
    /// 是否模拟真实导航开发
    var shouldSimulateRealNavigation: Bool = false
    
    var zkLimitHadOpen: Bool?
    
    // MARK: - 好评引导
    
    /// 获取好评引导配置
    var ratingGuideConfig: [String: Any] {
        return [
            "已显示": BaseConfig.getRateGoodHaveShow(),
            "启动次数": BaseConfig.getLaunchCount()
        ]
    }
    
    /// 清除好评引导缓存
    func clearRatingGuideCache() {
        UserDefaults.standard.removeObject(forKey: "RateGoodHaveShow")
        UserDefaults.standard.synchronize()
    }
    
    // MARK: - 会员页 AB 样式

    enum ABVariant: String {
        case A, B
    }

    // MARK: - 挽留页
    
    /// 获取挽留页开关状态
    var retentionPageEnabled: Bool = false
    
    // MARK: - 辅助方法
    
    /// 导出所有Debug信息
    func exportAllDebugInfo() -> String {
        var info = "===== Debug信息导出 =====\n\n"
        
        info += "【设备信息】\n"
        info += "当前设备号: \(currentDeviceId)\n"
        info += "原始设备号: \(originalDeviceId)\n"
        info += "IDFA: \(idfaValue)\n"
        info += "IDFV: \(idfvValue)\n"
        info += "数盟ID: \(digitalUnionId)\n\n"
        
        info += "【App信息】\n"
        info += "Bundle ID: \(bundleIdentifier)\n"
        info += "版本号: \(SDKEnvironment.appVersion)\n"
        info += "Build: \(SDKEnvironment.appBuildNumber)\n"
        info += "是否发布版本: \(isReleaseVersion ? "是" : "否")\n\n"
        
        info += "【地图Key】\n"
        info += "当前MapKey: \(currentMapKey)\n"
        info += "是否服务器Key: \(isUsingServerMapKey ? "是" : "否")\n"
        info += "模拟Key受限: \(shouldSimulateMapKeyLimit ? "是" : "否")\n\n"
        
        info += "【会员状态】\n"
        info += "Debug会员: \(isMember ?? false ? "是" : "否")\n\n"
        
        info += "【其他配置】\n"
        info += "模拟真实导航: \(shouldSimulateRealNavigation ? "是" : "否")\n"
        info += "好评已显示: \(BaseConfig.getRateGoodHaveShow() ? "是" : "否")\n"
        info += "启动次数: \(BaseConfig.getLaunchCount())\n"
        info += "挽留页开关: \(retentionPageEnabled ? "开启" : /*关闭*/"4oDQMNbegtUDiXHAneTuyA==".zf_decrypt())\n"
        
        return info
    }
    
    /// 重置所有Debug设置
    func resetAllSettings() {
        isMember = false
        shouldSimulateMapKeyLimit = false
        shouldSimulateRealNavigation = false
        clearRatingGuideCache()
    }
}
