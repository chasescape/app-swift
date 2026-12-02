import UIKit

protocol HomeProfileDockProviding: AnyObject {
    var transitionDock: UIView { get }
}

final class HomeProfileTransitionAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    private let operation: UINavigationController.Operation

    init(operation: UINavigationController.Operation) {
        self.operation = operation
    }

    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        0.26
    }

    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        guard let fromView = transitionContext.view(forKey: .from),
              let toView = transitionContext.view(forKey: .to) else {
            transitionContext.completeTransition(false)
            return
        }

        let container = transitionContext.containerView
        container.backgroundColor = .white
        let width = container.bounds.width
        let isPushing = operation == .push
        let fromDock = (transitionContext.viewController(forKey: .from) as? HomeProfileDockProviding)?.transitionDock
        let toDock = (transitionContext.viewController(forKey: .to) as? HomeProfileDockProviding)?.transitionDock
        fromView.frame = container.bounds
        toView.frame = container.bounds
        toView.transform = CGAffineTransform(translationX: isPushing ? width : -width, y: 0)
        toDock?.isHidden = true
        container.insertSubview(toView, belowSubview: fromView)

        UIView.animate(
            withDuration: transitionDuration(using: transitionContext),
            delay: 0,
            options: [.curveEaseInOut, .beginFromCurrentState, .allowUserInteraction],
            animations: {
                fromView.transform = CGAffineTransform(translationX: isPushing ? -width : width, y: 0)
                fromDock?.transform = CGAffineTransform(translationX: isPushing ? width : -width, y: 0)
                toView.transform = .identity
            },
            completion: { _ in
                let completed = !transitionContext.transitionWasCancelled
                fromView.transform = .identity
                fromDock?.transform = .identity
                toView.transform = .identity
                toDock?.isHidden = false
                if !completed { toView.removeFromSuperview() }
                transitionContext.completeTransition(completed)
            }
        )
    }
}
