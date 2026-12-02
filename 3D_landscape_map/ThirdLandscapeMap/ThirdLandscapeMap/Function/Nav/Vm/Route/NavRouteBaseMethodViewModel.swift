//
//  NavRouteBaseMethodViewModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/5/26.
//

import Foundation
import AMapNaviKit

// MARK: - 协议定义

/// 路线渲染配置提供者协议
/// 允许子类自定义渲染参数
protocol NavRouteRenderConfigProvider {
    /// 获取选中状态的路线纹理图片名称
    var selectedTextureImageName: String { get }
    
    /// 获取未选中状态的路线纹理图片名称
    var unselectedTextureImageName: String { get }
    
    /// 获取路线宽度
    var routeLineWidth: CGFloat { get }
}

// MARK: - 配置结构

/// 路线渲染配置
/// 用于自定义路线渲染参数
struct NavRouteRenderConfiguration {
    /// 选中状态的路线纹理图片名称
    let selectedTextureImageName: String
    
    /// 未选中状态的路线纹理图片名称
    let unselectedTextureImageName: String
    
    /// 路线宽度
    let lineWidth: CGFloat
    
    /// 默认配置（蓝色路线）
    static let `default` = NavRouteRenderConfiguration(
        selectedTextureImageName: "nav_route_blue",
        unselectedTextureImageName: "nav_route_unblue",
        lineWidth: 20
    )
}

// MARK: - 基类实现

/// 骑行和步行路线规划基类
/// 提供骑行和步行导航的路线渲染功能，支持自定义渲染配置
class NavRouteBaseMethodViewModel: NavRouteBaseViewModel {
    
    // MARK: - 属性
    
    /// 路线渲染配置
    private var renderConfiguration: NavRouteRenderConfiguration
    
    // MARK: - 初始化
    
    override init(mapView: MAMapView?, from: LocationInformationModel, to: LocationInformationModel) {
        self.renderConfiguration = .default
        super.init(mapView: mapView, from: from, to: to)
        updateConfigurationFromProvider()
    }
    
    // MARK: - 配置方法
    
    /// 更新渲染配置
    /// - Parameter configuration: 新的渲染配置
    func updateRenderConfiguration(_ configuration: NavRouteRenderConfiguration) {
        self.renderConfiguration = configuration
    }
    
    /// 从协议提供者更新配置（如果当前实例实现了协议）
    private func updateConfigurationFromProvider() {
        if let provider = self as? NavRouteRenderConfigProvider {
            self.renderConfiguration = NavRouteRenderConfiguration(
                selectedTextureImageName: provider.selectedTextureImageName,
                unselectedTextureImageName: provider.unselectedTextureImageName,
                lineWidth: provider.routeLineWidth
            )
        }
    }
    
    // MARK: - 公开方法
    
    /// 渲染路线到地图
    /// - Parameters:
    ///   - routeId: 路线ID
    ///   - coordinates: 路线坐标点数组
    ///   - mapView: 目标地图视图
    /// - Returns: 是否渲染成功
    @discardableResult
    func renderRoute(withId routeId: Int, coordinates: [AMapNaviPoint], on mapView: MAMapView) -> Bool {
        // 参数验证
        guard validateRouteParameters(routeId: routeId, coordinates: coordinates) else {
            logRouteRenderFailure(routeId: routeId, coordinatesCount: coordinates.count, reason: "参数验证失败")
            return false
        }
        
        // 构建渲染数据
        guard let renderData = buildRouteRenderData(from: coordinates) else {
            logRouteRenderFailure(routeId: routeId, coordinatesCount: coordinates.count, reason: "渲染数据构建失败")
            return false
        }
        
        // 创建路线覆盖层
        guard let overlay = createRouteOverlay(routeId: routeId, renderData: renderData) else {
            logRouteOverlayCreationFailure(routeId: routeId, coordinatesCount: coordinates.count)
            return false
        }
        
        // 添加到地图
        mapView.add(overlay, level: .aboveLabels)
        logRouteRenderSuccess(routeId: routeId, coordinatesCount: coordinates.count, pathLength: renderData.pathLength)
        
        return true
    }
    
    // MARK: - 私有方法
    
    /// 验证路线参数
    /// - Parameters:
    ///   - routeId: 路线ID
    ///   - coordinates: 坐标点数组
    /// - Returns: 是否有效
    private func validateRouteParameters(routeId: Int, coordinates: [AMapNaviPoint]) -> Bool {
        return routeId >= 0 && !coordinates.isEmpty
    }
    
