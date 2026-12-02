//
//  NavSearchEmptyView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/31/25.
//

import UIKit
import SnapKit

class NavSearchEmptyView: UIView {
    
    private lazy var imageView: UIImageView = {
        let view = UIImageView(image: .navSearchEmpty)
        return view
    }()
    
    private lazy var descriptionLabel: UILabel = {
        let label = UILabel()
        label.text = "最近无搜索\n搜一个想去的地方看看"
        label.textColor = UIColor(hexString: "#090D17", alpha: 0.6)
        label.font = .systemFont(ofSize: 16, weight: .regular)
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        initUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    private func initUI() {
        addSubview(imageView)
        addSubview(descriptionLabel)
        
        imageView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
        }
        
        descriptionLabel.snp.makeConstraints { make in
            make.top.equalTo(imageView.snp.bottom).offset(8)
            make.bottom.equalToSuperview()
        }
    }

}
