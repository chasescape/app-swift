//
//  FunctionVTwoImageCard.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/29/25.
//

import UIKit
import SnapKit

class FunctionVTwoImageCardView: UIView {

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
    private lazy var firContainer: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 功能图标
    private lazy var firstImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .systemBlue
        return imageView
    }()
    
    private lazy var lineView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.2)
        return view
    }()
    
    /// 图标容器
    private lazy var secContainer: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 功能图标
    private lazy var secondImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .systemBlue
        return imageView
    }()
    
    /// 点击回调
    var onFirstTapped: (() -> Void)?
    var onSecondTapped: (() -> Void)?
    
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
        containerView.addSubview(firContainer)
        firContainer.addSubview(firstImageView)
        containerView.addSubview(lineView)
        containerView.addSubview(secContainer)
        secContainer.addSubview(secondImageView)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(44)
        }
        
        firContainer.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.centerX.equalToSuperview()
        }
        
        firstImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(8)
        }
        
        lineView.snp.makeConstraints { make in
            make.top.equalTo(firContainer.snp.bottom)
            make.leading.trailing.equalToSuperview().inset(12)
            make.height.equalTo(1)
        }
        
        secContainer.snp.makeConstraints { make in
            make.top.equalTo(lineView.snp.bottom)
            make.bottom.equalToSuperview()
            make.centerX.equalToSuperview()
        }
        
        secondImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(8)
        }
    }
    
    private func setupActions() {
        let firstTapGesture = UITapGestureRecognizer(target: self, action: #selector(firstCardTapped))
        firContainer.isUserInteractionEnabled = true
        firContainer.addGestureRecognizer(firstTapGesture)
        
        let secondTapGesture = UITapGestureRecognizer(target: self, action: #selector(secondCardTapped))
        secContainer.isUserInteractionEnabled = true
        secContainer.addGestureRecognizer(secondTapGesture)
    }
    
    // MARK: - Actions
    
    @objc private func firstCardTapped() {
        onFirstTapped?()
    }
    
    @objc private func secondCardTapped() {
        onSecondTapped?()
    }
    
    // MARK: - Public Methods
    
    /// 配置卡片内容
    func configure(firIcon: UIImage?, secIcon: UIImage?) {
        firstImageView.image = firIcon
        secondImageView.image = secIcon
    }
    
    /// 设置卡片样式
    func setStyle(cornerRadius: CGFloat = 16,
                  backgroundColor: UIColor = .white,
                  shadowOpacity: Float = 0.08) {
        gradientLayer.cornerRadius = cornerRadius
        containerView.backgroundColor = backgroundColor
        containerView.layer.shadowOpacity = shadowOpacity
    }

}
