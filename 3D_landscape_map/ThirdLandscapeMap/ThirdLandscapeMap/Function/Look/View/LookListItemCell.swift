//
//  LookListItemCell.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/7/26.
//

import UIKit
import SnapKit
import Kingfisher

/// 看地图列表项 Cell
/// 根据 Figma 设计实现，包含图片、标题和角标
class LookListItemCell: UICollectionViewCell {
    
    // MARK: - Properties
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 图片容器
    private lazy var imageContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hexString: "#D9D9D9")
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        return view
    }()
    
    /// 图片视图
    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 16
        return imageView
    }()
    
    /// 角标容器
    private lazy var badgeContainerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 16
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMaxYCorner]
        view.isHidden = true
        return view
    }()
    
    /// 角标渐变层
    private lazy var badgeGradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.cornerRadius = 16
        layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMaxYCorner]
        return layer
    }()
    
    /// 角标标签
    private lazy var badgeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .semibold)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()
    
    /// 标题标签
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .regular)
        label.textColor = UIColor(hexString: "#000000")
        label.textAlignment = .center
        label.numberOfLines = 1
        return label
    }()
    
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
        badgeGradientLayer.frame = badgeContainerView.bounds.width == 0 ? CGRect(origin: .zero, size: CGSize(width: 40, height: 20)) : badgeContainerView.bounds
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        contentView.addSubview(containerView)
        containerView.addSubview(imageContainerView)
        imageContainerView.addSubview(imageView)
        imageContainerView.addSubview(badgeContainerView)
        badgeContainerView.layer.insertSublayer(badgeGradientLayer, at: 0)
        badgeContainerView.addSubview(badgeLabel)
        containerView.addSubview(titleLabel)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        imageContainerView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(128)
        }
        
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        badgeContainerView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.equalToSuperview().offset(-1)
            make.width.equalTo(40)
            make.height.equalTo(20)
        }
        
        badgeLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(imageContainerView.snp.bottom).offset(12)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }
    
    // MARK: - Public Methods
    
    /// 配置 Cell 内容
    /// - Parameter model: 数据模型
    func configure(with model: LookTouritModel) {
        titleLabel.text = model.title
        
        // 设置图片
        if !model.imgUrlStr.isEmpty {
            imageView.backgroundColor = UIColor(hexString: "#D9D9D9")
            imageView.kf.setImage(with: URL(string: model.imgUrlStr))
        } else {
            imageView.backgroundColor = UIColor(hexString: "#D9D9D9")
        }
        
        // 设置角标
        switch model.badgeType {
        case .hot:
            badgeContainerView.isHidden = false
            badgeLabel.text = "HOT"
            badgeGradientLayer.colors = [
                UIColor(hexString: "#FF7064").cgColor,
                UIColor(hexString: "#FF8A2E").cgColor
            ]
            badgeGradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
            badgeGradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
            
        case .recommend:
            badgeContainerView.isHidden = false
            badgeLabel.text = "推荐"
            badgeGradientLayer.colors = [
                UIColor(hexString: "#2ACAFF").cgColor,
                UIColor(hexString: "#00A1FF").cgColor
            ]
            badgeGradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
            badgeGradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
            
        case .none:
            badgeContainerView.isHidden = true
        }
    }
}

