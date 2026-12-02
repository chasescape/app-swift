//
//  BaseViewController.swift
//  MoodKit
//

import UIKit

class BaseViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.Color.background
        setupUI()
        bindViewModel()
    }

    /// Override to build view hierarchy. Keep layout only — no business logic.
    func setupUI() {}

    /// Override to bind ViewModel outputs → UI.
    func bindViewModel() {}
}
