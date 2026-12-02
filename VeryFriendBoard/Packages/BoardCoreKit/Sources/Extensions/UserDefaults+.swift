//
//  UserDefaults.swift
//
//
//  Created by morse on 2023/7/3.
//

import Foundation
import OSLog
import Yams

/// UserDefault 扩展
public extension UserDefaults {
  /// AppGroup 共享 UserDefaults
  static var hamster: UserDefaults {
    guard !BoardConstants.appGrouKye1pName.isEmpty,
          let suite = UserDefaults(suiteName: BoardConstants.appGrouKye1pName) else {
      return .standard
    }
    return suite
  }

  // MARK: - 好用键盘 1.0 版本相关参数

  func _removeFirstRunningForV1() {
    removeObject(forKey: Self._appFirstLaunchForV1)
  }

  /// 应用首次运行检测（仓 1.0 版本）
  var _firstRunningForV1: Bool? {
    if object(forKey: Self._appFirstLaunchForV1) != nil {
      return bool(forKey: Self._appFirstLaunchForV1)
    }
    return nil
  }

  /// 是否开启划动（仓 1.0 版本）
  var _enableKeyboardSwipeGestureSymbol: Bool? {
    if object(forKey: Self._enableKeyboardSwipeGestureSymbol) != nil {
      return bool(forKey: Self._enableKeyboardSwipeGestureSymbol)
    }
    return nil
  }

  /// 划动配置参数（仓 1.0 版本）
  var _keyboardSwipeGestureSymbol: [String: String]? {
    if object(forKey: Self._keyboardSwipeGestureSymbol) != nil {
      return object(forKey: Self._keyboardSwipeGestureSymbol) as? [String: String]
    }
    return nil
  }

  /// 是否显示按键气泡（仓 1.0 版本）
  var _showKeyPressBubble: Bool? {
    if object(forKey: Self._showKeyPressBubble) != nil {
      return bool(forKey: Self._showKeyPressBubble)
    }
    return nil
  }

  /// 是否开启键盘声音（仓 1.0 版本）
  var _enableKeyboardFeedbackSound: Bool? {
    if object(forKey: Self._enableKeyboardFeedbackSound) != nil {
      return bool(forKey: Self._enableKeyboardFeedbackSound)
    }
    return nil
  }

  /// 是否开启键盘震动（仓 1.0 版本）
  var _enableKeyboardFeedbackHaptic: Bool? {
    if object(forKey: Self._enableKeyboardFeedbackHaptic) != nil {
      return bool(forKey: Self._enableKeyboardFeedbackHaptic)
    }
    return nil
  }

  /// 是否显示键盘收起按键（仓 1.0 版本）
  var _showKeyboardDismissButton: Bool? {
    if object(forKey: Self._showKeyboardDismissButton) != nil {
      return bool(forKey: Self._showKeyboardDismissButton)
    }
    return nil
  }

  /// 是否显示分号键（仓 1.0 版本）
  var _showSemicolonButton: Bool? {
    if object(forKey: Self._showSemicolonButton) != nil {
      return bool(forKey: Self._showSemicolonButton)
    }
    return nil
  }

  /// 是否显示空格左边按键（仓 1.0 版本）
  var _showSpaceLeftButton: Bool? {
    if object(forKey: Self._showSpaceLeftButton) != nil {
      return bool(forKey: Self._showSpaceLeftButton)
    }
    return nil
  }

  /// 空格左边按键键值（仓 1.0 版本）
  var _spaceLeftButtonValue: String? {
    if object(forKey: Self._spaceLeftButtonValue) != nil {
      return string(forKey: Self._spaceLeftButtonValue)
    }
    return nil
  }

  /// 是否显示空格右边按键（仓 1.0 版本）
  var _showSpaceRightButton: Bool? {
    if object(forKey: Self._showSpaceRightButton) != nil {
      return bool(forKey: Self._showSpaceRightButton)
    }
    return nil
  }

