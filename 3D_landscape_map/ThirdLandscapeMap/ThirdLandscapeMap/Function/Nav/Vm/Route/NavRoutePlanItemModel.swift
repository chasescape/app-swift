//
//  NavRoutePlanModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/5/26.
//

import Foundation

// MARK: - 格式化配置

/// 路线方案格式化配置
/// 用于自定义时间和距离的显示格式
struct NavRoutePlanFormatConfiguration {
    /// 时间格式化选项
    struct TimeFormat {
        /// 小于1分钟时的显示文本
        let lessThanOneMinuteText: String
        /// 分钟单位文本
        let minuteUnit: String
        /// 小时单位文本
        let hourUnit: String
        
        static let `default` = TimeFormat(
            lessThanOneMinuteText: "< 1分钟",
            minuteUnit: "分钟",
            hourUnit: "小时"
        )
    }
    
    /// 距离格式化选项
    struct DistanceFormat {
        /// 米单位文本
        let meterUnit: String
        /// 公里单位文本
        let kilometerUnit: String
        /// 小于1公里时显示米数的阈值
        let meterThreshold: Int
        /// 精确显示的小数位数阈值（米）
        let precisionThreshold: Int
        
        static let `default` = DistanceFormat(
            meterUnit: "米",
            kilometerUnit: "公里",
            meterThreshold: 1000,
            precisionThreshold: 100
        )
    }
    
    /// 时间格式化选项
    let timeFormat: TimeFormat
    /// 距离格式化选项
    let distanceFormat: DistanceFormat
    
    /// 默认配置
    static let `default` = NavRoutePlanFormatConfiguration(
        timeFormat: .default,
        distanceFormat: .default
    )
}

// MARK: - 路线方案模型

/// 导航路线方案数据模型
/// 用于存储和展示单个路线方案的详细信息
class NavRoutePlanItemModel {
    
    // MARK: - 属性
    
    /// 路线方案ID
    let routePlanId: Int
    
    /// 路线方案名称
    let routePlanName: String
    
    /// 路线预计时间（秒）
    let estimatedDurationSeconds: Int
    
    /// 路线距离（米）
    let routeDistanceMeters: Int
    
    /// 路线红绿灯数量
    let trafficLightCount: Int
    
    var isSelcted: Bool = false
    
    /// 格式化配置
    private var formatConfiguration: NavRoutePlanFormatConfiguration
    
    // MARK: - 初始化
    
    /// 初始化路线方案模型
    /// - Parameters:
    ///   - routePlanId: 路线方案ID
    ///   - routePlanName: 路线方案名称
    ///   - estimatedDurationSeconds: 预计时间（秒）
    ///   - routeDistanceMeters: 路线距离（米）
    ///   - trafficLightCount: 红绿灯数量
    ///   - formatConfiguration: 格式化配置，默认使用默认配置
    init(
        routePlanId: Int,
        routePlanName: String,
        estimatedDurationSeconds: Int,
        routeDistanceMeters: Int,
        trafficLightCount: Int,
        formatConfiguration: NavRoutePlanFormatConfiguration = .default
    ) {
        self.routePlanId = routePlanId
        self.routePlanName = routePlanName
        self.estimatedDurationSeconds = estimatedDurationSeconds
        self.routeDistanceMeters = routeDistanceMeters
        self.trafficLightCount = trafficLightCount
        self.formatConfiguration = formatConfiguration
    }
    
    // MARK: - 格式化属性
    
    /// 格式化后的时间字符串
    /// 例如："30分钟"、"1小时30分钟"、"< 1分钟"
    var formattedDurationString: String {
        return formatDuration(seconds: estimatedDurationSeconds)
    }
    
    /// 格式化后的距离字符串
    /// 例如："500米"、"2.5公里"、"10公里"
    var formattedDistanceString: String {
        return formatDistance(meters: routeDistanceMeters)
    }
    
    // MARK: - 格式化方法
    
    /// 格式化时间
    /// - Parameter seconds: 时间（秒）
    /// - Returns: 格式化后的时间字符串
    func formatDuration(seconds: Int) -> String {
        guard seconds >= 0 else {
            TLLog("⚠️ [路线方案] 格式化时间失败 | 方案ID: \(routePlanId) | 无效时间: \(seconds)秒")
            return ""
        }
        
        let timeFormat = formatConfiguration.timeFormat
        
        // 小于1分钟的情况
        guard seconds >= 60 else {
            return timeFormat.lessThanOneMinuteText
        }
        
        let totalMinutes = seconds / 60
        
        // 小于1小时的情况
        if totalMinutes < 60 {
            return "\(totalMinutes)\(timeFormat.minuteUnit)"
        }
        
        // 1小时及以上的情况
        let hours = totalMinutes / 60
        let remainingMinutes = totalMinutes % 60
        
        if remainingMinutes == 0 {
            return "\(hours)\(timeFormat.hourUnit)"
        } else {
            return "\(hours)\(timeFormat.hourUnit)\(remainingMinutes)\(timeFormat.minuteUnit)"
        }
    }
    
