//
//  AlertView.swift
//  ThirdLandscapeMap
//
//  Created by Auto on 1/9/26.
//

import UIKit
import SnapKit

/// Alert 弹窗组件
/// 根据 Figma 设计实现，类似系统 Alert 效果
class AlertView: UIView {
    
    // MARK: - Properties
    
    /// 背景遮罩
    private lazy var backgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        view.alpha = 0
        return view
    }()
    
    /// 弹窗容器
    private lazy var alertContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 24
        view.clipsToBounds = true
        return view
    }()
    
    /// 装饰视图（渐变装饰）
    private lazy var decorationView: GradientView = {
        let view = GradientView()
        view.setColors(hexStrings: ["#D2FBFF", "#CAE7FF"], alpha: 1.0)
        view.setHorizontalGradient()
        return view
    }()
    
    /// 装饰视图（渐变装饰）
    private lazy var decorationVView: GradientView = {
        let view = GradientView()
        view.colors = [
            UIColor.white.withAlphaComponent(0),
            UIColor.white
        ]
        return view
    }()
    
    private lazy var topImageView: UIImageView = {
        let imageView = UIImageView()
        return imageView
    }()
    
    private lazy var closeBtn: UIButton = {
        let button = UIButton(type: .custom)
        button.addTarget(self, action: #selector(closeAction), for: .touchUpInside)
        return button
    }()
    
    /// 内容容器
    private lazy var contentContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 文字容器
    private lazy var textContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 标题标签
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "确定要删除历史记录吗"
        label.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        label.textColor = UIColor(hexString: "#090D17")
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    /// 副标题标签
    private lazy var messageLabel: UILabel = {
        let label = UILabel()
        label.text = "删除后记录无法恢复"
        label.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        label.textColor = UIColor(hexString: "#090D17", alpha: 0.4)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    /// 按钮容器
    private lazy var buttonContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 按钮横向容器
    private lazy var buttonHorizontalContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 取消按钮
    private lazy var cancelButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor.black.withAlphaComponent(0.05)
        button.layer.cornerRadius = 28
        button.setTitle("取消", for: .normal)
        button.setTitleColor(UIColor(hexString: "#090D17"), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        button.addTarget(self, action: #selector(cancelButtonTapped), for: .touchUpInside)
        return button
    }()
    
    /// 确定按钮
    private lazy var confirmButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor(hexString: "#2AE9FF")
        button.layer.cornerRadius = 28
        button.setTitle("确定", for: .normal)
        button.setTitleColor(UIColor(hexString: "#090D17"), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        button.addTarget(self, action: #selector(confirmButtonTapped), for: .touchUpInside)
        return button
    }()
    
    /// 弹窗中心约束（用于动画）
    private var alertCenterYConstraint: Constraint?
    
    /// 取消按钮点击回调
    var onCancelTapped: (() -> Void)?
    
    /// 确定按钮点击回调
    var onConfirmTapped: (() -> Void)?
    
    var onClosed: (() -> Void)?
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        backgroundColor = .clear
        
        addSubview(backgroundView)
        addSubview(alertContainerView)
        addSubview(topImageView)
        addSubview(closeBtn)
        
        alertContainerView.addSubview(decorationView)
        alertContainerView.addSubview(decorationVView)
        
        alertContainerView.addSubview(contentContainerView)
        
        contentContainerView.addSubview(textContainerView)
        contentContainerView.addSubview(buttonContainerView)
        
        textContainerView.addSubview(titleLabel)
        textContainerView.addSubview(messageLabel)
        
        buttonContainerView.addSubview(buttonHorizontalContainerView)
        buttonHorizontalContainerView.addSubview(cancelButton)
        buttonHorizontalContainerView.addSubview(confirmButton)
        
        // 背景遮罩约束
        backgroundView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 弹窗容器约束（居中）
        alertContainerView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            alertCenterYConstraint = make.centerY.equalToSuperview().constraint
            make.width.equalTo(308)
        }
        
        // 装饰视图约束
        decorationView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        decorationVView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 内容容器约束
        contentContainerView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(24)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview().offset(-16)
        }
        
        // 文字容器约束
        textContainerView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        // 标题标签约束
        titleLabel.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        // 副标题标签约束（距离标题16px）
        messageLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalToSuperview()
        }
        
        // 按钮容器约束（距离文字容器24px）
        buttonContainerView.snp.makeConstraints { make in
            make.top.equalTo(textContainerView.snp.bottom).offset(24)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        // 按钮横向容器约束
        buttonHorizontalContainerView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.bottom.equalToSuperview()
            make.height.equalTo(52)
            make.width.equalTo(276) // 133 + 10 + 133 = 276
        }
        
        // 取消按钮约束
        cancelButton.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.centerY.equalToSuperview()
            make.width.equalTo(133)
            make.height.equalTo(52)
        }
        
        // 确定按钮约束（距离取消按钮10px）
        confirmButton.snp.makeConstraints { make in
            make.leading.equalTo(cancelButton.snp.trailing).offset(10)
            make.trailing.equalToSuperview()
            make.centerY.equalToSuperview()
            make.width.equalTo(133)
            make.height.equalTo(52)
        }
        
        topImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(alertContainerView.snp.top).offset(-63)
        }
        
        closeBtn.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(alertContainerView.snp.bottom).offset(24)
            make.size.equalTo(24)
        }
    }
    
    // MARK: - Actions
    
    @objc private func cancelButtonTapped() {
        dismiss(animated: true)
        onCancelTapped?()
    }
    
    @objc private func confirmButtonTapped() {
        dismiss(animated: true)
        onConfirmTapped?()
    }
    
    @objc private func closeAction(){
        dismiss(animated: true)
        onClosed?()
    }
    
    // MARK: - Public Methods
    
    /// 显示弹窗
    /// - Parameter animated: 是否使用动画
    func show(animated: Bool = true) {
        if animated {
            // 设置初始状态（缩放和透明度）
            topImageView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
            topImageView.alpha = 0
            
            closeBtn.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
            closeBtn.alpha = 0

            alertContainerView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
            alertContainerView.alpha = 0
            backgroundView.alpha = 0
            
            // 动画显示
            UIView.animate(withDuration: 0.25, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0, options: .curveEaseOut) {
                self.backgroundView.alpha = 1.0
                self.alertContainerView.alpha = 1.0
                self.alertContainerView.transform = .identity
                
                self.topImageView.transform = .identity
                self.topImageView.alpha = 1.0
                
                self.cancelButton.transform = .identity
                self.closeBtn.alpha = 1.0
            }
        } else {
            backgroundView.alpha = 1.0
            alertContainerView.alpha = 1.0
            alertContainerView.transform = .identity
            
            self.topImageView.transform = .identity
            self.topImageView.alpha = 1.0
            
            self.cancelButton.transform = .identity
            self.closeBtn.alpha = 1.0
        }
    }
    
    /// 隐藏弹窗
    /// - Parameter animated: 是否使用动画
    func dismiss(animated: Bool = true) {
        if animated {
            UIView.animate(withDuration: 0.2, delay: 0, options: .curveEaseIn) {
                self.backgroundView.alpha = 0.0
                self.alertContainerView.alpha = 0.0
                self.alertContainerView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
                
                self.topImageView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
                self.topImageView.alpha = 0.0
                
                self.cancelButton.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
                self.closeBtn.alpha = 0.0
            } completion: { _ in
                self.removeFromSuperview()
            }
        } else {
            removeFromSuperview()
        }
    }
    
    /// 设置标题
    /// - Parameter title: 标题文字
    func setTitle(_ title: String) {
        titleLabel.text = title
    }
    
    /// 设置消息
    /// - Parameter message: 消息文字
    func setMessage(_ message: String) {
        messageLabel.text = message
    }
    
    /// 设置取消按钮文字
    /// - Parameter title: 按钮文字
    func setCancelButtonTitle(_ title: String) {
        cancelButton.setTitle(title, for: .normal)
    }
    
    /// 设置确定按钮文字
    /// - Parameter title: 按钮文字
    func setConfirmButtonTitle(_ title: String) {
        confirmButton.setTitle(title, for: .normal)
    }
    
    /// 设置确定按钮背景色
    /// - Parameter color: 背景颜色
    func setConfirmButtonBackgroundColor(_ color: UIColor) {
        confirmButton.backgroundColor = color
    }
    
    func setTopImageName(_ imageName: String?){
        topImageView.image = UIImage(named: imageName ?? "")
        
        if imageName?.isEmpty == false{
            self.contentContainerView.snp.remakeConstraints { make in
                make.top.equalToSuperview().offset(43)
                make.leading.trailing.equalToSuperview()
                make.bottom.equalToSuperview().offset(-16)
            }
        }
    }
    
    func setCloseImageName(_ imageName: String?){
        closeBtn.setImage(UIImage(named: imageName ?? ""), for: .normal)
    }
    
    func setTitleFont(_ font: UIFont?){
        titleLabel.font = font
    }
    
    func setMessageFont(_ font: UIFont?){
        messageLabel.font = font
    }
    
    func setTitleColor(_ color: UIColor?){
        titleLabel.textColor = color
    }
    
    func setMessageColor(_ color: UIColor?){
        messageLabel.textColor = color
    }
    
    func setConfirmButtonTitleColor(_ color: UIColor?){
        confirmButton.setTitleColor(color, for: .normal)
    }
    
    func setCancelButtonTitleColor(_ color: UIColor?){
        cancelButton.setTitleColor(color, for: .normal)
    }
    
    func setConfirmButtonTitleFont(_ font: UIFont?){
        confirmButton.titleLabel?.font = font
    }
    
    func setCancelButtonTitleFont(_ font: UIFont?){
        cancelButton.titleLabel?.font = font
    }
}

// MARK: - Convenience Extension

extension AlertView {
    
    /// 在指定视图中显示 Alert
    /// - Parameters:
    ///   - superView: 目标视图
    ///   - title: 标题
    ///   - message: 消息
    ///   - cancelTitle: 取消按钮文字
    ///   - confirmTitle: 确定按钮文字
    ///   - animated: 是否使用动画
    /// - Returns: AlertView 实例
    static func show(in superView: UIView,
                    title: String,
                    message: String? = nil,
                    cancelTitle: String = "取消",
                    confirmTitle: String = "确定",
                     topImageName: String? = nil,
                     closeImageName: String? = nil,
                    animated: Bool = true) -> AlertView {
        let alertView = AlertView()
        
        alertView.setTitle(title)
        if let message = message {
            alertView.setMessage(message)
        } else {
            alertView.messageLabel.isHidden = true
        }
        alertView.setCancelButtonTitle(cancelTitle)
        alertView.setConfirmButtonTitle(confirmTitle)
        alertView.setTopImageName(topImageName)
        alertView.setCloseImageName(closeImageName)
        
        superView.addSubview(alertView)
        alertView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        alertView.show(animated: animated)
        
        return alertView
    }
}

