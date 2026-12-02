//
//  NavingBikeViewController.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/5/26.
//

import UIKit
import SnapKit
import AMapNaviKit

// MARK: - 配置结构

/// 骑行导航视图配置
/// 用于自定义骑行导航界面的显示参数
struct NavingBikeViewConfiguration {
    /// 是否显示更多按钮
    let showMoreButton: Bool
    
    /// 地图视图模式类型
    let mapViewModeType: AMapNaviViewMapModeType
    
    /// 导航启动延迟时间（秒）
    let navigationStartDelay: TimeInterval
    
    /// 默认配置
    static let `default` = NavingBikeViewConfiguration(
        showMoreButton: false,
        mapViewModeType: .dayNightAuto,
        navigationStartDelay: 0.5
    )
}

// MARK: - 骑行导航视图控制器

/// 骑行导航视图控制器
/// 提供骑行导航的实时导航界面，支持自定义视图配置
class NavingBikeViewController: UIViewController {
    
    // MARK: - 属性
    
    /// 骑行导航视图
    private lazy var rideNavigationView: AMapNaviRideView = {
        let view = AMapNaviRideView()
        view.delegate = self
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.showMoreButton = viewConfiguration.showMoreButton
        view.mapViewModeType = viewConfiguration.mapViewModeType
        return view
    }()
    
    /// 骑行导航管理器
    private lazy var rideNavigationManager: AMapNaviRideManager = {
        AMapNaviRideManager.sharedInstance()
    }()
    
    /// 视图配置
    private var viewConfiguration: NavingBikeViewConfiguration
    
    // MARK: - 初始化
    
    /// 初始化骑行导航视图控制器
    /// - Parameter configuration: 视图配置，默认使用默认配置
    init(configuration: NavingBikeViewConfiguration = .default) {
        self.viewConfiguration = configuration
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        self.viewConfiguration = .default
        super.init(coder: coder)
    }
    
    // MARK: - 生命周期
    
    override func viewDidLoad() {
        super.viewDidLoad()
        logViewControllerInitialization()
        setupNavigationView()
        startNavigation()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // 如果视图控制器即将消失，清理导航资源
        if isMovingFromParent {
            cleanupNavigationResources()
        }
    }
    
    // MARK: - 配置方法
    
    /// 更新视图配置
    /// - Parameter configuration: 新的视图配置
    func updateViewConfiguration(_ configuration: NavingBikeViewConfiguration) {
        self.viewConfiguration = configuration
        applyViewConfiguration(configuration)
        TLLog("⚙️ [骑行导航] 更新视图配置 | 显示更多按钮: \(configuration.showMoreButton) | 地图模式: \(configuration.mapViewModeType.rawValue)")
    }
    
    /// 应用视图配置
    /// - Parameter configuration: 视图配置
    private func applyViewConfiguration(_ configuration: NavingBikeViewConfiguration) {
        rideNavigationView.showMoreButton = configuration.showMoreButton
        rideNavigationView.mapViewModeType = configuration.mapViewModeType
    }
    
    // MARK: - 私有方法
    
    /// 设置导航视图
    private func setupNavigationView() {
        view.addSubview(rideNavigationView)
        rideNavigationView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        logNavigationViewSetupCompleted()
    }
    
    /// 开始导航
    private func startNavigation() {
        DispatchQueue.main.asyncAfter(deadline: .now() + viewConfiguration.navigationStartDelay) { [weak self] in
            guard let self = self else { return }
            self.beginNavigation()
        }
    }
    
    /// 开始导航流程
    private func beginNavigation() {
        logNavigationStarting()
        
        // 添加数据代表
        rideNavigationManager.addDataRepresentative(rideNavigationView)
        
        // 配置后台定位
        rideNavigationManager.allowsBackgroundLocationUpdates = true
        
        // 启动模拟导航
        if DebugSettingsManager.shared.shouldSimulateRealNavigation{
            rideNavigationManager.startEmulatorNavi()
        }else{
            rideNavigationManager.startGPSNavi()
        }
        
        logNavigationStarted()
    }
    
