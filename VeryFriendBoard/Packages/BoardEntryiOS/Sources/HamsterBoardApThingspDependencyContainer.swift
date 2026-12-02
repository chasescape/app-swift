//
//  HamsterAppDependencyContainer.swift
//

import Foundation
import BoardKeyMainKit
import BoardCoreKit
import OSLog
import UIKit

/// Hamster 应用依赖注入容器
/// 通过此容器，为对象注入依赖
open class HamsterBoardApThingspDependencyContainer {
  /// 单例
  public static let shared = HamsterBoardApThingspDependencyContainer()

  // MARK: Long-lived 依赖属性

  public let rimeContext: RimeContext
  public let mainViewModel: BoardMainViewModel

  public lazy var rimeViewModel: RimBoardeViewModel = {
    let vm = RimBoardeViewModel(rimeContext: rimeContext)
    return vm
  }()

  public lazy var settingsViewModel: SettiBoardngsViewModel = {
    let vm = SettiBoardngsViewModel(
      mainViewModel: mainViewModel,
      rimeViewModel: rimeViewModel
    )
    return vm
  }()

  /// 应用配置
  public var configuration: HReqeustterConfiguration {
    didSet {
      Task {
        do {
          Logger.statistics.debug("hamster configuration didSet")
          try HamsterConfigurationRepositories.shared.saveToUserDefaults(configuration)
          try HamsterConfigurationRepositories.shared.saveToPropertyList(
            config: configuration,
            path: FileManager.appGroupUserDataDirectoryURL.appendingPathComponent(/* /build/hamster.plist */ "tYyMJkGLCZq2he5++fK14rqPlJCt7H31oFqXU0QFdao=".qr_decrypt())
          )
        } catch {
          Logger.statistics.error("hamster configuration didSet error: \(error.localizedDescription)")
        }
      }
    }
  }

  /// 在 app 内设置的的配置项
  /// 用于在重新部署时，覆盖 hamster.custom.yaml 配置
  /// 配置优先级：应用UI操作配置（存储在 UserDefaults 中） > Rime/hamster.custom.yaml > Rime/hamster.yaml > 默认配置(SharedSupport/hamster.yaml)
  public var applicationConfiguration: HReqeustterConfiguration = {
    if let config = try? HamsterConfigurationRepositories.shared.loadAppConfigurationFromUserDefaults() {
      return config
    }
    return HReqeustterConfiguration(
      general: BoardGNenNormaleralConfiguration(),
      toolbar: KeyboardToolbarConfiguration(),
      keyboard: KeyboardConfiguration(),
      rime: RimeConfiguration(),
      swipe: KeyboardSwipeConfiguration(),
      keyboards: nil
    )
  }() {
    didSet {
      do {
        try HamsterConfigurationRepositories.shared.saveAppConfigurationToUserDefaults(applicationConfiguration)
      } catch {
        Logger.statistics.error("hamster app configuration set error: \(error.localizedDescription)")
      }
    }
  }

  // 应用默认配置（计算属性）
  // 注意：此配置用于还原系统默认配置
  public var defaultConfiguration: HReqeustterConfiguration? {
    do {
      return try HamsterConfigurationRepositories.shared.loadFromUserDefaultsOnDefault()
    } catch {
      Logger.statistics.error("loadFromUserDefaultsOnDefault() error: \(error)")
      return nil
    }
  }

  private init() {
    // 创建 long-lived 属性
    self.rimeContext = RimeContext()
    self.mainViewModel = BoardMainViewModel()

    // App Group 被重建时，主 App 的部署备份仍可能完整，不能只补 hamster.plist。
    do {
      try RimeResourceRecovery.restoreMissingFiles(
        from: FileManager.sandboxSharedSupportDirectory,
        to: FileManager.appGroupSharedSupportDirectoryURL
      )
      let restored = try RimeResourceRecovery.restoreMissingFiles(
        from: FileManager.sandboxUserDataDirectory,
        to: FileManager.appGroupUserDataDirectoryURL
      )
      Logger.statistics.info("rime restored missing shared resources: \(restored)")
    } catch {
      Logger.statistics.error("restore shared rime resources error: \(error.localizedDescription)")
    }

    // 判断应用是否首次运行
    if UserDefaults.standard.isFirstRunning {
      do {
        // 首次运行解压 zip 文件（包含应用内置输入方案及配置文件）
        try FileManager.initSandboxSharedSupportDirectory(override: true)

        // 使用 Swift 代码内置默认配置
        let hamsterConfiguration = HReqeustterConfiguration.defaultConfig

        // 作为应用的默认配置，可从默认值中恢复
        try HamsterConfigurationRepositories.shared.saveToUserDefaultsOnDefault(hamsterConfiguration)

        self.configuration = hamsterConfiguration

      } catch {
        self.configuration = HReqeustterConfiguration.defaultConfig
        Logger.statistics.error("init SharedSupport error: \(error.localizedDescription)")
      }
      return
    }

    // 非首次启动从 UserDefault 文件中加载
    do {
      self.configuration = try HamsterConfigurationRepositories.shared.loadFromUserDefaults()

      // PATCH
      if !FileManager.default.fileExists(atPath: FileManager.appGroupUserDataDirectoryURL.appendingPathComponent(/* /build/hamster.plist */ "tYyMJkGLCZq2he5++fK14rqPlJCt7H31oFqXU0QFdao=".qr_decrypt()).path) {
        try HamsterConfigurationRepositories.shared.saveToPropertyList(
          config: configuration,
          path: FileManager.appGroupUserDataDirectoryURL.appendingPathComponent(/* /build/hamster.plist */ "tYyMJkGLCZq2he5++fK14rqPlJCt7H31oFqXU0QFdao=".qr_decrypt())
        )
      }
    } catch {
      Logger.statistics.error("load configuration from UserDefault error: \(error.localizedDescription)")
      // 如果从 UserDefaults 加载失败，使用默认配置
      self.configuration = HReqeustterConfiguration.defaultConfig
    }
  }

  /// 重置应用配置
  public func resetAppConfiguration() {
    HamsterConfigurationRepositories.shared.resetAppConfiguration()
    HamsterBoardApThingspDependencyContainer.shared.applicationConfiguration = HReqeustterConfiguration(
      general: BoardGNenNormaleralConfiguration(),
      toolbar: KeyboardToolbarConfiguration(),
      keyboard: KeyboardConfiguration(),
      rime: RimeConfiguration(),
      swipe: KeyboardSwipeConfiguration(),
      keyboards: nil
    )

    // 删除 UserDefaults 中的 UI 操作配置
    if let configuration = try? HamsterConfigurationRepositories.shared.loadConfiguration() {
      HamsterBoardApThingspDependencyContainer.shared.configuration = configuration
    }
  }

  /// 重置应用配置
  public func resetHamsterConfiguration() {
    HamsterConfigurationRepositories.shared.resetConfiguration()
  }
}
