//
//  UIColor+Hex.swift
//  VeryFriendBoard
//
//  Created by smk on 2026/7/9.
//

import UIKit
import VeryFriendlyBoardBaseSDK

extension UIColor {

    /// 通过十六进制颜色字符串创建颜色
    static func hex(_ hex: String, alpha: CGFloat = 1.0) -> UIColor {
        var str = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()

        if str.hasPrefix(/* 0X */ "mc9s6ihNWBZ5zQ8ViELXNA==".qr_decrypt()) {
            str = String(str.dropFirst(2))
        } else if str.hasPrefix("#") {
            str = String(str.dropFirst(1))
        }

        var hexAlpha = alpha

        if str.count == 8 {
            let alphaHex = String(str.suffix(2))
            var alphaValue: UInt64 = 0
            Scanner(string: alphaHex).scanHexInt64(&alphaValue)
            hexAlpha = CGFloat(alphaValue) / 255.0
            str = String(str.prefix(6))
        }

        guard str.count == 6 else { return .clear }

        var rgb: UInt64 = 0
        Scanner(string: str).scanHexInt64(&rgb)

        return UIColor(
            red: CGFloat((rgb >> 16) & 0xFF) / 255.0,
            green: CGFloat((rgb >> 8) & 0xFF) / 255.0,
            blue: CGFloat(rgb & 0xFF) / 255.0,
            alpha: hexAlpha
        )
    }
}
