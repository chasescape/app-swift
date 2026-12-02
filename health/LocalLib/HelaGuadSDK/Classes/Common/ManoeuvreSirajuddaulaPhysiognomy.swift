

import UIKit

let ksWidth = UIDevice.kScreenWidth
let ksHeight = UIDevice.kScreenHeight
extension UIDevice {
    
    public  static let kScreenWidth = UIScreen.main.bounds.width
    public static let kScreenHeight = UIScreen.main.bounds.height
    
    public static func isIPhoneXSeries() -> Bool {
        return self.mainWindow?.safeAreaInsets.bottom ?? 0.0 > 0.0
    }
    
    // 获取当前设备的主窗口
    public static var mainWindow: UIWindow? {
        if #available(iOS 13.0, *) {
            // iOS 13 及以上使用新的 API
            return UIApplication.shared.connectedScenes
                .filter { $0.activationState == .foregroundActive }
                .compactMap { $0 as? UIWindowScene }
                .first?.windows
                .filter { $0.isKeyWindow }
                .first
        } else {
            // iOS 12 及以下使用旧的 API
            return UIApplication.shared.keyWindow
        }
    }
    
    /// 底部安全区高度
    public  static func safeDistanceBottom() -> CGFloat {
        if #available(iOS 13.0, *) {
            let scene = UIApplication.shared.connectedScenes.first
            guard let windowScene = scene as? UIWindowScene else { return 0 }
            guard let window = windowScene.windows.first else { return 0 }
            return window.safeAreaInsets.bottom
        }
        return 0;
    }
    
    /// 顶部状态栏高度（包括安全区）
    public static func statusBarHeight() -> CGFloat {
        var statusBarHeight: CGFloat = 0
        if #available(iOS 13.0, *) {
            let scene = UIApplication.shared.connectedScenes.first
            guard let windowScene = scene as? UIWindowScene else { return 0 }
            guard let statusBarManager = windowScene.statusBarManager else { return 0 }
            statusBarHeight = statusBarManager.statusBarFrame.height
        } else {
            statusBarHeight = UIApplication.shared.statusBarFrame.height
        }
        return statusBarHeight
    }
    
    public static func tabBarHeight() -> CGFloat {
        return 49.0
    }
    
    public static func navigationBarHeight() -> CGFloat {
        return 44.0
    }
 
    
//    static func getVersionProjuect() -> String {
//        guard let infoDictionary = Bundle.main.infoDictionary,
//              let version = infoDictionary[/*CFBundleShortVersionString*/"fFUMqzDoWqBwRl2jac5uGNT4cK4YHP9PMVxtGU7zXE0=".lb_decrypt()] as? String,
//              let build = infoDictionary[/*CFBundleVersion*/"2q+AYX/SBjHlGPnXxXlEUg==".lb_decrypt()] as? String else {
//            return /*Unknown*/"SLQuV+5zF+qSN5wx7Smi7w==".lb_decrypt()
//        }
//        return "\(version)"
//    }
    

    
    public class func topViewController(base: UIViewController? = UIApplication.shared.keyWindow?.rootViewController) -> UIViewController? {
        if let nav = base as? UINavigationController {
            return topViewController(base: nav.visibleViewController)
        }
        
        if let tab = base as? UITabBarController, let selected = tab.selectedViewController {
            return topViewController(base: selected)
        }
        
        if let presented = base?.presentedViewController {
            return topViewController(base: presented)
        }
        
        return base
    }
    
    
}
