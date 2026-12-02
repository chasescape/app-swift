//
//  NavRouteBaseViewModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/5/26.
//

import Foundation
import AMapNaviKit

// MARK: - 结果类型

/// 路线规划结果
enum NavRoutePlanResult {
    /// 成功，包含路线方案列表
    case success([NavRoutePlanItemModel])
    /// 失败，包含错误信息
    case failure(Error?)
}

// MARK: - 错误类型

/// 路线规划错误类型
enum NavRoutePlanError: Error {
    /// 路线规划失败（路程遥远等）
    case routeCalculationFailed
    /// 其他错误
    case otherError(String)
    
    var localizedDescription: String {
        switch self {
        case .routeCalculationFailed:
            return /*该交通方式路程遥远，请切换其他交通方式出行*/"WBLYN/V9SWdwcNKxTVpGQ6aZauPXOnxMU9tusRVI6meYGjZZOTIcicUaUzI08elPb1aC6TjL161m988+/V7x8Q==".dm_decrypt()
        case .otherError(let message):
            return message.isEmpty ? /*路线规划失败，请切换起始位置重试*/"z6zqIF9Thurved/5zE0mjKqKMes3f0G8QLKGz5D7W2HcrL3YLKVtqd6UyRv30Sw2rtFA/4pr0C/3JmlhWHk99w==".dm_decrypt() : message
        }
    }
}

// MARK: - 配置结构

/// 路线标注配置
/// 用于自定义起点和终点的标注样式
struct NavRouteAnnotationConfiguration {
    /// 起点标题
    let originTitle: String
    /// 终点标题
    let destinationTitle: String
    
    /// 默认配置
    static let `default` = NavRouteAnnotationConfiguration(
        originTitle: /*起始点*/"WDKR4wlGzVm4Xu4Ysri4Sw==".dm_decrypt(),
        destinationTitle: /*目的地*/"HJTpUpm9H0TO4xLT6ixypw==".dm_decrypt()
    )
}

/// 路线选择配置
/// 用于自定义路线选择的渲染参数
struct NavRouteSelectionConfiguration {
    /// 渲染延迟时间（秒）
    let renderDelay: TimeInterval
    /// 是否使用动画
    let useAnimation: Bool
    
    /// 默认配置
    static let `default` = NavRouteSelectionConfiguration(
        renderDelay: 0.5,
        useAnimation: true
    )
}

// MARK: - 协议定义

/// 路线方案名称生成器协议
/// 允许自定义路线方案的命名规则
protocol NavRoutePlanNameGenerator {
    /// 生成路线方案名称
    /// - Parameters:
    ///   - route: 路线对象
    ///   - index: 路线索引
    ///   - bestMetrics: 最佳指标（时间、费用、距离、红绿灯数）
    /// - Returns: 方案名称
    func generatePlanName(
        for route: AMapNaviRoute,
        at index: Int,
        bestMetrics: RouteBestMetrics
    ) -> String
}

/// 路线最佳指标
struct RouteBestMetrics {
    let bestTime: Int
    let bestCost: Double
    let bestDistance: Int
    let bestTrafficLights: Int
}

// MARK: - 基类实现

/// 基础路线规划类
/// 提供路线规划的核心功能，包括标注管理、坐标计算、方案生成和路线选择
class NavRouteBaseViewModel: NSObject {
    
    // MARK: - 属性
    
    /// 起点位置信息
    var originLocation: LocationInformationModel
    
    /// 终点位置信息
    var destinationLocation: LocationInformationModel
    
    /// 地图视图（弱引用）
    weak var mapView: MAMapView?
    
    /// 路线规划回调
    var routePlanCallback: ((NavRoutePlanResult) -> Void)?
    
    /// 标注配置
    private var annotationConfiguration: NavRouteAnnotationConfiguration
    
    /// 路线选择配置
    private var selectionConfiguration: NavRouteSelectionConfiguration
    
    // MARK: - 初始化
    
    /// 初始化路线规划视图模型
    /// - Parameters:
    ///   - mapView: 地图视图
    ///   - from: 起点位置
    ///   - to: 终点位置
    init(mapView: MAMapView?, from: LocationInformationModel, to: LocationInformationModel) {
        self.mapView = mapView
        self.originLocation = from
        self.destinationLocation = to
        self.annotationConfiguration = .default
        self.selectionConfiguration = .default
        super.init()
    }
    
