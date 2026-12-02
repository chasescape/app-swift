//
//  NavRouteWalkViewModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/5/26.
//

import Foundation
import AMapNaviKit

// MARK: - 配置结构

/// 步行路线计算配置
/// 用于自定义步行路线计算的参数
struct NavRouteWalkCalculationConfiguration {
    /// 路线计算策略
    let routeStrategy: AMapNaviTravelStrategy
    
    /// 默认配置
    static let `default` = NavRouteWalkCalculationConfiguration(
        routeStrategy: .multipleDefault
    )
}

// MARK: - 步行路线规划类

/// 步行路线规划类
/// 提供步行导航的路线计算和渲染功能，支持自定义计算策略
class NavRouteWalkViewModel: NavRouteBaseMethodViewModel {
    
    // MARK: - 属性
    
    /// 步行导航管理器
    private lazy var walkNavigationManager: AMapNaviWalkManager = {
        let manager = AMapNaviWalkManager.sharedInstance()
        manager.delegate = self
        return manager
    }()
    
    /// 路线计算配置
    private var calculationConfiguration: NavRouteWalkCalculationConfiguration
    
    // MARK: - 初始化
    
    /// 初始化步行路线规划视图模型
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
    func updateCalculationConfiguration(_ configuration: NavRouteWalkCalculationConfiguration) {
        self.calculationConfiguration = configuration
        TLLog("⚙️ [步行路线] 更新计算配置 | 策略: \(configuration.routeStrategy.rawValue)")
    }
    
    // MARK: - 公开方法
    
    /// 开始驾车导航路线规划
    /// - Returns: 路线规划结果
    func startWalkNavigation(callback: @escaping (PlanResult) -> Void) {
        self.routePlanCallback = { result in
            callback(result)
        }
        self.beginWalkNavigation()
    }
    
    // MARK: - 私有方法
    
    /// 开始步行导航流程
    private func beginWalkNavigation() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.clearRouteDisplay()
            self.addRouteAnnotations()
            self.calculateWalkRoute()
        }
    }
    
    /// 计算步行路线
    private func calculateWalkRoute() {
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
        walkNavigationManager.calculateWalkRoute(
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
        let routes = walkNavigationManager.naviRoutes()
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
            guard walkNavigationManager.selectNaviRoute(withRouteID: plan.routePlanId),
                  let route = walkNavigationManager.naviRoute else {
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
    /// - Parameters:
    ///   - origin: 起点坐标
    ///   - destination: 终点坐标
    private func logRouteCalculationStarted(origin: CLLocationCoordinate2D, destination: CLLocationCoordinate2D) {
        TLLog("🚶 [步行路线] 开始计算路线 | 起点: (\(origin.latitude), \(origin.longitude)) | 终点: (\(destination.latitude), \(destination.longitude)) | 策略: \(calculationConfiguration.routeStrategy.rawValue)")
    }
    
    /// 记录路线计算失败日志
    /// - Parameter reason: 失败原因
    private func logRouteCalculationFailure(reason: String) {
        TLLog("❌ [步行路线] 路线计算失败 | 原因: \(reason)")
    }
    
    /// 记录路线渲染失败日志
    /// - Parameter reason: 失败原因
    private func logRouteRenderingFailure(reason: String) {
        TLLog("⚠️ [步行路线] 路线渲染失败 | 原因: \(reason)")
    }
    
    /// 记录路线渲染开始日志
    /// - Parameter planCount: 方案数量
    private func logRouteRenderingStarted(planCount: Int) {
        TLLog("🚀 [步行路线] 开始渲染路线 | 方案数量: \(planCount)")
    }
    
    /// 记录路线渲染成功日志
    /// - Parameters:
    ///   - planId: 方案ID
    ///   - planName: 方案名称
    private func logRouteRendered(planId: Int, planName: String) {
        TLLog("✅ [步行路线] 路线渲染成功 | 方案ID: \(planId) | 方案名称: \(planName)")
    }
    
    /// 记录路线渲染跳过日志
    /// - Parameters:
    ///   - planId: 方案ID
    ///   - reason: 跳过原因
    private func logRouteRenderingSkipped(planId: Int, reason: String) {
        TLLog("⏭️ [步行路线] 路线渲染跳过 | 方案ID: \(planId) | 原因: \(reason)")
    }
    
    /// 记录路线选择准备日志
    /// - Parameters:
    ///   - planId: 方案ID
    ///   - planName: 方案名称
    private func logRouteSelectionPrepared(planId: Int, planName: String) {
        TLLog("🎯 [步行路线] 准备选中默认路线 | 方案ID: \(planId) | 方案名称: \(planName)")
    }
}

// MARK: - AMapNaviWalkManagerDelegate

extension NavRouteWalkViewModel: AMapNaviWalkManagerDelegate {
    
    /// 导航语音播报回调
    /// - Parameters:
    ///   - walkManager: 步行导航管理器
    ///   - soundString: 语音文本
    ///   - soundStringType: 语音类型
    func walkManager(_ walkManager: AMapNaviWalkManager, playNaviSound soundString: String, soundStringType: AMapNaviSoundType) {
        NavRouteAudioer.shared.speak(soundString)
        TLLog("🔊 [步行路线] 语音播报 | 内容: \(soundString) | 类型: \(soundStringType.rawValue)")
    }
    
    /// 模拟导航结束回调
    /// - Parameter walkManager: 步行导航管理器
    func walkManagerDidEndEmulatorNavi(_ walkManager: AMapNaviWalkManager) {
        walkManager.stopNavi()
        TLLog("🛑 [步行路线] 模拟导航已结束")
    }
    
    /// 到达目的地回调
    /// - Parameter walkManager: 步行导航管理器
    func walkManager(onArrivedDestination walkManager: AMapNaviWalkManager) {
        walkManager.stopNavi()
        TLLog("🎉 [步行路线] 已到达目的地")
    }
    
    /// 路线计算失败回调
    /// - Parameters:
    ///   - walkManager: 步行导航管理器
    ///   - error: 错误信息
    func walkManager(_ walkManager: AMapNaviWalkManager, onCalculateRouteFailure error: any Error) {
        let errorDescription = error.localizedDescription
        TLLog("❌ [步行路线] 路线计算失败 | 错误: \(errorDescription)")
        TLLog("💡 [步行路线] 建议: 请检查起终点位置是否正确或网络连接状态")
        routePlanCallback?(.failure(PlanErrorType.routeFail))
        routePlanCallback = nil
    }
    
    /// 路线计算成功回调
    /// - Parameter walkManager: 步行导航管理器
    func walkManager(onCalculateRouteSuccess walkManager: AMapNaviWalkManager) {
        TLLog("✅ [步行路线] 路线计算成功 | 开始渲染路线到地图")
        renderCalculatedRoutes()
    }
}

// MARK: - 向后兼容性扩展

extension NavRouteWalkViewModel {
    /// 向后兼容：导航管理器（已重命名为 walkNavigationManager）
    @available(*, deprecated, renamed: "walkNavigationManager", message: "请使用 walkNavigationManager 属性")
    private var naviManager: AMapNaviWalkManager {
        return walkNavigationManager
    }
    
    /// 向后兼容：开始步行导航（已重命名参数）
    @available(*, deprecated, renamed: "startWalkNavigation", message: "请使用 startWalkNavigation() 方法")
    private func toStartWalkNavigation() {
        beginWalkNavigation()
    }
}
