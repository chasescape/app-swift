//
//  BoardManager.swift
//  HamsterKit
//

import CoreGraphics
import Foundation
import UIKit

public class BoardManager {
  public static let shared = BoardManager()
  public static let defaultKeyboardSortOrder = [/* pinyin9 */ "7/4apis5V/mMoLLI65PZQg==".qr_decrypt(), /* pinyin26 */ "YGlmc83X5/y5rlfoK6Ozpw==".qr_decrypt(), /* english26 */ "AngSTbntJClGASckVaR+Rw==".qr_decrypt()]
  public static let defaultVoiceLanguageId = /* zh-CN */ "M/mNhJx95qfnwHvzC9mq1w==".qr_decrypt()
  public static let sortOrderChangedDarwinNotificationName = "com.veryfriendboard.keyboard_sort_order_changed" as CFString

  public static func postSortOrderChangedNotification() {
    let center = CFNotificationCenterGetDarwinNotifyCenter()
    CFNotificationCenterPostNotification(
      center,
      CFNotificationName(rawValue: sortOrderChangedDarwinNotificationName),
      nil,
      nil,
      true
    )
  }
  
  public static var isTestEnvironment: Bool {
    let bundleId = Bundle.main.bundleIdentifier?.lowercased() ?? ""
    return bundleId.contains("test") || bundleId.contains("debug")
  }
  
  public var currentSuiteName: String {
    let suiteName = Self.isTestEnvironment ? "group.com.compl.test.encom" : "group.com.compl.encom"
    print("💾 [BoardManager] current suiteName: \(suiteName)")
    return suiteName
  }
  
  private var defaultSuite: UserDefaults? {
    return UserDefaults(suiteName: currentSuiteName)
  }
  private let keyboardSortOrderKey = /* keyboardSortOrder */ "7gH5ioDsIHVe/0ZFd9o/wOi9lzxX9UiWpv3hATcJZL4=".qr_decrypt()
  private let keyboardVoiceDefaultLanguageKey = /* keyboard_voice_default_language_id */ "6RtWjb6jADQVq/hOSTTgy/dlqGTKbsFNRSjYZQJ3JVvbrsC74Jyb9gkn2OpRf3BZ".qr_decrypt()
  private let keyboardInputBroadcastKey = "keyboard_input_broadcast_enabled"
  private let deviceIdKey = /* board_device_id */ "AW312+xc0KxcUX7MEpIbDQ==".qr_decrypt()
  private let gatewayKey = /* board_gateway */ "rgnfzW/UUsC65pJwA0mcPg==".qr_decrypt()
  private let productCodeKey = /* board_product_code */ "arDf4HhQdpqY/AhLjWPuy8aBQ/1MotIQFyRoILzbvPQ=".qr_decrypt()
  private let hostBundleIdKey = "lastHostBundleID"
    
  public var productID: String {
    get {
      return getProductCode()
    }
    set {
      setProductCode(newValue)
    }
  }
  
  private init() {}

  /// 设置背景类型 (1-8)
  public func setBackType(type: Int) {
    if type < 1 || type > 8 {
      return
    }
    defaultSuite?.set(type, forKey: /* typeInt */ "rCn6ka9m4qJB+ZG2BWRMsg==".qr_decrypt())
  }

  /// 获取背景类型 (默认返回 1)
  public func getBackType() -> Int {
    let type = defaultSuite?.value(forKey: /* typeInt */ "rCn6ka9m4qJB+ZG2BWRMsg==".qr_decrypt()) as? Int ?? 1
    return (1...8).contains(type) ? type : 1
  }

  /// 获取候选词字体大小 (默认 20.0pt，范围 18.0 - 30.0)
  public func getCandidateFontSize() -> CGFloat {
    let size = defaultSuite?.double(forKey: /* candidateFontSize */ "CNfThcnJyrAyuWHFhLX2oXrD23JVJe9NzC1s7AGmJko=".qr_decrypt()) ?? 20.0
    if size < 18.0 || size > 30.0 {
      return 20.0
    }
    return CGFloat(size)
  }

  /// 设置候选词字体大小
  public func setCandidateFontSize(_ size: CGFloat) {
    let clampedSize = min(max(size, 18.0), 30.0)
    defaultSuite?.set(Double(clampedSize), forKey: /* candidateFontSize */ "CNfThcnJyrAyuWHFhLX2oXrD23JVJe9NzC1s7AGmJko=".qr_decrypt())
  }

  /// 设置键盘排序
  public func setKeyboardSortOrder(_ order: [String]) {
    let sanitized = sanitizedKeyboardSortOrder(order)
    defaultSuite?.set(sanitized, forKey: keyboardSortOrderKey)
    defaultSuite?.synchronize()
    UserDefaults.standard.set(sanitized, forKey: keyboardSortOrderKey)
    UserDefaults.standard.synchronize()
    CFPreferencesAppSynchronize(kCFPreferencesCurrentApplication)
    
    Self.postSortOrderChangedNotification()
    NotificationCenter.default.post(name: NSNotification.Name("KeyboardSortOrderDidChange"), object: nil)
  }

