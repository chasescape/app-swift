//
//  MemberReceiveButton.swift
//  ThirdLandscapeMap
//
//  Created by Auto on 1/9/26.
//

import UIKit
import SnapKit

/// 会员领取按钮组件
/// 根据 Figma 设计实现，支持呼吸 + 扫光动画
class MemberReceiveButton: UIView {

    private lazy var containerView: UIView = {
        let view = UIView()
        view.layer.insertSublayer(gradientLayer, at: 0)
        view.layer.cornerRadius = 28
        view.clipsToBounds = true
        view.isUserInteractionEnabled = true
        return view
    }()

    private lazy var gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor(hexString: "#FFAA3B").cgColor,
            UIColor(hexString: "#FF4B3E").cgColor
        ]
        layer.startPoint = CGPoint(x: 0.0, y: 0.5)
        layer.endPoint = CGPoint(x: 1.0, y: 0.5)
        layer.cornerRadius = 28
        return layer
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "立即领取"
        label.font = UIFont(name: "PingFang SC", size: 18) ?? UIFont.systemFont(ofSize: 18, weight: .medium)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()

    private let motionEffect = MemberButtonMotionEffect()

    var isBreathingAnimationEnabled: Bool {
        get { motionEffect.isBreathingEnabled }
        set { motionEffect.isBreathingEnabled = newValue }
    }

    var isShineAnimationEnabled: Bool {
        get { motionEffect.isShineEnabled }
        set { motionEffect.isShineEnabled = newValue }
    }

    var onTapped: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupActions()
        motionEffect.install(on: containerView, foregroundViews: [titleLabel])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        motionEffect.stopAnimations()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        motionEffect.handleDidMoveToWindow(in: window)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = containerView.bounds
        motionEffect.handleLayoutSubviews()
    }

    private func setupUI() {
        addSubview(containerView)
        containerView.addSubview(titleLabel)

        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(276)
            make.height.equalTo(56)
        }

        titleLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }

    private func setupActions() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(buttonTapped))
        containerView.addGestureRecognizer(tapGesture)
    }

    @objc private func buttonTapped() {
        onTapped?()
    }

    func setTitle(_ title: String) {
        titleLabel.text = title
    }

    func setGradientColors(startColor: UIColor, endColor: UIColor) {
        gradientLayer.colors = [startColor.cgColor, endColor.cgColor]
    }

    func setBreathingAnimationEnabled(_ enabled: Bool) {
        isBreathingAnimationEnabled = enabled
    }

    func setShineAnimationEnabled(_ enabled: Bool) {
        isShineAnimationEnabled = enabled
    }
}
