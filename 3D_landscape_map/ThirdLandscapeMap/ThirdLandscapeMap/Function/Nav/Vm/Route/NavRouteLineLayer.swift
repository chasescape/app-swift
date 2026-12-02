//
//  NavRouteLineLayer.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/5/26.
//

import Foundation
import AMapNaviKit

// MARK: - 配置结构

/// 路线图层样式配置
/// 用于自定义路线图层的显示样式
struct NavRouteLineLayerStyleConfiguration {
    /// 线条宽度
    let lineWidth: CGFloat
    
    /// 线条颜色数组（可选，如果提供则使用颜色而非纹理）
    let lineColors: [UIColor]?
    
    /// 默认配置
    static let `default` = NavRouteLineLayerStyleConfiguration(
        lineWidth: 20,
        lineColors: nil
    )
}

// MARK: - 路线图层类

/// 导航路线图层
/// 用于在地图上显示导航路线，支持选中/未选中状态切换和自定义样式
class NavRouteLineLayer: MAMultiPolyline {
    
    // MARK: - 属性
    
    /// 路线方案ID
    var routePlanId: Int = 0
    
    /// 是否选中该路线方案
    var isSelectedPlan: Bool = false {
        didSet {
            updateSelectionState()
        }
    }
    
    /// 线条颜色数组（可选，如果提供则使用颜色而非纹理）
    var lineColors: [UIColor] = []
    
    /// 线条宽度
    var lineWidth: CGFloat = 0 {
        didSet {
            updateLineWidth()
        }
    }
    
    /// 选中状态的纹理图片数组
    var selectedPlanTextures: [UIImage] = [] {
        didSet {
            updateTexturesIfNeeded()
        }
    }
    
    /// 未选中状态的纹理图片数组
    var unselectedPlanTextures: [UIImage] = [] {
        didSet {
            updateTexturesIfNeeded()
        }
    }
    
    /// 样式配置
    private var styleConfiguration: NavRouteLineLayerStyleConfiguration
    
    // MARK: - 初始化
    
    /// 初始化路线图层
    /// - Parameters:
    ///   - coordinates: 坐标点数组（可修改）
    ///   - count: 坐标点数量
    ///   - drawStyleIndexes: 分段索引数组
    ///   - configuration: 样式配置，默认使用默认配置
    convenience init?(
        coordinates: inout [CLLocationCoordinate2D],
        count: UInt,
        drawStyleIndexes: [NSNumber],
        configuration: NavRouteLineLayerStyleConfiguration = .default
    ) {
        // 使用父类的类方法创建实例
        // 注意：MAMultiPolyline 是 Objective-C 类，Swift 会自动桥接其类方法
        // 但由于我们不能直接转换类型，我们需要通过其他方式
        // 为了保持兼容性，我们使用 unsafeBitCast 或直接调用父类初始化
        // 实际上，由于 Objective-C 桥接，我们可以直接使用父类的初始化器
        
        // 先调用基础初始化
        self.init()
        
        // 使用父类的方法设置坐标和索引
        // 注意：由于 MAMultiPolyline 有 setPolylineWithCoordinates 方法，我们可以使用它
        guard setPolylineWithCoordinates(&coordinates, count: count, drawStyleIndexes: drawStyleIndexes) else {
            return nil
        }
        
        // 设置配置
        self.styleConfiguration = configuration
        applyConfiguration(configuration)
    }
    
    /// 从坐标和分段索引初始化（兼容现有代码）
    /// - Parameters:
    ///   - coordinates: 坐标点数组（可修改）
    ///   - count: 坐标点数量
    ///   - drawStyleIndexes: 分段索引数组
    convenience init?(
        coordinates: inout [CLLocationCoordinate2D],
        count: UInt,
        drawStyleIndexes: [NSNumber]
    ) {
        self.init(coordinates: &coordinates, count: count, drawStyleIndexes: drawStyleIndexes, configuration: .default)
    }
    
    /// 基础初始化方法
    /// 注意：由于 MAMultiPolyline 是 Objective-C 类，Swift 会自动桥接其初始化方法
    override init() {
        self.styleConfiguration = .default
        super.init()
    }
    
    // MARK: - 配置方法
    
