//
//  VipUnlockView.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/4.
//

import SnapKit
import UIKit

class VipUnlockView: UIView {
    
    var didaltitudeSubTap: (() -> Void)?
    
    // 渐变背景层按钮
    private let gradientLayer = CAGradientLayer()
    
    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .center
        return stack
    }()
    
    private let lockIcon = UIImageView(image: UIImage(named: "altitude_lock_icon")) // 锁图标
    private let arrowIcon = UIImageView(image: UIImage(named: "altitude_arrow_right")) // 右箭头
    
    private let titleLabel: VipGradientLabel = {
        let label = VipGradientLabel()
        label.text = "解锁查看"
        label.textColor = UIColor(red: 0.45, green: 0.24, blue: 0.0, alpha: 1.0) // 棕褐色文字
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func setupUI() {
        // 1. 配置按钮渐变色
        gradientLayer.colors = [
            UIColor(red: 1, green: 0.937, blue: 0.859, alpha: 1).cgColor,
            UIColor(red: 1, green: 0.812, blue: 0.565, alpha: 1).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        layer.insertSublayer(gradientLayer, at: 0)
        
        // 2. 布局内容
        addSubview(stackView)
        stackView.addArrangedSubview(lockIcon)
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(arrowIcon)
        
        stackView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        lockIcon.snp.makeConstraints { make in
            make.size.equalTo(24)
        }
        
        arrowIcon.snp.makeConstraints { make in
            make.height.equalTo(16)
            make.width.equalTo(11)
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        layer.cornerRadius = bounds.height / 2 // 胶囊形状
    }
}
