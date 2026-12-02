import UIKit

struct FileOpenSource {
    enum TransitionStyle {
        case expand
        case slideDown
    }

    let frame: CGRect
    let cornerRadius: CGFloat
    let hiddenView: UIView?
    let transitionStyle: TransitionStyle

    static func capture(
        _ view: UIView,
        hiddenView: UIView? = nil,
        cornerRadius: CGFloat? = nil,
        transitionStyle: TransitionStyle = .expand
    ) -> FileOpenSource {
        let previousTransform = view.transform
        view.transform = .identity

        let frame = view.convert(view.bounds, to: nil)
        view.transform = previousTransform

        return FileOpenSource(
            frame: frame,
            cornerRadius: cornerRadius ?? view.layer.cornerRadius,
            hiddenView: hiddenView,
            transitionStyle: transitionStyle
        )
    }
}

protocol FileOpenDestination: AnyObject {
    var fileOpenSource: FileOpenSource? { get set }
}

final class FileOpenTransitionAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    private let operation: UINavigationController.Operation
    private let source: FileOpenSource

    init(operation: UINavigationController.Operation, source: FileOpenSource) {
        self.operation = operation
        self.source = source
    }

    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        if source.transitionStyle == .slideDown { return 0.38 }
        return operation == .pop ? 0.34 : 0.5
    }

    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        if source.transitionStyle == .slideDown {
            animateSlideDown(using: transitionContext)
            return
        }
        switch operation {
        case .push:
            animatePush(using: transitionContext)
        case .pop:
            animatePop(using: transitionContext)
        default:
            transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
        }
    }

    private func animateSlideDown(using context: UIViewControllerContextTransitioning) {
        guard let fromView = context.view(forKey: .from),
              let toView = context.view(forKey: .to),
              let toViewController = context.viewController(forKey: .to) else {
            context.completeTransition(false)
            return
        }

        let container = context.containerView
        let offset = container.bounds.height
        if operation == .push {
            toView.frame = context.finalFrame(for: toViewController)
            toView.transform = CGAffineTransform(translationX: 0, y: -offset)
            container.addSubview(toView)
            toView.layoutIfNeeded()
        } else {
            toView.frame = context.finalFrame(for: toViewController)
            container.insertSubview(toView, belowSubview: fromView)
            toView.layoutIfNeeded()
        }

        UIView.animate(
            withDuration: transitionDuration(using: context),
            delay: 0,
            options: [.curveEaseInOut, .allowUserInteraction],
            animations: {
                if self.operation == .push {
                    toView.transform = .identity
                } else {
                    fromView.transform = CGAffineTransform(translationX: 0, y: -offset)
                }
            },
            completion: { _ in
                let completed = !context.transitionWasCancelled
                fromView.transform = .identity
                toView.transform = .identity
                if !completed { toView.removeFromSuperview() }
                context.completeTransition(completed)
            }
        )
    }

    private func animatePush(using context: UIViewControllerContextTransitioning) {
        guard let toView = context.view(forKey: .to),
              let toViewController = context.viewController(forKey: .to) else {
            context.completeTransition(false)
            return
        }

        let container = context.containerView
        let finalFrame = context.finalFrame(for: toViewController)
        toView.frame = finalFrame
        container.addSubview(toView)
        toView.layoutIfNeeded()

        source.hiddenView?.isHidden = true
        let startFrame = sourceFrame(in: container)
        toView.transform = mappedTransform(from: startFrame, to: finalFrame)
        toView.layer.cornerRadius = source.cornerRadius
        toView.layer.cornerCurve = .continuous
        toView.layer.masksToBounds = true

        UIView.animate(
            withDuration: transitionDuration(using: context),
            delay: 0,
            usingSpringWithDamping: 0.94,
            initialSpringVelocity: 0,
            options: [.curveEaseInOut, .allowUserInteraction]
        ) {
            toView.transform = .identity
            toView.layer.cornerRadius = 0
        } completion: { _ in
            let completed = !context.transitionWasCancelled
            self.source.hiddenView?.isHidden = false
            toView.layer.masksToBounds = false
            if !completed {
                toView.transform = .identity
                toView.removeFromSuperview()
            }
            context.completeTransition(completed)
        }
    }

    private func animatePop(using context: UIViewControllerContextTransitioning) {
        guard let fromView = context.view(forKey: .from),
              let toView = context.view(forKey: .to),
              let toViewController = context.viewController(forKey: .to) else {
            context.completeTransition(false)
            return
        }

        let container = context.containerView
        let finalFrame = context.finalFrame(for: toViewController)
        let width = max(container.bounds.width, 1)
        let sourceView = source.hiddenView

        toView.frame = finalFrame
        container.insertSubview(toView, belowSubview: fromView)
        toView.layoutIfNeeded()

        // 返回时不再把整张详情页强行缩进卡片。首页轻微跟随，详情页自然向右退出。
        toView.transform = CGAffineTransform(translationX: -width * 0.12, y: 0)
        toView.alpha = 0.94

        let originalSourceTransform = sourceView?.transform ?? .identity
        let originalSourceAlpha = sourceView?.alpha ?? 1
        sourceView?.isHidden = false
        sourceView?.alpha = 0.55
        sourceView?.transform = originalSourceTransform.scaledBy(x: 0.94, y: 0.94)

        fromView.layer.shadowColor = UIColor.black.cgColor
        fromView.layer.shadowOpacity = 0.14
        fromView.layer.shadowRadius = 12
        fromView.layer.shadowOffset = CGSize(width: -4, height: 0)

        UIView.animate(
            withDuration: transitionDuration(using: context),
            delay: 0,
            options: [.curveEaseOut, .allowUserInteraction, .beginFromCurrentState]
        ) {
            fromView.transform = CGAffineTransform(translationX: width, y: 0)
            toView.transform = .identity
            toView.alpha = 1
            sourceView?.alpha = originalSourceAlpha
            sourceView?.transform = originalSourceTransform
        } completion: { _ in
            let completed = !context.transitionWasCancelled
            fromView.transform = .identity
            fromView.layer.shadowOpacity = 0
            fromView.layer.shadowRadius = 0
            fromView.layer.shadowOffset = .zero
            toView.transform = .identity
            toView.alpha = 1
            sourceView?.alpha = originalSourceAlpha
            sourceView?.transform = originalSourceTransform
            sourceView?.isHidden = !completed
            context.completeTransition(completed)
        }
    }

    private func sourceFrame(in container: UIView) -> CGRect {
        guard let window = container.window else { return source.frame }
        return window.convert(source.frame, to: container)
    }

    private func mappedTransform(from sourceFrame: CGRect, to finalFrame: CGRect) -> CGAffineTransform {
        let scaleX = sourceFrame.width / max(finalFrame.width, 1)
        let scaleY = sourceFrame.height / max(finalFrame.height, 1)
        let translationX = sourceFrame.midX - finalFrame.midX
        let translationY = sourceFrame.midY - finalFrame.midY
        return CGAffineTransform(translationX: translationX, y: translationY)
            .scaledBy(x: scaleX, y: scaleY)
    }
}
