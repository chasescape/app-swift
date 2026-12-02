//
//  AnalyticsBuilder.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation

// MARK: - 事件参数协议

/// 事件参数构建协议
protocol EventParameterBuilder {
    /// 转换为参数字典
    var toDictionary: [String: Any] { get }
    
    /// 重置所有属性
    func clear()
}

// MARK: - 分析事件参数键

/// 分析事件参数键枚举
enum AnalyticsParameterKey: String {
    case activityState
    case activityName
    case objectString
    case resumeFromBackground
    case activityMoney
    case openEntrance
    case eventType
    
    var rawValue: String{
        switch self {
        case .activityState:
            return /*activity_state*/"w/BWzrMoE/ZvocIO1RQC+Q==".dm_decrypt()
        case .activityName:
            return /*activity_name*/"MGJC6reHIELgRTAdKyTBkA==".dm_decrypt()
        case .objectString:
            return /*object_string1*/"TRLWi7t5wdEKNj1siGEoyw==".dm_decrypt()
        case .resumeFromBackground:
            return /*$resume_from_background*/"b5PdNOA5n5ve6MP96CYzjTOob3+VQMD/RZnOMeolnkM=".dm_decrypt()
        case .activityMoney:
            return /*activity_money*/"az9IIW+V7XT/suwOD78kZw==".dm_decrypt()
        case .openEntrance:
            return /*open_entrance*/"AO7NbiHSbaZAO53YzJQauA==".dm_decrypt()
        case .eventType:
            return /*event_type*/"pv7ZEQTx+CbTiE8WdJq4kA==".dm_decrypt()
        }
    }
}

// MARK: - 分析事件构建器

/// 分析事件构建器
/// 用于构建分析事件的参数，支持链式调用
///
/// 使用示例：
/// ```swift
/// let builder = AnalyticsBuilder()
///     .withActivityStatus("active")
///     .withActivityTitle("购买商品")
///     .withActivityPrice("99.99")
/// ```
class AnalyticsBuilder: EventParameterBuilder {
    
    // MARK: - 私有属性
    
    /// 存储所有参数的字典
    private var parameters: [String: Any] = [:]
    
    // MARK: - 公开属性
    
    /// 活动状态
    var activityStatus: String {
        get { parameters[AnalyticsParameterKey.activityState.rawValue] as? String ?? "" }
        set { setParameter(newValue, forKey: .activityState) }
    }
    
    /// 活动名称
    var activityTitle: String {
        get { parameters[AnalyticsParameterKey.activityName.rawValue] as? String ?? "" }
        set { setParameter(newValue, forKey: .activityName) }
    }
    
    /// 对象标识
    var objectIdentifier: String {
        get { parameters[AnalyticsParameterKey.objectString.rawValue] as? String ?? "" }
        set { setParameter(newValue, forKey: .objectString) }
    }
    
    /// 活动金额
    var activityPrice: String {
        get { parameters[AnalyticsParameterKey.activityMoney.rawValue] as? String ?? "" }
        set { setParameter(newValue, forKey: .activityMoney) }
    }
    
    /// 入口标识
    var entryPoint: String {
        get { parameters[AnalyticsParameterKey.openEntrance.rawValue] as? String ?? "" }
        set { setParameter(newValue, forKey: .openEntrance) }
    }
    
    /// 事件分类
    var eventCategory: String {
        get { parameters[AnalyticsParameterKey.eventType.rawValue] as? String ?? "" }
        set { setParameter(newValue, forKey: .eventType) }
    }
    
    /// 是否从后台恢复
    var isBackgroundResume: Bool? {
        get { parameters[AnalyticsParameterKey.resumeFromBackground.rawValue] as? Bool }
        set { 
            if let value = newValue {
                parameters[AnalyticsParameterKey.resumeFromBackground.rawValue] = value
            } else {
                parameters.removeValue(forKey: AnalyticsParameterKey.resumeFromBackground.rawValue)
            }
        }
    }
    
    // MARK: - 计算属性
    
    /// 转换为参数字典
    var toDictionary: [String: Any] {
        return parameters
    }
    
    /// 是否为空（没有任何参数）
    var isEmpty: Bool {
        return parameters.isEmpty
    }
    
