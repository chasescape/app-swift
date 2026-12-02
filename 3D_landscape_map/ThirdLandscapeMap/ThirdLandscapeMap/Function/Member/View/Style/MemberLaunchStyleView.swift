//
//  MemberLaunchStyleView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/9/26.
//

import UIKit
import SnapKit

class MemberLaunchStyleView: MemberBaseStyleView {
    
    private lazy var rateListView: MemberReviewListView = {
        let view = MemberReviewListView()
        return view
    }()
    
    private lazy var benifitListView: MemberBenefitListView = {
        let view = MemberBenefitListView()
        view.isAutoScrollingEnabled = true
        return view
    }()

    override func addViews() {
        super.addViews()
        
        self.addSubview(rateListView)
        self.addSubview(benifitListView)
    }
    
    override func addConstraints() {
        super.addConstraints()
        
        rateListView.snp.makeConstraints { make in
            make.bottom.equalTo(self.membenButton.snp.top).offset(-24)
            make.leading.trailing.equalToSuperview()
        }
        
        benifitListView.snp.makeConstraints { make in
            make.bottom.equalTo(self.rateListView.snp.top).offset(-24)
            make.leading.equalToSuperview().offset(12)
            make.height.equalTo(180)
            make.width.equalTo(203)
        }
    }
    
    override func initData() {
        super.initData()
        
        rateListView.configure(reviews: [
            .init(userName: "鹏程万里",
                  imageName: "mem_portrait_1",
                  rating: 5,
                  content: "我喜欢研究山川地形，三维地图很高清很实用！"),
            .init(userName: "君子",
                  imageName: "mem_portrait_2",
                  rating: 5,
                  content: "卫星地图画质相对比较清晰，足不出户可以看到大好河山。"),
            .init(userName: "微笑",
                  imageName: "mem_portrait_3",
                  rating: 5,
                  content: "罗盘指针方向准，信息也全，对研究山水布局有帮助。"),
            .init(userName: "康耀",
                  imageName: "mem_portrait_4",
                  rating: 5,
                  content: "测距离、圈面积功能简单，量个步道、算块野地特方便。"),
            .init(userName: "云淡风轻",
                  imageName: "mem_portrait_5",
                  rating: 5,
                  content: "北斗语音导航提示清楚，作为日常导航软件很合适！"),
            .init(userName: "老贾",
                  imageName: "mem_portrait_6",
                  rating: 5,
                  content: "能看所在位置的方向、海拔和天气，对户外活动太有用了。")
        ])
        
        let beStrs = self.viewModel?.pageConfigModel?.benifitString ?? ""
        benifitListView.isHidden = beStrs.isEmpty
        
        let items = beStrs.split(separator: "\n").map({
            MemberBenefitItem.init(title: String($0), icon: .memBenifitGetSel)
        })
        benifitListView.setDataSource(items)
    }
    
    override func getComdtyId() -> String {
        return self.viewModel?.pageConfigModel?.productList?.first?.serverProductId ?? ""
    }
    
    override func getProductId() -> String {
        return self.viewModel?.pageConfigModel?.productList?.first?.detailInfo?.productId ?? ""
    }
}