    // MARK: - 配置方法
    
    /// 更新标注配置
    /// - Parameter configuration: 新的标注配置
    func updateAnnotationConfiguration(_ configuration: NavRouteAnnotationConfiguration) {
        self.annotationConfiguration = configuration
    }
    
    /// 更新路线选择配置
    /// - Parameter configuration: 新的选择配置
    func updateSelectionConfiguration(_ configuration: NavRouteSelectionConfiguration) {
        self.selectionConfiguration = configuration
    }
    
    // MARK: - 位置更新方法
    
    /// 更新起点位置
    /// - Parameter location: 新的起点位置
    func updateOriginLocation(_ location: LocationInformationModel) {
        self.originLocation = location
    }
    
    /// 更新终点位置
    /// - Parameter location: 新的终点位置
    func updateDestinationLocation(_ location: LocationInformationModel) {
        self.destinationLocation = location
    }
    
    /// 更新地图视图
    /// - Parameter mapView: 新的地图视图
    func updateMapView(_ mapView: MAMapView) {
        self.mapView = mapView
    }
    
    // MARK: - 地图标注管理
    
    /// 添加路线标注（起点和终点）
    /// - Returns: 是否添加成功
    @discardableResult
    func addRouteAnnotations() -> Bool {
        guard let mapView = mapView else {
            logAnnotationOperationFailure(reason: "地图视图未初始化")
            return false
        }
        
        guard let originCoordinate = originLocation.coordinate,
              let destinationCoordinate = destinationLocation.coordinate else {
            logAnnotationOperationFailure(reason: "起点或终点坐标无效")
            return false
        }
        
        // 添加起点标注
        let originAnnotation = createOriginAnnotation(coordinate: originCoordinate)
        mapView.addAnnotation(originAnnotation)
        
        // 添加终点标注
        let destinationAnnotation = createDestinationAnnotation(coordinate: destinationCoordinate)
        mapView.addAnnotation(destinationAnnotation)
        
        // 设置地图中心点为起点
        mapView.centerCoordinate = originCoordinate
        
        logAnnotationsAdded(origin: originCoordinate, destination: destinationCoordinate)
        return true
    }
    
    /// 清除路线显示（标注和覆盖层）
    func clearRouteDisplay() {
        guard let mapView = mapView else {
            logClearOperationFailure(reason: "地图视图未初始化")
            return
        }
        
        let annotations = mapView.annotations.filter { $0 is NavRouteAnnotation }
        let overlays = mapView.overlays.filter { $0 is NavRouteLineLayer }
        
        mapView.removeAnnotations(annotations)
        mapView.removeOverlays(overlays)
        
        logRouteDisplayCleared(annotationsCount: annotations.count, overlaysCount: overlays.count)
    }
    
    // MARK: - 坐标计算工具
    
    /// 在两点之间插值计算中间点
    /// - Parameters:
    ///   - start: 起点
    ///   - end: 终点
    ///   - ratio: 插值比例（0.0-1.0）
    /// - Returns: 插值点，如果比例无效返回nil
    func interpolatePoint(from start: AMapNaviPoint, to end: AMapNaviPoint, ratio: Double) -> AMapNaviPoint? {
        guard ratio >= 0.0 && ratio <= 1.0 else {
            return nil
        }
        
        let startCoordinate = CLLocationCoordinate2D(
            latitude: CLLocationDegrees(start.latitude),
            longitude: CLLocationDegrees(start.longitude)
        )
        let endCoordinate = CLLocationCoordinate2D(
            latitude: CLLocationDegrees(end.latitude),
            longitude: CLLocationDegrees(end.longitude)
        )
        
        let startPoint = MAMapPointForCoordinate(startCoordinate)
        let endPoint = MAMapPointForCoordinate(endCoordinate)
        
        let deltaX = (endPoint.x - startPoint.x) * ratio
        let deltaY = (endPoint.y - startPoint.y) * ratio
        let resultPoint = MAMapPointMake(startPoint.x + deltaX, startPoint.y + deltaY)
        let resultCoordinate = MACoordinateForMapPoint(resultPoint)
        
        return AMapNaviPoint.location(
            withLatitude: CGFloat(resultCoordinate.latitude),
            longitude: CGFloat(resultCoordinate.longitude)
        )
    }
    