  /// 空格右边按键键值（仓 1.0 版本）
  var _spaceRightButtonValue: String? {
    if object(forKey: Self._spaceRightButtonValue) != nil {
      return string(forKey: Self._spaceRightButtonValue)
    }
    return nil
  }

  /// 是否显示空格右边中英文切换键（仓 1.0 版本）
  var _showSpaceRightSwitchLanguageButton: Bool? {
    if object(forKey: Self._showSpaceRightSwitchLanguageButton) != nil {
      return bool(forKey: Self._showSpaceRightSwitchLanguageButton)
    }
    return nil
  }

  /// 中英切换按键位于空格是否位于左侧（仓 1.0 版本）
  var _switchLanguageButtonInSpaceLeft: Bool? {
    if object(forKey: Self._switchLanguageButtonInSpaceLeft) != nil {
      return bool(forKey: Self._switchLanguageButtonInSpaceLeft)
    }
    return nil
  }

  /// rime 候选字最大数量（仓 1.0 版本）
  var _rimeMaxCandidateSize: Int? {
    if object(forKey: Self._rimeMaxCandidateSize) != nil {
      return integer(forKey: Self._rimeMaxCandidateSize)
    }
    return nil
  }

  /// rime 候选字Title字体大小（仓 1.0 版本）
  var _rimeCandidateTitleFontSize: Int? {
    if object(forKey: Self._rimeCandidateTitleFontSize) != nil {
      return integer(forKey: Self._rimeCandidateTitleFontSize)
    }
    return nil
  }

  /// rime 候选字 Comment 字体大小（仓 1.0 版本）
  var _rimeCandidateCommentFontSize: Int? {
    if object(forKey: Self._rimeCandidateCommentFontSize) != nil {
      return integer(forKey: Self._rimeCandidateCommentFontSize)
    }
    return nil
  }

  /// 候选栏高度（仓 1.0 版本）
  var _candidateBarHeight: Int? {
    if object(forKey: Self._candidateBarHeight) != nil {
      return integer(forKey: Self._candidateBarHeight)
    }
    return nil
  }

  /// RIME 简繁切换的key（仓 1.0 版本）
  var _rimeSimplifiedAndTraditionalSwitcherKey: String? {
    if object(forKey: Self._rimeSimplifiedAndTraditionalSwitcherKey) != nil {
      return string(forKey: Self._rimeSimplifiedAndTraditionalSwitcherKey)
    }
    return nil
  }

  /// 嵌入模式（仓 1.0 版本）
  var _enableInputEmbeddedMode: Bool? {
    if object(forKey: Self._enableInputEmbeddedMode) != nil {
      return bool(forKey: Self._enableInputEmbeddedMode)
    }
    return nil
  }

  /// 键盘是否自动小写（仓 1.0 版本）
  var _enableKeyboardAutomaticallyLowercase: Bool? {
    if object(forKey: Self._enableKeyboardAutomaticallyLowercase) != nil {
      return bool(forKey: Self._enableKeyboardAutomaticallyLowercase)
    }
    return nil
  }

  // MARK: - 好用键盘 2.0

  /// 应用首次运行
  var isFirstRunning: Bool {
    get {
      if object(forKey: Self.isFirstRunningOfKey) != nil {
        return bool(forKey: Self.isFirstRunningOfKey)
      }
      return true
    }
    set {
      setValue(newValue, forKey: Self.isFirstRunningOfKey)
      Logger.statistics.debug("save isFirstRunning: \(newValue)")
    }
  }

  /// 是否覆盖 RIME 的用户数据目录
  var overrideRimeDirectory: Bool {
    get {
      if object(forKey: Self.overrideRimeDirectoryOfKey) != nil {
        return bool(forKey: Self.overrideRimeDirectoryOfKey)
      }
      return true
    }
    set {
      setValue(newValue, forKey: Self.overrideRimeDirectoryOfKey)
      Logger.statistics.debug("save overrideRimeDirectory: \(newValue)")
    }
  }