  /// 获取键盘排序
  public func getKeyboardSortOrder() -> [String] {
    defaultSuite?.synchronize()
    UserDefaults.standard.synchronize()
    CFPreferencesAppSynchronize(kCFPreferencesCurrentApplication)
    
    let order = defaultSuite?.stringArray(forKey: keyboardSortOrderKey)
      ?? UserDefaults.standard.stringArray(forKey: keyboardSortOrderKey)
      ?? Self.defaultKeyboardSortOrder
    return sanitizedKeyboardSortOrder(order)
  }

  /// 设置语音输入默认语言
  public func setVoiceDefaultLanguageId(_ languageId: String) {
    guard !languageId.isEmpty else { return }
    defaultSuite?.set(languageId, forKey: keyboardVoiceDefaultLanguageKey)
  }

  /// 获取语音输入默认语言
  public func getVoiceDefaultLanguageId() -> String {
    let languageId = defaultSuite?.string(forKey: keyboardVoiceDefaultLanguageKey) ?? Self.defaultVoiceLanguageId
    return languageId.isEmpty ? Self.defaultVoiceLanguageId : languageId
  }

  /// 设置输入播报开关
  public func setInputBroadcastEnabled(_ enabled: Bool) {
    defaultSuite?.set(enabled, forKey: keyboardInputBroadcastKey)
    defaultSuite?.synchronize()
    UserDefaults.standard.set(enabled, forKey: keyboardInputBroadcastKey)
    UserDefaults.standard.synchronize()
  }

  /// 获取输入播报开关
  public func isInputBroadcastEnabled() -> Bool {
    defaultSuite?.synchronize()
    return defaultSuite?.bool(forKey: keyboardInputBroadcastKey)
      ?? UserDefaults.standard.bool(forKey: keyboardInputBroadcastKey)
      ?? false
  }

  /// 设置设备号
  public func setDeviceId(_ deviceId: String) {
    guard !deviceId.isEmpty else { return }
    defaultSuite?.set(deviceId, forKey: deviceIdKey)
  }

  /// 获取设备号
  public func getDeviceId() -> String {
    if let saved = defaultSuite?.string(forKey: deviceIdKey), !saved.isEmpty {
      return saved
    }
    return UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
  }

  /// 设置域名 (gateway)
  public func setGateway(_ gateway: String) {
    guard !gateway.isEmpty else { return }
    defaultSuite?.set(gateway, forKey: gatewayKey)
  }

  /// 获取域名
  public func getGateway() -> String {
    if let saved = defaultSuite?.string(forKey: gatewayKey), !saved.isEmpty {
      return saved
    }
    return Self.isTestEnvironment
      ? /* https://iostesthuyitool.jidiandian.cn */ "lOIZVbZgFRVbsAkFzIpSJZDxG8E2pnQxbCwE9Crrto9ClpFlJEzkI9U8mBT3VF42".qr_decrypt()
      : "https://app.guangzhouliangjing.com"
  }

  /// 设置产品号 (productCode)
  public func setProductCode(_ productCode: String) {
    guard !productCode.isEmpty else { return }
    defaultSuite?.set(productCode, forKey: productCodeKey)
    UserDefaults.standard.set(productCode, forKey: productCodeKey)
  }

  /// 获取产品号
  public func getProductCode() -> String {
    if let saved = defaultSuite?.string(forKey: productCodeKey), !saved.isEmpty {
      return saved
    }
    if let saved = UserDefaults.standard.string(forKey: productCodeKey), !saved.isEmpty {
      return saved
    }
    return Self.isTestEnvironment
      ? /* 134001 */ "mzr/ift1qewITl1brbmmRA==".qr_decrypt()
      : /* 134000 */ "4OtBgyrZMmvlAjS9/Z6y7Q==".qr_decrypt()
  }

  /// 设置宿主 App 包名 (hostBundleId)
  public func setHostBundleId(_ bundleId: String) {
    guard !bundleId.isEmpty else { return }
    defaultSuite?.set(bundleId, forKey: hostBundleIdKey)
    UserDefaults.standard.set(bundleId, forKey: hostBundleIdKey)
  }

  /// 获取宿主 App 包名
  public func getHostBundleId() -> String {
    if let saved = defaultSuite?.string(forKey: hostBundleIdKey), !saved.isEmpty {
      return saved
    }
    if let saved = UserDefaults.standard.string(forKey: hostBundleIdKey), !saved.isEmpty {
      return saved
    }
    return ""
  }

  /// 存储基础网络信息 (设备号、域名、产品号)
  public func storeBasicMessage(deviceId: String, gateway: String, productCode: String) {
    setDeviceId(deviceId)
    setGateway(gateway)
    setProductCode(productCode)
    print("💾 [BoardManager] storeBasicMessage 存储 -> 设备号: \(deviceId), 域名: \(gateway), 产品号: \(productCode)")
  }

  private func sanitizedKeyboardSortOrder(_ order: [String]) -> [String] {
    var seen = Set<String>()
    var result: [String] = []

    for item in order where Self.defaultKeyboardSortOrder.contains(item) && seen.insert(item).inserted {
      result.append(item)
    }

    for item in Self.defaultKeyboardSortOrder where seen.insert(item).inserted {
      result.append(item)
    }

    return result
  }
}
