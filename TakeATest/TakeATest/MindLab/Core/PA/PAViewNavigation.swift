//
//  UIViewController+.swift
//  QuickSearchBus
//
//  Created by xuuuuuu on 2025/7/18.
//

import UIKit
 
extension UIViewController {
    /// Returns the top most view controller from the given base view controller, default is the root view controller of the key window.
    static var current: UIViewController? {
        guard let rootViewController = UIApplication.shared.keyWindow?.rootViewController else {
            return nil
        }
        return topVC(from: rootViewController)
    }

    /// Recursively finds the top most view controller given a base view controller.
    ///
    /// - Parameter base: The base view controller from which to start the search.
    /// - Returns: The top most view controller currently presented.
    private static func topVC(from base: UIViewController) -> UIViewController? {
        if let nav = base as? UINavigationController {
            return topVC(from: nav.visibleViewController ?? nav)
        }
        if let tab = base as? UITabBarController {
            if let selected = tab.selectedViewController {
                return topVC(from: selected)
            }
        }
        if let presented = base.presentedViewController {
            return topVC(from: presented)
        }
        return base
    }
    
    func navigateAndRemoveCurrent(to viewController: UIViewController, animated: Bool) {
        if let navigationVC = self.navigationController {
            var viewControllers = navigationVC.viewControllers
            viewControllers.removeLast()
            viewControllers.append(viewController)
            navigationVC.setViewControllers(viewControllers, animated: animated)
        } else {
            // If there is no navigation controller, present modally
            let window = UIApplication.shared.windows.first { $0.isKeyWindow }
            window?.rootViewController = viewController
            window?.makeKeyAndVisible()
        }
    }
}