  /// RIME: 输入方案列表
  var schemas: [BoarRimeTargetSchema] {
    get {
      // 对数组类型且为Struct值需要特殊处理
      if let data = data(forKey: Self.schemasForKey), let array = try? JSONDecoder().decode([BoarRimeTargetSchema].self, from: data) {
        return array
      } else {
        return []
      }
    }
    set {
      if let data = try? JSONEncoder().encode(newValue) {
        UserDefaults.hamster.set(data, forKey: Self.schemasForKey)
        Logger.statistics.debug("save schemas: \(newValue)")
      }
    }
  }

  /// RIME: 用户选择输入方案列表
  var selectSchemas: [BoarRimeTargetSchema] {
    get {
      // 对数组类型且为Struct值需要特殊处理
      if let data = data(forKey: Self.selectSchemasForKey), let array = try? JSONDecoder().decode([BoarRimeTargetSchema].self, from: data) {
        return array
      } else {
        return []
      }
    }
    set {
      if let data = try? JSONEncoder().encode(newValue) {
        UserDefaults.hamster.set(data, forKey: Self.selectSchemasForKey)
        Logger.statistics.debug("save selectSchemas: \(newValue)")
      }
    }
  }

  /// RIME: 当前输入方案Schema
  var currentSchema: BoarRimeTargetSchema? {
    get {
      // 对数组类型且为Struct值需要特殊处理
      if let data = data(forKey: Self.currentSchemaForKey), let schema = try? JSONDecoder().decode(BoarRimeTargetSchema.self, from: data) {
        return schema
      } else {
        return nil
      }
    }
    set {
      if let data = try? JSONEncoder().encode(newValue) {
        UserDefaults.hamster.set(data, forKey: Self.currentSchemaForKey)
        Logger.statistics.debug("save currentSchema: \(data)")
      }
    }
  }

  /// RIME: 最近一次输入方案的Schema
  var latestSchema: BoarRimeTargetSchema? {
    get {
      // 对数组类型且为Struct值需要特殊处理
      if let data = data(forKey: Self.latestSchemaForKey), let schema = try? JSONDecoder().decode(BoarRimeTargetSchema.self, from: data) {
        return schema
      } else {
        return nil
      }
    }
    set {
      if let data = try? JSONEncoder().encode(newValue) {
        UserDefaults.hamster.set(data, forKey: Self.latestSchemaForKey)
        Logger.statistics.debug("save latestSchema: \(data)")
      }
    }
  }

  /// RIME Switch key
  var hotKeys: [String] {
    get {
      // 对数组类型且为Struct值需要特殊处理
      if let keys = array(forKey: Self.hotKeys) as? [String] {
        return keys
      } else {
        return [/* f4 */ "YF3yE58qKxMhLWzqGs9p6g==".qr_decrypt()]
      }
    }
    set {
      set(newValue, forKey: Self.hotKeys)
    }
  }
}

extension UserDefaults {
  // MARK: - 1.0 版本

