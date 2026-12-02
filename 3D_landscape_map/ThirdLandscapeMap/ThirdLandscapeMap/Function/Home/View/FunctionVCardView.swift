//
//  FunctionVCardView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/29/25.
//

import UIKit
import SnapKit

class FunctionVCardView: UIView {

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
        layer.cornerRadius = 16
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
        label.textColor = .black
        label.textAlignment = .center
        label.numberOfLines = 2
        return label
    }()
    
    /// 点击回调
    var onTapped: ((FunctionVCardView) -> Void)?
    var isSelected: Bool = false
    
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
        gradientLayer.frame = bounds
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        addSubview(containerView)
        containerView.addSubview(iconContainerView)
        iconContainerView.addSubview(iconImageView)
        containerView.addSubview(titleLabel)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(44)
        }
        
        iconContainerView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(9)
            make.centerX.equalToSuperview()
        }
        
        iconImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(iconContainerView.snp.bottom).offset(4)
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview().inset(9)
        }
    }
    
    private func setupActions() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(cardTapped))
        containerView.addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    
    @objc private func cardTapped() {
        onTapped?(self)
    }
    
    // MARK: - Public Methods
    
    /// 配置卡片内容
    func configure(title: String, icon: UIImage?, iconTintColor: UIColor? = nil) {
        titleLabel.text = title
        if let icon = icon {
            iconImageView.image = icon
        }
        if let tintColor = iconTintColor {
            iconImageView.tintColor = tintColor
        }
    }
    
    /// 设置图标背景色
    func setIconBackgroundColor(_ color: UIColor) {
        iconContainerView.backgroundColor = color
    }
    
    /// 设置卡片样式
    func setStyle(cornerRadius: CGFloat = 16,
                  backgroundColor: UIColor = .white,
                  shadowOpacity: Float = 0.08) {
        gradientLayer.cornerRadius = cornerRadius
        containerView.backgroundColor = backgroundColor
        containerView.layer.shadowOpacity = shadowOpacity
    }

    func updateIcon(image: UIImage?) {
        iconImageView.image = image
    }
    
    func updateTitleColor(_ color: UIColor) {
        titleLabel.textColor = color
    }
}
