//
//  MeasureFunctionCollectionViewCell.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2025/12/30.
//

import UIKit
import SnapKit

class MeasureFunctionCollectionViewCell: UICollectionViewCell {
    
    private lazy var functionIcon: UIImageView = {
        let fi = UIImageView()
        return fi
    }()
    
    private lazy var functionLabel: UILabel = {
        let fl = UILabel()
        fl.font = UIFont(name: "PingFangSC-Regular", size: 14)
        fl.textColor = UIColor(red: 0.035, green: 0.051, blue: 0.09, alpha: 1)
        fl.textAlignment = .center
        return fl
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setupUI() {
        self.backgroundColor = .clear
        contentView.addSubview(functionIcon)
        contentView.addSubview(functionLabel)
        
        functionIcon.snp.makeConstraints{ make in
            make.top.equalToSuperview().offset(12.35)
            make.leading.equalToSuperview().offset(22.3)
            make.height.equalTo(24)
            make.width.equalTo(24)
        }
        
        functionLabel.snp.makeConstraints{ make in
            make.top.equalTo(functionIcon.snp.bottom).offset(6)
            make.leading.equalToSuperview().offset(20.3)
        }
        
        
    }
    
    func configuration(model: MeasureCellModel) {
        functionLabel.text = model.title
        functionIcon.image = UIImage(named: model.icon)
    }
    
}
