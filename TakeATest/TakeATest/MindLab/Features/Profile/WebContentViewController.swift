//
//  WebContentViewController.swift
//  MindLab
//
//  Reusable text / WKWebView host for Privacy / Terms / About.
//

import UIKit
import WebKit

final class WebContentViewController: BaseViewController, WKNavigationDelegate, WKUIDelegate {
    private let pageTitle: String
    private let body: String?
    private let pageURL: URL?
    private let textView = UITextView()
    private let progressView = UIProgressView(progressViewStyle: .bar)
    private lazy var webView: WKWebView = {
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.navigationDelegate = self
        view.uiDelegate = self
        view.allowsBackForwardNavigationGestures = true
        return view
    }()
    private var progressObservation: NSKeyValueObservation?

    init(pageTitle: String, body: String) {
        self.pageTitle = pageTitle
        self.body = body
        pageURL = nil
        super.init(nibName: nil, bundle: nil)
    }

    init(pageTitle: String, url: URL) {
        self.pageTitle = pageTitle
        body = nil
        pageURL = url
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    override func setupUI() {
        title = pageTitle
        view.backgroundColor = .systemBackground
        guard let pageURL else {
            textView.isEditable = false
            textView.font = .preferredFont(forTextStyle: .body)
            textView.text = body
            textView.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(textView)
            textView.pinToSafeArea(of: view, insets: UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12))
            return
        }

        webView.translatesAutoresizingMaskIntoConstraints = false
        progressView.translatesAutoresizingMaskIntoConstraints = false
        progressView.progressTintColor = UIColor(hex: 0x14B1FF)
        progressView.trackTintColor = .clear
        view.addSubview(webView)
        view.addSubview(progressView)
        NSLayoutConstraint.activate([
            progressView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            progressView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            progressView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.topAnchor.constraint(equalTo: progressView.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        progressObservation = webView.observe(\.estimatedProgress, options: [.initial, .new]) { [weak self] webView, _ in
            let progress = Float(webView.estimatedProgress)
            self?.progressView.setProgress(progress, animated: true)
            self?.progressView.isHidden = progress >= 1
        }
        webView.load(URLRequest(url: pageURL))
    }

    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
            webView.load(URLRequest(url: url))
        }
        return nil
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard let scheme = navigationAction.request.url?.scheme?.lowercased() else {
            decisionHandler(.cancel)
            return
        }
        // 禁止唤起腾讯文档、QQ、微信等外部 App，只在当前 WebView 阅读网页正文。
        decisionHandler(["http", "https", "about"].contains(scheme) ? .allow : .cancel)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        showError(title: "加载失败", message: error.localizedDescription) { [weak self] in
            self?.webView.reload()
        }
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        showError(title: "加载失败", message: error.localizedDescription) { [weak self] in
            self?.webView.reload()
        }
    }
}
