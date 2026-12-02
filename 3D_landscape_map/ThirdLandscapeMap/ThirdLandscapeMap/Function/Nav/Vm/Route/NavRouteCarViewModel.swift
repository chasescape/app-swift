//
//  NavRouteCarViewModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/5/26.
//

import Foundation
import AMapNaviKit

// MARK: - 配置结构

/// 驾车路线计算配置
/// 用于自定义驾车路线计算的参数
struct NavRouteCarCalculationConfiguration {
    /// 路线计算策略
    let drivingStrategy: AMapNaviDrivingStrategy
    
    /// 途经点数组（可选）
    let wayPoints: [AMapNaviPoint]?
    
    /// 默认配置
    static let `default` = NavRouteCarCalculationConfiguration(
        drivingStrategy: .drivingStrategyMultipleDefault,
        wayPoints: nil
    )
}

// MARK: - 基类实现

/// 驾车路线规划类
/// 提供驾车导航的路线计算和渲染功能，支持交通状况显示和自定义计算策略
class NavRouteCarViewModel: NavRouteBaseViewModel {
    
    // MARK: - 属性
    
    /// 驾车导航管理器
    private lazy var driveNavigationManager: AMapNaviDriveManager = {
        let manager = AMapNaviDriveManager.sharedInstance()
        manager.delegate = self
        return manager
    }()
    
    /// 路线计算配置
    private var calculationConfiguration: NavRouteCarCalculationConfiguration
    
    // MARK: - 初始化
    
    /// 初始化驾车路线规划视图模型
    /// - Parameters:
    ///   - mapView: 地图视图
    ///   - from: 起点位置
    ///   - to: 终点位置
    override init(mapView: MAMapView?, from: LocationInformationModel, to: LocationInformationModel) {
        self.calculationConfiguration = .default
        super.init(mapView: mapView, from: from, to: to)
    }
    
    // MARK: - 配置方法
    
    /// 更新路线计算配置
    /// - Parameter configuration: 新的计算配置
    func updateCalculationConfiguration(_ configuration: NavRouteCarCalculationConfiguration) {
        self.calculationConfiguration = configuration
    }
    
    // MARK: - 公开方法
    
    /// 开始驾车导航路线规划
    /// - Returns: 路线规划结果
    func startDriveNavigation(callback: @escaping (PlanResult) -> Void) {
        self.routePlanCallback = { result in
            callback(result)
        }
        self.beginDriveNavigation()
    }
    
    // MARK: - 私有方法
    
