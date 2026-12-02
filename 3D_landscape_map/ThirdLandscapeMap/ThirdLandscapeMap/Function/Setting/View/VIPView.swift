//
//  VIPView.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/7.
//

import UIKit
import SnapKit

class VIPView: UIView {

    private lazy var backgroundImage: UIImageView = {
        let image = UIImageView()
        image.image = UIImage(named: "setting_vipbg")?.resizableImage(withCapInsets: .init(top: 0, left: 40, bottom: 0, right: 40), resizingMode: .stretch)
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
        image.image = UIImage(named: "setting_vipLabel")
        image.contentMode = .scaleAspectFit
        return image
    }()
    
    private lazy var validThrough: UILabel = {
        let label = UILabel()
        label.text = "会员有效期至：" + MemberManager.shared.memberExpireDateStr
        label.font =  UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = UIColor(red: 0.533, green: 0.337, blue: 0.02, alpha: 0.6)
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        print(MemberManager.shared.memberExpireDateStr)
        setupNotifications()
        refreshUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        addSubview(backgroundImage)
        backgroundImage.addSubview(vipIcon)
        backgroundImage.addSubview(vipLabelIcon)
        backgroundImage.addSubview(validThrough)
        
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
    }
    
    private func setupNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleStatusChange), name: .memberStatusChange, object: nil)
    }
    
    @objc private func handleStatusChange() {
        DispatchQueue.main.async {
            self.refreshUI()
        }
    }
    
    private func refreshUI() {
        //  更新过期时间
        validThrough.text = "会员有效期至：" + MemberManager.shared.memberExpireDateStr
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
}
