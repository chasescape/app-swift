//
//  FunctionTabView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/29/25.
//

import UIKit
import SnapKit

enum FunctionTab {
    case compass
    case area
    case altitude
    case navigation
}

/// Tab项数据模型
struct FunctionTabItem {
    let type: FunctionTab
    let title: String
    let icon: UIImage? // 后续开发者提供
    let isSelected: Bool
    
    init(type: FunctionTab, title: String, icon: UIImage? = nil, isSelected: Bool = false) {
        self.type = type
        self.title = title
        self.icon = icon
        self.isSelected = isSelected
    }
}

/// Tab项卡片组件（根据Figma设计）
class FunctionTabItemView: UIView {
    
    // MARK: - Properties
    
    /// 卡片容器
    private lazy var containerView: UIView = {
        let view = UIView()
        view.layer.insertSublayer(gradientLayer, at: 0)
        view.layer.cornerRadius = 16
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.white.cgColor
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 0)
        view.layer.shadowOpacity = 0.15
        view.layer.shadowRadius = 7.65
        return view
    }()
    
    private lazy var gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [UIColor(hexString: "#EAFDFF").cgColor,
                        UIColor(hexString: "#FFFFFF").cgColor]
        layer.startPoint = CGPoint(x: 0.5, y: 0.0)
        layer.endPoint = CGPoint(x: 0.5, y: 1.0)
        layer.cornerRadius = 16
        return layer
    }()
    
    /// 内容容器（Frame 27）
    private lazy var contentContainerView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 功能图标
    private lazy var iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    /// 功能标题
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "PingFang SC", size: 14) ?? .systemFont(ofSize: 14, weight: .regular)
        label.textColor = UIColor(hexString: "#090D17", alpha: 0.6)
        label.textAlignment = .center
        label.numberOfLines = 1
        return label
    }()
    
    /// 点击回调
    var onTapped: (() -> Void)?
    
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
        gradientLayer.frame = containerView.bounds
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        addSubview(containerView)
        containerView.addSubview(contentContainerView)
        contentContainerView.addSubview(iconImageView)
        contentContainerView.addSubview(titleLabel)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        contentContainerView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        iconImageView.snp.makeConstraints { make in
            make.top.centerX.equalToSuperview()
            make.size.equalTo(52)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(iconImageView.snp.bottom).offset(2)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }
    
    private func setupActions() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(itemTapped))
        containerView.addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    
    @objc private func itemTapped() {
        onTapped?()
    }
    
    // MARK: - Public Methods
    
    /// 配置Tab项内容
    func configure(item: FunctionTabItem) {
        titleLabel.text = item.title
        if let icon = item.icon {
            iconImageView.image = icon
        }
    }
}

/// Tab容器组件（根据Figma设计）
class FunctionTabView: UIView {
    
    private static let itemSpacing: CGFloat = 8
    static let itemHeight: CGFloat = 100
    
    // MARK: - Properties
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 16
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 0)
        view.layer.shadowOpacity = 0.15
        view.layer.shadowRadius = 10
        return view
    }()
    
    /// Tab项数组
    private var tabItems: [FunctionTabItem] = []
    
    /// Tab项视图数组
    private var tabItemViews: [FunctionTabItemView] = []
    
    /// 上次布局宽度，宽度变化时重建
    private var lastBuiltWidth: CGFloat = 0
    
    /// 当前选中的索引
    private var selectedIndex: Int = 0
    
    /// 选中项变化回调
    var onSelectionChanged: ((FunctionTabItem) -> Void)?
    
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
        addSubview(containerView)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 0, !tabItems.isEmpty else { return }
        if tabItemViews.isEmpty || abs(bounds.width - lastBuiltWidth) > 0.5 {
            rebuildTabItems()
        }
    }
    
    // MARK: - Public Methods
    
    /// 配置Tab项
    func configure(items: [FunctionTabItem]) {
        self.tabItems = items
        selectedIndex = 0
        lastBuiltWidth = 0
        tabItemViews.forEach { $0.removeFromSuperview() }
        tabItemViews.removeAll()
        setNeedsLayout()
    }
    
    private func rebuildTabItems() {
        guard bounds.width > 0, !tabItems.isEmpty else { return }
        lastBuiltWidth = bounds.width
        
        tabItemViews.forEach { $0.removeFromSuperview() }
        tabItemViews.removeAll()
        
        let itemWidth = (bounds.width - Self.itemSpacing * CGFloat(max(tabItems.count - 1, 0))) / CGFloat(max(tabItems.count, 1))
        
        var previousView: UIView?
        for (index, item) in tabItems.enumerated() {
            let itemView = FunctionTabItemView()
            itemView.configure(item: item)
            itemView.onTapped = { [weak self] in
                self?.selectItem(at: index)
            }
            
            containerView.addSubview(itemView)
            tabItemViews.append(itemView)
            
            itemView.snp.makeConstraints { make in
                make.top.bottom.equalToSuperview()
                make.width.equalTo(itemWidth)
                make.height.equalTo(Self.itemHeight)
                if let previous = previousView {
                    make.leading.equalTo(previous.snp.trailing).offset(Self.itemSpacing)
                } else {
                    make.leading.equalToSuperview()
                }
            }
            
            previousView = itemView
        }
        
        if let lastView = tabItemViews.last {
            lastView.snp.makeConstraints { make in
                make.trailing.equalToSuperview()
            }
        }
        
        containerView.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(Self.itemHeight)
        }
    }
    
    /// 选中指定索引的Tab项
    func selectItem(at index: Int) {
        guard index >= 0 && index < tabItems.count else { return }
        
        selectedIndex = index
        
        // 更新所有Tab项的状态
        for (i, itemView) in tabItemViews.enumerated() {
            let isSelected = (i == index)
            var updatedItem = tabItems[i]
            updatedItem = FunctionTabItem(type: updatedItem.type, title: updatedItem.title, icon: updatedItem.icon, isSelected: isSelected)
            itemView.configure(item: updatedItem)
        }
        
        if index < tabItems.count {
            onSelectionChanged?(tabItems[index])
        }
    }
    
    /// 获取当前选中的索引
    func getSelectedIndex() -> Int {
        return selectedIndex
    }
}

