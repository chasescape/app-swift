//
//  MemberButtonMotionEffect.swift
//  ThirdLandscapeMap
//

import UIKit

/// 会员主按钮扫光 + 呼吸动效，可挂载任意按钮容器
final class MemberButtonMotionEffect {

    private weak var containerView: UIView?
    private var foregroundViews: [UIView] = []

    var isBreathingEnabled = false {
        didSet { updateBreathing() }
    }

    var isShineEnabled = false {
        didSet { updateShine() }
    }

    private var breathingAnimation: CAAnimationGroup?
    private var isShineAnimating = false
    private var pendingShineStart = false

    private lazy var shineOverlayView: UIView = {
        let view = UIView()
        view.isUserInteractionEnabled = false
        view.backgroundColor = .clear
        view.isHidden = true
        view.layer.addSublayer(shineGradientLayer)
        return view
    }()

    private let shineGradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor.white.withAlphaComponent(0).cgColor,
            UIColor.white.withAlphaComponent(0.06).cgColor,
            UIColor.white.withAlphaComponent(0.22).cgColor,
            UIColor.white.withAlphaComponent(0.38).cgColor,
            UIColor.white.withAlphaComponent(0.22).cgColor,
            UIColor.white.withAlphaComponent(0.06).cgColor,
            UIColor.white.withAlphaComponent(0).cgColor
        ]
        layer.locations = [0.0, 0.15, 0.32, 0.5, 0.68, 0.85, 1.0]
        layer.startPoint = CGPoint(x: 0, y: 0.5)
        layer.endPoint = CGPoint(x: 1, y: 0.5)
        return layer
    }()

    private let shineSkewAngle: CGFloat = 25 * .pi / 180

    private var shineRotationTransform: CGAffineTransform {
        CGAffineTransform(rotationAngle: shineSkewAngle)
    }

    func install(on containerView: UIView, foregroundViews: [UIView] = []) {
        self.containerView = containerView
        self.foregroundViews = foregroundViews

        guard shineOverlayView.superview == nil else { return }
        containerView.addSubview(shineOverlayView)
        bringForegroundViewsToFront()
    }

    func handleDidMoveToWindow(in window: UIWindow?) {
        guard window != nil else { return }
        updateBreathing()
        updateShine()
    }

    func handleLayoutSubviews() {
        guard isShineEnabled else { return }

        if isShineAnimating {
            let bounds = containerView?.bounds ?? .zero
            if bounds.height > 0 {
                let stripeHeight = shineStripeHeight(for: bounds.height)
                shineOverlayView.bounds.size.height = stripeHeight
                shineOverlayView.center.y = bounds.midY
                shineGradientLayer.frame = shineOverlayView.bounds.insetBy(dx: -2, dy: -4)
            }
        } else {
            layoutShineOverlay(resetTransform: true)
        }

        if pendingShineStart, (containerView?.bounds.width ?? 0) > 0 {
            startShineAnimationIfNeeded()
        }
    }

    func stopAnimations() {
        stopBreathingAnimation()
        stopShineAnimation()
    }

    private func updateBreathing() {
        if isBreathingEnabled {
            startBreathingAnimation()
            startShineAnimationIfNeeded()
        } else {
            stopBreathingAnimation()
            stopShineAnimation()
        }
    }

    private func updateShine() {
        if isShineEnabled, isBreathingEnabled {
            startShineAnimationIfNeeded()
        } else {
            stopShineAnimation()
        }
    }

    private func startBreathingAnimation() {
        guard let containerView else { return }
        stopBreathingAnimation()

        let scaleAnimation = CAKeyframeAnimation(keyPath: "transform.scale")
        scaleAnimation.values = [1.0, 1.08, 1.0]
        scaleAnimation.keyTimes = [0.0, 0.5, 1.0]
        scaleAnimation.duration = 0.8
        scaleAnimation.repeatCount = .greatestFiniteMagnitude
        scaleAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        let opacityAnimation = CAKeyframeAnimation(keyPath: "opacity")
        opacityAnimation.values = [1.0, 0.9, 1.0]
        opacityAnimation.keyTimes = [0.0, 0.5, 1.0]
        opacityAnimation.duration = 0.8
        opacityAnimation.repeatCount = .greatestFiniteMagnitude
        opacityAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        let animationGroup = CAAnimationGroup()
        animationGroup.animations = [scaleAnimation, opacityAnimation]
        animationGroup.duration = 2.0
        animationGroup.repeatCount = .greatestFiniteMagnitude
        animationGroup.autoreverses = true

        containerView.layer.add(animationGroup, forKey: "breathingAnimation")
        breathingAnimation = animationGroup
    }

    private func stopBreathingAnimation() {
        containerView?.layer.removeAnimation(forKey: "breathingAnimation")
        breathingAnimation = nil
        containerView?.layer.transform = CATransform3DIdentity
        containerView?.layer.opacity = 1.0
    }

    private func shineStripeWidth(for containerWidth: CGFloat) -> CGFloat {
        min(72, max(36, containerWidth * 0.18))
    }

    private func shineStripeHeight(for containerHeight: CGFloat) -> CGFloat {
        containerHeight * 3.2
    }

    private func layoutShineOverlay(resetTransform: Bool) {
        guard let containerView else { return }
        let bounds = containerView.bounds
        guard bounds.width > 0, bounds.height > 0 else { return }

        let stripeWidth = shineStripeWidth(for: bounds.width)
        let stripeHeight = shineStripeHeight(for: bounds.height)
        shineOverlayView.bounds = CGRect(x: 0, y: 0, width: stripeWidth, height: stripeHeight)
        shineOverlayView.center = CGPoint(x: -stripeWidth * 0.5, y: bounds.midY)
        shineGradientLayer.frame = shineOverlayView.bounds.insetBy(dx: -2, dy: -4)

        if resetTransform {
            shineOverlayView.transform = shineRotationTransform
            shineOverlayView.layer.removeAllAnimations()
        }
    }

    private func startShineAnimationIfNeeded() {
        guard isShineEnabled, isBreathingEnabled, !UIAccessibility.isReduceMotionEnabled else { return }
        guard let containerView else { return }

        guard containerView.bounds.width > 0 else {
            pendingShineStart = true
            return
        }

        pendingShineStart = false
        stopShineAnimation()
        layoutShineOverlay(resetTransform: true)
        shineOverlayView.isHidden = false
        bringForegroundViewsToFront()
        isShineAnimating = true
        runShineSweepLoop()
    }

    private func runShineSweepLoop() {
        guard isShineAnimating, isShineEnabled, let containerView else { return }

        let bounds = containerView.bounds
        guard bounds.width > 0 else { return }

        let stripeWidth = shineOverlayViewWidth()
        let startCenter = CGPoint(x: -stripeWidth * 0.5, y: bounds.midY)
        let endCenter = CGPoint(x: bounds.width + stripeWidth * 0.5, y: bounds.midY)

        shineOverlayView.transform = shineRotationTransform
        shineOverlayView.center = startCenter

        UIView.animate(
            withDuration: 1.15,
            delay: 0,
            options: [.curveEaseInOut, .beginFromCurrentState]
        ) { [weak self] in
            self?.shineOverlayView.center = endCenter
        } completion: { [weak self] finished in
            guard let self, finished, self.isShineAnimating, self.isShineEnabled else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) { [weak self] in
                self?.runShineSweepLoop()
            }
        }
    }

    private func shineOverlayViewWidth() -> CGFloat {
        if shineOverlayView.bounds.width > 0 { return shineOverlayView.bounds.width }
        return shineStripeWidth(for: containerView?.bounds.width ?? 0)
    }

    private func stopShineAnimation() {
        isShineAnimating = false
        pendingShineStart = false
        shineOverlayView.layer.removeAllAnimations()
        shineOverlayView.transform = .identity
        shineOverlayView.isHidden = true
    }

    private func bringForegroundViewsToFront() {
        guard let containerView else { return }
        foregroundViews.forEach { containerView.bringSubviewToFront($0) }
    }
}