    /// 开始驾车导航流程
    private func beginDriveNavigation() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.clearRouteDisplay()
            self.addRouteAnnotations()
            self.calculateDriveRoute()
        }
    }
    
    /// 计算驾车路线
    private func calculateDriveRoute() {
        // 验证坐标
        guard let originCoordinate = originLocation.coordinate,
              let destinationCoordinate = destinationLocation.coordinate else {
            handleRouteCalculationFailure(reason: "起点或终点坐标无效")
            return
        }
        
        // 创建起点和终点
        guard let originPoint = createNaviPoint(from: originCoordinate),
              let destinationPoint = createNaviPoint(from: destinationCoordinate) else {
            handleRouteCalculationFailure(reason: "无法创建导航点")
            return
        }
        
        // 发起路线计算
        driveNavigationManager.calculateDriveRoute(
            withStart: [originPoint],
            end: [destinationPoint],
            wayPoints: calculationConfiguration.wayPoints,
            drivingStrategy: calculationConfiguration.drivingStrategy
        )
        
        logRouteCalculationStarted(origin: originCoordinate, destination: destinationCoordinate)
    }
    
    /// 从坐标创建导航点
    /// - Parameter coordinate: 坐标
    /// - Returns: 导航点，如果创建失败返回nil
    private func createNaviPoint(from coordinate: CLLocationCoordinate2D) -> AMapNaviPoint? {
        return AMapNaviPoint.location(
            withLatitude: coordinate.latitude,
            longitude: coordinate.longitude
        )
    }
    
    /// 处理路线计算失败
    /// - Parameter reason: 失败原因
    private func handleRouteCalculationFailure(reason: String) {
        logRouteCalculationFailure(reason: reason)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.routePlanCallback?(.failure(PlanErrorType.routeFail))
            self?.routePlanCallback = nil
        }
    }
    
    /// 渲染计算完成的路线
    private func renderCalculatedRoutes() {
        // 获取路线数据
        guard let routes = driveNavigationManager.naviRoutes else {
            logRouteRenderingFailure(reason: "导航管理器中无可用路线数据")
            handleRouteRenderingFailure()
            return
        }
        
        // 生成路线方案
        guard let planModels = generateRoutePlans(from: routes), !planModels.isEmpty else {
            logRouteRenderingFailure(reason: "无法生成有效的路线方案模型")
            handleRouteRenderingFailure()
            return
        }
        
        logRouteRenderingStarted(planCount: planModels.count)
        
        // 渲染每条路线
        renderAllRoutes(plans: planModels)
        
        // 选中第一条路线
        selectFirstRoute(plans: planModels)
        
        // 通知成功
        notifyRouteCalculationSuccess(plans: planModels)
    }
    
    /// 渲染所有路线
    /// - Parameter plans: 路线方案列表
    private func renderAllRoutes(plans: [NavRoutePlanItemModel]) {
        for plan in plans {
            let success = renderRoute(withId: plan.routePlanId)
            if success {
                logRouteRendered(planId: plan.routePlanId, planName: plan.routePlanName)
            } else {
                logRouteRenderingSkipped(planId: plan.routePlanId, reason: "渲染失败")
            }
        }
    }
    
    /// 选中第一条路线
    /// - Parameter plans: 路线方案列表
    private func selectFirstRoute(plans: [NavRoutePlanItemModel]) {
        guard let firstPlan = plans.first else { return }
        
        logRouteSelectionPrepared(planId: firstPlan.routePlanId, planName: firstPlan.routePlanName)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.selectRoute(withId: firstPlan.routePlanId)
        }
    }
    
    /// 通知路线计算成功
    /// - Parameter plans: 路线方案列表
    private func notifyRouteCalculationSuccess(plans: [NavRoutePlanItemModel]) {
        routePlanCallback?(.success(plans))
        routePlanCallback = nil
    }
    
    /// 处理路线渲染失败
    private func handleRouteRenderingFailure() {
        routePlanCallback?(.failure(PlanErrorType.routeFail))
        routePlanCallback = nil
    }
    
    // MARK: - 路线渲染方法
    
    /// 渲染指定ID的路线
    /// - Parameter routeId: 路线ID
    /// - Returns: 是否渲染成功
    @discardableResult
    func renderRoute(withId routeId: Int) -> Bool {
        // 参数验证
        guard routeId >= 0 else {
            logRouteRenderingFailure(routeId: routeId, reason: "路线ID无效")
            return false
        }
        
        // 选择路线
        guard driveNavigationManager.selectNaviRoute(withRouteID: routeId),
              let route = driveNavigationManager.naviRoute,
              !route.routeCoordinates.isEmpty else {
            logRouteRenderingFailure(routeId: routeId, reason: "路线数据无效或坐标为空")
            return false
        }
        
        // 获取交通信息
        let coordinates = route.routeCoordinates
        let trafficStatuses = driveNavigationManager.getTrafficStatuses(
            withStartPosition: 0,
            distance: Int32(route.routeLength)
        )
        
        // 构建渲染数据
        let renderData = buildRouteRenderData(
            coordinates: coordinates,
            trafficStatuses: trafficStatuses
        )
        
        // 添加到地图
        return addRouteToMap(routeId: routeId, renderData: renderData)
    }
    
    /// 构建路线渲染数据
    /// - Parameters:
    ///   - coordinates: 路线坐标点数组
    ///   - trafficStatuses: 交通状况数组（可选）
    /// - Returns: 渲染数据
    private func buildRouteRenderData(
        coordinates: [AMapNaviPoint],
        trafficStatuses: [AMapNaviTrafficStatus]?
    ) -> RouteRenderData {
        // 如果有交通状况数据，构建带交通状况的路线
        if let traffic = trafficStatuses, !traffic.isEmpty {
            logTrafficDataFound(routeId: driveNavigationManager.naviRoute?.routeUID ?? 0,
                               coordinatesCount: coordinates.count,
                               trafficSegmentsCount: traffic.count)
            return buildTrafficRenderData(coordinates: coordinates, traffic: traffic)
        } else {
            // 否则构建基础路线
            logBasicRouteData(routeId: driveNavigationManager.naviRoute?.routeUID ?? 0, 
                            coordinatesCount: coordinates.count)
            return buildBasicRenderData(coordinates: coordinates)
        }
    }
    
    /// 构建带交通状况的渲染数据
    /// - Parameters:
    ///   - coordinates: 路线坐标点数组
    ///   - traffic: 交通状况数组
    /// - Returns: 渲染数据
    private func buildTrafficRenderData(
        coordinates: [AMapNaviPoint],
        traffic: [AMapNaviTrafficStatus]
    ) -> RouteRenderData {
        var pathCoords: [AMapNaviPoint] = [coordinates[0]]
        var segmentIndexes: [NSNumber] = []
        var selectedTextures: [UIImage] = []
        var unselectedTextures: [UIImage] = []
        
        var currentDistance = 0
        var trafficIndex = 0
        var segmentDistance = traffic[0].length
        
        // 遍历坐标点，根据交通状况分段
        for i in 1..<coordinates.count {
            let distance = Int(calculateDistance(from: coordinates[i-1], to: coordinates[i]))
            currentDistance += distance
            pathCoords.append(coordinates[i])
            
            // 检查是否需要创建新的交通段
            if trafficIndex < traffic.count && currentDistance >= segmentDistance {
                let status = traffic[trafficIndex].status
                segmentIndexes.append(NSNumber(value: pathCoords.count - 1))
                selectedTextures.append(getTrafficTexture(for: status, selected: true))
                unselectedTextures.append(getTrafficTexture(for: status, selected: false))
                
                trafficIndex += 1
                if trafficIndex < traffic.count {
                    segmentDistance += traffic[trafficIndex].length
                }
            }
        }
        
        // 确保有结束点
        ensureEndPoint(
            segmentIndexes: &segmentIndexes,
            pathCoords: pathCoords,
            selectedTextures: &selectedTextures,
            unselectedTextures: &unselectedTextures,
            lastTrafficStatus: traffic.last?.status
        )
        
        return RouteRenderData(
            coordinates: pathCoords,
            segmentIndexes: segmentIndexes,
            selectedTextures: selectedTextures,
            unselectedTextures: unselectedTextures
        )
    }
    
    /// 构建基础渲染数据（无交通状况）
    /// - Parameter coordinates: 路线坐标点数组
    /// - Returns: 渲染数据
    private func buildBasicRenderData(coordinates: [AMapNaviPoint]) -> RouteRenderData {
        guard let selectedTexture = UIImage(named: "nav_route_green"),
              let unselectedTexture = UIImage(named: "nav_route_ungreen") else {
            // 如果图片加载失败，使用默认的交通状况构建方法
            return buildTrafficRenderData(coordinates: coordinates, traffic: [])
        }
        
        return RouteRenderData(
            coordinates: coordinates,
            segmentIndexes: [NSNumber(value: coordinates.count - 1)],
            selectedTextures: [selectedTexture],
            unselectedTextures: [unselectedTexture]
        )
    }
    
    /// 确保有结束点
    /// - Parameters:
    ///   - segmentIndexes: 分段索引数组（可修改）
    ///   - pathCoords: 路径坐标数组
    ///   - selectedTextures: 选中纹理数组（可修改）
    ///   - unselectedTextures: 未选中纹理数组（可修改）
    ///   - lastTrafficStatus: 最后一个交通状况
    private func ensureEndPoint(
        segmentIndexes: inout [NSNumber],
        pathCoords: [AMapNaviPoint],
        selectedTextures: inout [UIImage],
        unselectedTextures: inout [UIImage],
        lastTrafficStatus: AMapNaviRouteStatus?
    ) {
        let endIndex = pathCoords.count - 1
        if segmentIndexes.isEmpty || segmentIndexes.last?.intValue != endIndex {
            segmentIndexes.append(NSNumber(value: endIndex))
            let status = lastTrafficStatus ?? .smooth
            selectedTextures.append(getTrafficTexture(for: status, selected: true))
            unselectedTextures.append(getTrafficTexture(for: status, selected: false))
        }
    }
    
    /// 添加路线到地图
    /// - Parameters:
    ///   - routeId: 路线ID
    ///   - renderData: 渲染数据
    /// - Returns: 是否添加成功
    private func addRouteToMap(routeId: Int, renderData: RouteRenderData) -> Bool {
        guard let mapView = mapView else {
            logRouteOverlayCreationFailure(routeId: routeId, reason: "地图视图未初始化")
            return false
        }
        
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
            logRouteOverlayCreationFailure(routeId: routeId, reason: "无法基于\(clCoordinates.count)个坐标点创建路线图层")
            return false
        }
        
        // 配置覆盖层属性
        overlay.routePlanId = routeId
        overlay.lineWidth = 20
        overlay.isSelectedPlan = false
        overlay.unselectedPlanTextures = renderData.unselectedTextures
        overlay.selectedPlanTextures = renderData.selectedTextures
        
        // 添加到地图
        mapView.add(overlay, level: .aboveLabels)
        
        logRouteRendered(routeId: routeId, 
                        coordinatesCount: clCoordinates.count, 
                        segmentsCount: renderData.segmentIndexes.count)
        return true
    }
    
    /// 获取交通状况对应的纹理图片
    /// - Parameters:
    ///   - status: 交通状况
    ///   - selected: 是否选中状态
    /// - Returns: 纹理图片
    private func getTrafficTexture(for status: AMapNaviRouteStatus, selected: Bool) -> UIImage {
        let imageName = getTrafficTextureImageName(for: status, selected: selected)
        guard let image = UIImage(named: imageName) else {
            // 如果图片加载失败，使用默认绿色
            return UIImage(named: selected ? "nav_route_green" : "nav_route_ungreen")!
        }
        return image
    }
    
    /// 获取交通状况对应的纹理图片名称
    /// - Parameters:
    ///   - status: 交通状况
    ///   - selected: 是否选中状态
    /// - Returns: 图片名称
    private func getTrafficTextureImageName(for status: AMapNaviRouteStatus, selected: Bool) -> String {
        switch status {
        case .seriousJam:
            return selected ? "nav_route_serious_red" : "nav_route_serious_unred"
        case .jam:
            return selected ? "nav_route_m_red" : "nav_route_m_unred"
        case .slow:
            return selected ? "nav_route_yellow" : "nav_route_unyellow"
        case .smooth:
            return selected ? "nav_route_green" : "nav_route_ungreen"
        default:
            return selected ? "nav_route_green" : "nav_route_ungreen"
        }
    }
    
    // MARK: - 日志方法
    
    /// 记录路线计算开始日志
    private func logRouteCalculationStarted(origin: CLLocationCoordinate2D, destination: CLLocationCoordinate2D) {
        TLLog("🚗 [驾车路线] 开始计算 | 起点: (\(origin.latitude), \(origin.longitude)) | 终点: (\(destination.latitude), \(destination.longitude))")
    }
    
    /// 记录路线计算失败日志
    private func logRouteCalculationFailure(reason: String) {
        TLLog("❌ [驾车路线] 计算失败 | 原因: \(reason)")
    }
    
    /// 记录路线计算成功日志
    private func logRouteCalculationSuccess(planType: AMapNaviRoutePlanType) {
        TLLog("✅ [驾车路线] 计算成功 | 规划类型: \(planType.rawValue) | 开始渲染路线到地图")
    }
    
    /// 记录路线渲染开始日志
    private func logRouteRenderingStarted(planCount: Int) {
        TLLog("🚀 [驾车路线] 开始渲染 | 方案数量: \(planCount)")
    }
    
    /// 记录路线渲染失败日志
    private func logRouteRenderingFailure(reason: String) {
        TLLog("❌ [驾车路线] 渲染失败 | 原因: \(reason)")
    }
    
    /// 记录路线渲染失败日志（带路线ID）
    private func logRouteRenderingFailure(routeId: Int, reason: String) {
        TLLog("❌ [驾车路线] 渲染失败 | 路线ID: \(routeId) | 原因: \(reason)")
    }
    
    /// 记录路线渲染成功日志
    private func logRouteRendered(planId: Int, planName: String) {
        TLLog("✅ [驾车路线] 渲染成功 | 路线ID: \(planId) | 方案名称: \(planName)")
    }
    
    /// 记录路线渲染成功日志（详细信息）
    private func logRouteRendered(routeId: Int, coordinatesCount: Int, segmentsCount: Int) {
        TLLog("✅ [驾车路线] 渲染成功 | 路线ID: \(routeId) | 坐标点数: \(coordinatesCount) | 纹理段数: \(segmentsCount)")
    }
    
    /// 记录路线渲染跳过日志
    private func logRouteRenderingSkipped(planId: Int, reason: String) {
        TLLog("⚠️ [驾车路线] 渲染跳过 | 路线ID: \(planId) | 原因: \(reason)")
    }
    
    /// 记录路线选择准备日志
    private func logRouteSelectionPrepared(planId: Int, planName: String) {
        TLLog("🎯 [驾车路线] 准备选中默认路线 | 路线ID: \(planId) | 方案名称: \(planName)")
    }
    
    /// 记录交通数据找到日志
    private func logTrafficDataFound(routeId: UInt, coordinatesCount: Int, trafficSegmentsCount: Int) {
        TLLog("🚦 [驾车路线] 构建交通状况路线 | 路线ID: \(routeId) | 坐标数: \(coordinatesCount) | 交通段数: \(trafficSegmentsCount)")
    }
    
    /// 记录基础路线数据日志
    private func logBasicRouteData(routeId: UInt, coordinatesCount: Int) {
        TLLog("🟢 [驾车路线] 构建基础路线 | 路线ID: \(routeId) | 坐标数: \(coordinatesCount) | 无交通状况数据")
    }
    
    /// 记录路线覆盖层创建失败日志
    private func logRouteOverlayCreationFailure(routeId: Int, reason: String) {
        TLLog("❌ [驾车路线] 覆盖层创建失败 | 路线ID: \(routeId) | 原因: \(reason)")
    }
    
    /// 记录导航到达目的地日志
    private func logArrivedAtDestination() {
        TLLog("🏁 [驾车导航] 已到达目的地")
    }
    
    /// 记录导航结束日志
    private func logNavigationEnded() {
        TLLog("🛑 [驾车导航] 导航已结束")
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
    }
}

