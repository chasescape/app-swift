//
//  BaseNavigationController.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/29/25.
//

import UIKit

class BaseNavigationController: UINavigationController, UINavigationControllerDelegate, UIGestureRecognizerDelegate {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // 启用系统自带的交互式弹出手势
        self.interactivePopGestureRecognizer?.delegate = self
        
        // 设置代理以启用交互式弹出手势
        self.delegate = self
        
        navigationBar.isHidden = true
    }
    
    override func pushViewController(_ viewController: UIViewController, animated: Bool) {
        if self.viewControllers.count > 0 {
            viewController.hidesBottomBarWhenPushed = true
        }
        super.pushViewController(viewController, animated: animated)
    }
    
    // 实现 UINavigationControllerDelegate
    func navigationController(_ navigationController: UINavigationController, didShow viewController: UIViewController, animated: Bool) {
        // 只有在根视图控制器时禁用滑动手势
        let isRootVC = viewController == navigationController.viewControllers.first
        self.interactivePopGestureRecognizer?.isEnabled = !isRootVC
    }
    
    // 实现 UIGestureRecognizerDelegate
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        // 只有在不是根控制器时才允许手势
        return self.viewControllers.count > 1
    }
}