    /// 计算两点之间的距离
    /// - Parameters:
    ///   - start: 起点
    ///   - end: 终点
    /// - Returns: 距离（米）
    func calculateDistance(from start: AMapNaviPoint, to end: AMapNaviPoint) -> Double {
        let startCoordinate = CLLocationCoordinate2D(
            latitude: CLLocationDegrees(start.latitude),
            longitude: CLLocationDegrees(start.longitude)
        )
        let endCoordinate = CLLocationCoordinate2D(
            latitude: CLLocationDegrees(end.latitude),
            longitude: CLLocationDegrees(end.longitude)
        )
        
        let startPoint = MAMapPointForCoordinate(startCoordinate)
        let endPoint = MAMapPointForCoordinate(endCoordinate)
        
        return MAMetersBetweenMapPoints(startPoint, endPoint)
    }
    
    // MARK: - 路线方案生成
    
    /// 从路线字典生成路线方案列表
    /// - Parameter routes: 路线字典，key为路线ID，value为路线对象
    /// - Returns: 路线方案模型数组，如果失败返回nil
    func generateRoutePlans(from routes: [NSNumber: AMapNaviRoute]) -> [NavRoutePlanItemModel]? {
        guard !routes.isEmpty else {
            logRoutePlanGenerationFailure(reason: "路线字典为空")
            return nil
        }
        
        let routeList = Array(routes.values)
        let bestMetrics = calculateBestMetrics(from: routeList)
        
        let planNameGenerator: NavRoutePlanNameGenerator = (self as? NavRoutePlanNameGenerator) ?? DefaultRoutePlanNameGenerator()
        
        let plans = Array(routes.keys).enumerated().compactMap { index, routeId -> NavRoutePlanItemModel? in
            guard let route = routes[routeId] else { return nil }
            
            let planName = planNameGenerator.generatePlanName(
                for: route,
                at: index,
                bestMetrics: bestMetrics
            )
            
            return NavRoutePlanItemModel(routePlanId: routeId.intValue,
                                         routePlanName: planName,
                                         estimatedDurationSeconds: route.routeTime,
                                         routeDistanceMeters: route.routeLength,
                                         trafficLightCount:  route.routeTrafficLightCount)
        }
        
        guard !plans.isEmpty else {
            logRoutePlanGenerationFailure(reason: "无法生成有效的路线方案")
            return nil
        }
        
        logRoutePlansGenerated(count: plans.count)
        return plans
    }
    
    // MARK: - 路线选择管理
    
    /// 选择指定ID的路线
    /// - Parameter routeId: 路线ID
    /// - Returns: 是否选择成功
    @discardableResult
    func selectRoute(withId routeId: Int) -> Bool {
        guard let mapView = mapView else {
            logRouteSelectionFailure(routeId: routeId, reason: "地图视图未初始化")
            return false
        }
        
        let routeOverlays = mapView.overlays.compactMap { $0 as? NavRouteLineLayer }
        guard !routeOverlays.isEmpty else {
            logRouteSelectionFailure(routeId: routeId, reason: "未找到路线覆盖层")
            return false
        }
        
        // 更新选中状态并刷新渲染
        updateRouteOverlaySelection(overlays: routeOverlays, selectedRouteId: routeId, in: mapView)
        
        // 将选中路线移到最前并显示
        moveSelectedRouteToFront(overlays: routeOverlays, in: mapView)
        
        logRouteSelected(routeId: routeId)
        return true
    }
    
    // MARK: - 私有辅助方法
    
    /// 创建起点标注
    private func createOriginAnnotation(coordinate: CLLocationCoordinate2D) -> NavRouteAnnotation {
        let annotation = NavRouteAnnotation()
        annotation.isOrigin = true
        annotation.title = annotationConfiguration.originTitle
        annotation.coordinate = coordinate
        return annotation
    }
    
    /// 创建终点标注
    private func createDestinationAnnotation(coordinate: CLLocationCoordinate2D) -> NavRouteAnnotation {
        let annotation = NavRouteAnnotation()
        annotation.title = annotationConfiguration.destinationTitle
        annotation.coordinate = coordinate
        return annotation
    }
    
