//
//  HapticIntensity.swift
//
//
//  Created by morse on 2023/6/30.
//

import Foundation
import UIKit

/// 震动反馈强度
public enum HapticIntensity: Int, CaseIterable, Hashable, Identifiable {
  public var id: Int {
    return rawValue
  }

  case softImpact = 0
  case lightImpact = 1
  case rigidImpact = 2
  case mediumImpact = 3
  case heavyImpact = 4

  public var text: String {
    switch self {
    case .softImpact:
      return /* 超轻 */ "eBuEtreFPjwp8COvkdTcvQ==".qr_decrypt()
    case .lightImpact:
      return /* 轻 */ "DyJOzYTPtPr1G4unhP4ebw==".qr_decrypt()
    case .rigidImpact:
      return /* 默认 */ "Tl1SPQS1qvPJ5dBJXdvAgw==".qr_decrypt()
    case .mediumImpact:
      return /* 较强 */ "3qIYtqVOmeb0MmViENlc0Q==".qr_decrypt()
    case .heavyImpact:
      return /* 强 */ "JNOPFEBdbviWTaPa3dgyCQ==".qr_decrypt()
    }
  }

  public func feedbackStyle() -> UIImpactFeedbackGenerator.FeedbackStyle {
    switch self {
    case .softImpact:
      return .soft
    case .lightImpact:
      return .light
    case .rigidImpact:
      return .rigid
    case .mediumImpact:
      return .medium
    case .heavyImpact:
      return .heavy
    }
  }
}
