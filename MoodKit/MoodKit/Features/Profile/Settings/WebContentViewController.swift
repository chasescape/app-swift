//
//  WebContentViewController.swift
//  MoodKit
//
//  Reusable plain-text / future WKWebView host for Privacy / Terms / About.
//

import UIKit

final class WebContentViewController: BaseViewController {
    private let pageTitle: String
    private let body: String
    private let textView = UITextView()

    init(pageTitle: String, body: String) {
        self.pageTitle = pageTitle
        self.body = body
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func setupUI() {
        title = pageTitle
        textView.isEditable = false
        textView.font = .preferredFont(forTextStyle: .body)
        textView.text = body
        textView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(textView)
        textView.pinToSafeArea(of: view, insets: UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12))
    }
}