    /// 计算最佳指标
    private func calculateBestMetrics(from routes: [AMapNaviRoute]) -> RouteBestMetrics {
        let bestTime = routes.min(by: { $0.routeTime < $1.routeTime })?.routeTime ?? 0
        let bestCost = routes.min(by: { $0.routeTollCost < $1.routeTollCost })?.routeTollCost ?? 0
        let bestDistance = routes.min(by: { $0.routeLength < $1.routeLength })?.routeLength ?? 0
        let bestTrafficLights = routes.min(by: { $0.routeTrafficLightCount < $1.routeTrafficLightCount })?.routeTrafficLightCount ?? 0
        
        return RouteBestMetrics(
            bestTime: bestTime,
            bestCost: Double(bestCost),
            bestDistance: bestDistance,
            bestTrafficLights: bestTrafficLights
        )
    }
    
    /// 更新路线覆盖层的选中状态
    private func updateRouteOverlaySelection(overlays: [NavRouteLineLayer], selectedRouteId: Int, in mapView: MAMapView) {
        overlays.forEach { overlay in
            overlay.isSelectedPlan = (overlay.routePlanId == selectedRouteId)
            if let renderer = mapView.renderer(for: overlay) as? MAMultiTexturePolylineRenderer {
                renderer.strokeTextureImages = overlay.isSelectedPlan ? overlay.selectedPlanTextures : overlay.unselectedPlanTextures
                
                if selectionConfiguration.useAnimation {
                    DispatchQueue.main.asyncAfter(deadline: .now() + selectionConfiguration.renderDelay) {
                        renderer.glRender()
                    }
                } else {
                    renderer.glRender()
                }
            }
        }
    }
    
    /// 将选中的路线移到最前
    private func moveSelectedRouteToFront(overlays: [NavRouteLineLayer], in mapView: MAMapView) {
        guard let selectedOverlay = overlays.first(where: { $0.isSelectedPlan }),
              let selectedIndex = mapView.overlays.firstIndex(where: { ($0 as? NavRouteLineLayer) === selectedOverlay }) else {
            return
        }
        
        let topIndex = mapView.overlays.count - 1
        if selectedIndex != topIndex {
            mapView.exchangeOverlay(at: UInt(selectedIndex), withOverlayAt: UInt(topIndex))
        }
        
        if selectionConfiguration.useAnimation {
            mapView.showOverlays([selectedOverlay], animated: true)
        } else {
            mapView.showOverlays([selectedOverlay], animated: false)
        }
    }
    
    // MARK: - 日志方法
    
    /// 记录标注添加成功日志
    private func logAnnotationsAdded(origin: CLLocationCoordinate2D, destination: CLLocationCoordinate2D) {
        TLLog("✅ [路线标注] 标注添加成功 | 起点: (\(origin.latitude), \(origin.longitude)) | 终点: (\(destination.latitude), \(destination.longitude))")
    }
    
    /// 记录标注操作失败日志
    private func logAnnotationOperationFailure(reason: String) {
        TLLog("❌ [路线标注] 操作失败 | 原因: \(reason)")
    }
    
    /// 记录路线显示清除日志
    private func logRouteDisplayCleared(annotationsCount: Int, overlaysCount: Int) {
        TLLog("🗑️ [路线显示] 已清除 | 标注数: \(annotationsCount) | 覆盖层数: \(overlaysCount)")
    }
    
    /// 记录清除操作失败日志
    private func logClearOperationFailure(reason: String) {
        TLLog("❌ [路线显示] 清除失败 | 原因: \(reason)")
    }
    
    /// 记录路线方案生成成功日志
    private func logRoutePlansGenerated(count: Int) {
        TLLog("✅ [路线方案] 生成成功 | 方案数量: \(count)")
    }
    
    /// 记录路线方案生成失败日志
    private func logRoutePlanGenerationFailure(reason: String) {
        TLLog("❌ [路线方案] 生成失败 | 原因: \(reason)")
    }
    
    /// 记录路线选择成功日志
    private func logRouteSelected(routeId: Int) {
        TLLog("✅ [路线选择] 选择成功 | 路线ID: \(routeId)")
    }
    
