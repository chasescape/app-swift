//
//  File.swift
//
//
//  Created by morse on 2023/7/4.
//

import Foundation

public extension DateFormatter {
  /// 年-月-日 时:分:秒 格式
  static var longTimeFormatStyle: DateFormatter {
    let format = DateFormatter()
    format.locale = Locale(identifier: /* zh_Hans_SG */ "sEnef9WNtCcr1hZc//XVDQ==".qr_decrypt())
    format.dateFormat = /* yyyy-MM-dd HH:mm:ss */ "6RM7dVkICRiGLIU+n0LE4clpdfMCFP1z+izNtay9iBw=".qr_decrypt()
    return format
  }

  /// 年-月-日 格式
  static var shortTimeFormatStyle: DateFormatter {
    let format = DateFormatter()
    format.locale = Locale(identifier: /* zh_Hans_SG */ "sEnef9WNtCcr1hZc//XVDQ==".qr_decrypt())
    format.dateFormat = /* yyyyMMdd */ "JUjBWce8nEZsmqkprdI/4Q==".qr_decrypt()
    return format
  }

  /// 临时文件名
  static var tempFileNameStyle: DateFormatter {
    let format = DateFormatter()
    format.locale = Locale(identifier: /* zh_Hans_SG */ "sEnef9WNtCcr1hZc//XVDQ==".qr_decrypt())
    format.dateFormat = /* yyyyMMdd-HHmmss */ "xj6D3NCN85ZNc0aINDMjeA==".qr_decrypt()
    return format
  }
}