    /// 构建路线渲染数据
    /// - Parameter coordinates: 路线坐标点数组
    /// - Returns: 渲染数据，如果失败返回nil
    private func buildRouteRenderData(from coordinates: [AMapNaviPoint]) -> RouteRenderData? {
        guard !coordinates.isEmpty else { return nil }
        
        // 计算路径总长度
        let pathLength = calculateRoutePathLength(coordinates: coordinates)
        
        // 加载纹理图片
        guard let selectedTexture = UIImage(named: renderConfiguration.selectedTextureImageName),
              let unselectedTexture = UIImage(named: renderConfiguration.unselectedTextureImageName) else {
            TLLog("⚠️ [路线渲染] 纹理图片加载失败：选中[\(renderConfiguration.selectedTextureImageName)] 未选中[\(renderConfiguration.unselectedTextureImageName)]")
            return nil
        }
        
        return RouteRenderData(
            coordinates: coordinates,
            segmentIndexes: [NSNumber(value: coordinates.count - 1)],
            selectedTextures: [selectedTexture],
            unselectedTextures: [unselectedTexture],
            pathLength: pathLength
        )
    }
    
    /// 计算路线路径长度
    /// - Parameter coordinates: 坐标点数组
    /// - Returns: 路径长度（米）
    private func calculateRoutePathLength(coordinates: [AMapNaviPoint]) -> Int {
        guard coordinates.count > 1 else { return 0 }
        
        return coordinates.enumerated().dropFirst().reduce(0) { total, item in
            let distance = calculateDistance(from: coordinates[item.offset - 1], to: item.element)
            return total + Int(distance)
        }
    }
    
    /// 创建路线覆盖层
    /// - Parameters:
    ///   - routeId: 路线ID
    ///   - renderData: 渲染数据
    /// - Returns: 路线覆盖层，如果创建失败返回nil
    private func createRouteOverlay(routeId: Int, renderData: RouteRenderData) -> NavRouteLineLayer? {
        // 转换坐标格式
        var clCoordinates = renderData.coordinates.map { point in
            CLLocationCoordinate2D(
                latitude: CLLocationDegrees(point.latitude),
                longitude: CLLocationDegrees(point.longitude)
            )
        }
        
        // 创建覆盖层
        guard let overlay = NavRouteLineLayer(
            coordinates: &clCoordinates,
            count: UInt(clCoordinates.count),
            drawStyleIndexes: renderData.segmentIndexes
        ) else {
            return nil
        }
        
        // 配置覆盖层属性
        overlay.routePlanId = routeId
        overlay.isSelectedPlan = false
        overlay.lineWidth = renderConfiguration.lineWidth
        overlay.selectedPlanTextures = renderData.selectedTextures
        overlay.unselectedPlanTextures = renderData.unselectedTextures
        
        return overlay
    }
    
    // MARK: - 日志方法
    
    /// 记录路线渲染失败日志
    /// - Parameters:
    ///   - routeId: 路线ID
    ///   - coordinatesCount: 坐标点数量
    ///   - reason: 失败原因
    private func logRouteRenderFailure(routeId: Int, coordinatesCount: Int, reason: String) {
        TLLog("❌ [路线渲染] 渲染失败 | 路线ID: \(routeId) | 坐标点数: \(coordinatesCount) | 原因: \(reason)")
    }
    
    /// 记录路线覆盖层创建失败日志
    /// - Parameters:
    ///   - routeId: 路线ID
    ///   - coordinatesCount: 坐标点数量
    private func logRouteOverlayCreationFailure(routeId: Int, coordinatesCount: Int) {
        TLLog("❌ [路线渲染] 覆盖层创建失败 | 路线ID: \(routeId) | 坐标点数: \(coordinatesCount)")
    }
    
    /// 记录路线渲染成功日志
    /// - Parameters:
    ///   - routeId: 路线ID
    ///   - coordinatesCount: 坐标点数量
    ///   - pathLength: 路径长度（米）
    private func logRouteRenderSuccess(routeId: Int, coordinatesCount: Int, pathLength: Int) {
        TLLog("✅ [路线渲染] 渲染成功 | 路线ID: \(routeId) | 坐标点数: \(coordinatesCount) | 路径长度: \(pathLength)米")
    }
    
    // MARK: - 数据结构
    
    /// 路线渲染数据
    /// 包含渲染路线所需的所有数据
    private struct RouteRenderData {
        /// 路线坐标点
        let coordinates: [AMapNaviPoint]
        
        /// 分段索引
        let segmentIndexes: [NSNumber]
        
        /// 选中状态的纹理图片数组
        let selectedTextures: [UIImage]
        
        /// 未选中状态的纹理图片数组
        let unselectedTextures: [UIImage]
        
        /// 路径长度（米）
        let pathLength: Int
    }
}
