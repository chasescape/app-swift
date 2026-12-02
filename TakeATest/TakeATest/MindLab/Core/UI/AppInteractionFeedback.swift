import UIKit
import ObjectiveC

enum AppInteractionFeedback {
    private static var installedKey: UInt8 = 0
    private static let handler = ButtonFeedbackHandler()

    static func install(in rootView: UIView) {
        if let button = rootView as? UIButton,
           objc_getAssociatedObject(button, &installedKey) == nil {
            objc_setAssociatedObject(button, &installedKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            button.addTarget(handler, action: #selector(ButtonFeedbackHandler.press(_:)), for: .touchDown)
            button.addTarget(handler, action: #selector(ButtonFeedbackHandler.commit(_:)), for: .touchUpInside)
            button.addTarget(handler, action: #selector(ButtonFeedbackHandler.cancel(_:)), for: [.touchUpOutside, .touchCancel, .touchDragExit])
        }
        rootView.subviews.forEach { install(in: $0) }
    }

    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }

    static func setPressed(_ pressed: Bool, view: UIView) {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        let transform = pressed ? CGAffineTransform(scaleX: 0.975, y: 0.975) : .identity
        UIView.animate(
            withDuration: pressed ? 0.12 : 0.32,
            delay: 0,
            usingSpringWithDamping: pressed ? 1 : 0.72,
            initialSpringVelocity: pressed ? 0 : 0.5,
            options: [.allowUserInteraction, .beginFromCurrentState]
        ) {
            view.transform = transform
            view.alpha = pressed ? 0.92 : 1
        }
    }

    static func animateCardEntrance(_ view: UIView, index: Int) {
        guard !UIAccessibility.isReduceMotionEnabled else {
            view.alpha = 1
            view.transform = .identity
            return
        }
        view.layer.removeAllAnimations()
        view.alpha = 0
        view.transform = CGAffineTransform(scaleX: 0.82, y: 0.82)
        let delay = min(Double(index % 6) * 0.06, 0.3)
        UIView.animate(
            withDuration: 0.3,
            delay: delay,
            options: [.curveEaseOut, .allowUserInteraction, .beginFromCurrentState]
        ) {
            view.alpha = 1
            view.transform = CGAffineTransform(scaleX: 1.035, y: 1.035)
        } completion: { finished in
            guard finished else { return }
            UIView.animate(
                withDuration: 0.24,
                delay: 0,
                usingSpringWithDamping: 0.72,
                initialSpringVelocity: 0.45,
                options: [.allowUserInteraction, .beginFromCurrentState]
            ) {
                view.transform = .identity
            }
        }
    }

    static func animateCompactCardEntrance(_ view: UIView, index: Int) {
        guard !UIAccessibility.isReduceMotionEnabled else {
            view.alpha = 1
            view.transform = .identity
            return
        }
        view.layer.removeAllAnimations()
        view.alpha = 0.08
        view.transform = CGAffineTransform(scaleX: 0.94, y: 0.94)
        UIView.animate(
            withDuration: 0.5,
            delay: min(Double(index % 6) * 0.15, 0.75),
            usingSpringWithDamping: 0.9,
            initialSpringVelocity: 0.15,
            options: [.allowUserInteraction, .beginFromCurrentState]
        ) {
            view.alpha = 1
            view.transform = .identity
        }
    }
}

private final class ButtonFeedbackHandler: NSObject {
    private let impact = UIImpactFeedbackGenerator(style: .light)

    @objc func press(_ sender: UIButton) {
        guard sender.isEnabled else { return }
        impact.prepare()
        AppInteractionFeedback.setPressed(true, view: sender)
    }

    @objc func commit(_ sender: UIButton) {
        AppInteractionFeedback.setPressed(false, view: sender)
        guard sender.isEnabled else { return }
        impact.impactOccurred(intensity: 0.6)
    }

    @objc func cancel(_ sender: UIButton) {
        AppInteractionFeedback.setPressed(false, view: sender)
    }
}
