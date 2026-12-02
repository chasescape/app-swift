//
//  NavRoutePlanBottomView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/4/26.
//

import UIKit
import SnapKit

/// 路线规划底部弹窗组件
/// 根据Figma设计实现
class NavRoutePlanBottomView: UIView {
    
    // MARK: - Properties
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 24
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 0)
        view.layer.shadowOpacity = 0.05
        view.layer.shadowRadius = 10
        return view
    }()
    
    /// 装饰图片（顶部）
    private lazy var decorationImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.clipsToBounds = true
        imageView.image = .navRouteDe
        return imageView
    }()
    
    /// 方案滚动容器
    private lazy var planScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.backgroundColor = .clear
        return scrollView
    }()
    
    /// 方案容器
    private lazy var planContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    private(set) lazy var errorLabel: UILabel = {
        let view = UILabel()
        view.text = "没有可用的方案"
        view.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        view.textColor = .black.withAlphaComponent(0.6)
        view.isHidden = true
        return view
    }()
    
    /// 方案卡片数组
    private var planCardViews: [NavRoutePlanCardView] = []
    
    /// 当前选中的索引
    private var selectedIndex: Int = 0
    
    /// 按钮容器
    private(set) lazy var buttonContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        return view
    }()
    
    /// 开始导航按钮
    private lazy var startNavButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor(hexString: "#2AE9FF")
        button.layer.cornerRadius = 28
        button.setTitle("开始导航", for: .normal)
        button.setTitleColor(UIColor(hexString: "#090D17"), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        return button
    }()
    
    private var planModels: [NavRoutePlanItemModel] = []
    
    /// 方案选择回调
    var onPlanSelected: ((NavRoutePlanItemModel) -> Void)?
    
    /// 开始导航回调
    var onStartNavigation: (() -> Void)?
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupActions()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        updateScrollViewContentSize()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        backgroundColor = .clear
        
        addSubview(containerView)
        containerView.addSubview(decorationImageView)
        containerView.addSubview(planScrollView)
        containerView.addSubview(errorLabel)
        planScrollView.addSubview(planContainerView)
        containerView.addSubview(buttonContainerView)
        buttonContainerView.addSubview(startNavButton)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        decorationImageView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(50)
        }
        
        planScrollView.snp.makeConstraints { make in
            make.top.equalTo(23)
            make.leading.trailing.equalToSuperview()
        }
        
        errorLabel.snp.makeConstraints { make in
            make.center.equalTo(planScrollView)
        }
        
        planContainerView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.height.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(12)
        }
        
        buttonContainerView.snp.makeConstraints { make in
            make.top.equalTo(planScrollView.snp.bottom).offset(20)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(safeAreaLayoutGuide.snp.bottom)
            make.height.equalTo(56)
        }
        
        startNavButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(12)
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }
    
    private func setupActions() {
        startNavButton.addTarget(self, action: #selector(startNavTapped), for: .touchUpInside)
    }
    
    // MARK: - Actions
    
    @objc private func startNavTapped() {
        onStartNavigation?()
    }
    
    // MARK: - Public Methods
    
    /// 配置路线方案
    /// - Parameter plans: 路线方案数组
    func configure(plans: [NavRoutePlanItemModel]) {
        planModels = plans
        // 清除旧的卡片
        planCardViews.forEach { $0.removeFromSuperview() }
        planCardViews.removeAll()
        
        // 创建新的卡片
        var previousView: UIView?
        for (index, plan) in plans.enumerated() {
            let cardView = NavRoutePlanCardView()
            cardView.configure(model: plan)
            cardView.onTapped = { [weak self] in
                self?.selectPlan(at: index)
            }
            
            planContainerView.addSubview(cardView)
            planCardViews.append(cardView)
            
            cardView.snp.makeConstraints { make in
                make.top.bottom.equalToSuperview()
                make.width.equalTo(152)
                
                if let previous = previousView {
                    make.leading.equalTo(previous.snp.trailing).offset(8)
                } else {
                    make.leading.equalToSuperview()
                }
            }
            
            previousView = cardView
        }
        
        // 设置最后一个卡片的trailing约束，确保可以滚动
        if let lastView = planCardViews.last {
            lastView.snp.makeConstraints { make in
                make.trailing.equalToSuperview()
            }
        }
        
        // 更新布局并设置contentSize
        DispatchQueue.main.async { [weak self] in
            self?.updateScrollViewContentSize()
        }
        
        // 设置初始选中状态
        if !plans.isEmpty {
            selectedIndex = 0
            selectPlan(at: 0)
        }
    }
    
    /// 选中指定索引的方案
    /// - Parameter index: 方案索引
    func selectPlan(at index: Int) {
        guard index >= 0 && index < planCardViews.count else { return }
        
        selectedIndex = index
        
        // 更新所有卡片的状态
        for (i, cardView) in planCardViews.enumerated() {
            let isSelected = (i == index)
            cardView.updateSelectionState(isSelected: isSelected)
        }
        
        if index < planModels.count {
            onPlanSelected?(planModels[index])
        }
    }
    
    /// 获取当前选中的索引
    func getSelectedIndex() -> Int {
        return selectedIndex
    }
    
    /// 设置装饰图片
    func setDecorationImage(_ image: UIImage?) {
        decorationImageView.image = image
    }
    
    /// 设置开始导航按钮文本
    func setStartButtonTitle(_ title: String) {
        startNavButton.setTitle(title, for: .normal)
    }
    
    // MARK: - Private Methods
    
    /// 更新滚动视图的contentSize
    private func updateScrollViewContentSize() {
        guard !planCardViews.isEmpty else {
            planScrollView.contentSize = .zero
            return
        }
        
        // 计算内容宽度：卡片宽度 * 数量 + 间距 * (数量-1) + 左右内边距
        let cardWidth: CGFloat = 152
        let spacing: CGFloat = 8
        let horizontalPadding: CGFloat = 24 // 左右各12pt
        let contentWidth = CGFloat(planCardViews.count) * cardWidth + 
                           CGFloat(planCardViews.count - 1) * spacing + 
                           horizontalPadding
        
        // 获取容器高度
        let contentHeight = planContainerView.bounds.height > 0 ? 
            planContainerView.bounds.height : 100
        
        planScrollView.contentSize = CGSize(width: contentWidth, height: contentHeight)
    }
}

