//
//  NavRouteBikeViewModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/5/26.
//

import Foundation
import AMapNaviKit

// MARK: - 配置结构

/// 骑行路线计算配置
/// 用于自定义骑行路线计算的参数
struct NavRouteBikeCalculationConfiguration {
    /// 路线计算策略
    let routeStrategy: AMapNaviTravelStrategy
    
    /// 默认配置
    static let `default` = NavRouteBikeCalculationConfiguration(
        routeStrategy: .multipleDefault
    )
}

// MARK: - 基类实现

/// 骑行路线规划类
/// 提供骑行导航的路线计算和渲染功能，支持自定义计算策略
class NavRouteBikeViewModel: NavRouteBaseMethodViewModel, NavRouteRenderConfigProvider {
    /// 获取选中状态的路线纹理图片名称
    var selectedTextureImageName: String = "nav_route_green"
    
    /// 获取未选中状态的路线纹理图片名称
    var unselectedTextureImageName: String = "nav_route_ungreen"
    
    /// 获取路线宽度
    var routeLineWidth: CGFloat = 20
    
    
    // MARK: - 属性
    
    /// 骑行导航管理器
    private lazy var rideNavigationManager: AMapNaviRideManager = {
        let manager = AMapNaviRideManager.sharedInstance()
        manager.delegate = self
        return manager
    }()
    
    /// 路线计算配置
    private var calculationConfiguration: NavRouteBikeCalculationConfiguration
    
    // MARK: - 初始化
    
    /// 初始化骑行路线规划视图模型
    /// - Parameters:
    ///   - mapView: 地图视图
    ///   - from: 起点位置
    ///   - to: 终点位置
    ///   - configuration: 计算配置，默认使用默认配置
    override init(mapView: MAMapView?, from: LocationInformationModel, to: LocationInformationModel) {
        self.calculationConfiguration = .default
        super.init(mapView: mapView, from: from, to: to)
    }
    
    // MARK: - 配置方法
    
    /// 更新路线计算配置
    /// - Parameter configuration: 新的计算配置
    func updateCalculationConfiguration(_ configuration: NavRouteBikeCalculationConfiguration) {
        self.calculationConfiguration = configuration
    }
    
    // MARK: - 公开方法
    
    /// 开始驾车导航路线规划
    /// - Returns: 路线规划结果
    func startRideNavigation(callback: @escaping (PlanResult) -> Void) {
        self.routePlanCallback = { result in
            callback(result)
        }
        self.beginRideNavigation()
    }
    
    // MARK: - 私有方法
    