    /// 清理导航资源
    private func cleanupNavigationResources() {
        logNavigationCleaningUp()
        
        // 停止导航
        rideNavigationManager.stopNavi()
        
        // 移除数据代表
        rideNavigationManager.removeDataRepresentative(rideNavigationView)
        
        // 禁用后台定位
        rideNavigationManager.allowsBackgroundLocationUpdates = false
        
        // 停止语音播报
        NavRouteAudioer.shared.stop()
        
        logNavigationCleanupCompleted()
    }
    
    /// 切换视图显示模式
    /// - Parameter currentMode: 当前显示模式
    /// - Returns: 下一个显示模式
    private func getNextShowMode(from currentMode: AMapNaviRideViewShowMode) -> AMapNaviRideViewShowMode {
        switch currentMode {
        case .overview:
            return .carPositionLocked
        case .carPositionLocked:
            return .normal
        case .normal:
            return .overview
        @unknown default:
            return .normal
        }
    }
    
    // MARK: - 日志方法
    
    /// 记录视图控制器初始化日志
    private func logViewControllerInitialization() {
        TLLog("🚲 [骑行导航] 视图控制器初始化开始")
    }
    
    /// 记录导航视图设置完成日志
    private func logNavigationViewSetupCompleted() {
        TLLog("✅ [骑行导航] 导航视图布局完成 | 显示更多按钮: \(viewConfiguration.showMoreButton) | 地图模式: \(viewConfiguration.mapViewModeType.rawValue)")
    }
    
    /// 记录导航开始准备日志
    private func logNavigationStarting() {
        TLLog("🚀 [骑行导航] 准备启动导航 | 延迟: \(viewConfiguration.navigationStartDelay)秒")
    }
    
    /// 记录导航已启动日志
    private func logNavigationStarted() {
        TLLog("✅ [骑行导航] 导航已启动 | 模拟导航模式 | 后台定位: 已启用")
    }
    
    /// 记录导航清理开始日志
    private func logNavigationCleaningUp() {
        TLLog("🧹 [骑行导航] 开始清理导航资源")
    }
    
    /// 记录导航清理完成日志
    private func logNavigationCleanupCompleted() {
        TLLog("✅ [骑行导航] 导航资源清理完成")
    }
    
    /// 记录视图模式切换日志
    /// - Parameters:
    ///   - from: 原模式
    ///   - to: 新模式
    private func logViewModeChanged(from: AMapNaviRideViewShowMode, to: AMapNaviRideViewShowMode) {
        TLLog("🔄 [骑行导航] 视图模式切换 | \(from.rawValue) → \(to.rawValue)")
    }
    
    /// 记录导航结束日志
    private func logNavigationEnded() {
        TLLog("🛑 [骑行导航] 导航结束 | 用户点击关闭按钮")
    }
}

// MARK: - AMapNaviRideViewDelegate

extension NavingBikeViewController: AMapNaviRideViewDelegate {
    
    /// 转向指示器视图点击回调
    /// - Parameter rideView: 骑行导航视图
    func rideViewTrunIndicatorViewTapped(_ rideView: AMapNaviRideView) {
        let currentMode = rideView.showMode
        let nextMode = getNextShowMode(from: currentMode)
        
        rideNavigationView.showMode = nextMode
        logViewModeChanged(from: currentMode, to: nextMode)
    }
    
    /// 关闭按钮点击回调
    /// - Parameter rideView: 骑行导航视图
    func rideViewCloseButtonClicked(_ rideView: AMapNaviRideView) {
        logNavigationEnded()
        cleanupNavigationResources()
        navigationController?.popViewController(animated: true)
    }
}

// MARK: - 向后兼容性扩展

extension NavingBikeViewController {
    /// 向后兼容：导航视图（已重命名为 rideNavigationView）
    @available(*, deprecated, renamed: "rideNavigationView", message: "请使用 rideNavigationView 属性")
    private var naviView: AMapNaviRideView {
        return rideNavigationView
    }
    
    /// 向后兼容：导航管理器（已重命名为 rideNavigationManager）
    @available(*, deprecated, renamed: "rideNavigationManager", message: "请使用 rideNavigationManager 属性")
    private var naviManager: AMapNaviRideManager {
        return rideNavigationManager
    }
}
