//
//  CompassFunctionBarView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/6/26.
//

import UIKit
import SnapKit

/// 罗盘功能栏视图组件
/// 包含多个功能按钮，平均分布在父控件中
class CompassFunctionBarView: UIView {
    
    // MARK: - Properties
    
    /// 功能项视图数组
    private var itemViews: [CompassFunctionItemView] = []
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        view.layer.insertSublayer(gradientLayer, at: 0)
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
    
    private(set) lazy var sliderView: CompassSliderView = {
        let view = CompassSliderView()
        view.value = 1.0
        return view
    }()
    
    /// 功能项点击回调
    var onItemTapped: ((Bool, CompassFunctionItem) -> Void)?
    var onValueChanged: ((CGFloat) -> Void)?{
        didSet{
            sliderView.onValueChanged = onValueChanged
        }
    }
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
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
        removeSlider()
    }
    
    func addSlider(){
        sliderView.isHidden = false
        containerView.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(130)
        }
        
        containerView.addSubview(sliderView)
        sliderView.snp.remakeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(22)
            make.bottom.equalTo(-16)
            make.height.equalTo(38)
        }
    }
    
    func removeSlider(){
        sliderView.isHidden = true
        containerView.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(72)
        }
        
        let itemView = itemViews.filter({ $0.item?.type == .alpha }).first
        itemView?.isSel = false
        itemView?.updateIcon(itemView?.item?.icon)
        itemView?.updateTitleColor(UIColor(hexString: "#090D17"))
    }
    
    // MARK: - Public Methods
    
    /// 配置功能项列表
    /// - Parameter items: 功能项数据模型数组
    func configure(items: [CompassFunctionItem]) {
        // 清除旧的视图
        itemViews.forEach { $0.removeFromSuperview() }
        itemViews.removeAll()
        
        // 创建新的功能项视图
        for (_, item) in items.enumerated() {
            let itemView = CompassFunctionItemView()
            itemView.configure(with: item)
            itemView.onTapped = { [weak self] weakItemView in
                if item.selIcon != nil{
                    weakItemView.isSel = !weakItemView.isSel
                    weakItemView.updateIcon(weakItemView.isSel ? item.selIcon : item.icon)
                    weakItemView.updateTitleColor(UIColor(hexString: weakItemView.isSel ? "#00D0FF" : "#090D17"))
                }
                self?.onItemTapped?(weakItemView.isSel, item)
            }
            
            containerView.addSubview(itemView)
            itemViews.append(itemView)
        }
        
        // 布局功能项视图，平均分布
        layoutItemViews()
    }
    
    /// 更新指定索引的功能项
    /// - Parameters:
    ///   - index: 功能项索引
    ///   - item: 新的功能项数据
    func updateItem(at index: Int, with item: CompassFunctionItem) {
        guard index >= 0 && index < itemViews.count else { return }
        itemViews[index].configure(with: item)
    }
    
    /// 更新指定索引的图标
    /// - Parameters:
    ///   - index: 功能项索引
    ///   - icon: 新的图标
    func updateIcon(at index: Int, icon: UIImage?) {
        guard index >= 0 && index < itemViews.count else { return }
        itemViews[index].updateIcon(icon)
    }
    
    /// 更新指定索引的标题
    /// - Parameters:
    ///   - index: 功能项索引
    ///   - title: 新的标题
    func updateTitle(at index: Int, title: String) {
        guard index >= 0 && index < itemViews.count else { return }
        itemViews[index].updateTitle(title)
    }
    
    // MARK: - Private Methods
    
    /// 布局功能项视图，平均分布
    private func layoutItemViews() {
        guard !itemViews.isEmpty else { return }
        
        let itemCount = itemViews.count
        
        for (index, itemView) in itemViews.enumerated() {
            itemView.snp.remakeConstraints { make in
                make.top.equalToSuperview()
                make.height.equalTo(72)
                
                if itemCount == 1 {
                    // 只有一个项，占满整个宽度
                    make.leading.trailing.equalToSuperview()
                } else if index == 0 {
                    // 第一项，左边对齐
                    make.leading.equalToSuperview()
                    make.width.equalToSuperview().dividedBy(itemCount)
                } else if index == itemCount - 1 {
                    // 最后一项，右边对齐
                    make.leading.equalTo(itemViews[index - 1].snp.trailing)
                    make.trailing.equalToSuperview()
                } else {
                    // 中间项，平均分布
                    make.leading.equalTo(itemViews[index - 1].snp.trailing)
                    make.width.equalToSuperview().dividedBy(itemCount)
                }
            }
        }
    }
}