    /// 更新样式配置
    /// - Parameter configuration: 新的样式配置
    func updateStyleConfiguration(_ configuration: NavRouteLineLayerStyleConfiguration) {
        self.styleConfiguration = configuration
        applyConfiguration(configuration)
    }
    
    /// 应用配置
    /// - Parameter configuration: 样式配置
    private func applyConfiguration(_ configuration: NavRouteLineLayerStyleConfiguration) {
        self.lineWidth = configuration.lineWidth
        if let colors = configuration.lineColors {
            self.lineColors = colors
        }
    }
    
    // MARK: - 便捷方法
    
    /// 设置路线方案信息
    /// - Parameters:
    ///   - planId: 路线方案ID
    ///   - isSelected: 是否选中
    func setRoutePlan(planId: Int, isSelected: Bool) {
        self.routePlanId = planId
        self.isSelectedPlan = isSelected
    }
    
    /// 设置纹理图片
    /// - Parameters:
    ///   - selectedTextures: 选中状态的纹理图片数组
    ///   - unselectedTextures: 未选中状态的纹理图片数组
    func setTextures(selectedTextures: [UIImage], unselectedTextures: [UIImage]) {
        self.selectedPlanTextures = selectedTextures
        self.unselectedPlanTextures = unselectedTextures
    }
    
    /// 设置线条样式
    /// - Parameters:
    ///   - width: 线条宽度
    ///   - colors: 线条颜色数组（可选）
    func setLineStyle(width: CGFloat, colors: [UIColor]? = nil) {
        self.lineWidth = width
        if let colors = colors {
            self.lineColors = colors
        }
    }
    
    /// 获取当前使用的纹理图片数组
    /// - Returns: 根据选中状态返回对应的纹理图片数组
    func getCurrentTextures() -> [UIImage] {
        return isSelectedPlan ? selectedPlanTextures : unselectedPlanTextures
    }
    
    /// 切换选中状态
    /// - Parameter animated: 是否使用动画（预留，当前版本不实现动画）
    func toggleSelection(animated: Bool = false) {
        isSelectedPlan.toggle()
    }
    
    // MARK: - 私有方法
    
    /// 更新选中状态（当 isSelectedPlan 改变时调用）
    private func updateSelectionState() {
        // 可以在这里添加状态变化时的额外逻辑
        // 例如：通知代理、更新渲染等
    }
    
    /// 更新线条宽度（当 lineWidth 改变时调用）
    private func updateLineWidth() {
        // 可以在这里添加宽度变化时的额外逻辑
    }
    
    /// 更新纹理（当纹理数组改变时调用）
    private func updateTexturesIfNeeded() {
        // 可以在这里添加纹理变化时的额外逻辑
    }
}

// MARK: - 向后兼容性扩展

extension NavRouteLineLayer {
    /// 向后兼容：路线方案ID（已重命名为 routePlanId）
    @available(*, deprecated, renamed: "routePlanId", message: "请使用 routePlanId 属性")
    var planId: Int {
        get { routePlanId }
        set { routePlanId = newValue }
    }
    
    /// 向后兼容：是否选中方案（已重命名为 isSelectedPlan）
    @available(*, deprecated, renamed: "isSelectedPlan", message: "请使用 isSelectedPlan 属性")
    var isSelPlan: Bool {
        get { isSelectedPlan }
        set { isSelectedPlan = newValue }
    }
    
    /// 向后兼容：线条宽度（已重命名为 lineWidth）
    @available(*, deprecated, renamed: "lineWidth", message: "请使用 lineWidth 属性")
    var lineW: CGFloat {
        get { lineWidth }
        set { lineWidth = newValue }
    }
    
    /// 向后兼容：选中状态纹理（已重命名为 selectedPlanTextures）
    @available(*, deprecated, renamed: "selectedPlanTextures", message: "请使用 selectedPlanTextures 属性")
    var planSelImages: [UIImage] {
        get { selectedPlanTextures }
        set { selectedPlanTextures = newValue }
    }
    
    /// 向后兼容：未选中状态纹理（已重命名为 planUnselImages）
    @available(*, deprecated, renamed: "unselectedPlanTextures", message: "请使用 unselectedPlanTextures 属性")
    var planUnselImages: [UIImage] {
        get { unselectedPlanTextures }
        set { unselectedPlanTextures = newValue }
    }
}
