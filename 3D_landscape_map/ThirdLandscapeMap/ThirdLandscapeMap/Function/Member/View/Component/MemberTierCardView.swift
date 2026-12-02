//
//  MemberTierCardView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/9/26.
//

import UIKit
import SnapKit

class MemberBadgeTierView: UIView{
    
    /// 优惠标签渐变层
    private lazy var discountGradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor(hexString: "#FFD169", alpha: 1.0).cgColor,
            UIColor(hexString: "#FF8724", alpha: 1.0).cgColor
        ]
        layer.startPoint = CGPoint(x: 0, y: 0.5)
        layer.endPoint = CGPoint(x: 1, y: 0.5)
        layer.cornerRadius = 12
        layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner, .layerMaxXMaxYCorner]
        return layer
    }()
    
    /// 优惠标签文本
    private(set) lazy var discountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "PingFang SC", size: 14) ?? UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = UIColor.white
        label.textAlignment = .center
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        addViews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        self.discountGradientLayer.frame = self.bounds
    }
    
    func addViews(){
        self.layer.addSublayer(self.discountGradientLayer)
        self.addSubview(self.discountLabel)
        
        discountLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 1, left: 8, bottom: 1, right: 8))
        }
    }
}

/// 会员档位卡片组件
/// 根据 Figma 设计实现，包含勾选框、文案、价格和优惠标签
class MemberTierCardView: UIView {
    
    // MARK: - Properties
    
    /// 档位数据模型
    struct TierData {
        let title: String                    // 标题（如："首周优惠试用"）
        let subtitle: String                 // 副标题（如："新人特惠，后续¥48.00/周"）
        let subTitleAlpha: CGFloat
        let price: String                    // 价格（如："¥8.0/周"）
        let discountText: String?            // 优惠标签文本（如："立省85%"）
        let isSelected: Bool                // 是否选中
        
        init(title: String, subtitle: String, subTitleAlpha: CGFloat = 1.0, price: String, discountText: String? = nil, isSelected: Bool = false) {
            self.title = title
            self.subtitle = subtitle
            self.subTitleAlpha = subTitleAlpha
            self.price = price
            self.discountText = discountText
            self.isSelected = isSelected
        }
    }
    
    /// 是否选中
    var isSelected: Bool = false {
        didSet {
            updateSelectionState()
        }
    }
    
    /// 点击回调
    var onTapped: (() -> Void)?
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 主卡片视图
    private lazy var cardView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hexString: "#00D0FF", alpha: 0.1)
        view.layer.cornerRadius = 28
        view.layer.borderWidth = 2
        view.layer.borderColor = UIColor(hexString: "#00D0FF", alpha: 1.0).cgColor
        view.clipsToBounds = true
        return view
    }()
    
    /// 勾选框按钮
    private lazy var checkboxButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(.memItemGetUnsel, for: .normal)
        button.setImage(.memItemGetSel, for: .selected)
        button.addTarget(self, action: #selector(checkboxTapped), for: .touchUpInside)
        return button
    }()
    
    /// 文案容器视图
    private lazy var textContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 标题标签
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        label.textColor = UIColor(hexString: "#090D17", alpha: 1.0)
        return label
    }()
    
    /// 副标题标签
    private lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 11, weight: .regular)
        label.textColor = UIColor(red: 16/255.0, green: 18/255.0, blue: 21/255.0, alpha: 0.4)
        return label
    }()
    
    /// 价格标签
    private lazy var priceLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        label.textColor = UIColor(hexString: "#090D17", alpha: 1.0)
        label.textAlignment = .right
        return label
    }()
    
    private lazy var badgeView: MemberBadgeTierView = {
        let view = MemberBadgeTierView()
        return view
    }()
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupTapGesture()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        addSubview(containerView)
        containerView.addSubview(cardView)
        containerView.addSubview(badgeView)
        
        cardView.addSubview(checkboxButton)
        cardView.addSubview(textContainerView)
        cardView.addSubview(priceLabel)
        
        textContainerView.addSubview(titleLabel)
        textContainerView.addSubview(subtitleLabel)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(56)
        }
        
        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        checkboxButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.size.equalTo(20)
        }
        
        textContainerView.snp.makeConstraints { make in
            make.leading.equalTo(checkboxButton.snp.trailing).offset(8)
            make.centerY.equalToSuperview()
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(6)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        priceLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
        }
        
        badgeView.snp.makeConstraints { make in
            make.trailing.equalTo(cardView.snp.trailing).offset(-16)
            make.centerY.equalTo(cardView.snp.top)
        }
    }
    
    private func setupTapGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(cardTapped))
        cardView.addGestureRecognizer(tapGesture)
    }
    
    @objc private func checkboxTapped(){
        onTapped?()
    }
    
    @objc private func cardTapped() {
        onTapped?()
    }
    
    // MARK: - Private Methods
    
    /// 更新选中状态
    private func updateSelectionState() {
        checkboxButton.isSelected = isSelected
        
        if isSelected {
            cardView.backgroundColor = UIColor(hexString: "#00D0FF", alpha: 0.1)
            cardView.layer.borderColor = UIColor(hexString: "#00D0FF", alpha: 1.0).cgColor
            titleLabel.textColor = UIColor(hexString: "#090D17")
            priceLabel.textColor = UIColor(hexString: "#090D17")
        } else {
            cardView.backgroundColor = UIColor.clear
            cardView.layer.borderColor = UIColor(hexString: "##000000", alpha: 0.2).cgColor
            titleLabel.textColor = UIColor(hexString: "#090D17", alpha: 0.5)
            priceLabel.textColor = UIColor(hexString: "#090D17", alpha: 0.5)
        }
    }
    
    // MARK: - Public Methods
    
    /// 配置档位数据
    /// - Parameter data: 档位数据
    func configure(with data: TierData) {
        titleLabel.text = data.title
        subtitleLabel.text = data.subtitle
        subtitleLabel.alpha = data.subTitleAlpha
        priceLabel.text = data.price
        
        if let discountText = data.discountText {
            badgeView.discountLabel.text = discountText
            badgeView.isHidden = false
        } else {
            badgeView.isHidden = true
        }
        
        if data.subtitle.isEmpty{
            self.subtitleLabel.snp.removeConstraints()
            self.titleLabel.snp.remakeConstraints { make in
                make.leading.trailing.equalToSuperview()
                make.top.equalToSuperview()
                make.bottom.equalToSuperview()
            }
        }else{
            self.titleLabel.snp.remakeConstraints { make in
                make.top.leading.equalToSuperview()
            }
            
            self.subtitleLabel.snp.remakeConstraints { make in
                make.leading.trailing.bottom.equalToSuperview()
                make.top.equalTo(titleLabel.snp.bottom).offset(6)
            }
        }
        
        isSelected = data.isSelected
    }
    
    /// 设置选中状态
    /// - Parameters:
    ///   - selected: 是否选中
    ///   - animated: 是否使用动画
    func setSelected(_ selected: Bool, animated: Bool = false) {
        if animated {
            UIView.animate(withDuration: 0.2) {
                self.isSelected = selected
            }
        } else {
            self.isSelected = selected
        }
    }
}

