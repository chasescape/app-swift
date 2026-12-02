//
//  UIViewController+Alert.swift
//  MoodKit
//

import UIKit

extension UIViewController {
    func presentConfirm(
        title: String,
        message: String?,
        confirmTitle: String = "确认",
        cancelTitle: String = "取消",
        confirmStyle: UIAlertAction.Style = .destructive,
        onConfirm: @escaping () -> Void
    ) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: cancelTitle, style: .cancel))
        alert.addAction(UIAlertAction(title: confirmTitle, style: confirmStyle, handler: { _ in
            onConfirm()
        }))
        present(alert, animated: true)
    }
}
