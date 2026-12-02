//
//  BaseNavigationController.swift
//  MindLab
//

import UIKit

final class BaseNavigationController: UINavigationController, UINavigationControllerDelegate, UIGestureRecognizerDelegate {
    private let fileOpenEdgePan = UIScreenEdgePanGestureRecognizer()
    private var fileOpenInteraction: UIPercentDrivenInteractiveTransition?

    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
        navigationBar.prefersLargeTitles = false

        fileOpenEdgePan.edges = .left
        fileOpenEdgePan.delegate = self
        fileOpenEdgePan.addTarget(self, action: #selector(handleFileOpenPop(_:)))
        view.addGestureRecognizer(fileOpenEdgePan)

        interactivePopGestureRecognizer?.delegate = self
        interactivePopGestureRecognizer?.isEnabled = true
        interactivePopGestureRecognizer?.require(toFail: fileOpenEdgePan)
    }

    override func pushViewController(_ viewController: UIViewController, animated: Bool) {
        let hasFileOpenSource = (viewController as? FileOpenDestination)?.fileOpenSource != nil
        let shouldAnimate = animated && !UIAccessibility.isReduceMotionEnabled
            && (hasFileOpenSource
                || isMainTabTransition(from: topViewController, to: viewController)
                || isProfileMenuTransition(from: topViewController, to: viewController))
        super.pushViewController(viewController, animated: shouldAnimate)
    }

    override func popViewController(animated: Bool) -> UIViewController? {
        let destination = viewControllers.dropLast().last
        let hasFileOpenSource = (topViewController as? FileOpenDestination)?.fileOpenSource != nil
        let shouldAnimate = animated && !UIAccessibility.isReduceMotionEnabled
            && (hasFileOpenSource
                || isMainTabTransition(from: topViewController, to: destination)
                || isProfileMenuTransition(from: topViewController, to: destination))
        return super.popViewController(animated: shouldAnimate)
    }

    override func popToViewController(_ viewController: UIViewController, animated: Bool) -> [UIViewController]? {
        let shouldAnimate = animated && !UIAccessibility.isReduceMotionEnabled
            && isMainTabTransition(from: topViewController, to: viewController)
        return super.popToViewController(viewController, animated: shouldAnimate)
    }

    override func popToRootViewController(animated: Bool) -> [UIViewController]? {
        let shouldAnimate = animated && !UIAccessibility.isReduceMotionEnabled
            && isMainTabTransition(from: topViewController, to: viewControllers.first)
        return super.popToRootViewController(animated: shouldAnimate)
    }

    func navigationController(
        _ navigationController: UINavigationController,
        animationControllerFor operation: UINavigationController.Operation,
        from fromVC: UIViewController,
        to toVC: UIViewController
    ) -> UIViewControllerAnimatedTransitioning? {
        if isMainTabTransition(from: fromVC, to: toVC),
           !UIAccessibility.isReduceMotionEnabled {
            return HomeProfileTransitionAnimator(operation: operation)
        }
        let destination: FileOpenDestination?
        switch operation {
        case .push: destination = toVC as? FileOpenDestination
        case .pop: destination = fromVC as? FileOpenDestination
        default: destination = nil
        }
        guard !UIAccessibility.isReduceMotionEnabled,
              let destination,
              let source = destination.fileOpenSource else { return nil }
        return FileOpenTransitionAnimator(operation: operation, source: source)
    }

    private func isMainTabTransition(from source: UIViewController?, to destination: UIViewController?) -> Bool {
        guard let source, let destination else { return false }
        let sourceIsMainTab = source is GamesHomeViewController
            || source is PsychHomeViewController
            || source is ProfileViewController
        let destinationIsMainTab = destination is GamesHomeViewController
            || destination is PsychHomeViewController
            || destination is ProfileViewController
        return sourceIsMainTab && destinationIsMainTab
    }

    private func isProfileMenuTransition(from source: UIViewController?, to destination: UIViewController?) -> Bool {
        let sourceIsMenu = source is HistoryListViewController || source is WebContentViewController
        let destinationIsMenu = destination is HistoryListViewController || destination is WebContentViewController
        return (source is ProfileViewController && destinationIsMenu)
            || (sourceIsMenu && destination is ProfileViewController)
    }

    func navigationController(
        _ navigationController: UINavigationController,
        interactionControllerFor animationController: UIViewControllerAnimatedTransitioning
    ) -> UIViewControllerInteractiveTransitioning? {
        guard animationController is FileOpenTransitionAnimator else { return nil }
        return fileOpenInteraction
    }

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard viewControllers.count > 1 else { return false }
        let usesFileOpen = (topViewController as? FileOpenDestination)?.fileOpenSource != nil
            && !UIAccessibility.isReduceMotionEnabled

        if gestureRecognizer === fileOpenEdgePan {
            return usesFileOpen
        }
        if gestureRecognizer === interactivePopGestureRecognizer {
            return !usesFileOpen
        }
        return true
    }

    @objc private func handleFileOpenPop(_ pan: UIScreenEdgePanGestureRecognizer) {
        let distance = pan.translation(in: view).x
        let progress = min(max(distance / max(view.bounds.width, 1), 0), 1)

        switch pan.state {
        case .began:
            fileOpenInteraction = UIPercentDrivenInteractiveTransition()
            fileOpenInteraction?.completionCurve = .easeInOut
            _ = popViewController(animated: true)
        case .changed:
            fileOpenInteraction?.update(progress)
        case .ended, .cancelled:
            let velocity = pan.velocity(in: view).x
            if progress > 0.34 || velocity > 750 {
                fileOpenInteraction?.finish()
            } else {
                fileOpenInteraction?.cancel()
            }
            fileOpenInteraction = nil
        default:
            break
        }
    }
}
