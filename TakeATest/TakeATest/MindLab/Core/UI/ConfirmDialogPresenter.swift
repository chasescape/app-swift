//
//  ConfirmDialogPresenter.swift
//  MindLab
//

import UIKit

enum ConfirmDialogPresenter {
    static func present(
        from vc: UIViewController,
        title: String,
        message: String?,
        confirmTitle: String = "确认",
        cancelTitle: String = "取消",
        destructive: Bool = false,
        onConfirm: @escaping () -> Void
    ) {
        vc.presentConfirm(
            title: title,
            message: message,
            confirmTitle: confirmTitle,
            cancelTitle: cancelTitle,
            confirmStyle: destructive ? .destructive : .default,
            onConfirm: onConfirm
        )
    }
}
