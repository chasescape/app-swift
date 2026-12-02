//
//  PositionNotAuthorisedView.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/7.
//

import UIKit
import SnapKit

class PositionNotAuthorisedView: UIView {
    
    var didTapSettingsHandle: (() -> Void)?

    private lazy var BGView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.7)
        v.layer.cornerRadius = 16
        v.clipsToBounds = true
        return v
    }()
    
    private lazy var warnIcon: UIImageView = {
        let icon = UIImageView()
        icon.contentMode = .scaleAspectFit
        icon.image = UIImage(named: "altitude_warnIcon")
        return icon
    }()
    
    private lazy var warnLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        label.textColor = .white
        label.text = "未授权位置，无法获取当前海拔数据"
        return label
    }()
    
    private lazy var warnStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [warnIcon, warnLabel])
        stack.axis = .horizontal
        stack.spacing = 4
        stack.alignment = .center
        return stack
    }()
    
    private lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.textColor = UIColor(red: 0, green: 0.817, blue: 1, alpha: 1)
        label.text = "去“设置-位置”打开"
        let gesture = UITapGestureRecognizer(target: self, action: #selector(onLabelTap))
        label.addGestureRecognizer(gesture)
        label.isUserInteractionEnabled = true
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        addSubview(BGView)
        BGView.addSubview(warnStack)
//BGView.addSubview(warnLabel)
        BGView.addSubview(tipLabel)
        
        BGView.snp.makeConstraints{ make in
            make.edges.equalToSuperview()
        }
        
        warnStack.snp.makeConstraints{ make in
            make.top.equalToSuperview().offset(20)
            make.leading.trailing.equalToSuperview().offset(32)
            //make.centerX.equalToSuperview()
            make.height.equalTo(20)
        }
        
        warnIcon.snp.makeConstraints{ make in
            make.size.equalTo(20)
        }
        
        warnLabel.snp.makeConstraints{ make in
            make.centerY.equalToSuperview()
        }
        
        tipLabel.snp.makeConstraints{ make in
            make.top.equalTo(warnStack.snp.bottom).offset(16)
            make.centerX.equalToSuperview()
        }
        
    }
    
    @objc private func onLabelTap() {
        didTapSettingsHandle?()
    }
}
