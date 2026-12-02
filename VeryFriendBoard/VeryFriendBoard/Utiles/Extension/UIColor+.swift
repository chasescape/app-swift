//
//  UIColor+.swift
//  VeryFriendBoard
//
//  Created by xmiles on 9/7/2026.
//

import SwiftUI

extension UIColor {

    convenience init(hex: String) {
        let heex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: heex).scanHexInt64(&value)

        let r, g, b, a: UInt64
        switch heex.count {
        case 3:
            (r, g, b, a) = (
                (value >> 8) * 17,
                (value >> 4 & 0xF) * 17,
                (value & 0xF) * 17,
                255
            )
        case 6:
            (r, g, b, a) = (
                value >> 16,
                value >> 8 & 0xFF,
                value & 0xFF,
                255
            )
        case 8: // AARRGGBB
            (a, r, g, b) = (
                value >> 24,
                value >> 16 & 0xFF,
                value >> 8 & 0xFF,
                value & 0xFF
            )
        default:
            (r, g, b, a) = (0, 0, 0, 0)
        }

        self.init(
            red: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue: CGFloat(b) / 255,
            alpha: CGFloat(a) / 255
        )
    }
}

extension Color {
    init(hex: String, opacity: Double = 1.0) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var wInt: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&wInt)
        let r, g, b: UInt64
        switch hex.count {
        case 3:
            (r, g, b) = ((wInt >> 8) * 17, (wInt >> 4 & 0xF) * 17, (wInt & 0xF) * 17)
        case 6:
            (r, g, b) = (wInt >> 16, wInt >> 8 & 0xFF, wInt & 0xFF)
        case 8:
            (r, g, b) = (wInt >> 16 & 0xFF, wInt >> 8 & 0xFF, wInt & 0xFF)
        default:
            (r, g, b) = (0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: opacity
        )
    }
}
