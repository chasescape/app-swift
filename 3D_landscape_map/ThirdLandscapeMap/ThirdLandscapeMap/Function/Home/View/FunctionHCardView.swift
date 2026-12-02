//
//  FunctionCardView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/29/25.
//

import UIKit
import SnapKit

/// 通用功能卡片组件
class FunctionHCardView: UIView {
    
    // MARK: - Properties
    
    /// 卡片容器
    private lazy var containerView: UIView = {
        let view = UIView()
        view.layer.insertSublayer(gradientLayer, at: 0)
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowOpacity = 0.08
        view.layer.shadowRadius = 6
        return view
    }()
    
    private lazy var gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [UIColor(hexString: "#EAFDFF").cgColor,
                        UIColor(hexString: "#FFFFFF").cgColor]
        layer.startPoint = CGPoint(x: 0.5, y: 0.0)
        layer.endPoint = CGPoint(x: 0.5, y: 1.0)
        layer.cornerRadius = 22
        return layer
    }()
    
    /// 图标容器
    private lazy var iconContainerView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 功能图标
    private lazy var iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .systemBlue
        return imageView
    }()
    
    /// 功能标题
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = UIColor(hexString: "#090D17", alpha: 0.4)
        label.textAlignment = .left
        label.numberOfLines = 1
        return label
    }()
    
    private lazy var badgeImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.isHidden = true
        return imageView
    }()
    
    /// 点击回调
    var onTapped: (() -> Void)?
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = false
        setupUI()
        setupActions()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        addSubview(containerView)
        addSubview(badgeImageView)
        containerView.addSubview(iconContainerView)
        iconContainerView.addSubview(iconImageView)
        containerView.addSubview(titleLabel)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(44)
        }
        
        badgeImageView.snp.makeConstraints { make in
            make.trailing.equalTo(containerView.snp.trailing).offset(6)
            make.top.equalTo(containerView.snp.top).offset(-6)
            make.height.equalTo(20)
        }
        
        iconContainerView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(12)
            make.centerY.equalToSuperview()
            make.size.equalTo(16)
        }
        
        iconImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(iconContainerView.snp.trailing).offset(8)
            make.centerY.equalToSuperview()
            make.trailing.lessThanOrEqualToSuperview().inset(12)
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
    func configure(title: String, icon: UIImage?, iconTintColor: UIColor? = nil, badgeImage: UIImage? = nil) {
        titleLabel.text = title
        if let icon = icon {
            iconImageView.image = icon
        }
        if let tintColor = iconTintColor {
            iconImageView.tintColor = tintColor
        }
        if let badgeImage = badgeImage {
            badgeImageView.image = badgeImage
            badgeImageView.isHidden = false
        } else {
            badgeImageView.isHidden = true
        }
    }
    
    /// 设置图标背景色
    func setIconBackgroundColor(_ color: UIColor) {
        iconContainerView.backgroundColor = color
    }
    
    /// 设置卡片样式
    func setStyle(cornerRadius: CGFloat = 20,
                  backgroundColor: UIColor = .white,
                  shadowOpacity: Float = 0.08) {
        gradientLayer.cornerRadius = cornerRadius
        containerView.backgroundColor = backgroundColor
        containerView.layer.shadowOpacity = shadowOpacity
    }
}

