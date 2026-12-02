//
//  NavRoutePlanCardView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/4/26.
//

import UIKit
import SnapKit

/// 路线方案卡片组件
/// 根据Figma设计实现
class NavRoutePlanCardView: UIView {
    
    // MARK: - Properties
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 12
        return view
    }()
    
    /// 方案名称标签
    private lazy var planNameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15, weight: .regular)
        label.textColor = UIColor(hexString: "#090D17", alpha: 0.8)
        return label
    }()
    
    /// 时间标签
    private lazy var durationLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.textColor = UIColor(hexString: "#090D17")
        return label
    }()
    
    /// 距离容器
    private lazy var distanceContainerView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 距离标签
    private lazy var distanceLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15, weight: .regular)
        label.textColor = UIColor(hexString: "#090D17", alpha: 0.8)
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
    
    // MARK: - Setup
    
    private func setupUI() {
        addSubview(containerView)
        containerView.addSubview(planNameLabel)
        containerView.addSubview(durationLabel)
        containerView.addSubview(distanceContainerView)
        distanceContainerView.addSubview(distanceLabel)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        planNameLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(12)
            make.leading.equalToSuperview().offset(10)
            make.trailing.lessThanOrEqualToSuperview().offset(-10)
        }
        
        durationLabel.snp.makeConstraints { make in
            make.top.equalTo(planNameLabel.snp.bottom).offset(8)
            make.leading.equalToSuperview().offset(10)
            make.trailing.lessThanOrEqualToSuperview().offset(-10)
        }
        
        distanceContainerView.snp.makeConstraints { make in
            make.top.equalTo(durationLabel.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(10)
            make.bottom.equalToSuperview().offset(-12)
        }
        
        distanceLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.top.bottom.equalToSuperview()
            make.centerY.equalToSuperview()
        }
    }
    
    private func setupActions() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(cardTapped))
        containerView.addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    
    @objc private func cardTapped() {
        onTapped?()
    }
    
    // MARK: - Public Methods
    
    /// 配置卡片内容
    func configure(model: NavRoutePlanItemModel) {
        planNameLabel.text = model.routePlanName
        durationLabel.text = model.formattedDurationString
        distanceLabel.text = model.formattedDistanceString
        updateSelectionState(isSelected: model.isSelcted)
    }
    
    /// 更新选中状态
    func updateSelectionState(isSelected: Bool) {
        if isSelected {
            // 选中状态：渐变背景 + 蓝色边框
            containerView.backgroundColor = UIColor.clear
            containerView.layer.borderWidth = 2
            containerView.layer.borderColor = UIColor(hexString: "#00D0FF").cgColor
            
            // 设置渐变背景
            let gradientLayer = CAGradientLayer()
            gradientLayer.colors = [
                UIColor(hexString: "#00D0FF", alpha: 0.1).cgColor,
                UIColor(hexString: "#00D7CF", alpha: 0.15).cgColor
            ]
            gradientLayer.cornerRadius = 12
            gradientLayer.frame = containerView.bounds
            
            // 移除旧的渐变层
            containerView.layer.sublayers?.forEach { layer in
                if layer is CAGradientLayer {
                    layer.removeFromSuperlayer()
                }
            }
            containerView.layer.insertSublayer(gradientLayer, at: 0)
            
            // 更新文本颜色
            planNameLabel.textColor = UIColor(hexString: "#090D17", alpha: 0.8)
            durationLabel.textColor = UIColor(hexString: "#090D17")
            distanceLabel.textColor = UIColor(hexString: "#090D17", alpha: 0.8)
        } else {
            // 未选中状态：灰色背景 + 无边框
            containerView.backgroundColor = UIColor.black.withAlphaComponent(0.05)
            containerView.layer.borderWidth = 0
            containerView.layer.borderColor = nil
            
            // 移除渐变层
            containerView.layer.sublayers?.forEach { layer in
                if layer is CAGradientLayer {
                    layer.removeFromSuperlayer()
                }
            }
            
            // 更新文本颜色
            planNameLabel.textColor = UIColor(hexString: "#090D17", alpha: 0.6)
            durationLabel.textColor = UIColor(hexString: "#090D17", alpha: 0.6)
            distanceLabel.textColor = UIColor(hexString: "#090D17", alpha: 0.6)
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        // 更新渐变层frame
        containerView.layer.sublayers?.forEach { layer in
            if let gradientLayer = layer as? CAGradientLayer {
                gradientLayer.frame = containerView.bounds
            }
        }
    }
}

