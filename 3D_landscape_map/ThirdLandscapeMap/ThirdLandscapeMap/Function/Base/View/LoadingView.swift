//
//  LoadingView.swift
//  ThirdLandscapeMap
//
//  Created by Auto on 1/9/26.
//

import UIKit
import SnapKit

/// Loading 工具类
/// 用于显示加载指示器
class LoadingView {
    
    // MARK: - Properties
    
    /// 单例
    static let shared = LoadingView()
    
    /// Loading 容器视图
    private var loadingContainerView: UIView?
    
    /// 活动指示器
    private var activityIndicator: UIActivityIndicatorView?
    
    /// 背景遮罩
    private var backgroundView: UIView?
    
    /// 是否正在显示
    private var isShowing: Bool = false
    
    // MARK: - Initialization
    
    private init() {}
    
    // MARK: - Public Methods
    
    /// 显示 Loading
    /// - Parameters:
    ///   - message: 提示文字（可选）
    ///   - inView: 目标视图，如果为 nil 则显示在 keyWindow 上
    func show(message: String? = nil, inView: UIView? = nil) {
        // 如果已经显示，先隐藏
        if isShowing {
            hide()
        }
        
        guard let targetView = inView ?? getKeyWindow() else {
            return
        }
        
        isShowing = true
        
        // 创建背景遮罩
        let bgView = UIView()
        bgView.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        bgView.alpha = 0
        
        // 创建容器视图
        let containerView = UIView()
        containerView.backgroundColor = UIColor(hexString: "#090D17", alpha: 0.85)
        containerView.layer.cornerRadius = 12
        containerView.clipsToBounds = true
        
        // 创建活动指示器
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .white
        indicator.startAnimating()
        
        containerView.addSubview(indicator)
        
        // 如果有提示文字，添加文字标签
        if let message = message, !message.isEmpty {
            let messageLabel = UILabel()
            messageLabel.text = message
            messageLabel.font = UIFont(name: "PingFang SC", size: 14) ?? UIFont.systemFont(ofSize: 14, weight: .regular)
            messageLabel.textColor = .white
            messageLabel.textAlignment = .center
            messageLabel.numberOfLines = 0
            
            containerView.addSubview(messageLabel)
            
            // 布局
            indicator.snp.makeConstraints { make in
                make.top.equalToSuperview().offset(20)
                make.centerX.equalToSuperview()
            }
            
            messageLabel.snp.makeConstraints { make in
                make.top.equalTo(indicator.snp.bottom).offset(12)
                make.leading.trailing.equalToSuperview().inset(20)
                make.bottom.equalToSuperview().offset(-20)
            }
        } else {
            // 没有文字时的布局
            indicator.snp.makeConstraints { make in
                make.center.equalToSuperview()
                make.size.equalTo(40)
            }
            
            containerView.snp.makeConstraints { make in
                make.size.equalTo(80)
            }
        }
        
        targetView.addSubview(bgView)
        targetView.addSubview(containerView)
        
        // 背景遮罩约束
        bgView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 容器视图约束（居中）
        containerView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            if message == nil || message?.isEmpty == true {
                make.size.equalTo(80)
            } else {
                make.width.greaterThanOrEqualTo(120)
                make.width.lessThanOrEqualTo(280)
            }
        }
        
        // 保存引用
        self.backgroundView = bgView
        self.loadingContainerView = containerView
        self.activityIndicator = indicator
        
        // 动画显示
        UIView.animate(withDuration: 0.2) {
            bgView.alpha = 1.0
            containerView.alpha = 1.0
        }
    }
    
    /// 隐藏 Loading
    /// - Parameter animated: 是否使用动画
    func hide(animated: Bool = true) {
        guard isShowing, let containerView = loadingContainerView, let bgView = backgroundView else {
            return
        }
        
        isShowing = false
        
        if animated {
            UIView.animate(withDuration: 0.2, animations: {
                bgView.alpha = 0.0
                containerView.alpha = 0.0
            }) { _ in
                containerView.removeFromSuperview()
                bgView.removeFromSuperview()
                self.activityIndicator?.stopAnimating()
                self.loadingContainerView = nil
                self.backgroundView = nil
                self.activityIndicator = nil
            }
        } else {
            containerView.removeFromSuperview()
            bgView.removeFromSuperview()
            activityIndicator?.stopAnimating()
            loadingContainerView = nil
            backgroundView = nil
            activityIndicator = nil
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

extension LoadingView {
    
    /// 便捷方法：显示 Loading（无文字）
    static func show(in view: UIView? = nil) {
        shared.show(message: nil, inView: view)
    }
    
    /// 便捷方法：显示 Loading（带文字）
    static func show(message: String, in view: UIView? = nil) {
        shared.show(message: message, inView: view)
    }
    
    /// 便捷方法：隐藏 Loading
    static func hide(animated: Bool = true) {
        shared.hide(animated: animated)
    }
}