// MARK: - AMapNaviDriveManagerDelegate

extension NavRouteCarViewModel: AMapNaviDriveManagerDelegate {
    
    /// 检查导航语音是否正在播放
    func driveManagerIsNaviSoundPlaying(_ driveManager: AMapNaviDriveManager) -> Bool {
        return NavRouteAudioer.shared.isSpeaking
    }
    
    /// 播放导航语音
    func driveManager(_ driveManager: AMapNaviDriveManager, playNaviSound soundString: String, soundStringType: AMapNaviSoundType) {
        NavRouteAudioer.shared.speak(soundString)
    }
    
    /// 导航结束（模拟导航）
    func driveManagerDidEndEmulatorNavi(_ driveManager: AMapNaviDriveManager) {
        driveManager.stopNavi()
        logNavigationEnded()
    }
    
    /// 到达目的地
    func driveManager(onArrivedDestination driveManager: AMapNaviDriveManager) {
        driveManager.stopNavi()
        logArrivedAtDestination()
    }
    
    /// 路线计算成功
    func driveManager(_ driveManager: AMapNaviDriveManager, onCalculateRouteSuccessWith type: AMapNaviRoutePlanType) {
        logRouteCalculationSuccess(planType: type)
        renderCalculatedRoutes()
    }
    
    /// 路线计算失败
    func driveManager(_ driveManager: AMapNaviDriveManager, onCalculateRouteFailure error: any Error) {
        let errorDescription = error.localizedDescription
        logRouteCalculationFailure(reason: errorDescription)
        handleRouteCalculationFailure(reason: errorDescription)
    }
}

// MARK: - 向后兼容性扩展

extension NavRouteCarViewModel {
    /// 向后兼容：导航管理器（已重命名为 driveNavigationManager）
    @available(*, deprecated, renamed: "driveNavigationManager", message: "请使用 driveNavigationManager 属性")
    private var naviManager: AMapNaviDriveManager {
        return driveNavigationManager
    }
    
    /// 向后兼容：开始驾车导航（保持原有方法名）
    @available(*, deprecated, message: "请使用 startDriveNavigation() 方法")
    private func toStartDriveNavigation() {
        beginDriveNavigation()
    }
}

