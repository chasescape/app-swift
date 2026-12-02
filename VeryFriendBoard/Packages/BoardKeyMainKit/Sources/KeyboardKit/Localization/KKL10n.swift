//
//  KKL10n.swift
//  KeyboardKit
//
//  Created by Daniel Saidi on 2021-02-25.
//  Copyright © 2021-2023 Daniel Saidi. All rights reserved.
//
import UIKit

/**
 This enum defines keyboard-specific, localized texts.
 */
public enum KKL10n: String, CaseIterable, Identifiable {
  case
    done,
    go,
    join,
    next,
    ok,
    `return`,
    search,
    send,
    space,

    keyboardTypeAlphabetic,
    keyboardTypeNumeric,
    keyboardTypeSymbolic,

    searchEmoji
}

public extension KKL10n {
  /**
   The bundle to use to retrieve localized strings.

   You should only override this value when the entire set
   of localized texts should be loaded from another bundle.
   */
  static var bundle: Bundle = .hamsterKeyboard
}

public extension KKL10n {
  /**
   The item's unique identifier.
   */
  var id: String { rawValue }

  /**
   The item's localization key.
   */
  var key: String { rawValue }

  /**
   The item's localized text.
   */
  var text: String {
    Self.text(forKey: key)
  }

  /**
   Get the localized text for a certain ``KeyboardLocale``.
   */
  func text(for locale: KeyboardLocale) -> String {
    text
  }

  /**
   Get the localized text for a certain `Locale`.
   */
  func text(for locale: Locale) -> String {
    text
  }

  /**
   Get a localized text for a certain ``KeyboardLocale``.
   */
  static func text(forKey key: String, locale: KeyboardLocale) -> String {
    text(forKey: key)
  }

  /**
   Get a localized text for a certain `Locale`.
   */
  static func text(forKey key: String, locale: Locale) -> String {
    text(forKey: key)
  }

  /**
   Get text for key directly.
   */
  static func text(forKey key: String) -> String {
    switch key {
    case "locale": return "zh-Hans"
    case "done": return "完成"
    case "go": return "前往"
    case "join": return "加入"
    case "ok": return "确定"
    case "return": return "换行"
    case "search": return "搜索"
    case "space": return "空格"
    case "send": return "发送"
    case "next": return "next"

    case "keyboardTypeAlphabetic": return "英"
    case "keyboardTypeNumeric": return "123"
    case "keyboardTypeSymbolic": return "#+="

    case "keyboard.action.switchInputSchema": return "#方案切换"

    case "frequent": return "常用"
    case "ascii": return "英文"
    case "cn": return "中文"
    case "math": return "数学"
    case "special": return "特殊"
    case "unit": return "单位"
    case "list": return "列表"
    case "pinyin": return "拼音"
    case "bopomofo": return "注音"
    case "radical": return "部首"
    case "grease": return "希腊"
    case "rusa": return "俄文"
    case "lation": return "拉丁"
    case "korea": return "韩文"
    case "phonetic": return "音标"
    case "kaomoji": return "颜文字"
    case "jp": return "片假"

    case "searchEmoji": return "搜索Emoji"
    default: return key
    }
  }
}
