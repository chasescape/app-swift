//
//  File.swift
//
//
//  Created by morse on 2023/7/4.
//

import Foundation

@testable import BoardKeyMainKit

public extension HamsterPatchConfiguration {
  static let preview = HamsterPatchConfiguration(
    patch: HReqeustterConfiguration(
      general: BoardGNenNormaleralConfiguration(
        enableAppleCloud: false
      ),
      toolbar: KeyboardToolbarConfiguration(
        enableToolbar: false
      ),
      keyboard: KeyboardConfiguration(
        displayButtonBubbles: false
      )
    )
  )

  static let preview2 = HamsterPatchConfiguration(patch: HReqeustterConfiguration.preview)
}
