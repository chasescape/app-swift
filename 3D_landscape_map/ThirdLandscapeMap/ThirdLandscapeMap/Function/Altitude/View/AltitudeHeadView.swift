//
//  WeatherItemView.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/4.
//

import UIKit
import SnapKit

class AltitudeHeadView: UIView {
    let width = UIScreen.main.bounds.width
    
    private lazy var bg: UIImageView = {
        let bg = UIImageView()
        bg.image = UIImage(named: "altitude_information_bg")
        bg.contentMode = .scaleAspectFit
        bg.layer.cornerRadius = 16
        bg.clipsToBounds = true
        //bg.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        return bg
    }()
    
    private lazy var informationNameLabel: UILabel = {
        let name = UILabel()
        name.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        name.textColor = UIColor(red: 0.035, green: 0.051, blue: 0.09, alpha: 0.6)
        return name
    }()
    
    private lazy var informationStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [informationNameLabel])
        stack.axis = .horizontal //水平排列
        stack.spacing = 4 //间隔
        stack.alignment = .center //垂直居中对齐
        stack.distribution = .fill //填充模式
        return stack
    }()
    
    private lazy var dataLabel: UILabel = {
        let data = UILabel()
        data.font = UIFont.systemFont(ofSize: 32, weight: .medium)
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
        backgroundColor = .white
        addSubview(bg)
        bg.addSubview(informationStack)
        bg.addSubview(dataLabel)
        
        bg.snp.makeConstraints{ make in
            make.edges.equalToSuperview()
        }
        
        informationStack.snp.makeConstraints{ make in
            make.top.equalToSuperview().offset(23)
            make.centerX.equalToSuperview()
            //make.height.equalTo(86)
        }
        
        dataLabel.snp.makeConstraints{ make in
            make.top.equalTo(informationStack.snp.bottom).offset(8)
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview().offset(-21)
        }
    }
    
    func configure(dataLabel: String, nameLabel: String, isVip: Bool) {
        self.dataLabel.text = dataLabel
        self.informationNameLabel.text = nameLabel
        self.informationNameLabel.isHidden = !isVip
    }
    
}
