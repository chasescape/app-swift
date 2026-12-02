//
//  SettingViewModel.swift
//  Hamster
//
//  Created by morse on 2023/6/13.
//

import Combine
import BoardKeyMainKit
import BoardCoreKit
import OSLog
import ProgressHUD
import UIKit

public class SettiBoardngsViewModel: ObservableObject {
  private var cancelable = Set<AnyCancellable>()
  private unowned let mainViewModel: BoardMainViewModel
  private let rimeViewModel: RimBoardeViewModel

  init(mainViewModel: BoardMainViewModel, rimeViewModel: RimBoardeViewModel) {
    self.mainViewModel = mainViewModel
    self.rimeViewModel = rimeViewModel
  }

  public var enableColorSchema: Bool {
    get {
      HamsterBoardApThingspDependencyContainer.shared.configuration.keyboard?.enableColorSchema ?? false
    }
    set {
      HamsterBoardApThingspDependencyContainer.shared.configuration.keyboard?.enableColorSchema = newValue
      HamsterBoardApThingspDependencyContainer.shared.applicationConfiguration.keyboard?.enableColorSchema = newValue
    }
  }

  public var enableAppleCloud: Bool {
    get {
      HamsterBoardApThingspDependencyContainer.shared.configuration.general?.enableAppleCloud ?? false
    }
    set {
      HamsterBoardApThingspDependencyContainer.shared.configuration.general?.enableAppleCloud = newValue
      HamsterBoardApThingspDependencyContainer.shared.applicationConfiguration.general?.enableAppleCloud = newValue
    }
  }
}

public extension SettiBoardngsViewModel {
  /// 启动加载数据
  public func loadAppData() async throws {
    // PATCH: 仓1.0版本处理
//    if let v1FirstRunning = UserDefaults.hamster._firstRunningForV1, v1FirstRunning == false {
////      await ProgressHUD.animate("迁移 1.0 配置中……", interaction: false)
//
//      var appConfig = HamsterAppDependencyContainer.shared.applicationConfiguration
//
//      // 读取 1.0 配置参数
//      _setupConfigurationForV1Update(configuration: &appConfig)
//
//      // merge 1.0 配置参数
//      var configuration = HamsterAppDependencyContainer.shared.configuration
//      configuration = try configuration.merge(with: appConfig, uniquingKeysWith: { _, appConfig in appConfig })
//
//      // 部署 RIME
//      try rimeViewModel.rimeContext.deployment(configuration: &configuration)
//
//      // 修改应用首次运行标志
//      UserDefaults.standard.isFirstRunning = false
//
//      /// 删除 V1 标识
//      UserDefaults.hamster._removeFirstRunningForV1()
//
//      HamsterAppDependencyContainer.shared.configuration = configuration
//      HamsterAppDependencyContainer.shared.applicationConfiguration = appConfig
//
////      await ProgressHUD.success("迁移完成", interaction: false, delay: 1.5)
//      return
//    }

    // 判断应用是否首次运行
    guard UserDefaults.standard.isFirstRunning else { return }

    // 判断是否首次运行
//    await ProgressHUD.animate("初次启动，需要编译输入方案，请耐心等待……", interaction: false)

    // 首次启动始化输入方案目录
    do {
      try FileManager.initSandboxUserDataDirectory(override: true, unzip: true)
      try FileManager.initSandboxBackupDirectory(override: true)
    } catch {
      Logger.statistics.error("rime init file directory error: \(error.localizedDescription)")
      throw error
    }

    var configuration = HamsterBoardApThingspDependencyContainer.shared.configuration

    // 部署 RIME
    try rimeViewModel.rimeContext.deployment(configuration: &configuration)

    // TODO: 内置雾凇方案，将默认选择方案改为雾凇拼音
    let rimeSchema = BoarRimeTargetSchema(schemaId: /* rime_ice */ "oB2XWTsVbWQZuQCVjwz0mQ==".qr_decrypt(), schemaName: /* 雾凇拼音 */ "40n1SNnfc2S3OflE246Jpg==".qr_decrypt())
    rimeViewModel.rimeContext.selectSchemas = [rimeSchema]
    rimeViewModel.rimeContext.currentSchema = rimeSchema

    // 修改应用首次运行标志
    UserDefaults.standard.isFirstRunning = false

    HamsterBoardApThingspDependencyContainer.shared.configuration = configuration

//    await ProgressHUD.success("部署完成", interaction: false, delay: 1.5)
  }