  private static let _appFirstLaunchForV1 = /* app.launch.isFirst */ "4liyfgdHNPPui75N5eEpD97BgyfLhcGZeL1D1ztst+Y=".qr_decrypt()
  // 是否显示按键气泡
  private static let _showKeyPressBubble = /* view.keyboard.showKeyPressBubble */ "EoUZ3UzAYxLeGv0wjM+btXy2+G8Y+C0Obj6Yw3csMoujboJznE74GmdykXo+QVNM".qr_decrypt()
  // 是否开启键盘声音
  private static let _enableKeyboardFeedbackSound = /* app.keyboard.feedback.sound */ "E/uijJ67A1OmzG6IDIGg3PvvRQCrraFhHniLKma1FEs=".qr_decrypt()
  // 是否开启键盘震动
  private static let _enableKeyboardFeedbackHaptic = /* app.keyboard.feedback.haptic */ "E/uijJ67A1OmzG6IDIGg3Fpo/RPtGBcMUpL0pTLuOSw=".qr_decrypt()
  // 是否显示键盘收起按键
  private static let _showKeyboardDismissButton = /* app.keyboard.showDismissButton */ "VDVBZHoGHeO0pdFrahhhaoCpq9kLYT6v9B7gcIIvl+0=".qr_decrypt()
  // 是否显示分号键
  private static let _showSemicolonButton = /* app.keyboard.showSemicolonButton */ "VDVBZHoGHeO0pdFrahhhauA5Y8ItluV15pO+CBdihf8ZDwJctHxhCf4q2+TIQQ0z".qr_decrypt()
  // 是否显示空格左边按键
  private static let _showSpaceLeftButton = /* app.keyboard.showSpaceLeftButton */ "VDVBZHoGHeO0pdFrahhhattrlIGolXLo6Bzl/rMYuAfgmFiwYxwtLR1PKhhbp50d".qr_decrypt()
  // 空格左边按键键值
  private static let _spaceLeftButtonValue = /* app.keyboard.spaceLeftButtonValue */ "BkRNkUNM8+DCq0E8B476FfbJaUXBuPP2gA5nm8lGWUiLiT5ZHFQgQ9/GScnuHy0b".qr_decrypt()
  // 是否显示空格右边按键
  private static let _showSpaceRightButton = /* app.keyboard.showSpaceRightButton */ "VDVBZHoGHeO0pdFrahhhauNs8myg8zjr3l5GPM6wwLjb4/tKQKT4E2cb+yrx6+Ct".qr_decrypt()
  // 空格右边按键键值
  private static let _spaceRightButtonValue = /* app.keyboard.spaceRightButtonValue */ "BkRNkUNM8+DCq0E8B476FclCLYIrgQHG+TSjHo5tseH/CPe+F+WpUQ7tNNanMjmk".qr_decrypt()
  // 是否显示空格右边中英文切换键
  private static let _showSpaceRightSwitchLanguageButton = /* app.keyboard.showSpaceRightSwitchLanguageButton */ "VDVBZHoGHeO0pdFrahhhai/ofruiySB6PSlGkVkfgg7u+n1AWzJIdIHvglWcam9Y".qr_decrypt()
  // 中英切换按键位于空格是否位于左侧
  private static let _switchLanguageButtonInSpaceLeft = /* app.keyboard.switchLanguageButtonInSpaceLeft */ "N2QcDra8Raazh3oEOhKpJzfhpZ12pM5DeAfMhtkwbTSUtHJ/Ipfv12BElxg8U0wR".qr_decrypt()
  // rime 候选字最大数量
  private static let _rimeMaxCandidateSize = /* rime.maxCandidateSize */ "0l/AL8gnmc72pyEk1oRMxp1L99trwX1FTqy5YWM2maQ=".qr_decrypt()
  // rime 候选字Title字体大小
  private static let _rimeCandidateTitleFontSize = /* rime.candidateTitleFontSize */ "7QqHOgpvpQC4X+ItLvUDZYi+HKv5qqBRew6LQa96W08=".qr_decrypt()
  private static let _rimeCandidateCommentFontSize = /* rime.candidateCommentFontSize */ "pAHA+uWaSSYIUSTJdBlRefHyG8t4EUIdKMIV7FYuEXg=".qr_decrypt()
  // 候选栏高度
  private static let _candidateBarHeight = /* app.keyboard.candidateBarHeight */ "LorwAyRXxCk8n/c1OTXLS3RB2MavvIv/szGvfnSe79A=".qr_decrypt()
  // 是否开启划动手势
  private static let _enableKeyboardSwipeGestureSymbol = /* keyboard.enableSwipeGestureSymbol */ "MDG/jaQZ5xO9DdO+sQ9ZZRAtJKdT76Y9CPTbSFfaPrK2b8aaoXxVnpTyf2efq9Lq".qr_decrypt()
  // 划动输入符号
  private static let _keyboardSwipeGestureSymbol = /* keyboard.swipeGestureSymbol */ "j/899OSU/PaWid/l+YO982LtTAluPfeLwmPqF87VBUE=".qr_decrypt()
  // 简繁切换的值
  private static let _rimeSimplifiedAndTraditionalSwitcherKey = /* rime.rimeSimplifiedAndTraditionalSwitcherKey */ "eWfqeKoBeQWKdLB1qE/h1qF/JXnlAd4EtmKIBKKmVswceRN3AG9IHqYuM9EX69H/".qr_decrypt()
  // 嵌入模式
  private static let _enableInputEmbeddedMode = /* keyboard.enableInputEmbeddedMode */ "c/zUVRls4o4VX8oUqZi8QdJRJF7CQ/LBhiOE0q0HlHtJJt/GUEENd5uBka+Dhoxd".qr_decrypt()
  // Shift是否锁定
  private static let _enableKeyboardAutomaticallyLowercase = "keyboard.enableKeyboardAutomaticallyLowercase"

