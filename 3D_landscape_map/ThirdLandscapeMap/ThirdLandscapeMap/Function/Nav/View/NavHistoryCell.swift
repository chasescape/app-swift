//
//  NavHistoryCell.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/31/25.
//

import UIKit
import SnapKit

/// 搜索历史列表项Cell
/// 根据Figma设计实现
class NavHistoryCell: UICollectionViewCell {
    
    // MARK: - Properties
    
    /// 图标视图
    private lazy var iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = .navLocation
        imageView.tintColor = .white
        return imageView
    }()
    
    /// 文案容器
    private lazy var textContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 主标题标签
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = UIColor(hexString: "#090D17")
        label.numberOfLines = 1
        return label
    }()
    
    /// 副标题标签
    private lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15, weight: .regular)
        label.textColor = UIColor(hexString: "#090D17", alpha: 0.4)
        label.numberOfLines = 1
        return label
    }()
    
    private lazy var lineView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.05)
        return view
    }()
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        contentView.backgroundColor = .clear
        
        contentView.addSubview(iconImageView)
        contentView.addSubview(textContainerView)
        textContainerView.addSubview(titleLabel)
        textContainerView.addSubview(subtitleLabel)
        contentView.addSubview(lineView)
        
        iconImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(20)
        }
        
        textContainerView.snp.makeConstraints { make in
            make.leading.equalTo(iconImageView.snp.trailing).offset(8)
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
            make.top.greaterThanOrEqualToSuperview()
            make.bottom.lessThanOrEqualToSuperview()
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(10)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        lineView.snp.makeConstraints { make in
            make.leading.equalTo(textContainerView.snp.leading)
            make.bottom.equalToSuperview()
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(1)
        }
    }
    
    private func getAttribute(text: String, keyword: String? = nil) -> NSMutableAttributedString{
        let attrString = NSMutableAttributedString(string: text)
        if let keyword = keyword {
            let range = (text as NSString).range(of: keyword)
            attrString.addAttribute(.foregroundColor, value: UIColor(hexString: "#00D0FF"), range: range)
        }
        return attrString
    }
    
    // MARK: - Public Methods
    
    /// 配置Cell内容
    func configure(title: String, subtitle: String?, icon: UIImage? = nil, keyword: String? = nil) {
        titleLabel.attributedText = getAttribute(text: title, keyword: keyword)
        subtitleLabel.text = subtitle
        subtitleLabel.isHidden = subtitle == nil || subtitle?.isEmpty == true
        
        if let icon = icon {
            iconImageView.image = icon
        }
        
        // 更新约束
        if subtitle == nil || subtitle?.isEmpty == true {
            subtitleLabel.snp.remakeConstraints { make in
                make.top.equalTo(titleLabel.snp.bottom)
                make.leading.trailing.bottom.equalToSuperview()
                make.height.equalTo(0)
            }
        } else {
            subtitleLabel.snp.remakeConstraints { make in
                make.top.equalTo(titleLabel.snp.bottom).offset(10)
                make.leading.trailing.bottom.equalToSuperview()
            }
        }
    }
    
    /// 配置Cell内容（使用LocationInformationModel）
    func configure(with location: LocationInformationModel, icon: UIImage? = nil) {
        let title = location.name ?? location.address ?? "未知位置"
        let subtitle = location.address
        configure(title: title, subtitle: subtitle, icon: icon, keyword: location.keyword)
    }
    
    /// 设置图标
    func setIcon(_ image: UIImage?) {
        iconImageView.image = image
    }
}

