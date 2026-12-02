//
//  NavHistoryHeaderView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/31/25.
//

import UIKit
import SnapKit

/// 搜索历史标题组件
/// 根据Figma设计实现，包含标题和清空按钮
class NavHistoryHeaderView: UIView {
    
    // MARK: - Properties
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 标题标签
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.textColor = UIColor(hexString: "#090D17")
        label.text = "搜索历史"
        return label
    }()
    
    /// 清空按钮容器
    private(set) lazy var clearButtonContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 清空按钮
    private lazy var clearButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(.navDelete, for: .normal)
        return button
    }()
    
    /// 清空按钮点击回调
    var onClearTapped: (() -> Void)?
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupActions()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        backgroundColor = .clear
        
        addSubview(containerView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(clearButtonContainer)
        clearButtonContainer.addSubview(clearButton)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(343)
            make.height.equalTo(24) // 根据内容自适应高度
        }
        
        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.centerY.equalToSuperview()
        }
        
        clearButtonContainer.snp.makeConstraints { make in
            make.trailing.equalToSuperview()
            make.centerY.equalToSuperview()
            make.width.height.equalTo(16)
        }
        
        clearButton.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    private func setupActions() {
        clearButton.addTarget(self, action: #selector(clearTapped), for: .touchUpInside)
    }
    
    // MARK: - Actions
    
    @objc private func clearTapped() {
        onClearTapped?()
    }
    
    // MARK: - Public Methods
    
    /// 设置标题文本
    func setTitle(_ text: String) {
        titleLabel.text = text
    }
    
    /// 设置清空按钮图标
    func setClearButtonIcon(_ image: UIImage?) {
        clearButton.setImage(image, for: .normal)
    }
    
    /// 隐藏/显示清空按钮
    func setClearButtonHidden(_ hidden: Bool) {
        clearButtonContainer.isHidden = hidden
    }
}