    /// 格式化距离
    /// - Parameter meters: 距离（米）
    /// - Returns: 格式化后的距离字符串
    func formatDistance(meters: Int) -> String {
        guard meters >= 0 else {
            TLLog("⚠️ [路线方案] 格式化距离失败 | 方案ID: \(routePlanId) | 无效距离: \(meters)米")
            return ""
        }
        
        let distanceFormat = formatConfiguration.distanceFormat
        
        // 小于1公里显示米数
        guard meters >= distanceFormat.meterThreshold else {
            return "\(meters)\(distanceFormat.meterUnit)"
        }
        
        let distanceInKilometers = Double(meters) / Double(distanceFormat.meterThreshold)
        let remainderMeters = meters % distanceFormat.meterThreshold
        
        // 根据余数决定显示精度
        if remainderMeters < distanceFormat.precisionThreshold {
            return String(format: "%.0f\(distanceFormat.kilometerUnit)", distanceInKilometers)
        } else {
            let adjustedDistance = distanceInKilometers - 0.5
            return String(format: "%.1f\(distanceFormat.kilometerUnit)", adjustedDistance)
        }
    }
    
    // MARK: - 配置方法
    
    /// 更新格式化配置
    /// - Parameter configuration: 新的格式化配置
    func updateFormatConfiguration(_ configuration: NavRoutePlanFormatConfiguration) {
        self.formatConfiguration = configuration
    }
    
    // MARK: - 便捷方法
    
    /// 获取路线方案的完整描述
    /// - Returns: 包含时间、距离和红绿灯数量的描述字符串
    func getFullDescription() -> String {
        return "\(formattedDurationString) | \(formattedDistanceString) | \(trafficLightCount)个红绿灯"
    }
    
    /// 获取路线方案的简要描述
    /// - Returns: 仅包含时间和距离的描述字符串
    func getBriefDescription() -> String {
        return "\(formattedDurationString) | \(formattedDistanceString)"
    }
    
    /// 比较两个路线方案的时间
    /// - Parameter other: 另一个路线方案
    /// - Returns: 比较结果（-1: 当前方案时间更短，0: 相等，1: 当前方案时间更长）
    func compareDuration(with other: NavRoutePlanItemModel) -> Int {
        if estimatedDurationSeconds < other.estimatedDurationSeconds {
            return -1
        } else if estimatedDurationSeconds > other.estimatedDurationSeconds {
            return 1
        } else {
            return 0
        }
    }
    
    /// 比较两个路线方案的距离
    /// - Parameter other: 另一个路线方案
    /// - Returns: 比较结果（-1: 当前方案距离更短，0: 相等，1: 当前方案距离更长）
    func compareDistance(with other: NavRoutePlanItemModel) -> Int {
        if routeDistanceMeters < other.routeDistanceMeters {
            return -1
        } else if routeDistanceMeters > other.routeDistanceMeters {
            return 1
        } else {
            return 0
        }
    }
    
    /// 检查路线方案是否有效
    /// - Returns: 如果时间、距离和红绿灯数量都有效则返回true
    func isValid() -> Bool {
        return estimatedDurationSeconds >= 0 &&
               routeDistanceMeters >= 0 &&
               trafficLightCount >= 0
    }
}

// MARK: - 向后兼容性扩展

extension NavRoutePlanItemModel {
    /// 向后兼容：路线方案ID（已重命名为 routePlanId）
    @available(*, deprecated, renamed: "routePlanId", message: "请使用 routePlanId 属性")
    var planId: Int {
        return routePlanId
    }
    
    /// 向后兼容：路线方案名称（已重命名为 routePlanName）
    @available(*, deprecated, renamed: "routePlanName", message: "请使用 routePlanName 属性")
    var planName: String {
        return routePlanName
    }
    
    /// 向后兼容：预计时间（已重命名为 estimatedDurationSeconds）
    @available(*, deprecated, renamed: "estimatedDurationSeconds", message: "请使用 estimatedDurationSeconds 属性")
    var planTimeSeconds: Int {
        return estimatedDurationSeconds
    }
    
    /// 向后兼容：路线距离（已重命名为 routeDistanceMeters）
    @available(*, deprecated, renamed: "routeDistanceMeters", message: "请使用 routeDistanceMeters 属性")
    var planDistanceMeters: Int {
        return routeDistanceMeters
    }
    
    /// 向后兼容：红绿灯数量（已重命名为 trafficLightCount）
    @available(*, deprecated, renamed: "trafficLightCount", message: "请使用 trafficLightCount 属性")
    var planTrafficLights: Int {
        return trafficLightCount
    }
    
    /// 向后兼容：格式化时间字符串（已重命名为 formattedDurationString）
    @available(*, deprecated, renamed: "formattedDurationString", message: "请使用 formattedDurationString 属性")
    var durationFormatStr: String {
        return formattedDurationString
    }
    
    /// 向后兼容：格式化距离字符串（已重命名为 formattedDistanceString）
    @available(*, deprecated, renamed: "formattedDistanceString", message: "请使用 formattedDistanceString 属性")
    var distanceFormatStr: String {
        return formattedDistanceString
    }
    
    /// 向后兼容：初始化方法（已重命名参数）
    @available(*, deprecated, renamed: "init(routePlanId:routePlanName:estimatedDurationSeconds:routeDistanceMeters:trafficLightCount:formatConfiguration:)", message: "请使用新的初始化方法")
    convenience init(
        planId: Int,
        planName: String,
        planTimeSeconds: Int,
        planDistanceMeters: Int,
        planTrafficLights: Int
    ) {
        self.init(
            routePlanId: planId,
            routePlanName: planName,
            estimatedDurationSeconds: planTimeSeconds,
            routeDistanceMeters: planDistanceMeters,
            trafficLightCount: planTrafficLights,
            formatConfiguration: .default
        )
    }
}
