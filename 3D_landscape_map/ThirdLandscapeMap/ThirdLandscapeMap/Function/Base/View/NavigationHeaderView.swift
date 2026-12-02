//
//  NavigationHeaderView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/31/25.
//

import UIKit
import SnapKit

/// 自定义导航栏头部视图
/// 提供返回按钮、标题和右侧按钮的导航栏组件
public class NavigationHeaderView: UIView {
    
    // MARK: - 常量定义
    
    private enum LayoutConstants {
        static let headerHeight: CGFloat = 44
        static let backButtonSize: CGFloat = 32
        static let backButtonLeadingOffset: CGFloat = 12
        static let rightButtonTrailingOffset: CGFloat = 16
    }
    
    // MARK: - UI 组件
    
    /// 背景视图
    private(set) lazy var backgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 内容容器视图
    private lazy var contentContainerView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 返回按钮
    private(set) lazy var backButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.imagePadding = 4
        let button = UIButton(configuration: config)
        button.addTarget(self, action: #selector(handleBackButtonTap), for: .touchUpInside)
        button.setImage(.comBlackBack, for: .normal)
        return button
    }()
    
    /// 标题标签
    private(set) lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.textColor = UIColor(hexString: "#1F1F1F", alpha: 1.0)
        label.textAlignment = .center
        return label
    }()
    
    /// 右侧按钮
    private(set) lazy var rightButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitleColor(UIColor.black, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        return button
    }()
    
    // MARK: - 回调闭包
    
    /// 返回按钮点击回调
    public var onBackButtonTapped: (() -> Void)?
    
    /// 右侧按钮点击回调
    public var onRightButtonTapped: (() -> Void)?
    
    // MARK: - 初始化方法
    
    override public init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
        setupConstraints()
    }
    
    required public init?(coder: NSCoder) {
        super.init(coder: coder)
        setupSubviews()
        setupConstraints()
    }
    
    // MARK: - 布局设置
    
    /// 设置子视图
    private func setupSubviews() {
        addSubview(backgroundView)
        backgroundView.addSubview(contentContainerView)
        contentContainerView.addSubview(backButton)
        contentContainerView.addSubview(titleLabel)
        contentContainerView.addSubview(rightButton)
        
        // 设置右侧按钮点击事件
        rightButton.addTarget(self, action: #selector(handleRightButtonTap), for: .touchUpInside)
    }
    
    /// 设置约束
    private func setupConstraints() {
        backgroundView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        contentContainerView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalTo(safeAreaLayoutGuide.snp.top)
            make.height.equalTo(LayoutConstants.headerHeight)
        }
        
        backButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(LayoutConstants.backButtonLeadingOffset)
            make.centerY.equalToSuperview()
            make.size.equalTo(LayoutConstants.backButtonSize)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.greaterThanOrEqualTo(backButton.snp.trailing).offset(8)
            make.trailing.lessThanOrEqualTo(rightButton.snp.leading).offset(-8)
        }
        
        rightButton.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(LayoutConstants.rightButtonTrailingOffset)
        }
    }
    
    // MARK: - 事件处理
    
    @objc private func handleBackButtonTap() {
        onBackButtonTapped?()
    }
    
    @objc private func handleRightButtonTap() {
        onRightButtonTapped?()
    }
    
    // MARK: - 公共配置方法
    
    /// 配置标题
    /// - Parameter title: 标题文本
    public func configureTitle(_ title: String?) {
        titleLabel.text = title
    }
    
    /// 配置右侧按钮
    /// - Parameters:
    ///   - title: 按钮标题
    ///   - image: 按钮图片
    ///   - isHidden: 是否隐藏
    public func configureRightButton(title: String? = nil, image: UIImage? = nil, isHidden: Bool = false) {
        rightButton.isHidden = isHidden
        if let title = title {
            rightButton.setTitle(title, for: .normal)
        }
        if let image = image {
            rightButton.setImage(image, for: .normal)
        }
    }
    
    /// 配置返回按钮
    /// - Parameter isHidden: 是否隐藏
    public func configureBackButton(isHidden: Bool = false) {
        backButton.isHidden = isHidden
    }
    
    /// 配置背景颜色
    /// - Parameter color: 背景颜色
    public func configureBackgroundColor(_ color: UIColor) {
        backgroundView.backgroundColor = color
    }
    
    /// 配置标题样式
    /// - Parameters:
    ///   - font: 字体
    ///   - color: 文字颜色
    public func configureTitleStyle(font: UIFont? = nil, color: UIColor? = nil) {
        if let font = font {
            titleLabel.font = font
        }
        if let color = color {
            titleLabel.textColor = color
        }
    }
}
