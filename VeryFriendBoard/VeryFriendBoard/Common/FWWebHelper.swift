//
//  FWWebHelper.swift
//  VeryFriendBoard
//
//  Created by xmiles on 2026/7/28.
//

import UIKit
import VeryFriendlyBoardBaseSDK

enum FWWebHelper {
    static func open(title: String, urlString: String, from sourceViewController: UIViewController? = nil) {
        open(config: FWWebControllerConfig(title: title, urlString: urlString), from: sourceViewController)
    }

    static func open(title: String, fileURL: URL, from sourceViewController: UIViewController? = nil) {
        open(config: FWWebControllerConfig(title: title, fileURL: fileURL), from: sourceViewController)
    }

    static func open(config: FWWebControllerConfig, from sourceViewController: UIViewController? = nil) {
        let webViewController = FWWebController(config: config)

        guard let sourceViewController = sourceViewController ?? topViewController() else { return }

        if let navigationController = sourceViewController.navigationController {
            navigationController.pushViewController(webViewController, animated: true)
        } else {
            let navigationController = UINavigationController(rootViewController: webViewController)
            navigationController.modalPresentationStyle = .fullScreen
            sourceViewController.present(navigationController, animated: true)
        }
    }

    static func open(title: String, htmlNamed name: String, from sourceViewController: UIViewController? = nil) {
        if let fileURL = Bundle.main.url(forResource: name, withExtension: "html") ?? Bundle.main.url(forResource: name, withExtension: nil) {
            open(title: title, fileURL: fileURL, from: sourceViewController)
        } else if let path = Bundle.main.path(forResource: name, ofType: "html") {
            open(title: title, fileURL: URL(fileURLWithPath: path), from: sourceViewController)
        } else {
            open(title: title, urlString: name, from: sourceViewController)
        }
    }

    static func openUserAgreement(from sourceViewController: UIViewController? = nil) {
        open(
            title: /* 用户协议 */ "0iJ7yZ8Ypi/VlfCJLlesCA==".qr_decrypt(),
            urlString: /* https://docs.qq.com/doc/DY0Ruck15eWxmVXR5 */ "https://docs.qq.com/doc/DY0Ruck15eWxmVXR5",
            from: sourceViewController
        )
    }

    static func openPrivacyAgreement(from sourceViewController: UIViewController? = nil) {
        open(
            title: /* 隐私协议 */ "FAmMKG8SGIRlU+buKdg8tQ==".qr_decrypt(),
            urlString: /* https://docs.qq.com/doc/DY3JwbWd6cUZVUWRG */ "https://docs.qq.com/doc/DY3JwbWd6cUZVUWRG",
            from: sourceViewController
        )
    }

    static func openRefundGuide(from sourceViewController: UIViewController? = nil) {
        open(
            title: /* 退款指引 */ "9cTlPezPnZnGjyF1YaU3eQ==".qr_decrypt(),
            htmlNamed: /* haoyongjianpan */ "F5M6BDMFXGl6TcNVnRcdFw==".qr_decrypt(),
            from: sourceViewController
        )
    }

    static func openCustomerService(from sourceViewController: UIViewController? = nil) {
        let customerServiceURLString = AngularveinGenusgalax
            .representMultiplicationKissoflife
            .tackleIncomprehensibilityCarnationfamily()
        guard !customerServiceURLString.isEmpty else { return }

        open(
            title: /* 联系客服 */ "h6skomrAGtRJqjTIwuQYdg==".qr_decrypt(),
            urlString: customerServiceURLString,
            from: sourceViewController
        )
    }

    private static func topViewController(
        from rootViewController: UIViewController? = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first(where: { $0.isKeyWindow })?
            .rootViewController
    ) -> UIViewController? {
        if let navigationController = rootViewController as? UINavigationController {
            return topViewController(from: navigationController.visibleViewController)
        }

        if let tabBarController = rootViewController as? UITabBarController {
            return topViewController(from: tabBarController.selectedViewController)
        }

        if let presentedViewController = rootViewController?.presentedViewController {
            return topViewController(from: presentedViewController)
        }

        return rootViewController
    }
}
