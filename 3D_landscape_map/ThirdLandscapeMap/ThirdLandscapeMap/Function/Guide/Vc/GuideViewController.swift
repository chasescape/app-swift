//
//  GuideViewController.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/8.
//

import UIKit
import SnapKit

class GuideViewController: UIViewController {
    
    var onTapLastPage: (() -> Void)?
    
    static let guideVideoUrls = [
        Bundle.main.path(forResource: "guide1", ofType: "mp4") ?? "",
        Bundle.main.path(forResource: "guide2", ofType: "mp4") ?? "",
        Bundle.main.path(forResource: "guide3", ofType: "mp4") ?? ""
    ]
    
    let guideData: [GuideModel] = [
        GuideModel(title1: "三维", title2: "山水地图", title3: "直观查看山脉走势布局", videoUrl: URL(fileURLWithPath: guideVideoUrls[0])),
        GuideModel(title1: "超高清", title2: "3D地形", title3: "家乡地图一目了然", videoUrl: URL(fileURLWithPath: guideVideoUrls[1])),
        GuideModel(title1: "超高", title2: "倍数放大", title3: "乡间街道也能看清", videoUrl: URL(fileURLWithPath: guideVideoUrls[2])),
    ]
    
    private lazy var collectionView: UICollectionView = {
        let layer = UICollectionViewFlowLayout()
        layer.scrollDirection = .horizontal
        layer.minimumLineSpacing  = 0
        layer.minimumInteritemSpacing = 0
        layer.itemSize = CGSize(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layer)
        cv.dataSource = self
        //cv.delegate = self
        cv.backgroundColor = .clear
        cv.isPagingEnabled = true
        cv.isScrollEnabled = false
        cv.showsHorizontalScrollIndicator = false
        cv.contentInsetAdjustmentBehavior = .never 
        cv.register(GuideCollectionViewCell.self, forCellWithReuseIdentifier: "GuideCollectionViewCell")
        return cv
    }()
    
    private lazy var memberContinueButton = MemberContinueButton()

    private var currPage = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupUI()
        memberContinueButton.isBreathingAnimationEnabled = true
        memberContinueButton.isShineAnimationEnabled = true
        setupTap()
        
        AnalyticsManager.track { builder in
            builder.withActivityTitle(/*启动流程*/"hAI7UpMnqRP9dPiOmizoZw==".dm_decrypt())
            builder.withActivityStatus(/*引导页1展示*/"L0kgbXFfDktC/WPP8PJM0+eUcxkYVV1y24xgpUp8KkM=".dm_decrypt())
        }
        // Do any additional setup after loading the view.
    }
    
    private func setupUI() {
        view.addSubview(collectionView)
        view.addSubview(memberContinueButton)
        
        collectionView.snp.makeConstraints{ make in
            make.edges.equalToSuperview()
        }
        
        memberContinueButton.snp.makeConstraints{ make in
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-20)
        }
    }
    
    private func setupTap() {
        memberContinueButton.onTapped = { [weak self] in
            guard let self = self else { return }
            
            let nextIndex = currPage + 1
            
            AnalyticsManager.track { builder in
                let s2: String = "引导页\(nextIndex + 1)展示"
                builder.withActivityTitle(/*启动流程*/"hAI7UpMnqRP9dPiOmizoZw==".dm_decrypt())
                builder.withActivityStatus(s2)
            }
            
            AnalyticsManager.track { builder in
                let s1: String = "引导页\(self.currPage + 1)点击"
                builder.withActivityTitle(/*启动流程*/"hAI7UpMnqRP9dPiOmizoZw==".dm_decrypt())
                builder.withActivityStatus(s1)
            }
            
            self.currPage += 1
            
            if nextIndex < self.guideData.count {
                self.collectionView.scrollToItem(at: IndexPath(item: nextIndex, section: 0), at: .centeredHorizontally, animated: true)
            } else {
                self.onTapLastPage?()
            }
        }
    }
}

extension GuideViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        guideData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "GuideCollectionViewCell", for: indexPath) as! GuideCollectionViewCell
        let model = guideData[indexPath.item]
        cell.configura(model: model)
        return cell
    }
    
    
}
