//
//  HomePromoBannerView.swift
//  ThirdLandscapeMap
//
//  Created by Cursor on 2026/6/11.
//

import UIKit
import SnapKit

/// 首页底部优惠 Banner（Figma 2011:29433）
class HomePromoBannerView: UIView {
    
    private static let claimButtonHeight: CGFloat = 34
    
    struct BannerContent {
        let title: String
        let subtitle: String
    }
    
    var onClaimTapped: (() -> Void)?
    var onCloseTapped: (() -> Void)?
    
    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(.homeLayerClose2, for: .normal)
        button.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor(hexString: "#F7E8B1").cgColor,
            UIColor(hexString: "#FBE7C9").cgColor
        ]
        layer.startPoint = CGPoint(x: 0, y: 0.5)
        layer.endPoint = CGPoint(x: 1, y: 0.5)
        layer.cornerRadius = 16
        return layer
    }()
    
    private lazy var containerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        return view
    }()
    
    private lazy var giftImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .homeGift
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        label.textColor = UIColor(hexString: "#60081F")
        return label
    }()
    
    private lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 11, weight: .medium)
        label.textColor = UIColor(hexString: "#8B440C")
        return label
    }()
    
    private lazy var claimButton: MemberImageActionButton = {
        let button = MemberImageActionButton(
            image: .homeGetBtn,
            cornerRadius: Self.claimButtonHeight / 2,
            contentMode: .scaleAspectFit
        )
        button.onTapped = { [weak self] in
            self?.claimTapped()
        }
        return button
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = false
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = containerView.bounds
    }
    
    private func setupUI() {
        addSubview(containerView)
        addSubview(closeButton)
        containerView.layer.insertSublayer(gradientLayer, at: 0)
        containerView.addSubview(giftImageView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(subtitleLabel)
        containerView.addSubview(claimButton)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(77)
        }
        
        closeButton.snp.makeConstraints { make in
            make.trailing.equalTo(containerView.snp.trailing).offset(0)
            make.top.equalTo(containerView.snp.top).offset(-6)
            make.size.equalTo(20)
        }
        
        giftImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(2)
            make.centerY.equalToSuperview()
            make.width.equalTo(90)
            make.height.equalTo(77)
        }
        
        claimButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-17)
            make.centerY.equalToSuperview().offset(2)
            make.width.equalTo(98)
            make.height.equalTo(Self.claimButtonHeight)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(giftImageView.snp.trailing).offset(0)
            make.trailing.lessThanOrEqualTo(claimButton.snp.leading).offset(-8)
            make.top.equalToSuperview().offset(21)
        }
        
        subtitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(titleLabel)
            make.trailing.lessThanOrEqualTo(claimButton.snp.leading).offset(-8)
            make.top.equalTo(titleLabel.snp.bottom).offset(6)
        }
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(claimTapped))
        containerView.addGestureRecognizer(tapGesture)
        containerView.bringSubviewToFront(claimButton)
        bringSubviewToFront(closeButton)
    }
    
    func configure(content: BannerContent) {
        titleLabel.text = content.title
        subtitleLabel.text = content.subtitle
    }
    
    @objc private func claimTapped() {
        onClaimTapped?()
    }
    
    @objc private func closeTapped() {
        onCloseTapped?()
    }
}
