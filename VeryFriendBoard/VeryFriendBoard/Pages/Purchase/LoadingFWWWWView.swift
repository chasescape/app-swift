//
//  LoadingFWWWWView.swift
//  VeryFriendBoard
//
//  Created by xmiles on 15/7/2026.
//


import Foundation
import SVProgressHUD
import VeryFriendlyBoardBaseSDK

/// SVProgressHUD 的统一封装，提供轻量级的加载提示能力。
/// 使用方式：
/// ```
/// LoadingView.showLoading()
/// LoadingView.showSuccess(/*保存成功*/"1AQEoC+NPCIH4jO2TSNKGw==".cc_decrypt())
/// LoadingView.dismiss()
/// ```
enum LoadingFWWWWView {
    
    /// 默认自动关闭的时间
    private static let defaultFWWWWDismissDelay: TimeInterval = 1.2
    
    /// 用于避免重复初始化
    private static var isFWWWWConfigured = false
    
    /// 展示 Loading HUD
    /// - Parameters:
    ///   - message: 可选提示文案
    ///   - autoDismissAfter: 自动消失时间，传 nil 则需要手动调用 `dismiss`
    static func showFWWWWLoading(_ message: String? = nil, autoDismissAfter: TimeInterval? = nil) {
        executeFWWWWOnMainThread {
            configureFWWWWIfNeeded()
            if let message = message, !message.isEmpty {
                SVProgressHUD.show(withStatus: message)
            } else {
                SVProgressHUD.show()
            }
            
            if let delay = autoDismissAfter {
                SVProgressHUD.dismiss(withDelay: max(0, delay))
            }
        }
    }
    
    /// 展示成功提示
    /// - Parameters:
    ///   - message: 提示文案
    ///   - autoDismissAfter: 自动消失时间，默认 1.2 秒
    static func showFWWWWSuccess(_ message: String = /* 成功 */ "EIbA/fcH3aQQbSj5jUhp0Q==".qr_decrypt(), autoDismissAfter: TimeInterval = defaultFWWWWDismissDelay) {
        executeFWWWWOnMainThread {
            configureFWWWWIfNeeded()
            SVProgressHUD.showSuccess(withStatus: message)
            SVProgressHUD.dismiss(withDelay: max(0, autoDismissAfter))
        }
    }
    
    /// 展示失败提示
    /// - Parameters:
    ///   - message: 提示文案
    ///   - autoDismissAfter: 自动消失时间，默认 1.5 秒
    static func showFWWWWError(_ message: String = /* 失败 */ "H9U5ZgQ0rRRjNjfigFT1tQ==".qr_decrypt(), autoDismissAfter: TimeInterval = defaultFWWWWDismissDelay + 0.3) {
        executeFWWWWOnMainThread {
            configureFWWWWIfNeeded()
            SVProgressHUD.showError(withStatus: message)
            SVProgressHUD.dismiss(withDelay: max(0, autoDismissAfter))
        }
    }
    
    /// 展示信息提示
    /// - Parameters:
    ///   - message: 提示文案
    ///   - autoDismissAfter: 自动消失时间，默认 1.2 秒
    static func showFWWWWInfo(_ message: String, autoDismissAfter: TimeInterval = defaultFWWWWDismissDelay) {
        executeFWWWWOnMainThread {
            configureFWWWWIfNeeded()
            SVProgressHUD.showInfo(withStatus: message)
            SVProgressHUD.dismiss(withDelay: max(0, autoDismissAfter))
        }
    }
    
    /// 手动关闭 HUD
    /// - Parameter delay: 延迟关闭时间，默认立即关闭
    static func dismissFWWWW(after delay: TimeInterval? = nil) {
        executeFWWWWOnMainThread {
            guard let delay = delay else {
                SVProgressHUD.dismiss()
                return
            }
            SVProgressHUD.dismiss(withDelay: max(0, delay))
        }
    }
}

// MARK: - Private Helpers
private extension LoadingFWWWWView {
    
    /// 初始化 SVProgressHUD 全局配置
    static func configureFWWWWIfNeeded() {
        guard !isFWWWWConfigured else { return }
        isFWWWWConfigured = true
        
        SVProgressHUD.setDefaultMaskType(.clear)
        SVProgressHUD.setDefaultStyle(.dark)
        SVProgressHUD.setDefaultAnimationType(.native)
        SVProgressHUD.setMinimumSize(CGSize(width: 110, height: 110))
        SVProgressHUD.setMaximumDismissTimeInterval(2.0)
        SVProgressHUD.setMinimumDismissTimeInterval(0.8)
        SVProgressHUD.setFadeInAnimationDuration(0.15)
        SVProgressHUD.setFadeOutAnimationDuration(0.15)
    }
    
    /// 确保所有 UI 操作在主线程执行
    static func executeFWWWWOnMainThread(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async {
                block()
            }
        }
    }
}

