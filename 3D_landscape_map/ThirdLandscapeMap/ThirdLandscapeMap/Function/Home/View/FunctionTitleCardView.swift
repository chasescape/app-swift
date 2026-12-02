//
//  FunctionTitleCardView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/29/25.
//

import UIKit
import SnapKit

class FunctionTitleCardView: UIView {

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
    
    /// 功能标题
    private(set) lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 20, weight: .semibold)
        label.textColor = UIColor(hexString: "#090D17")
        label.textAlignment = .center
        label.numberOfLines = 2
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
        gradientLayer.frame = bounds
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        addSubview(containerView)
        containerView.addSubview(titleLabel)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.size.equalTo(44)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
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
    func configure(title: String, is3D: Bool = false) {
        titleLabel.text = title
        titleLabel.textColor = UIColor(hexString: is3D ? "#00D0FF" : "#090D17")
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
