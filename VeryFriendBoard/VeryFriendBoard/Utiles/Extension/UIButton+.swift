//
//  UIButton+.swift
//  VeryFriendBoard
//
//  Created by xmiles on 9/7/2026.
//

import UIKit
import ObjectiveC
import SnapKit
import VeryFriendlyBoardBaseSDK

private var hitFWWWEdgeInsetsKey: Void?
private var hasInstalledTapFeedback = false

extension UIButton {

    /// Install one centralized feedback hook for all UIButton actions.
    static func installTapFeedback() {
        guard !hasInstalledTapFeedback else { return }
        hasInstalledTapFeedback = true

        let originalSelector = #selector(UIControl.sendAction(_:to:for:))
        let swizzledSelector = #selector(UIControl.fb_sendAction(_:to:for:))
        guard let originalMethod = class_getInstanceMethod(UIControl.self, originalSelector),
              let swizzledMethod = class_getInstanceMethod(UIControl.self, swizzledSelector) else {
            hasInstalledTapFeedback = false
            return
        }

        method_exchangeImplementations(originalMethod, swizzledMethod)
    }
    
    var hitFWWWEdgeInsets: UIEdgeInsets? {
        get {
            return objc_getAssociatedObject(self, &hitFWWWEdgeInsetsKey) as? UIEdgeInsets
        }
        set {
            objc_setAssociatedObject(self, &hitFWWWEdgeInsetsKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
    
    open override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        guard let insets = hitFWWWEdgeInsets else {
            return super.point(inside: point, with: event)
        }
        
        let hitwefqFrame = bounds.inset(by: insets)
        return hitwefqFrame.contains(point)
    }
}

private extension UIControl {

    @objc func fb_sendAction(_ action: Selector, to target: Any?, for event: UIControl.Event) {
        if event.contains(.touchUpInside) || event.contains(.primaryActionTriggered) {
            tapfeedback()
        }

        // After swizzling, this selector resolves to UIKit's original implementation.
        fb_sendAction(action, to: target, for: event)
    }
}

// button.hitTestEdgeInsets = UIEdgeInsets(top: -10, left: -10, bottom: -10, right: -10)

//按钮放大缩小
extension UIButton {

    private static let pulseFWWWKey = /* fb_pulse_scale */ "c9uPrXJow+ShE9uc5pDKjw==".qr_decrypt()

    func startFWWWPulseScale(
        minFWWWScale: CGFloat = 0.95,
        maxScale: CGFloat = 1.05,
        duration: CFTimeInterval = 0.8
    ) {
        // 防止重复添加
        if layer.animation(forKey: Self.pulseFWWWKey) != nil {
            return
        }

        let anima = CABasicAnimation(keyPath: /* transform.scale */ "8C1+f3rzfOSG88yACrW0eg==".qr_decrypt())
        anima.fromValue = minFWWWScale
        anima.toValue = maxScale
        anima.duration = duration
        anima.autoreverses = true
        anima.repeatCount = .infinity
        anima.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        layer.add(anima, forKey: Self.pulseFWWWKey)
    }

    func stopFWWWPulseScale() {
        layer.removeAnimation(forKey: Self.pulseFWWWKey)
    }
}

//按钮扫光特效
extension UIButton {
    func addFBShimmer() {
        let shimmer = FBShimmerView(jsonName: /* btn_light */ "tmXUbx4Ix38qqXXdHNleaw==".qr_decrypt())
        addSubview(shimmer)
        shimmer.snp.makeConstraints { $0.edges.equalToSuperview()
        clipsToBounds = true
}
    }
}
