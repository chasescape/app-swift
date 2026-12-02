//
//  MemberImageActionButton.swift
//  ThirdLandscapeMap
//

import UIKit
import SnapKit

/// 图片主按钮（挽留页/优惠弹窗等），支持扫光 + 呼吸动效
final class MemberImageActionButton: UIView {

    var onTapped: (() -> Void)?

    var isBreathingAnimationEnabled: Bool {
        get { motionEffect.isBreathingEnabled }
        set { motionEffect.isBreathingEnabled = newValue }
    }

    var isShineAnimationEnabled: Bool {
        get { motionEffect.isShineEnabled }
        set { motionEffect.isShineEnabled = newValue }
    }

    private let motionEffect = MemberButtonMotionEffect()

    private lazy var containerView: UIView = {
        let view = UIView()
        view.clipsToBounds = true
        view.isUserInteractionEnabled = true
        return view
    }()

    private lazy var imageView: UIImageView = {
        let view = UIImageView()
        view.contentMode = .scaleAspectFill
        view.isUserInteractionEnabled = false
        return view
    }()

    init(image: UIImage, cornerRadius: CGFloat = 0, contentMode: UIView.ContentMode = .scaleAspectFill) {
        super.init(frame: .zero)
        imageView.image = image
        imageView.contentMode = contentMode
        containerView.layer.cornerRadius = cornerRadius
        setupUI()
        motionEffect.install(on: containerView)
        isBreathingAnimationEnabled = true
        isShineAnimationEnabled = true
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
        motionEffect.handleLayoutSubviews()
    }

    private func setupUI() {
        addSubview(containerView)
        containerView.addSubview(imageView)

        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        containerView.addGestureRecognizer(tap)
    }

    @objc private func handleTap() {
        onTapped?()
    }
}
