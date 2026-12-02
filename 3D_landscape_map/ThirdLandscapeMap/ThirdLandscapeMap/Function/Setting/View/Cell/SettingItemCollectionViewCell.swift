//
//  VIPViewCollectionViewCell.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/7.
//

import UIKit
import SnapKit

class SettingItemCollectionViewCell: UICollectionViewCell {
    private lazy var itemIcon: UIImageView = {
        let icon = UIImageView()
        icon.contentMode = .scaleAspectFit
        return icon
    }()
    
    private lazy var itemLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        label.textColor =  UIColor(red: 0.035, green: 0.051, blue: 0.09, alpha: 1)
        return label
    }()
    
    private lazy var arrowButton: UIButton = {
        let ab = UIButton()
        ab.setImage(.settingArrow, for: .normal)
        ab.addTarget(self, action: #selector(arrowTap), for: .touchUpInside)
        return ab
    }()
    
    private lazy var currentVersion: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        label.textColor = UIColor(red: 0.035, green: 0.051, blue: 0.09, alpha: 0.4)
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
        addSubview(itemIcon)
        addSubview(itemLabel)
        addSubview(arrowButton)
        addSubview(currentVersion)
        
        itemIcon.snp.makeConstraints{ make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(16)
            make.size.equalTo(24)
        }
        
        itemLabel.snp.makeConstraints{ make in
            make.leading.equalTo(itemIcon.snp.trailing).offset(8)
            make.centerY.equalToSuperview()
        }
        
        arrowButton.snp.makeConstraints{ make in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(16)
            make.size.equalTo(24)
        }
        
        currentVersion.snp.makeConstraints{ make in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(16)
        }
        
    }
    
    func configure(with model: SettingModel) {
        self.itemIcon.image = UIImage(named: model.iconName)
        self.itemLabel.text = model.iconLabel
        
        switch model.right {
        case .arrow:
            self.arrowButton.isHidden = false
            self.currentVersion.isHidden = true
        case .version(let right):
            self.arrowButton.isHidden = true
            self.currentVersion.isHidden = false
            self.currentVersion.text = right
        }
    }
    
    @objc private func arrowTap() {
        print("arrow")
    }
}
