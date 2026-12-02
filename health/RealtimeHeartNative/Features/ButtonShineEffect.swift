import SnapKit
import UIKit

/// 主按钮扫光（移植自桌面 `3D_landscape_map` / `MemberButtonMotionEffect`）
final class ButtonShineEffect {
    private weak var containerView: UIView?
    private var foregroundViews: [UIView] = []

    var isEnabled = false {
        didSet { updateShine() }
    }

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
        containerView.clipsToBounds = true
        containerView.addSubview(shineOverlayView)
        bringForegroundViewsToFront()
    }

    func handleDidMoveToWindow(in window: UIWindow?) {
        guard window != nil else { return }
        updateShine()
    }

    func handleLayoutSubviews() {
        guard isEnabled else { return }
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

    func stop() {
        stopShineAnimation()
    }

    private func updateShine() {
        if isEnabled {
            startShineAnimationIfNeeded()
        } else {
            stopShineAnimation()
        }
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
        guard isEnabled, !UIAccessibility.isReduceMotionEnabled else { return }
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
        guard isShineAnimating, isEnabled, let containerView else { return }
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
            guard let self, finished, self.isShineAnimating, self.isEnabled else { return }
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

/// 主按钮呼吸（参考桌面 `3D_landscape_map` / `MemberContinueButton`）
final class ButtonBreathingEffect {
    private static let animationKey = "hg.continueButton.breathing"

    private weak var targetView: UIView?

    var isEnabled = false {
        didSet { update() }
    }

    func install(on view: UIView) {
        targetView = view
    }

    func handleDidMoveToWindow(in window: UIWindow?) {
        if window != nil {
            update()
        } else {
            stop()
        }
    }

    func handleLayoutIfNeeded() {
        guard isEnabled else { return }
        startIfNeeded()
    }

    func stop() {
        guard let view = targetView else { return }
        view.layer.removeAnimation(forKey: Self.animationKey)
        view.layer.transform = CATransform3DIdentity
        view.layer.opacity = 1
    }

    private func update() {
        if isEnabled {
            startIfNeeded()
        } else {
            stop()
        }
    }

    private func startIfNeeded() {
        guard isEnabled, !UIAccessibility.isReduceMotionEnabled, let view = targetView else { return }
        guard view.bounds.width > 0, view.bounds.height > 0 else { return }
        if view.layer.animation(forKey: Self.animationKey) != nil { return }

        stop()

        let scaleAnimation = CAKeyframeAnimation(keyPath: "transform.scale")
        // 静态按钮已经按设计稿保留 16pt 横向边距；呼吸只向内收缩，
        // 确保动画最宽状态仍为原始尺寸，不会越过页面安全间距。
        scaleAnimation.values = [1.0, 0.94, 1.0]
        scaleAnimation.keyTimes = [0.0, 0.5, 1.0]
        scaleAnimation.duration = 0.8
        scaleAnimation.timingFunctions = [
            CAMediaTimingFunction(name: .easeInEaseOut),
            CAMediaTimingFunction(name: .easeInEaseOut),
        ]

        let opacityAnimation = CAKeyframeAnimation(keyPath: "opacity")
        opacityAnimation.values = [1.0, 0.9, 1.0]
        opacityAnimation.keyTimes = [0.0, 0.5, 1.0]
        opacityAnimation.duration = 0.8
        opacityAnimation.timingFunctions = [
            CAMediaTimingFunction(name: .easeInEaseOut),
            CAMediaTimingFunction(name: .easeInEaseOut),
        ]

        let group = CAAnimationGroup()
        group.animations = [scaleAnimation, opacityAnimation]
        group.duration = 0.8
        group.repeatCount = .greatestFiniteMagnitude
        group.isRemovedOnCompletion = false

        view.layer.add(group, forKey: Self.animationKey)
    }
}

/// 健康首页等主色胶囊按钮：样式同 `PrimaryButton`，带扫光
final class PrimaryShineButton: UIButton {
    private let motion = ButtonShineEffect()
    private let breathing = ButtonBreathingEffect()
    private let enablesBreathing: Bool

    init(title: String, enablesBreathing: Bool = false) {
        self.enablesBreathing = enablesBreathing
        super.init(frame: .zero)
        configuration = .filled()
        configuration?.title = title
        configuration?.baseBackgroundColor = AppColor.primary
        configuration?.baseForegroundColor = .white
        configuration?.cornerStyle = .capsule
        titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        clipsToBounds = true
        motion.install(on: self)
        motion.isEnabled = true
        breathing.install(on: self)
        breathing.isEnabled = enablesBreathing
    }

    required init?(coder: NSCoder) { nil }

    deinit {
        motion.stop()
        breathing.stop()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        motion.handleDidMoveToWindow(in: window)
        if enablesBreathing {
            breathing.handleDidMoveToWindow(in: window)
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        motion.handleLayoutSubviews()
        if enablesBreathing {
            breathing.handleLayoutIfNeeded()
        }
        if let titleLabel { bringSubviewToFront(titleLabel) }
        if let imageView { bringSubviewToFront(imageView) }
    }
}

/// 引导页 / 订阅页「继续」、协议半弹窗「同意」共用尺寸（与 `SubscriptionViewController` 一致）
enum ShineContinueButtonLayout {
    static let height: CGFloat = 48
    static let horizontalInset: CGFloat = 16
}

/// 订阅/协议等「继续」：扫光 + 呼吸；引导页可关呼吸（`enablesBreathing: false`）
final class ShineContinueButton: UIControl {
    private let titleLabel = UILabel()
    private let motion = ButtonShineEffect()
    private let breathing = ButtonBreathingEffect()
    private let enablesBreathing: Bool

    var title: String = "继续" {
        didSet { titleLabel.text = title }
    }

    init(enablesBreathing: Bool = true) {
        self.enablesBreathing = enablesBreathing
        super.init(frame: .zero)
        backgroundColor = AppColor.primary
        layer.cornerRadius = 24
        clipsToBounds = true

        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.isUserInteractionEnabled = false
        addSubview(titleLabel)
        titleLabel.snp.makeConstraints { $0.center.equalToSuperview() }

        motion.install(on: self, foregroundViews: [titleLabel])
        motion.isEnabled = true
        breathing.install(on: self)
        breathing.isEnabled = enablesBreathing
    }

    required init?(coder: NSCoder) { nil }

    deinit {
        motion.stop()
        breathing.stop()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        motion.handleDidMoveToWindow(in: window)
        if enablesBreathing {
            breathing.handleDidMoveToWindow(in: window)
        }
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: ShineContinueButtonLayout.height)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.height / 2
        motion.handleLayoutSubviews()
        if enablesBreathing {
            breathing.handleLayoutIfNeeded()
        }
    }
}
