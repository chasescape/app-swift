//
//  WeatherItemView.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/4.
//

import UIKit
import SnapKit

class WeatherNoVIPItemView: UIView {
    let width = UIScreen.main.bounds.width
    
    private lazy var informationNameLabel: UILabel = {
        let name = UILabel()
        name.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        name.textColor = UIColor(red: 0.035, green: 0.051, blue: 0.09, alpha: 0.6)
        return name
    }()
    
    private lazy var vipIcon: UIImageView = {
        let vip = UIImageView()
        vip.contentMode = .scaleAspectFit
        vip.image = UIImage(named: "altitude_information_vipIcon")
        return vip
    }()
    
    private lazy var informationStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [vipIcon, informationNameLabel])
        stack.axis = .horizontal //水平排列
        stack.spacing = 4 //间隔
        stack.alignment = .center //垂直居中对齐
        stack.distribution = .fill //填充模式
        return stack
    }()
    
    private lazy var dataLabel: UILabel = {
        let data = UILabel()
        data.font = UIFont.systemFont(ofSize: 20, weight: .medium)
        data.textColor = UIColor(red: 0.035, green: 0.051, blue: 0.09, alpha: 1)
        return data
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        addSubview(informationStack)
        addSubview(dataLabel)
//        addSubview(blurEffectView)
        
        informationStack.snp.makeConstraints{ make in
            make.top.equalToSuperview()
            make.centerX.equalToSuperview()
            //make.height.equalTo(86)
        }
        
        vipIcon.snp.makeConstraints{ make in
            make.height.equalTo(14.8)
            make.width.equalTo(16)
        }
        
        dataLabel.snp.makeConstraints{ make in
            make.top.equalTo(informationStack.snp.bottom).offset(8)
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }
    
    func configure(dataLabel: String, nameLabel: String, isVip: Bool) {
        self.dataLabel.text = dataLabel
        self.dataLabel.isHidden = !isVip
        self.informationNameLabel.text = nameLabel
        self.vipIcon.isHidden = isVip
        //self.blurEffectView.isHidden = isVip
        //self.dataLabel.alpha = isVip ? 1.0 : 0.5
    }
    
}