    /// 参数数量
    var count: Int {
        return parameters.count
    }
    
    // MARK: - 初始化
    
    /// 默认初始化
    init() {}
    
    /// 使用字典初始化
    /// - Parameter dictionary: 参数字典
    init(dictionary: [String: Any]) {
        self.parameters = dictionary
    }
    
    // MARK: - 链式调用方法
    
    /// 设置活动状态
    /// - Parameter status: 活动状态
    /// - Returns: 构建器实例
    @discardableResult
    func withActivityStatus(_ status: String) -> Self {
        activityStatus = status
        return self
    }
    
    /// 设置活动名称
    /// - Parameter title: 活动名称
    /// - Returns: 构建器实例
    @discardableResult
    func withActivityTitle(_ title: String) -> Self {
        activityTitle = title
        return self
    }
    
    /// 设置对象标识
    /// - Parameter identifier: 对象标识
    /// - Returns: 构建器实例
    @discardableResult
    func withObjectIdentifier(_ identifier: String) -> Self {
        objectIdentifier = identifier
        return self
    }
    
    /// 设置活动金额
    /// - Parameter price: 活动金额
    /// - Returns: 构建器实例
    @discardableResult
    func withActivityPrice(_ price: String) -> Self {
        activityPrice = price
        return self
    }
    
    /// 设置入口标识
    /// - Parameter entry: 入口标识
    /// - Returns: 构建器实例
    @discardableResult
    func withEntryPoint(_ entry: String) -> Self {
        entryPoint = entry
        return self
    }
    
    /// 设置事件分类
    /// - Parameter category: 事件分类
    /// - Returns: 构建器实例
    @discardableResult
    func withEventCategory(_ category: String) -> Self {
        eventCategory = category
        return self
    }
    
    /// 设置是否从后台恢复
    /// - Parameter isResume: 是否从后台恢复
    /// - Returns: 构建器实例
    @discardableResult
    func withBackgroundResume(_ isResume: Bool) -> Self {
        isBackgroundResume = isResume
        return self
    }
    
    /// 设置自定义参数
    /// - Parameter params: 自定义参数字典
    /// - Returns: 构建器实例
    @discardableResult
    func withCustomParams(_ params: [String: Any]) -> Self {
        parameters.merge(params) { _, new in new }
        return self
    }
    
    /// 设置单个自定义参数
    /// - Parameters:
    ///   - value: 参数值
    ///   - key: 参数键
    /// - Returns: 构建器实例
    @discardableResult
    func withCustomParam(_ value: Any, forKey key: String) -> Self {
        parameters[key] = value
        return self
    }
    
    /// 移除指定参数
    /// - Parameter key: 参数键
    /// - Returns: 构建器实例
    @discardableResult
    func removeParameter(forKey key: String) -> Self {
        parameters.removeValue(forKey: key)
        return self
    }
    
    /// 重置所有属性
    func clear() {
        parameters.removeAll()
    }
    
    // MARK: - 私有方法
    
    /// 设置参数
    /// - Parameters:
    ///   - value: 参数值
    ///   - key: 参数键
    private func setParameter(_ value: String, forKey key: AnalyticsParameterKey) {
        if value.isEmpty {
            parameters.removeValue(forKey: key.rawValue)
        } else {
            parameters[key.rawValue] = value
        }
    }
}

// MARK: - 行为事件参数键

/// 行为事件参数键枚举
enum BehaviorParameterKey: String {
    case content
    
    var rawValue: String{
        switch self {
        case .content:
            return /*content*/"gffQp8xI8naMksAGoAOqIQ==".dm_decrypt()
        }
    }
}

// MARK: - 行为事件构建器

/// 行为事件构建器
/// 用于构建行为事件的参数，支持链式调用
///
/// 使用示例：
/// ```swift
/// let builder = BehaviorBuilder()
///     .withContent("用户点击了按钮")
/// ```
class BehaviorBuilder: EventParameterBuilder {
    
    // MARK: - 私有属性
    
    /// 存储所有参数的字典
    private var parameters: [String: Any] = [:]
    
    // MARK: - 公开属性
    
