//
//  ToastView.swift
//  ThirdLandscapeMap
//
//  Created by Auto on 1/9/26.
//

import UIKit
import SnapKit

/// Toast 工具类
/// 用于显示提示消息
class ToastView {
    
    // MARK: - Properties
    
    /// 单例
    static let shared = ToastView()
    
    /// Toast 队列
    private var toastQueue: [ToastItem] = []
    
    /// 当前显示的 Toast
    private var currentToast: UIView?
    
    /// 是否正在显示
    private var isShowing: Bool = false
    
    /// Toast 配置
    struct ToastConfig {
        var duration: TimeInterval = 2.0
        var position: ToastPosition = .center
        var backgroundColor: UIColor = UIColor(hexString: "#090D17", alpha: 0.85)
        var textColor: UIColor = .white
        var fontSize: CGFloat = 14
        var cornerRadius: CGFloat = 8
        var maxWidth: CGFloat = UIScreen.main.bounds.width - 80
        var minHeight: CGFloat = 44
        
        enum ToastPosition {
            case top
            case center
            case bottom
        }
    }
    
    /// Toast 项
    private struct ToastItem {
        let message: String
        let config: ToastConfig
    }
    
    // MARK: - Initialization
    
    private init() {}
    
    // MARK: - Public Methods
    
    /// 显示 Toast
    /// - Parameters:
    ///   - message: 提示消息
    ///   - duration: 显示时长（秒），默认 2.0
    ///   - position: 显示位置，默认居中
    ///   - inView: 目标视图，如果为 nil 则显示在 keyWindow 上
    func show(message: String,
              duration: TimeInterval = 2.0,
              position: ToastConfig.ToastPosition = .center,
              inView: UIView? = nil) {
        
        let config = ToastConfig(duration: duration, position: position)
        let item = ToastItem(message: message, config: config)
        
        if isShowing {
            // 如果正在显示，加入队列
            toastQueue.append(item)
        } else {
            // 立即显示
            showToast(item: item, inView: inView)
        }
    }
    
    /// 显示 Toast（使用自定义配置）
    /// - Parameters:
    ///   - message: 提示消息
    ///   - config: Toast 配置
    ///   - inView: 目标视图
    func show(message: String, config: ToastConfig, inView: UIView? = nil) {
        let item = ToastItem(message: message, config: config)
        
        if isShowing {
            toastQueue.append(item)
        } else {
            showToast(item: item, inView: inView)
        }
    }
    
    /// 显示 Toast（内部方法）
    private func showToast(item: ToastItem, inView: UIView?) {
        guard let targetView = inView ?? getKeyWindow() else {
            return
        }
        
        isShowing = true
        
        // 创建 Toast 容器
        let toastView = UIView()
        toastView.backgroundColor = item.config.backgroundColor
        toastView.layer.cornerRadius = item.config.cornerRadius
        toastView.clipsToBounds = true
        toastView.alpha = 0
        
        // 创建文字标签
        let messageLabel = UILabel()
        messageLabel.text = item.message
        messageLabel.font = UIFont(name: "PingFang SC", size: item.config.fontSize) ?? UIFont.systemFont(ofSize: item.config.fontSize, weight: .regular)
        messageLabel.textColor = item.config.textColor
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.lineBreakMode = .byWordWrapping
        
        toastView.addSubview(messageLabel)
        
        // 计算文字大小
        let maxSize = CGSize(width: item.config.maxWidth - 32, height: CGFloat.greatestFiniteMagnitude)
        let textSize = (item.message as NSString).boundingRect(
            with: maxSize,
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: messageLabel.font!],
            context: nil
        ).size
        
        let labelWidth = min(textSize.width, item.config.maxWidth - 32)
        let labelHeight = max(textSize.height, 20)
        let toastWidth = labelWidth + 32
        let toastHeight = max(labelHeight + 24, item.config.minHeight)
        
