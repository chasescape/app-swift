//
//  ScreenAdapt.swift
//  VeryFriendBoard
//
//  Created by smk on 2026/7/9.
//

import UIKit

/// 以 375pt 设计稿宽度为基准做屏幕适配
func adapt(_ value: CGFloat) -> CGFloat {
    value * UIScreen.main.bounds.width / 375.0
}
