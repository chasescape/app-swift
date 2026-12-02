//
//  MemberSubscriptionStyleView.swift
//  ThirdLandscapeMap
//
//  Created by Cursor on 2026/6/10.
//

import UIKit
import SnapKit

/// 新版启动订阅页（Figma 2011:29651），不含假五星评论
class MemberSubscriptionStyleView: MemberBaseStyleView {
    
    private lazy var lifetimeCardView: MemberLifetimeVIPCardView = {
        MemberLifetimeVIPCardView()
    }()
    
    private lazy var featurePanelView: MemberSubscriptionFeaturePanelView = {
        MemberSubscriptionFeaturePanelView()
    }()
    
    override func addViews() {
        super.addViews()
        addSubview(lifetimeCardView)
        addSubview(featurePanelView)
    }
    
    override func addConstraints() {
        super.addConstraints()
        
        lifetimeCardView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.width.equalTo(145)
            make.height.equalTo(179)
            make.bottom.equalTo(membenButton.snp.top).offset(-24)
        }
        
        featurePanelView.snp.makeConstraints { make in
            make.leading.equalTo(lifetimeCardView.snp.trailing).offset(20)
            make.trailing.equalToSuperview().offset(-16)
            make.top.bottom.equalTo(lifetimeCardView)
        }
        
        bottomMaskImageView.snp.remakeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalTo(lifetimeCardView.snp.top).offset(-250)
        }
        
        membenButton.snp.updateConstraints { make in
            make.bottom.equalTo(protocolCheckboxView.snp.top).offset(-12)
        }
        
        protocolCheckboxView.snp.updateConstraints { make in
            make.bottom.equalTo(safeAreaLayoutGuide.snp.bottom).offset(-8)
        }
    }
    
    override func initData() {
        super.initData()
        
        bottomMaskImageView.contentMode = .scaleToFill
        bottomMaskImageView.clipsToBounds = true
        bottomMaskImageView.image = .guideMask
        
        let product = viewModel?.pageConfigModel?.productList?.first
        lifetimeCardView.configure(with: product)
        
        let benefitString = viewModel?.pageConfigModel?.benifitString ?? ""
        if !benefitString.isEmpty {
            featurePanelView.setBenefitString(benefitString)
        }

        protocolCheckboxView.showsAutoRenewalAgreement = false
    }
    
    override func getComdtyId() -> String {
        viewModel?.pageConfigModel?.productList?.first?.serverProductId ?? ""
    }
    
    override func getProductId() -> String {
        viewModel?.pageConfigModel?.productList?.first?.detailInfo?.productId ?? ""
    }
    
    override func startCardPriceAnimation() {
        lifetimeCardView.startPriceAnimation()
    }
}
