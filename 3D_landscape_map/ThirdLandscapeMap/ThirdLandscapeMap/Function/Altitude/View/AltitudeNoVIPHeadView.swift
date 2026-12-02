//
//  WeatherItemView.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/4.
//

import UIKit
import SnapKit

class AltitudeNoVIPHeadView: UIView {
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
        
        informationStack.snp.makeConstraints{ make in
            make.top.equalToSuperview().offset(23)
            make.centerX.equalToSuperview()
            //make.height.equalTo(86)
        }
        
        vipIcon.snp.makeConstraints{ make in
            make.height.equalTo(16)
            make.width.equalTo(16)
        }
    }
    
    func configure(dataLabel: String, nameLabel: String, isVip: Bool) {
        self.informationNameLabel.text = nameLabel
        self.vipIcon.isHidden = isVip
    }
    
}
