//
//  DirectionIndicatorView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/7/26.
//

import UIKit
import SnapKit

/// 方向标组件
/// 根据 Figma 设计实现，包含四个方向的图标（上、下、左、右）
class DirectionIndicatorView: UIView {
    
    // MARK: - Properties
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 上方方向图标
    private lazy var topDirectionView: UIButton = {
        var configuration = UIButton.Configuration.plain()
        configuration.imagePadding = 20
        let btn = UIButton(configuration: configuration)
        btn.setImage(.homeUp, for: .normal)
        btn.addTarget(self, action: #selector(upAction), for: .touchUpInside)
        return btn
    }()
    
    /// 下方方向图标
    private lazy var bottomDirectionView: UIButton = {
        var configuration = UIButton.Configuration.plain()
        configuration.imagePadding = 20
        let btn = UIButton(configuration: configuration)
        btn.setImage(.homeDowm, for: .normal)
        btn.addTarget(self, action: #selector(downAction), for: .touchUpInside)
        return btn
    }()
    
    /// 左侧方向图标
    private lazy var leftDirectionView: UIButton = {
        var configuration = UIButton.Configuration.plain()
        configuration.imagePadding = 20
        let btn = UIButton(configuration: configuration)
        btn.setImage(.homeLeft, for: .normal)
        btn.addTarget(self, action: #selector(leftAction), for: .touchUpInside)
        return btn
    }()
    
    /// 右侧方向图标
    private lazy var rightDirectionView: UIButton = {
        var configuration = UIButton.Configuration.plain()
        configuration.imagePadding = 20
        let btn = UIButton(configuration: configuration)
        btn.setImage(.homeRight, for: .normal)
        btn.addTarget(self, action: #selector(rightAction), for: .touchUpInside)
        return btn
    }()
    
    private lazy var centerImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = .homePlus
        return imageView
    }()
    
    var onUpAction: (() -> Void)?
    var onDownAction: (() -> Void)?
    var onLeftAction: (() -> Void)?
    var onRightAction: (() -> Void)?
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let view = super.hitTest(point, with: event)
        if view == self.containerView {
            return nil
        }
        return view
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        addSubview(containerView)
        containerView.addSubview(topDirectionView)
        containerView.addSubview(bottomDirectionView)
        containerView.addSubview(leftDirectionView)
        containerView.addSubview(rightDirectionView)
        containerView.addSubview(centerImageView)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.size.equalTo(CGSize(width: 160, height: 160))
        }
        
        // 上方方向图标（顶部居中）
        topDirectionView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.centerX.equalToSuperview()
            make.size.equalTo(40)
        }
        
        // 下方方向图标（底部居中）
        bottomDirectionView.snp.makeConstraints { make in
            make.bottom.equalToSuperview()
            make.centerX.equalToSuperview()
            make.size.equalTo(40)
        }
        
        // 左侧方向图标（左侧居中）
        leftDirectionView.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.centerY.equalToSuperview()
            make.size.equalTo(40)
        }
        
        // 右侧方向图标（右侧居中）
        rightDirectionView.snp.makeConstraints { make in
            make.trailing.equalToSuperview()
            make.centerY.equalToSuperview()
            make.size.equalTo(40)
        }
        
        centerImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(18)
        }
    }
    
    @objc private func upAction() {
        onUpAction?()
    }
    
    @objc private func downAction() {
        onDownAction?()
    }
    
    @objc private func leftAction() {
        onLeftAction?()
    }
    
    @objc private func rightAction() {
        onRightAction?()
    }
}

