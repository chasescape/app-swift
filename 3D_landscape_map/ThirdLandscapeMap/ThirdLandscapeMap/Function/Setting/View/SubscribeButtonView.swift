//
//  SubscribeButtonView.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/7.
//

import UIKit
import SnapKit

class SubscribeButtonView: UIView {
    
    var didSettingSubTap: (() -> Void)?
    
    private lazy var gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor(red: 0.42, green: 0.265, blue: 0, alpha: 1).cgColor,
            UIColor(red: 0.182, green: 0.112, blue: 0, alpha: 1).cgColor
        ]
        layer.startPoint = CGPoint(x: 0.25, y: 0.5)
        layer.endPoint = CGPoint(x: 0.75, y: 0.5)
        return layer
    }()

    private lazy var bg: UIView = {
        let v = UIView()
        v.backgroundColor = .clear
        v.layer.insertSublayer(gradientLayer, at: 0)
        v.layer.cornerRadius = 28
        v.clipsToBounds = true
        v.isUserInteractionEnabled = true
        return v
    }()
    
    private lazy var contentStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 4
        stack.alignment = .center
        return stack
    }()
    
    private lazy var contentLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.text = "开通享受权益"
        label.textColor = UIColor(red: 0.992, green: 0.922, blue: 0.824, alpha: 1)
        label.textAlignment = .center
        return label
    }()
    
    private lazy var contentIcon: UIImageView = {
        let icon = UIImageView()
        icon.contentMode = .scaleAspectFit
        icon.image = UIImage(named: "setting_in")
        return icon
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupTap()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bg.bounds
    }
    
    private func setupUI() {
        addSubview(bg)
        bg.addSubview(contentStack)
        contentStack.addArrangedSubview(contentLabel)
        contentStack.addArrangedSubview(contentIcon)
        
        bg.snp.makeConstraints{ make in
            make.edges.equalToSuperview()
        }
        
        contentStack.snp.makeConstraints{ make in
            make.center.equalToSuperview()
        }
    }
    
    private func setupTap() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(settingSubTap))
        self.addGestureRecognizer(tap)
        self.isUserInteractionEnabled = true
    }
    
    @objc private func settingSubTap() {
        UIView.animate(withDuration: 0.1, animations: {
            self.alpha = 0.5
        }) { _ in
            UIView.animate(withDuration: 0.1, animations: {
                self.alpha = 1.0
            })
        }
        didSettingSubTap?()
        
    }
}
