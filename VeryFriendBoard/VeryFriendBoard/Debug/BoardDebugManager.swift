//
//  BoardDebugManager.swift
//  VeryFriendBoard
//

import UIKit
import VeryFriendlyBoardBaseSDK

// MARK: - BoardDebugWindow

/// Overlay UIWindow that passes touch events through to underlying windows except when tapping the debug floating button.
public final class BoardDebugWindow: UIWindow {
    public override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        guard let rootVC = rootViewController as? DebugFloatingViewController else {
            return super.point(inside: point, with: event)
        }
        
        // 当 rootVC 弹出模态视图（如 BoardDebugVC）时，整个 Window 应该正常接收点击事件，防止事件穿透到下层页面
        if rootVC.presentedViewController != nil {
            return super.point(inside: point, with: event)
        }
        
        guard let floatButton = rootVC.floatingButton else {
            return false
        }
        let convertedPoint = floatButton.convert(point, from: self)
        return floatButton.bounds.contains(convertedPoint)
    }
}

// MARK: - DebugFloatingViewController

public final class DebugFloatingViewController: UIViewController {
    
    fileprivate(set) var floatingButton: UIButton?
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        setupFloatingButton()
    }
    
    private func setupFloatingButton() {
        let button = UIButton(type: .custom)
        button.setTitle(/* DEBUG */ "7Z4D13II1lAQrz+kXY3KiA==".qr_decrypt(), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 13)
        button.backgroundColor = UIColor.systemRed.withAlphaComponent(0.9)
        button.layer.cornerRadius = 25
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 6
        button.layer.shadowOpacity = 0.35
        
        let screenBounds = UIScreen.main.bounds
        let btnSize: CGFloat = 50
        button.frame = CGRect(
            x: screenBounds.width - btnSize - 16,
            y: screenBounds.height - 180,
            width: btnSize,
            height: btnSize
        )
        
        view.addSubview(button)
        self.floatingButton = button
        
        // Pan gesture for dragging
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePanGesture(_:)))
        button.addGestureRecognizer(panGesture)
        
        // Tap action
        button.addTarget(self, action: #selector(floatingButtonTapped), for: .touchUpInside)
    }
    
    @objc private func handlePanGesture(_ gesture: UIPanGestureRecognizer) {
        guard let button = floatingButton else { return }
        let translation = gesture.translation(in: view)
        
        switch gesture.state {
        case .changed:
            let newCenterX = button.center.x + translation.x
            let newCenterY = button.center.y + translation.y
            button.center = CGPoint(x: newCenterX, y: newCenterY)
            gesture.setTranslation(.zero, in: view)
        case .ended, .cancelled:
            snapToNearestEdge()
        default:
            break
        }
    }
    
    private func snapToNearestEdge() {
        guard let button = floatingButton else { return }
        let screenWidth = view.bounds.width
        let screenHeight = view.bounds.height
        let buttonWidth = button.frame.width
        let buttonHeight = button.frame.height
        
        let margin: CGFloat = 16
        let safeTop = view.safeAreaInsets.top + margin
        let safeBottom = screenHeight - view.safeAreaInsets.bottom - buttonHeight - margin
        
        var targetX: CGFloat = margin
        if button.center.x > screenWidth / 2 {
            targetX = screenWidth - buttonWidth - margin
        }
        
        var targetY = button.frame.origin.y
        targetY = max(safeTop, min(safeBottom, targetY))
        
        UIView.animate(
            withDuration: 0.3,
            delay: 0,
            usingSpringWithDamping: 0.8,
            initialSpringVelocity: 0.5,
            options: .curveEaseOut,
            animations: {
                button.frame.origin = CGPoint(x: targetX, y: targetY)
            },
            completion: nil
        )
    }
    
    @objc private func floatingButtonTapped() {
        BoardDebugManager.shared.presentDebugVC()
    }
}

// MARK: - BoardDebugManager

public final class BoardDebugManager {
    public static let shared = BoardDebugManager()
    
    private var debugWindow: BoardDebugWindow?
    
    private init() {}
    
    /// Initializes and displays the persistent floating debug button window.
    public func setupFloatingButton() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self, self.debugWindow == nil else { return }
            
            let window: BoardDebugWindow
            if #available(iOS 13.0, *) {
                if let windowScene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first(where: { $0.activationState == .foregroundActive || $0.activationState == .foregroundInactive }) ?? UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first {
                    window = BoardDebugWindow(windowScene: windowScene)
                } else {
                    window = BoardDebugWindow(frame: UIScreen.main.bounds)
                }
            } else {
                window = BoardDebugWindow(frame: UIScreen.main.bounds)
            }
            
            window.windowLevel = .alert + 100
            window.rootViewController = DebugFloatingViewController()
            window.isHidden = false
            self.debugWindow = window
        }
    }
    
    /// Presents full screen BoardDebugVC from debug window root controller.
    public func presentDebugVC() {
        guard let rootVC = debugWindow?.rootViewController else { return }
        
        // Avoid presenting duplicate debug controller
        if rootVC.presentedViewController != nil {
            return
        }
        
        let debugVC = BoardDebugVC()
        let nav = UINavigationController(rootViewController: debugVC)
        nav.modalPresentationStyle = .fullScreen
        rootVC.present(nav, animated: true, completion: nil)
    }
    
    private func getTopViewController(base: UIViewController? = nil) -> UIViewController? {
        let baseVC = base ?? {
            if #available(iOS 13.0, *) {
                return UIApplication.shared.connectedScenes
                    .compactMap { $0 as? UIWindowScene }
                    .flatMap { $0.windows }
                    .first { $0.isKeyWindow }?.rootViewController ?? AppDelegate.storeWindow?.rootViewController
            } else {
                return UIApplication.shared.keyWindow?.rootViewController ?? AppDelegate.storeWindow?.rootViewController
            }
        }()
        
        if let nav = baseVC as? UINavigationController {
            return getTopViewController(base: nav.visibleViewController)
        }
        if let tab = baseVC as? UITabBarController {
            if let selected = tab.selectedViewController {
                return getTopViewController(base: selected)
            }
        }
        if let presented = baseVC?.presentedViewController {
            return getTopViewController(base: presented)
        }
        return baseVC
    }
}
