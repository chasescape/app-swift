//
//  CompassFunctionItemView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/6/26.
//

import UIKit
import SnapKit

/// 罗盘功能项数据模型
struct CompassFunctionItem {
    enum CompassFuncItemType: String{
        case exit
        case zoomOut
        case zoomIn
        case alpha
        case location
        case full
        case exitFull
    }
    
    let type: CompassFuncItemType
    let title: String
    let icon: UIImage?
    var selIcon: UIImage?
    
    init(type: CompassFuncItemType, title: String, icon: UIImage? = nil, selIcon: UIImage? = nil) {
        self.type = type
        self.title = title
        self.icon = icon
        self.selIcon = selIcon
    }
}

/// 罗盘功能项视图组件
/// 单个功能按钮，包含图标和文字
class CompassFunctionItemView: UIView {
    
    // MARK: - Properties
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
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
    
    /// 内容容器（垂直布局）
    private lazy var contentContainerView: UIView = {
        let view = UIView()
        return view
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
        imageView.tintColor = UIColor(hexString: "#FFFFFF")
        return imageView
    }()
    
    /// 功能标题
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "PingFang SC", size: 14) ?? .systemFont(ofSize: 14, weight: .regular)
        label.textColor = UIColor(hexString: "#090D17")
        label.textAlignment = .center
        label.numberOfLines = 1
        return label
    }()
    
    /// 点击回调
    var onTapped: ((CompassFunctionItemView) -> Void)?
    var addGradientLayer: Bool = false
    var item: CompassFunctionItem?
    
    var isSel = false
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupActions()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        if addGradientLayer{
            containerView.layer.insertSublayer(gradientLayer, at: 0)
            gradientLayer.frame = containerView.bounds
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        addSubview(containerView)
        containerView.addSubview(contentContainerView)
        contentContainerView.addSubview(iconContainerView)
        iconContainerView.addSubview(iconImageView)
        contentContainerView.addSubview(titleLabel)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        contentContainerView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.greaterThanOrEqualToSuperview().priority(.high)
            make.trailing.lessThanOrEqualToSuperview().priority(.high)
        }
        
        iconContainerView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.centerX.equalToSuperview()
            make.width.equalTo(26)
            make.height.equalTo(24)
        }
        
        iconImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(24)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(iconContainerView.snp.bottom).offset(6)
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }
    
    private func setupActions() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(itemTapped))
        containerView.addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    
    @objc private func itemTapped() {
        onTapped?(self)
    }
    
    // MARK: - Public Methods
    
    /// 配置功能项内容
    /// - Parameter item: 功能项数据模型
    func configure(with item: CompassFunctionItem) {
        titleLabel.text = item.title
        self.item = item
        if let icon = item.icon {
            iconImageView.image = icon
        }
    }
    
    /// 更新图标
    /// - Parameter icon: 图标图片
    func updateIcon(_ icon: UIImage?) {
        iconImageView.image = icon
    }
    
    /// 更新标题
    /// - Parameter title: 标题文字
    func updateTitle(_ title: String) {
        titleLabel.text = title
    }
    
    func updateTitleColor(_ color: UIColor) {
        titleLabel.textColor = color
    }
}

