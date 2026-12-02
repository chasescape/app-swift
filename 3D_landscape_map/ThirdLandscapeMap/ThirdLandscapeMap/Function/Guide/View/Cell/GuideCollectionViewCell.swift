//
//  GuideCollectionViewCell.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/8.
//

import UIKit
import AVFoundation
import SnapKit

class GuideCollectionViewCell: UICollectionViewCell {
    private lazy var videoView = VideoView()

    private lazy var maskImageView: UIImageView = {
        let maskImage = UIImageView()
        maskImage.image = UIImage(named: "guide_mask")
        maskImage.contentMode = .scaleAspectFill
        return maskImage
    }()
    
    private lazy var titleLabel1: UILabel = {
        let title = UILabel()
        title.font = UIFont.systemFont(ofSize: 36, weight: .heavy)
        title.textColor = UIColor(red: 0, green: 0.817, blue: 1, alpha: 1)
        return title
    }()
    
    private lazy var titleLabel2: UILabel = {
        let title = UILabel()
        title.font = UIFont.systemFont(ofSize: 36, weight: .heavy)
        title.textColor = UIColor(red: 0.063, green: 0.071, blue: 0.082, alpha: 1)
        return title
    }()
    
    private lazy var titleView: UIStackView = {
        let v = UIStackView(arrangedSubviews: [titleLabel1, titleLabel2])
        v.axis = .horizontal
        v.spacing = 0
        v.alignment = .center
        v.backgroundColor = .clear
        return v
    }()
    
    private lazy var titleLabel3: UILabel = {
        let title = UILabel()
        title.font = UIFont.systemFont(ofSize: 18, weight: .regular)
        title.textColor = UIColor(red: 0.063, green: 0.071, blue: 0.082, alpha: 0.6)
        return title
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        videoView.stopAndClear()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(videoView)
        contentView.addSubview(maskImageView)
        maskImageView.addSubview(titleView)
        maskImageView.addSubview(titleLabel3)
        
        videoView.snp.makeConstraints{ make in
            make.edges.equalToSuperview()
        }
        
        maskImageView.snp.makeConstraints{ make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(312)
        }
        
        titleView.snp.makeConstraints{ make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(99)
        }
        
        titleLabel3.snp.makeConstraints{ make in
            make.top.equalTo(titleView.snp.bottom).offset(4)
            make.centerX.equalToSuperview()
        }
    }
    
    func configura(model: GuideModel?) {
        if let url = model?.videoUrl {
            videoView.configure(url: url)
            videoView.play()
        }
        self.titleLabel1.text = model?.title1
        self.titleLabel2.text = model?.title2
        self.titleLabel3.text = model?.title3
    }
}