  /// 仓1.0迁移配置参数
//  private func _setupConfigurationForV1Update(configuration: inout HamsterConfiguration) {
//    if let _showKeyPressBubble = UserDefaults.hamster._showKeyPressBubble {
//      configuration.keyboard?.displayButtonBubbles = _showKeyPressBubble
//    }
//
//    if let _enableKeyboardFeedbackSound = UserDefaults.hamster._enableKeyboardFeedbackSound {
//      configuration.keyboard?.enableKeySounds = _enableKeyboardFeedbackSound
//    }
//
//    if let _enableKeyboardFeedbackHaptic = UserDefaults.hamster._enableKeyboardFeedbackHaptic {
//      configuration.keyboard?.enableHapticFeedback = _enableKeyboardFeedbackHaptic
//    }
//
//    if let _showKeyboardDismissButton = UserDefaults.hamster._showKeyboardDismissButton {
//      configuration.toolbar?.displayKeyboardDismissButton = _showKeyboardDismissButton
//    }
//
//    if let _showSemicolonButton = UserDefaults.hamster._showSemicolonButton {
//      configuration.keyboard?.displaySemicolonButton = _showSemicolonButton
//    }
//
//    if let _showSpaceLeftButton = UserDefaults.hamster._showSpaceLeftButton {
//      configuration.keyboard?.displaySpaceLeftButton = _showSpaceLeftButton
//    }
//
//    if let _spaceLeftButtonValue = UserDefaults.hamster._spaceLeftButtonValue {
//      configuration.keyboard?.keyValueOfSpaceLeftButton = _spaceLeftButtonValue
//    }
//
//    if let _showSpaceRightButton = UserDefaults.hamster._showSpaceRightButton {
//      configuration.keyboard?.displaySpaceRightButton = _showSpaceRightButton
//    }
//
//    if let _spaceRightButtonValue = UserDefaults.hamster._spaceRightButtonValue {
//      configuration.keyboard?.keyValueOfSpaceRightButton = _spaceRightButtonValue
//    }
//
//    if let _showSpaceRightSwitchLanguageButton = UserDefaults.hamster._showSpaceRightSwitchLanguageButton {
//      configuration.keyboard?.displayChineseEnglishSwitchButton = _showSpaceRightSwitchLanguageButton
//    }
//
//    if let _switchLanguageButtonInSpaceLeft = UserDefaults.hamster._switchLanguageButtonInSpaceLeft {
//      configuration.keyboard?.chineseEnglishSwitchButtonIsOnLeftOfSpaceButton = _switchLanguageButtonInSpaceLeft
//    }
//
//    if let _rimeMaxCandidateSize = UserDefaults.hamster._rimeMaxCandidateSize {
//      configuration.rime?.maximumNumberOfCandidateWords = _rimeMaxCandidateSize
//    }
//
//    if let _rimeCandidateTitleFontSize = UserDefaults.hamster._rimeCandidateTitleFontSize {
//      configuration.toolbar?.candidateWordFontSize = _rimeCandidateTitleFontSize
//    }
//
//    if let _rimeCandidateCommentFontSize = UserDefaults.hamster._rimeCandidateCommentFontSize {
//      configuration.toolbar?.candidateCommentFontSize = _rimeCandidateCommentFontSize
//    }
//
//    if let _candidateBarHeight = UserDefaults.hamster._candidateBarHeight {
//      configuration.toolbar?.heightOfToolbar = _candidateBarHeight
//    }
//
//    if let _rimeSimplifiedAndTraditionalSwitcherKey = UserDefaults.hamster._rimeSimplifiedAndTraditionalSwitcherKey {
//      configuration.rime?.keyValueOfSwitchSimplifiedAndTraditional = _rimeSimplifiedAndTraditionalSwitcherKey
//    }
//
//    if let _enableInputEmbeddedMode = UserDefaults.hamster._enableInputEmbeddedMode {
//      configuration.keyboard?.enableEmbeddedInputMode = _enableInputEmbeddedMode
//    }
//
//    if let _enableKeyboardAutomaticallyLowercase = UserDefaults.hamster._enableKeyboardAutomaticallyLowercase {
//      configuration.keyboard?.lockShiftState = !_enableKeyboardAutomaticallyLowercase
//    }
//
//    if let _rimeSimplifiedAndTraditionalSwitcherKey = UserDefaults.hamster._rimeSimplifiedAndTraditionalSwitcherKey {
//      configuration.rime?.keyValueOfSwitchSimplifiedAndTraditional = _rimeSimplifiedAndTraditionalSwitcherKey
//    }
//
//    if let _keyboardSwipeGestureSymbol = UserDefaults.hamster._keyboardSwipeGestureSymbol {
//      let translateShortCommand = { (name: String) -> ShortcutCommand? in
//        if name.trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("#") {
//          return ShortcutCommand(rawValue: name)
//        }
//        return nil
//      }
//
//      var keySwipeMap = [KeyboardAction: [KeySwipe]]()
//      for (fullKey, fullValue) in _keyboardSwipeGestureSymbol {
//        let value = fullValue.trimmingCharacters(in: .whitespacesAndNewlines)
//        guard !value.isEmpty else { continue }
//
//        var key = fullKey.trimmingCharacters(in: .whitespacesAndNewlines)
//        let suffix = String(key.removeLast())
//        let action: KeyboardAction = .character(key.lowercased())
//
//        var direction: KeySwipe.Direction
//        switch suffix {
//        case Self._SlideUp:
//          direction = .up
//        case Self._SlideDown:
//          direction = .down
//        case Self._SlideLeft:
//          direction = .left
//        case Self._SlideRight:
//          direction = .right
//        default: continue
//        }
//
//        var keySwipe: KeySwipe
//        if let command = translateShortCommand(value) {
//          keySwipe = KeySwipe(direction: direction, action: .shortCommand(command), label: .empty)
//        } else {
//          keySwipe = KeySwipe(direction: direction, action: .character(value), label: .empty)
//        }
//
//        if var value = keySwipeMap[action] {
//          value.append(keySwipe)
//          keySwipeMap[action] = value
//        } else {
//          keySwipeMap[action] = [keySwipe]
//        }
//      }
//
//      let keys = keySwipeMap.map { key, value in Key(action: key, swipe: value) }
//      if let index = configuration.swipe?.keyboardSwipe?.firstIndex(where: { $0.keyboardType?.isChinese ?? false }) {
//        configuration.swipe?.keyboardSwipe?[index] = KeyboardSwipe(keyboardType: .chinese(.lowercased), keys: keys)
//      } else {
//        configuration.swipe?.keyboardSwipe?.append(KeyboardSwipe(keyboardType: .chinese(.lowercased), keys: keys))
//      }
//    }
//  }
}

extension SettiBoardngsViewModel {
  static let _SlideUp = /* ↑ */ "aMHLfV2PhpKSYlCmcVSNNw==".qr_decrypt() // 表示上滑 Upwards Arrow: https://www.compart.com/en/unicode/U+2191
  static let _SlideDown = /* ↓ */ "xHIAOy+zQMG6eIH/YKst6Q==".qr_decrypt() // 表示下滑 Downwards Arrow: https://www.compart.com/en/unicode/U+2193
  static let _SlideLeft = /* ← */ "VxI/p2Dg01i/M8HN4izMUQ==".qr_decrypt() // 表示左滑 Leftwards Arrow: https://www.compart.com/en/unicode/U+2190
  static let _SlideRight = /* → */ "eijPRtgTq9xqgFOQPsVggA==".qr_decrypt() // 表示右滑 Rightwards Arrow: https://www.compart.com/en/unicode/U+2192
}
