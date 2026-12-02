//
//  MemberContinueButton.swift
//  ThirdLandscapeMap
//
//  Created by Auto on 1/9/26.
//

import UIKit
import SnapKit

/// 会员继续按钮组件
/// 根据 Figma 设计实现，支持呼吸 + 扫光动画
class MemberContinueButton: UIView {

    private lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hexString: "#2AE9FF")
        view.layer.cornerRadius = 28
        view.clipsToBounds = true
        view.isUserInteractionEnabled = true
        return view
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "继续"
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.textColor = UIColor(hexString: "#090D17")
        label.textAlignment = .center
        return label
    }()

    private lazy var iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .memEnter
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = UIColor(hexString: "#090D17")
        return imageView
    }()

    private let motionEffect = MemberButtonMotionEffect()
    private var gradientLayer: CAGradientLayer?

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
        motionEffect.install(on: containerView, foregroundViews: [titleLabel, iconImageView])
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
        gradientLayer?.frame = containerView.bounds
        motionEffect.handleLayoutSubviews()
    }

    private func setupUI() {
        addSubview(containerView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(iconImageView)

        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(56)
        }

        titleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview().offset(-6)
            make.centerY.equalToSuperview()
        }

        iconImageView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-19)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(18)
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

    func setIcon(_ image: UIImage?) {
        iconImageView.image = image
    }

    func setBackgroundColor(_ color: UIColor) {
        containerView.backgroundColor = color
    }

    func setTitleTextColor(_ color: UIColor) {
        titleLabel.textColor = color
    }

    func applyGradientBackground(colors: [UIColor], borderColor: UIColor? = nil) {
        gradientLayer?.removeFromSuperlayer()
        let gl = CAGradientLayer()
        gl.colors = colors.map { $0.cgColor }
        gl.startPoint = CGPoint(x: 0, y: 0.5)
        gl.endPoint = CGPoint(x: 1, y: 0.5)
        gl.cornerRadius = 28
        gl.frame = containerView.bounds
        containerView.backgroundColor = .clear
        containerView.layer.insertSublayer(gl, at: 0)
        gradientLayer = gl

        if let borderColor {
            containerView.layer.borderColor = borderColor.cgColor
            containerView.layer.borderWidth = 1
        }
    }

    func setBreathingAnimationEnabled(_ enabled: Bool) {
        isBreathingAnimationEnabled = enabled
    }

    func setShineAnimationEnabled(_ enabled: Bool) {
        isShineAnimationEnabled = enabled
    }
}
