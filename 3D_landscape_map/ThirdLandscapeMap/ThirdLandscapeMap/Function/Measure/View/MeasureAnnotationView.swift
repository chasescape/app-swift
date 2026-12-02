//
//  Annotation.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2025/12/31.
//

import UIKit
import AMapNaviKit
import SnapKit

class MeasureAnnotationView: MAAnnotationView {
    
    // 1. 上方的蓝色矩形块 (112x64)
    private lazy var bubbleView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(red: 0, green: 0.82, blue: 1, alpha: 1) // 蓝色背景
        v.layer.cornerRadius = 16
        return v
    }()
    
    private lazy var latLabel: UILabel = {
        let l = UILabel()
        l.textColor = .white
        l.font = UIFont.systemFont(ofSize: 16, weight: .medium) // 字体可以根据喜好调
        l.textAlignment = .center
        return l
    }()
    
    private lazy var lonLabel: UILabel = {
        let l = UILabel()
        l.textColor = .white
        l.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        l.textAlignment = .center
        return l
    }()
    
    // 2. 下面的蓝色原点
    private lazy var dotIcon: UIImageView = {
        let v = UIImageView()
        v.image = .measureDot//UIImage(named: "measure_dot")
        return v
    }()

    // 构造函数
    override init!(annotation: MAAnnotation!, reuseIdentifier: String!) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        
        // 总高度 = 气泡64 + 间距4 + 圆点16 = 84
        self.bounds = CGRect(x: 0, y: 0, width: 112, height: 84)
        
        // 核心设置：让整个视图的底部中心对准经纬度坐标点
        // 默认中心在中间，我们需要向上偏移一半的高度
        self.centerOffset = CGPoint(x: 0, y: -34)
        
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        addSubview(dotIcon)
        addSubview(bubbleView)
        bubbleView.addSubview(latLabel)
        bubbleView.addSubview(lonLabel)
        
        // 圆点在最底下
        dotIcon.snp.makeConstraints { make in
            make.bottom.centerX.equalToSuperview()
            make.size.equalTo(16)
        }
        
        // 气泡在最上面，宽高按你要求的 112x64
        bubbleView.snp.makeConstraints { make in
            make.top.centerX.equalToSuperview()
            make.width.equalTo(112)
            make.height.equalTo(64)
        }
        
        latLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(12)
            make.leading.trailing.equalToSuperview()
        }
        
        lonLabel.snp.makeConstraints { make in
            make.bottom.equalToSuperview().offset(-12)
            make.leading.trailing.equalToSuperview()
        }
    }
    
    // 关键：当数据变化时更新文字
    override var annotation: MAAnnotation! {
        didSet {
            guard let anno = annotation as? MeasurePointAnnotation else { return }
            let dms = anno.coordinate.toDMS()
            latLabel.text = dms.lat
            lonLabel.text = dms.lon
        }
    }
}