  // MARK: - 2.0 版本

  public static let isFirstRunningOfKey = /* com.ihsiao.apps.Hamster.UserDefaults.isFirstRunning */ "E91eCVxnA9AmeLXawAA0oWqLYEApU/7GI81irzEy2sC5uFeNuMNcFB+ek74BL/Nh/BRqG3HUo7UbBEZnu7TgZQ==".qr_decrypt()
  private static let overrideRimeDirectoryOfKey = /* com.ihsiao.apps.Hamster.UserDefaults.overrideRimeDirectory */ "E91eCVxnA9AmeLXawAA0oWqLYEApU/7GI81irzEy2sBdcYnN0iSNcyhgmlUBpg5ZWw/LDuJiyK5vzTlEr4n0nw==".qr_decrypt()
  private static let schemasForKey = /* com.ihsiao.apps.Hamster.UserDefault.keys.schemas */ "E91eCVxnA9AmeLXawAA0oWqLYEApU/7GI81irzEy2sB0PGWsPo2kMecTUWjxpeYp1eB6ppAnJFQaMH7CJA5JSQ==".qr_decrypt()
  private static let selectSchemasForKey = /* com.ihsiao.apps.Hamster.UserDefault.keys.selectSchemas */ "E91eCVxnA9AmeLXawAA0oWqLYEApU/7GI81irzEy2sCyOuXRMQ/ufDJffABlszMoB4WWyLRx58kj52sYC9iykg==".qr_decrypt()
  private static let currentSchemaForKey = /* com.ihsiao.apps.Hamster.UserDefault.keys.currentSchema */ "E91eCVxnA9AmeLXawAA0oWqLYEApU/7GI81irzEy2sDj3MG1B+3uy3QvLXAHoDQ5pvevdd4L1VfLOSEhsHR1zg==".qr_decrypt()
  private static let latestSchemaForKey = /* com.ihsiao.apps.Hamster.UserDefault.keys.latestSchemaForKey */ "E91eCVxnA9AmeLXawAA0oWqLYEApU/7GI81irzEy2sD1MW8gC9yaj7S86yDKqGj/G3e/vqAEBtwKZ/ZqTiUHHQ==".qr_decrypt()
  private static let hotKeys = /* com.ihsiao.apps.Hamster.UserDefault.keys.hotKeys */ "E91eCVxnA9AmeLXawAA0oWqLYEApU/7GI81irzEy2sBE4rhbxaf7yT4EMwuCb0wZraIfiP+vlKAqzLvsUY3F7A==".qr_decrypt()

  // MARK: - 补丁

  public static let patch_2_65 = /* com.ihsiao.apps.Hamster.patchState.2.0.0-65 */ "E91eCVxnA9AmeLXawAA0oYjbs/XdWNedQhsc8xKHuO4UOozLs7CcSS+yG6GA1v8l".qr_decrypt()
}