    /// 记录路线选择失败日志
    private func logRouteSelectionFailure(routeId: Int, reason: String) {
        TLLog("❌ [路线选择] 选择失败 | 路线ID: \(routeId) | 原因: \(reason)")
    }
}

// MARK: - 默认方案名称生成器

/// 默认路线方案名称生成器
private struct DefaultRoutePlanNameGenerator: NavRoutePlanNameGenerator {
    func generatePlanName(for route: AMapNaviRoute, at index: Int, bestMetrics: RouteBestMetrics) -> String {
        if route.routeTime <= bestMetrics.bestTime {
            return "时间最短"
        } else if route.routeTrafficLightCount <= bestMetrics.bestTrafficLights {
            return "红绿灯少"
        } else if Double(route.routeTollCost) <= bestMetrics.bestCost {
            return "收费较少"
        } else if route.routeLength <= bestMetrics.bestDistance {
            return "距离最短"
        } else {
            return index == 0 ? "大众常选" : "方案\(index + 1)"
        }
    }
}

// MARK: - 向后兼容性扩展

extension NavRouteBaseViewModel {
    /// 向后兼容：起点位置（已重命名为 originLocation）
    @available(*, deprecated, renamed: "originLocation", message: "请使用 originLocation 属性")
    var startLocation: LocationInformationModel {
        get { originLocation }
        set { originLocation = newValue }
    }
    
    /// 向后兼容：终点位置（已重命名为 destinationLocation）
    @available(*, deprecated, renamed: "destinationLocation", message: "请使用 destinationLocation 属性")
    var endLocation: LocationInformationModel {
        get { destinationLocation }
        set { destinationLocation = newValue }
    }
    
    /// 向后兼容：路线回调（已重命名为 routePlanCallback）
    @available(*, deprecated, renamed: "routePlanCallback", message: "请使用 routePlanCallback 属性")
    var routeCallback: ((NavRoutePlanResult) -> Void)? {
        get { routePlanCallback }
        set { routePlanCallback = newValue }
    }
    
    /// 向后兼容：设置起点位置（已重命名为 updateOriginLocation）
    @available(*, deprecated, renamed: "updateOriginLocation", message: "请使用 updateOriginLocation 方法")
    func setStartLocation(_ location: LocationInformationModel) {
        updateOriginLocation(location)
    }
    
    /// 向后兼容：设置终点位置（已重命名为 updateDestinationLocation）
    @available(*, deprecated, renamed: "updateDestinationLocation", message: "请使用 updateDestinationLocation 方法")
    func setEndLocation(_ location: LocationInformationModel) {
        updateDestinationLocation(location)
    }
    
    /// 向后兼容：设置地图视图（已重命名为 updateMapView）
    @available(*, deprecated, renamed: "updateMapView", message: "请使用 updateMapView 方法")
    func setMapView(_ mapView: MAMapView) {
        updateMapView(mapView)
    }
    
    /// 向后兼容：PlanResult 类型别名
    typealias PlanResult = NavRoutePlanResult
    
    /// 向后兼容：PlanErrorType 类型别名
    typealias PlanErrorType = NavRoutePlanError
    
    /// 向后兼容：PlanErrorType 扩展，提供旧的错误类型
    enum PlanErrorTypeCompatibility {
        static var routeFail: NavRoutePlanError {
            return .routeCalculationFailed
        }
        
        static var otherFail: NavRoutePlanError {
            return .otherError(/*路线规划失败，请切换起始位置重试*/"z6zqIF9Thurved/5zE0mjKqKMes3f0G8QLKGz5D7W2HcrL3YLKVtqd6UyRv30Sw2rtFA/4pr0C/3JmlhWHk99w==".dm_decrypt())
        }
    }
}

// MARK: - PlanErrorType 向后兼容扩展

extension NavRoutePlanError {
    /// 向后兼容：routeFail 错误
    static var routeFail: NavRoutePlanError {
        return .routeCalculationFailed
    }
    
    /// 向后兼容：otherFail 错误
    static var otherFail: NavRoutePlanError {
        return .otherError(/*路线规划失败，请切换起始位置重试*/"z6zqIF9Thurved/5zE0mjKqKMes3f0G8QLKGz5D7W2HcrL3YLKVtqd6UyRv30Sw2rtFA/4pr0C/3JmlhWHk99w==".dm_decrypt())
    }
}
