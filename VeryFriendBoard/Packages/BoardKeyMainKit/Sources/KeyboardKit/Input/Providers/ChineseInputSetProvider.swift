//
//  ChineseInputSetProvider.swift

import Foundation

/**
 中文键盘输入集合
 */
open class ChineseInputSetProvider: InputSetProvider {
  /**
   The input set to use for alphabetic keyboards.

   用于字母键盘的输入集。
   */
  public var alphabeticInputSet: AlphabeticInputSet

  /**
   The input set to use for numeric keyboards.

   数字键盘使用的输入集。
   */
  public var numericInputSet: NumericInputSet

  /**
   The input set to use for symbolic keyboards.

   用于符号键盘的输入集。
   */
  public var symbolicInputSet: SymbolicInputSet

  public init(
    alphabetic: AlphabeticInputSet = .chinese
  ) {
    self.alphabeticInputSet = alphabetic
    self.numericInputSet = .chinese
    self.symbolicInputSet = .chinese
  }
}

public extension AlphabeticInputSet {
  /**
   中文标准26键
   */
  static let chinese = AlphabeticInputSet(rows: [
    .init(chars: /* qwertyuiop */ "mMSg/Un3IA0nruFpJQJNTQ==".qr_decrypt()),
    .init(chars: /* asdfghjkl */ "jOnOmw7I1auyOvTHlWzQVQ==".qr_decrypt()),
    .init(phone: /* zxcvbnm */ "MpSaeRbHLEiSkGV3RPwAbQ==".qr_decrypt(), pad: /* zxcvbnm，。 */ "1IThyE+aGIEeXAwYFlsLRA==".qr_decrypt())
  ])
}

public extension NumericInputSet {
  /// 中文键盘数字
  static let chinese = NumericInputSet(rows: [
    .init(chars: /* 1234567890 */ "xcLF76ZKz3ObM00swMkcmw==".qr_decrypt()),
    .init(phone: /* -/：；（）$@“” */ "JvT/7cj7ivITYGc1IaC/UZhB2U6uiclwZGF9qxTz1P4=".qr_decrypt(), pad: /* @#$/（）“”‘ */ "MILP7E03ktOk1/wZ0XS3cCrs8BDj2hDLIKatrdD/NTg=".qr_decrypt()),
    .init(phone: /* 。，、？！. */ "fJMAgr35iJL35l69rq4dV+yRXy25XSvCfH4VmgPby3Y=".qr_decrypt(), pad: /* %-~…、；：，。 */ "bWUE4VmWyBiMPk/g27Ml82m0RHx2c9lKUOv98JyF76Y=".qr_decrypt())
  ])
}

public extension SymbolicInputSet {
  /// 中文键盘符号
  static let chinese = SymbolicInputSet(rows: [
    .init(phone: /* 【】｛｝#%^*+= */ "ddWVdQ20zf/Z47GvuODACpQktD0/IUJOhNBlzdk0k+A=".qr_decrypt(), pad: /* ^_｜\\<>{},. */ "HRI8ZTEiygaZrI/mQkAp/Q==".qr_decrypt()),
    .init(phone: /* _—\\|~《》￥&· */ "nUZdr8ax2Rxc9wWHq0pcANwyGJ/a5fyzcroOBGtvJqFGyH5MMIDf2QSwOcOktlsI".qr_decrypt(), pad: /* &¥€*【】「」• */ "PmH7QX39bmSkf4uzCS7hxvrpEyUYFptRqFJm26oI6wI=".qr_decrypt()),
    .init(phone: /* …。，？！‘ */ "3g9gYiWEKpQdsqa+KwbZYgNW02pUVIEUkZx/jjh8Bes=".qr_decrypt(), pad: /* _—+=·《》！？ */ "nG1LBdnAZkB4y3VNwkcRCyI/GUS2WafCsC1FuEjQrmc=".qr_decrypt())
  ])
}
