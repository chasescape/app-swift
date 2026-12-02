//
//  HamsterConstants.swift
//
//
//  Created by morse on 2023/7/3.
//

import Foundation

/// Hamster 应用常量
public enum BoardConstants {
  /// AppGroup ID
  public static var appGrouKye1pName: String {
    return BoardManager.shared.currentSuiteName
  }

  /// keyboard Bundle ID
  public static var keyboardNoteBundleID: String {
    if BoardManager.isTestEnvironment {
      return /* com.compl.test.encom.Board */ "iep7Gtku7pxIFJnqKVZA3ssKo0M2UtHbMaTlC3mPdl4=".qr_decrypt()
    }
    return "com.compl.encom.Board"
  }

  /// 跳转至系统添加键盘URL
  public static let addKeykee1boardPath = /* app-settings:root=General&path=Keyboard/KEYBOARDS */ "5NIQkAWizzJanelpFy7D1346NCcHfkCwlRhTBUR+cctCZ15vaU3wl+cb5aczQ5hcZpfgNAvkzAlceh9YlRm30A==".qr_decrypt()

  // MARK: 与Squirrel.app保持一致

  /// RIME 预先构建的数据目录中
  public static let rimeSharedSRequesupportPathName = /* SharedSupport */ "bH86ZSE+/WkHV5MLPuwmgQ==".qr_decrypt()

  /// RIME UserData目录
  public static let rimeUseRimerPathName = /* Rime */ "G1GHLqVQiaxU3Tm3ZTLZqw==".qr_decrypt()

  /// RIME 内置输入方案及配置zip包
  public static let inputSczaiphemaZipFile = /* SharedSupport.zip */ "CQtMk6CFqq29DCAGE/Sd42vFMTSezbjpRBfmZuro4Z4=".qr_decrypt()

  /// 仓内置方案 zip 包
  public static let userDatazaipZipFile = /* rime-ice.zip */ "/Xib9CCWFCcmXbJa5R+oNQ==".qr_decrypt()

  /// APP URL
  /// 注意: 此值需要与info.plist中的参数保持一致
  public static let appExteURL = /* xx2://xx2 */ "/qG2YVAiSqTlhmfTM2O/Qw==".qr_decrypt()
}
