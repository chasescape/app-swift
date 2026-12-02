//
//  FWWebController.swift
//  VeryFriendBoard
//
//  Created by xmiles on 2026/7/28.
//

import UIKit
import WebKit
import SnapKit

struct FWWebControllerConfig {
    let title: String
    let urlString: String
    let fileURL: URL?

    init(title: String, urlString: String = "", fileURL: URL? = nil) {
        self.title = title
        self.urlString = urlString
        self.fileURL = fileURL
    }
}

final class FWWebController: UIViewController {

    private let config: FWWebControllerConfig
    private var progressObservation: NSKeyValueObservation?

    private lazy var progressView: UIProgressView = {
        let view = UIProgressView(progressViewStyle: .default)
        view.progressTintColor = UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt())
        view.trackTintColor = UIColor.systemGray5
        view.isHidden = true
        return view
    }()

    private lazy var webView: WKWebView = {
        let webView = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
        webView.navigationDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        return webView
    }()

    private lazy var loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt())
        indicator.hidesWhenStopped = true
        return indicator
    }()

    init(config: FWWebControllerConfig) {
        self.config = config
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupProgressObservation()
        loadContent()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
        navigationController?.navigationBar.isHidden = false
        navigationItem.title = config.title
        updateLeftBarButtonItem()
    }

    deinit {
        progressObservation?.invalidate()
    }

    private func setupUI() {
        view.backgroundColor = .white
        title = config.title

        view.addSubview(progressView)
        view.addSubview(webView)
        view.addSubview(loadingIndicator)

        progressView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(2)
        }

        webView.snp.makeConstraints { make in
            make.top.equalTo(progressView.snp.bottom)
            make.leading.trailing.bottom.equalToSuperview()
        }

        loadingIndicator.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }

    private func updateLeftBarButtonItem() {
        guard shouldShowCloseButton else {
            navigationItem.leftBarButtonItem = nil
            return
        }

        navigationItem.hidesBackButton = true
        let closeItem = UIBarButtonItem(
            title: /* 关闭 */ "MnpCWD5FhU+SoKn2FqsjAA==".qr_decrypt(),
            style: .plain,
            target: self,
            action: #selector(closeTapped)
        )
        closeItem.tintColor = UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt())
        navigationItem.leftBarButtonItem = closeItem
    }

    private var shouldShowCloseButton: Bool {
        if presentingViewController != nil {
            return true
        }

        if let navigationController,
           navigationController.viewControllers.first == self,
           navigationController.presentingViewController != nil {
            return true
        }

        return false
    }

    private func setupProgressObservation() {
        progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] webView, _ in
            guard let self else { return }
            let progress = Float(webView.estimatedProgress)
            self.progressView.isHidden = progress >= 1
            self.progressView.alpha = progress >= 1 ? 0 : 1
            self.progressView.setProgress(progress, animated: true)
        }
    }

    private func loadContent() {
        if let fileURL = config.fileURL {
            loadingIndicator.startAnimating()
            let readAccessURL = fileURL.deletingLastPathComponent()
            webView.loadFileURL(fileURL, allowingReadAccessTo: readAccessURL)
            return
        }

        if !config.urlString.isEmpty {
            if let fileURL = Bundle.main.url(forResource: config.urlString, withExtension: nil) ?? Bundle.main.url(forResource: config.urlString, withExtension: "html") {
                loadingIndicator.startAnimating()
                let readAccessURL = fileURL.deletingLastPathComponent()
                webView.loadFileURL(fileURL, allowingReadAccessTo: readAccessURL)
                return
            }

            if let url = URL(string: config.urlString) {
                if url.isFileURL {
                    loadingIndicator.startAnimating()
                    webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
                    return
                }

                loadingIndicator.startAnimating()
                webView.load(URLRequest(url: url))
                return
            }
        }

        showLoadError(message: /* 无效的URL地址 */ "r90FKOpZV7K160bxEoMEQ6vDMoDa7CXIX6fdIx3yrqE=".qr_decrypt())
    }

    private func showLoadError(message: String) {
        let alert = UIAlertController(
            title: /* 错误 */ "fJYyXgitOd2X4M3yUkVW6g==".qr_decrypt(),
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: /* 确定 */ "Jpg2rIramiA5gBAUMIYTMg==".qr_decrypt(), style: .default) { [weak self] _ in
            self?.closeOrPop()
        })
        present(alert, animated: true)
    }

    @objc
    private func closeTapped() {
        tapfeedback()
        closeOrPop()
    }

    private func closeOrPop() {
        if let navigationController, navigationController.viewControllers.first != self {
            navigationController.popViewController(animated: true)
        } else if navigationController?.presentingViewController != nil {
            navigationController?.dismiss(animated: true)
        } else {
            dismiss(animated: true)
        }
    }
}

extension FWWebController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        progressView.isHidden = false
        progressView.alpha = 1
        progressView.setProgress(0, animated: false)
        loadingIndicator.startAnimating()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        loadingIndicator.stopAnimating()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        loadingIndicator.stopAnimating()
        showLoadError(message: error.localizedDescription)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        loadingIndicator.stopAnimating()
        showLoadError(message: error.localizedDescription)
    }
}