        // 布局
        messageLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.lessThanOrEqualTo(item.config.maxWidth - 32)
        }
        
        targetView.addSubview(toastView)
        
        // Toast 约束
        toastView.snp.makeConstraints { make in
            make.width.equalTo(toastWidth)
            make.height.equalTo(toastHeight)
            make.centerX.equalToSuperview()
            
            switch item.config.position {
            case .top:
                make.top.equalTo(targetView.safeAreaLayoutGuide.snp.top).offset(60)
            case .center:
                make.centerY.equalToSuperview()
            case .bottom:
                make.bottom.equalTo(targetView.safeAreaLayoutGuide.snp.bottom).offset(-60)
            }
        }
        
        currentToast = toastView
        
        // 动画显示
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut) {
            toastView.alpha = 1.0
            toastView.transform = CGAffineTransform(scaleX: 1.0, y: 1.0)
        } completion: { _ in
            // 延迟隐藏
            DispatchQueue.main.asyncAfter(deadline: .now() + item.config.duration) {
                self.hideToast(toastView: toastView, animated: true)
            }
        }
    }
    
    /// 隐藏 Toast（内部方法）
    private func hideToast(toastView: UIView, animated: Bool) {
        guard toastView == currentToast else {
            return
        }
        
        if animated {
            UIView.animate(withDuration: 0.25, delay: 0, options: .curveEaseIn) {
                toastView.alpha = 0.0
                toastView.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
            } completion: { _ in
                toastView.removeFromSuperview()
                self.currentToast = nil
                self.isShowing = false
                
                // 显示队列中的下一个 Toast
                if !self.toastQueue.isEmpty {
                    let nextItem = self.toastQueue.removeFirst()
                    self.showToast(item: nextItem, inView: nil)
                }
            }
        } else {
            toastView.removeFromSuperview()
            currentToast = nil
            isShowing = false
            
            // 显示队列中的下一个 Toast
            if !toastQueue.isEmpty {
                let nextItem = toastQueue.removeFirst()
                showToast(item: nextItem, inView: nil)
            }
        }
    }
    
    /// 获取 KeyWindow
    private func getKeyWindow() -> UIWindow? {
        if #available(iOS 13.0, *) {
            return UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap { $0.windows }
                .first { $0.isKeyWindow }
        } else {
            return UIApplication.shared.keyWindow
        }
    }
}

// MARK: - Convenience Extension

extension ToastView {
    
    /// 便捷方法：显示 Toast（居中）
    static func show(_ message: String, duration: TimeInterval = 2.0, in view: UIView? = nil) {
        shared.show(message: message, duration: duration, position: .center, inView: view)
    }
    
    /// 便捷方法：显示 Toast（顶部）
    static func showTop(_ message: String, duration: TimeInterval = 2.0, in view: UIView? = nil) {
        shared.show(message: message, duration: duration, position: .top, inView: view)
    }
    
    /// 便捷方法：显示 Toast（底部）
    static func showBottom(_ message: String, duration: TimeInterval = 2.0, in view: UIView? = nil) {
        shared.show(message: message, duration: duration, position: .bottom, inView: view)
    }
    
    /// 便捷方法：显示成功 Toast
    static func showSuccess(_ message: String, duration: TimeInterval = 2.0, in view: UIView? = nil) {
        var config = ToastConfig()
        config.backgroundColor = UIColor(hexString: "#25C861", alpha: 0.9)
        shared.show(message: message, config: config, inView: view)
    }
    
    /// 便捷方法：显示错误 Toast
    static func showError(_ message: String, duration: TimeInterval = 2.0, in view: UIView? = nil) {
        var config = ToastConfig()
        config.backgroundColor = UIColor(hexString: "#FF3B30", alpha: 0.9)
        shared.show(message: message, config: config, inView: view)
    }
    
    /// 便捷方法：显示警告 Toast
    static func showWarning(_ message: String, duration: TimeInterval = 2.0, in view: UIView? = nil) {
        var config = ToastConfig()
        config.backgroundColor = UIColor(hexString: "#FF9500", alpha: 0.9)
        shared.show(message: message, config: config, inView: view)
    }
}

