//
//  NoVIPView.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/7.
//

import UIKit
import SnapKit

class NoVIPView: UIView {
    
    var didSettingSub: (() -> Void)?
    
    private lazy var backgroundImage: UIImageView = {
        let image = UIImageView()
        image.image = UIImage(named: "setting_noVipbg")?.resizableImage(withCapInsets: .init(top: 0, left: 40, bottom: 0, right: 40), resizingMode: .stretch)
        image.isUserInteractionEnabled = true
        return image
    }()
    
    private lazy var vipIcon: UIImageView = {
        let image = UIImageView()
        image.image = UIImage(named: "setting_vipIcon")
        image.contentMode = .scaleAspectFit
        return image
    }()
    
    private lazy var vipLabelIcon: UIImageView = {
        let image = UIImageView()
        image.image = UIImage(named: "setting_vip_service")
        image.contentMode = .scaleAspectFit
        return image
    }()
    
    private lazy var validThrough: UILabel = {
        let label = UILabel()
        label.text = "看三维地图，使用专业工具"
        label.font =  UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = UIColor(red: 0.533, green: 0.337, blue: 0.02, alpha: 0.6)
        return label
    }()

    private lazy var subscribeButtonView = SubscribeButtonView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupTap()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        addSubview(backgroundImage)
        backgroundImage.addSubview(vipIcon)
        backgroundImage.addSubview(vipLabelIcon)
        backgroundImage.addSubview(validThrough)
        backgroundImage.addSubview(subscribeButtonView)
        
        backgroundImage.snp.makeConstraints{ make in
            make.edges.equalToSuperview()
        }
        
        vipIcon.snp.makeConstraints{ make in
            make.top.leading.equalToSuperview().offset(16)
            make.size.equalTo(58)
        }
        
        vipLabelIcon.snp.makeConstraints{ make in
            make.top.equalTo(vipIcon.snp.top).offset(5)
            make.leading.equalTo(vipIcon.snp.trailing).offset(19)
        }
        
        validThrough.snp.makeConstraints{ make in
            make.bottom.equalTo(vipIcon.snp.bottom)
            make.leading.equalTo(vipIcon.snp.trailing).offset(16)
        }
        
        subscribeButtonView.snp.makeConstraints{ make in
            make.top.equalTo(vipIcon.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(56)
        }
    }
    
    private func setupTap() {
        subscribeButtonView.didSettingSubTap = { [weak self] in
            self?.didSettingSub?()
        }
    }
    

}
