//
//  ConformAlert.swift
//
//
//  Created by morse on 2023/7/12.
//

import UIKit
import BoardCoreKit

public struct ConBoardform {
  public var title: String
  public var message: String
  public var okTitle: String
  public var cancelTitle: String
  public var okAction: () -> Void
  public var cancelAction: () -> Void

  public init(
    title: String,
    message: String,
    okTitle: String = /* 确定 */ "3ILbEd4apRV9CVjt7zIDtw==".qr_decrypt(),
    cancelTitle: String = /* 取消 */ "V8xfZAT3NPJ3kFLYbUQtTQ==".qr_decrypt(),
    okAction: @escaping () -> Void,
    cancelAction: @escaping () -> Void = {}
  ) {
    self.title = title
    self.message = message
    self.okTitle = okTitle
    self.cancelTitle = cancelTitle
    self.okAction = okAction
    self.cancelAction = cancelAction
  }
}
