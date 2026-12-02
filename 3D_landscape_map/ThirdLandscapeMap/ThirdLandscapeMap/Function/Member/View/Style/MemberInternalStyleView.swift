//
//  MemberInternalStyleView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/9/26.
//

import UIKit
import SnapKit

class MemberInternalStyleView: MemberBaseStyleView {

    private lazy var firstMemberCard: MemberTierCardView = {
        let view = MemberTierCardView()
        view.onTapped = { [weak self] in
            self?.firstMemberCard.isSelected = true
            self?.secondMemberCard.isSelected = false
        }
        return view
    }()
    
    private lazy var secondMemberCard: MemberTierCardView = {
        let view = MemberTierCardView()
        view.onTapped = { [weak self] in
            self?.firstMemberCard.isSelected = false
            self?.secondMemberCard.isSelected = true
        }
        return view
    }()
    
    private lazy var textSelView: MemberSellingPointView = {
        let view = MemberSellingPointView()
        return view
    }()
    
    override func addViews() {
        super.addViews()
        self.addSubview(secondMemberCard)
        self.addSubview(firstMemberCard)
        self.addSubview(textSelView)
    }
    
    override func addConstraints() {
        super.addConstraints()
        
        self.secondMemberCard.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(12)
            make.bottom.equalTo(self.membenButton.snp.top).offset(-20)
        }
        
        self.firstMemberCard.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(12)
            make.bottom.equalTo(self.secondMemberCard.snp.top).offset(-12)
        }
        
        self.textSelView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(self.firstMemberCard.snp.top).offset(-28)
        }
    }
    
    override func initData() {
        super.initData()
        
        // 设置数据源
        let items = [
            MemberSellingPointItem(title: "高清三维山水地图"),
            MemberSellingPointItem(title: "GPS海拔测亩多工具"),
            MemberSellingPointItem(title: "等高线海拔多工具"),
            MemberSellingPointItem(title: "北斗实况精准导航")
        ]
        textSelView.setDataSource(items)

        // 可选：自定义标题
        textSelView.setTitle("体验全部功能")
        
        var firstDefaultSelected = self.viewModel?.pageConfigModel?.productList?.first?.defaultSelected ?? false
        let firstTitle = self.viewModel?.pageConfigModel?.productList?.first?.remarkName ?? ""
        let firstSubTitle = self.viewModel?.pageConfigModel?.productList?.first?.extraDescription ?? ""
        let firstSubAlpha = self.viewModel?.pageConfigModel?.productList?.first?.extraDescriptionAlpha ?? 1.0
        let firstPrice = self.viewModel?.pageConfigModel?.productList?.first?.discountDescription ?? ""
        let discountText = self.viewModel?.pageConfigModel?.productList?.first?.topTag ?? ""
        
        let secDefaultSelected = self.viewModel?.pageConfigModel?.productList?.last?.defaultSelected ?? false
        let secTitle = self.viewModel?.pageConfigModel?.productList?.last?.remarkName ?? ""
        let secSubTitle = self.viewModel?.pageConfigModel?.productList?.last?.extraDescription ?? ""
        let secSubAlpha = self.viewModel?.pageConfigModel?.productList?.last?.extraDescriptionAlpha ?? 1.0
        let secPrice = self.viewModel?.pageConfigModel?.productList?.last?.discountDescription ?? ""
        let secDiscountText = self.viewModel?.pageConfigModel?.productList?.last?.topTag ?? ""
        
        //默认选中第一个
        if !secDefaultSelected{
            firstDefaultSelected = true
        }else{
            firstDefaultSelected = false
        }
        
        self.firstMemberCard.configure(with:
                .init(title: firstTitle,
                      subtitle: firstSubTitle,
                      subTitleAlpha: firstSubAlpha,
                      price: firstPrice,
                      discountText: discountText,
                      isSelected: firstDefaultSelected)
        )
        
        self.secondMemberCard.configure(with:
                .init(title: secTitle,
                      subtitle: secSubTitle,
                      subTitleAlpha: secSubAlpha,
                      price: secPrice,
                      discountText: secDiscountText,
                      isSelected: secDefaultSelected)
        )
    }
    
    override func getComdtyId() -> String {
        if self.firstMemberCard.isSelected{
            return self.viewModel?.pageConfigModel?.productList?.first?.serverProductId ?? ""
        }
        return self.viewModel?.pageConfigModel?.productList?.last?.serverProductId ?? ""
    }
    
    override func getProductId() -> String {
        if self.firstMemberCard.isSelected{
            return self.viewModel?.pageConfigModel?.productList?.first?.detailInfo?.productId ?? ""
        }
        return self.viewModel?.pageConfigModel?.productList?.last?.detailInfo?.productId ?? ""
    }
}
