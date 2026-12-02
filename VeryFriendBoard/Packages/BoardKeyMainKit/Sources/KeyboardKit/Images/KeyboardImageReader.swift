//
//  KeyboardImageReader.swift
//  KeyboardKit
//
//  Created by Daniel Saidi on 2020-03-11.
//  Copyright © 2020-2023 Daniel Saidi. All rights reserved.
//

import UIKit

/**
 This protocol can be implemented by any type that should be
 able to access keyboard-specific images.

 该协议可以由任何能够访问键盘特定图像的类型来实现。

 This protocol is implemented by `UIImage`. This means that it
 is possible to use e.g. `Image.keyboardSettings` to get the
 standard keyboard settings icon.

 该协议由 `UIImage` 实现。这意味着可以使用 `UIImage.keyboardSettings` 来获取标准键盘设置图标。
 */
public protocol KeyboardImageReader {}

public class HamsterUIImage: KeyboardImageReader {
  public static let shared = HamsterUIImage()
  private init() {}
  public lazy var keyboard: UIImage = .init(systemName: /* keyboard */ "rbabe9j+6+SgSHuHrIUGYA==".qr_decrypt())!
  public lazy var keyboardBackspace: UIImage = .init(systemName: /* delete.left */ "373AgECl/+uVczX6dZ3h+A==".qr_decrypt())!
  public lazy var keyboardBackspaceRtl: UIImage = .init(systemName: /* delete.right */ "IoIDJf23Kf6SY3U3ycn2jA==".qr_decrypt())!
  public lazy var keyboardCommand: UIImage = .init(systemName: /* command */ "b03bZt0wzNsZWAPeW33/UA==".qr_decrypt())!
  public lazy var keyboardControl: UIImage = .init(systemName: /* control */ "UE0cEnmEnzh8k5f9Zheu/w==".qr_decrypt())!
  public lazy var keyboardDictation: UIImage = .init(systemName: /* mic */ "yxObTT6eyZedwa9clhu55Q==".qr_decrypt())!
  public lazy var keyboardDismiss: UIImage = .init(systemName: /* keyboard.chevron.compact.down */ "wesJyjZjFcu+ZbskU5vfeHILOtoIswlR3Nerq69MRwQ=".qr_decrypt())!
  public lazy var keyboardEmail: UIImage = .init(systemName: /* envelope */ "TqNLr2lAw7PF6mMChCOYIg==".qr_decrypt())!
  public lazy var keyboardEmoji: UIImage = .asset(/* keyboardEmoji */ "PfyPcTMPwrVcw/ijkqP4dQ==".qr_decrypt())!
  public lazy var keyboardStateChinese: UIImage = .asset(/* chineseState */ "JkfYoPOsy/dGrcobZ0Z4TA==".qr_decrypt())!
  public lazy var keyboardStateEnglish: UIImage = .asset(/* englishState */ "uBDruA76h1wGlzCLxTJjlw==".qr_decrypt())!
  public lazy var keyboardEmojiSymbol: UIImage = .init(systemName: /* face.smiling */ "KS3AuJwd31utMowO6SIkuQ==".qr_decrypt())!
  public lazy var keyboardGlobe: UIImage = .init(systemName: /* globe */ "5Wknr4C7ssxXQOb6TEtCfw==".qr_decrypt())!
  public lazy var keyboardImages: UIImage = .init(systemName: /* photo */ "5v3QWQNTr0zOohvXAl1pUw==".qr_decrypt())!
  public lazy var keyboardLeft: UIImage = .init(systemName: /* arrow.left */ "CiDPzuY2ayZFLFmyzc8+qg==".qr_decrypt())!
  public lazy var keyboardNewline: UIImage = .init(systemName: /* arrow.turn.down.left */ "+vbnJesv3wZHGol/FaY1mJNaitWXU6T+5+7lWfdeB/A=".qr_decrypt())!
  public lazy var keyboardNewlineRtl: UIImage = .init(systemName: /* arrow.turn.down.right */ "+vbnJesv3wZHGol/FaY1mEQqqKrJlRgqv2NvDe0KEKE=".qr_decrypt())!
  public lazy var keyboardOption: UIImage = .init(systemName: /* option */ "kkLFxG9oO1JvK2gvBpOJYw==".qr_decrypt())!
  public lazy var keyboardRedo: UIImage = .init(systemName: /* arrow.uturn.right */ "N6136I930QA32DkWwPk3++1nI+Bsf/lD2ros4oL8l9k=".qr_decrypt())!
  public lazy var keyboardRight: UIImage = .init(systemName: /* arrow.right */ "BkXPGdZgidMf9bZZSbg6zA==".qr_decrypt())!
  public lazy var keyboardSettings: UIImage = .init(systemName: /* gearshape */ "S5ZsjDAbTKcobAUfMJdZRQ==".qr_decrypt())!
  public lazy var keyboardShiftCapslocked: UIImage = .init(systemName: /* capslock.fill */ "3lJegSP1GhNMDomzjKJfgA==".qr_decrypt())!
  public lazy var keyboardShiftLowercased: UIImage = .init(systemName: /* shift */ "p6BwEL8J400fBmJooPRKOw==".qr_decrypt())!
  public lazy var keyboardShiftUppercased: UIImage = .init(systemName: /* shift.fill */ "eG7uBATeUHgSF+xjs1d6uw==".qr_decrypt())!
  public lazy var keyboardTab: UIImage = .init(systemName: /* arrow.right.to.line */ "ZrjDg4UnJGrivH2YX0+p7JWgPj74XaJlzySrLPcKhNg=".qr_decrypt())!
  public lazy var keyboardUndo: UIImage = .init(systemName: /* arrow.uturn.left */ "+WuMXeP+roIa+6rYis4ixlUltER4RCj30w7cLHEZCIw=".qr_decrypt())!
  public lazy var keyboardZeroWidthSpace: UIImage = .init(systemName: /* circle.dotted */ "HJWzuS9oAZjEIQGpyf4MyQ==".qr_decrypt())!

  public func keyboardNewline(for locale: Locale) -> UIImage {
    locale.isLeftToRight ? self.keyboardNewline : self.keyboardNewlineRtl
  }
}

extension UIImage {
  static func asset(_ name: String) -> UIImage? {
    UIImage(named: name, in: .hamsterKeyboard, with: .none)
  }

  static func symbol(_ name: String) -> UIImage? {
    UIImage(systemName: name)
  }
}