    /// 开始骑行导航流程
    private func beginRideNavigation() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.clearRouteDisplay()
            self.addRouteAnnotations()
            self.calculateRideRoute()
        }
    }
    
    /// 计算骑行路线
    private func calculateRideRoute() {
        // 验证坐标
        guard let originCoordinate = originLocation.coordinate,
              let destinationCoordinate = destinationLocation.coordinate else {
            handleRouteCalculationFailure(reason: "起点或终点坐标无效")
            return
        }
        
        // 创建起点POI
        let originPOI = createPOIInfo(coordinate: originCoordinate)
        
        // 创建终点POI
        let destinationPOI = createPOIInfo(coordinate: destinationCoordinate)
        
        // 发起路线计算
        rideNavigationManager.calculateRideRoute(
            withStart: originPOI,
            end: destinationPOI,
            strategy: calculationConfiguration.routeStrategy
        )
        
        logRouteCalculationStarted(origin: originCoordinate, destination: destinationCoordinate)
    }
    
    /// 创建POI信息
    /// - Parameter coordinate: 坐标
    /// - Returns: POI信息对象
    private func createPOIInfo(coordinate: CLLocationCoordinate2D) -> AMapNaviPOIInfo {
        let poi = AMapNaviPOIInfo()
        poi.locPoint = AMapNaviPoint.location(
            withLatitude: coordinate.latitude,
            longitude: coordinate.longitude
        )
        return poi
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
        guard let mapView = mapView else {
            logRouteRenderingFailure(reason: "地图视图未初始化")
            handleRouteRenderingFailure()
            return
        }
        
        // 获取路线数据
        let routes = rideNavigationManager.naviRoutes()
        guard !routes.isEmpty else {
            logRouteRenderingFailure(reason: "未获取到路线数据")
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
        renderAllRoutes(plans: planModels, in: mapView)
        
        // 选中第一条路线
        selectFirstRoute(plans: planModels)
        
        // 通知成功
        notifyRouteCalculationSuccess(plans: planModels)
    }
    
    /// 渲染所有路线
    /// - Parameters:
    ///   - plans: 路线方案列表
    ///   - mapView: 地图视图
    private func renderAllRoutes(plans: [NavRoutePlanItemModel], in mapView: MAMapView) {
        for plan in plans {
            guard rideNavigationManager.selectNaviRoute(withRouteID: plan.routePlanId),
                  let route = rideNavigationManager.naviRoute else {
                logRouteRenderingSkipped(planId: plan.routePlanId, reason: "无法选择或获取路线")
                continue
            }
            
            let success = renderRoute(
                withId: plan.routePlanId,
                coordinates: route.routeCoordinates,
                on: mapView
            )
            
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
    
    // MARK: - 日志方法
    
    /// 记录路线计算开始日志
    private func logRouteCalculationStarted(origin: CLLocationCoordinate2D, destination: CLLocationCoordinate2D) {
        TLLog("🚴 [骑行路线] 开始计算 | 起点: (\(origin.latitude), \(origin.longitude)) | 终点: (\(destination.latitude), \(destination.longitude))")
    }
    
    /// 记录路线计算失败日志
    private func logRouteCalculationFailure(reason: String) {
        TLLog("❌ [骑行路线] 计算失败 | 原因: \(reason)")
    }
    
    /// 记录路线计算成功日志
    private func logRouteCalculationSuccess() {
        TLLog("✅ [骑行路线] 计算成功 | 开始渲染路线到地图")
    }
    
    /// 记录路线渲染开始日志
    private func logRouteRenderingStarted(planCount: Int) {
        TLLog("🚀 [骑行路线] 开始渲染 | 方案数量: \(planCount)")
    }
    
    /// 记录路线渲染失败日志
    private func logRouteRenderingFailure(reason: String) {
        TLLog("❌ [骑行路线] 渲染失败 | 原因: \(reason)")
    }
    
    /// 记录路线渲染成功日志
    private func logRouteRendered(planId: Int, planName: String) {
        TLLog("✅ [骑行路线] 渲染成功 | 路线ID: \(planId) | 方案名称: \(planName)")
    }
    
    /// 记录路线渲染跳过日志
    private func logRouteRenderingSkipped(planId: Int, reason: String) {
        TLLog("⚠️ [骑行路线] 渲染跳过 | 路线ID: \(planId) | 原因: \(reason)")
    }
    
    /// 记录路线选择准备日志
    private func logRouteSelectionPrepared(planId: Int, planName: String) {
        TLLog("🎯 [骑行路线] 准备选中默认路线 | 路线ID: \(planId) | 方案名称: \(planName)")
    }
    
    /// 记录导航到达目的地日志
    private func logArrivedAtDestination() {
        TLLog("🏁 [骑行导航] 已到达目的地")
    }
    
    /// 记录导航结束日志
    private func logNavigationEnded() {
        TLLog("🛑 [骑行导航] 导航已结束")
    }
}

// MARK: - AMapNaviRideManagerDelegate

extension NavRouteBikeViewModel: AMapNaviRideManagerDelegate {
    
    /// 播放导航语音
    func rideManager(_ rideManager: AMapNaviRideManager, playNaviSound soundString: String, soundStringType: AMapNaviSoundType) {
        NavRouteAudioer.shared.speak(soundString)
    }
    
    /// 导航结束（模拟导航）
    func rideManagerDidEndEmulatorNavi(_ rideManager: AMapNaviRideManager) {
        rideManager.stopNavi()
        logNavigationEnded()
    }
    
    /// 到达目的地
    func rideManager(onArrivedDestination rideManager: AMapNaviRideManager) {
        rideManager.stopNavi()
        logArrivedAtDestination()
    }
    
    /// 路线计算失败
    func rideManager(_ rideManager: AMapNaviRideManager, onCalculateRouteFailure error: any Error) {
        let errorDescription = error.localizedDescription
        logRouteCalculationFailure(reason: errorDescription)
        TLLog("💡 [骑行路线] 建议：距离可能过远，建议选择其他出行方式")
        
        handleRouteCalculationFailure(reason: errorDescription)
    }
    
    /// 路线计算成功
    func rideManager(onCalculateRouteSuccess rideManager: AMapNaviRideManager) {
        logRouteCalculationSuccess()
        renderCalculatedRoutes()
    }
}

// MARK: - 向后兼容性扩展

extension NavRouteBikeViewModel {
    /// 向后兼容：导航管理器（已重命名为 rideNavigationManager）
    @available(*, deprecated, renamed: "rideNavigationManager", message: "请使用 rideNavigationManager 属性")
    private var naviManager: AMapNaviRideManager {
        return rideNavigationManager
    }
    
    /// 向后兼容：开始骑行导航（保持原有方法名）
    @available(*, deprecated, message: "请使用 startRideNavigation() 方法")
    private func toStartRideNavigation() {
        beginRideNavigation()
    }
}
