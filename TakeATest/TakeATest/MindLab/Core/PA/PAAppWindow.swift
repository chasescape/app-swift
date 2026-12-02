//
//  UIApplication+.swift
//  Gromore-WebContainer
//
//  Created by kkkkkramel on 2026/5/9.
//

import UIKit

extension UIApplication {
    var keyWindow: UIWindow? {
        // For iOS 13 and later
        return self.connectedScenes
            .filter { $0.activationState == .foregroundActive }
            .map { $0 as? UIWindowScene }
            .compactMap { $0 }
            .first?.windows
            .filter { $0.isKeyWindow }
            .first
    }
}
