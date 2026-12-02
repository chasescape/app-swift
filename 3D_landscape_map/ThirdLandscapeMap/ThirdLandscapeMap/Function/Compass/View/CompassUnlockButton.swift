//
//  CompassUnlockButton.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/6/26.
//

import UIKit
import SnapKit

/// 罗盘解锁按钮组件
/// 显示解锁查看按钮，包含锁图标、文字和进入图标
class CompassUnlockButton: UIView {
    
    // MARK: - Properties
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 28
        view.layer.insertSublayer(gradientLayer, at: 0)
        return view
    }()
    
    /// 渐变背景层
    private lazy var gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor(hexString: "#FFEFDB").cgColor,
            UIColor(hexString: "#FFCF90").cgColor
        ]
        layer.startPoint = CGPoint(x: 0.5, y: 0.0)
        layer.endPoint = CGPoint(x: 0.5, y: 1.0)
        layer.cornerRadius = 28
        return layer
    }()
    
    private lazy var contentView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 锁图标
    private lazy var lockIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = .compassLock
        return imageView
    }()
    
    /// 文字标签
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = UIColor(hexString: "#3F2906")
        label.textAlignment = .center
        label.text = "解锁查看"
        return label
    }()
    
    private lazy var arrowIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = .compassEnter
        return imageView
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
        containerView.addSubview(contentView)
        contentView.addSubview(lockIconImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(arrowIconImageView)
        
        containerView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(56).priority(.high)
            make.bottom.equalToSuperview()
        }
        
        contentView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        lockIconImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.top.bottom.equalToSuperview()
            make.size.equalTo(24)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalTo(lockIconImageView.snp.trailing).offset(4)
        }
        
        arrowIconImageView.snp.makeConstraints { make in
            make.trailing.equalToSuperview()
            make.centerY.equalToSuperview()
            make.leading.equalTo(titleLabel.snp.trailing).offset(4)
            make.size.equalTo(CGSize(width: 11, height: 16))
        }
    }
    
    private func setupActions() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(buttonTapped))
        containerView.addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    
    @objc private func buttonTapped() {
        onTapped?()
    }
    
    // MARK: - Public Methods
    
    /// 设置锁图标
    /// - Parameter image: 锁图标图片
    func setLockIcon(_ image: UIImage?) {
        lockIconImageView.image = image
    }
    
    /// 设置进入图标
    /// - Parameter image: 进入图标图片
    func setArrowIcon(_ image: UIImage?) {
        arrowIconImageView.image = image
    }
    
    /// 更新按钮文字
    /// - Parameter title: 按钮文字
    func updateTitle(_ title: String) {
        titleLabel.text = title
    }
    
    /// 设置按钮是否可用
    /// - Parameter enabled: 是否可用
    func setEnabled(_ enabled: Bool) {
        isUserInteractionEnabled = enabled
        alpha = enabled ? 1.0 : 0.5
    }
}

