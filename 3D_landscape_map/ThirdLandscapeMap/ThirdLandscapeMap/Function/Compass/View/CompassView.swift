//
//  CompassView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/6/26.
//

import UIKit
import VisualEffectView
import SnapKit

class CompassView: UIView {
    
    private lazy var containerView: UIView = {
        let view = UIView()
        return view
    }()
    
    private lazy var visualEffectView: VisualEffectView = {
        let view = VisualEffectView()
        view.colorTint = UIColor.white
        view.colorTintAlpha = 0.2
        view.blurRadius = 10
        view.scale = 1.0
        return view
    }()
    
    private lazy var bgImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .compassTextBg
        return imageView
    }()
    
    private lazy var tableImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .compassTable
        return imageView
    }()
    
    private lazy var textImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .compassText
        return imageView
    }()
    
    private lazy var compassImageview: UIImageView = {
        let view = UIImageView()
        view.image = .compassCompass
        return view
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        initUI()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        visualEffectView.layer.cornerRadius = (self.bounds.width + 10)/2
        visualEffectView.clipsToBounds = true
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func initUI(){
        addSubview(containerView)
        containerView.addSubview(visualEffectView)
        containerView.addSubview(bgImageView)
        containerView.addSubview(tableImageView)
        containerView.addSubview(textImageView)
        containerView.addSubview(compassImageview)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        visualEffectView.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().offset(-5)
            make.trailing.bottom.equalToSuperview().offset(5)
        }
        
        bgImageView.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().offset(-5)
            make.trailing.bottom.equalToSuperview().offset(5)
        }
        
        tableImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        textImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        compassImageview.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }
    
    func setBgAlpha(_ alpha: CGFloat) {
        bgImageView.alpha = alpha
    }
    
    /// 设置指南针旋转角度
    /// - Parameter angle: 旋转角度（度，0-360）
    func setCompassRotation(angle: CGFloat) {
        // 将角度转换为弧度，并取负值（因为指南针需要反向旋转）
        let radians = -angle * .pi / 180.0
        UIView.animate(withDuration: 0.3, delay: 0, options: [.curveEaseInOut], animations: {
            self.bgImageView.transform = CGAffineTransform(rotationAngle: radians)
            self.textImageView.transform = CGAffineTransform(rotationAngle: radians)
            self.tableImageView.transform = CGAffineTransform(rotationAngle: radians)
            self.compassImageview.transform = CGAffineTransform(rotationAngle: radians)
        })
    }
}
