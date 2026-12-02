//
//  UIColor+Ex.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/29/25.
//

import UIKit

extension UIColor{

    convenience init(hexString: String, alpha: CGFloat = 1.0) {
        let hexString = hexString.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var rValue = UInt64()
        Scanner(string: hexString).scanHexInt64(&rValue)
        let r, g, b: UInt64
        switch hexString.count {
        case 3: // RGB (12-bit)
            (_, r, g, b) = (255, (rValue >> 8) * 17, (rValue >> 4 & 0xF) * 17, (rValue & 0xF) * 17)
        case 6: // RGB (24-bit)
            (_, r, g, b) = (255, rValue >> 16, rValue >> 8 & 0xFF, rValue & 0xFF)
        default:
            (_, r, g, b) = (255, 0, 0, 0)
        }
        self.init(red: CGFloat(r) / 255, green: CGFloat(g) / 255, blue: CGFloat(b) / 255, alpha: alpha)
    }
    
}