    /// 内容文本
    var contentText: String {
        get { parameters[BehaviorParameterKey.content.rawValue] as? String ?? "" }
        set { setParameter(newValue, forKey: .content) }
    }
    
    // MARK: - 计算属性
    
    /// 转换为参数字典
    var toDictionary: [String: Any] {
        return parameters
    }
    
    /// 是否为空（没有任何参数）
    var isEmpty: Bool {
        return parameters.isEmpty
    }
    
    /// 参数数量
    var count: Int {
        return parameters.count
    }
    
    // MARK: - 初始化
    
    /// 默认初始化
    init() {}
    
    /// 使用字典初始化
    /// - Parameter dictionary: 参数字典
    init(dictionary: [String: Any]) {
        self.parameters = dictionary
    }
    
    // MARK: - 链式调用方法
    
    /// 设置内容文本
    /// - Parameter content: 内容文本
    /// - Returns: 构建器实例
    @discardableResult
    func withContent(_ content: String) -> Self {
        contentText = content
        return self
    }
    
    /// 设置自定义参数
    /// - Parameter params: 自定义参数字典
    /// - Returns: 构建器实例
    @discardableResult
    func withCustomParams(_ params: [String: Any]) -> Self {
        parameters.merge(params) { _, new in new }
        return self
    }
    
    /// 设置单个自定义参数
    /// - Parameters:
    ///   - value: 参数值
    ///   - key: 参数键
    /// - Returns: 构建器实例
    @discardableResult
    func withCustomParam(_ value: Any, forKey key: String) -> Self {
        parameters[key] = value
        return self
    }
    
    /// 移除指定参数
    /// - Parameter key: 参数键
    /// - Returns: 构建器实例
    @discardableResult
    func removeParameter(forKey key: String) -> Self {
        parameters.removeValue(forKey: key)
        return self
    }
    
    /// 重置所有属性
    func clear() {
        parameters.removeAll()
    }
    
    // MARK: - 私有方法
    
    /// 设置参数
    /// - Parameters:
    ///   - value: 参数值
    ///   - key: 参数键
    private func setParameter(_ value: String, forKey key: BehaviorParameterKey) {
        if value.isEmpty {
            parameters.removeValue(forKey: key.rawValue)
        } else {
            parameters[key.rawValue] = value
        }
    }
}

// MARK: - 便捷扩展

extension AnalyticsBuilder {
    
    /// 创建一个购买事件构建器
    /// - Parameters:
    ///   - productName: 商品名称
    ///   - price: 价格
    /// - Returns: 构建器实例
    static func forPurchase(productName: String, price: String) -> AnalyticsBuilder {
        return AnalyticsBuilder()
            .withActivityTitle(productName)
            .withActivityPrice(price)
            .withActivityStatus("purchase")
    }
    
    /// 创建一个页面浏览事件构建器
    /// - Parameter pageName: 页面名称
    /// - Returns: 构建器实例
    static func forPageView(pageName: String) -> AnalyticsBuilder {
        return AnalyticsBuilder()
            .withActivityTitle(pageName)
            .withActivityStatus("page_view")
    }
    
    /// 创建一个按钮点击事件构建器
    /// - Parameters:
    ///   - buttonName: 按钮名称
    ///   - entry: 入口标识
    /// - Returns: 构建器实例
    static func forButtonClick(buttonName: String, entry: String) -> AnalyticsBuilder {
        return AnalyticsBuilder()
            .withActivityTitle(buttonName)
            .withEntryPoint(entry)
            .withActivityStatus("button_click")
    }
}

extension BehaviorBuilder {
    
    /// 创建一个搜索行为构建器
    /// - Parameter searchText: 搜索文本
    /// - Returns: 构建器实例
    static func forSearch(searchText: String) -> BehaviorBuilder {
        return BehaviorBuilder()
            .withContent(searchText)
    }
}

// MARK: - 调试支持

extension AnalyticsBuilder: CustomStringConvertible {
    var description: String {
        return "AnalyticsBuilder(parameters: \(parameters))"
    }
}

extension BehaviorBuilder: CustomStringConvertible {
    var description: String {
        return "BehaviorBuilder(parameters: \(parameters))"
    }
}
