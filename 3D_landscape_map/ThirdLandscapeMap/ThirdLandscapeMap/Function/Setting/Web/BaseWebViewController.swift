//
//  BaseWebViewController.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/8.
//

import UIKit
import WebKit
import SnapKit

class BaseWebViewController: UIViewController {
    var urlString: String?
    var htmlFileName: String?
    var pageTitle: String?

    private var localHTMLURL: URL? {
        guard let htmlFileName, !htmlFileName.isEmpty else { return nil }
        return Bundle.main.url(
            forResource: htmlFileName,
            withExtension: "html",
            subdirectory: "Function/Setting/Web"
        ) ?? Bundle.main.url(forResource: htmlFileName, withExtension: "html")
    }
    private var progressObservation: NSKeyValueObservation?
    
    private lazy var backButton: UIButton = {
        let back = UIButton()
        back.setImage(.settingBack, for: .normal)
        back.addTarget(self, action: #selector(onBackButtonTapped), for: .touchUpInside)
        return back
    }()
    
    private lazy var reloadButton: UIButton = {
        let back = UIButton()
        back.setImage(.measureRedo, for: .normal)
        back.addTarget(self, action: #selector(handleRefresh), for: .touchUpInside)
        return back
    }()

    private lazy var titleLabel: UILabel = {
        let title = UILabel()
        title.textColor = UIColor(red: 0.122, green: 0.122, blue: 0.122, alpha: 1)
        title.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        title.textAlignment = .center
        return title
    }()
    
    private lazy var progressView: UIProgressView = {
        let p = UIProgressView(progressViewStyle: .default)
        p.progressTintColor = .systemBlue   //进度条颜色
        p.trackTintColor = .clear //轨道颜色
        return p
    }()
    
    private lazy var refreshControl: UIRefreshControl = {
        let rc = UIRefreshControl()
        
        rc.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        
        rc.tintColor = .systemBlue
        
        return rc
    }()
    
    private lazy var webView: WKWebView = {
        let web = WKWebView()
        web.scrollView.refreshControl = refreshControl
        web.navigationDelegate = self
        return web
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupKVO()
        // Do any additional setup after loading the view.
    }

    
    private func setupUI() {
        view.backgroundColor = .white
        view.addSubview(backButton)
        view.addSubview(titleLabel)
        view.addSubview(reloadButton)
        view.addSubview(progressView)
        view.addSubview(webView)

        titleLabel.text = pageTitle
        titleLabel.isHidden = pageTitle?.isEmpty != false
        
        backButton.snp.makeConstraints{ make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(10)
            make.leading.equalToSuperview().offset(16)
            make.size.equalTo(24)
        }

        titleLabel.snp.makeConstraints { make in
            make.centerY.equalTo(backButton)
            make.centerX.equalToSuperview()
            make.leading.greaterThanOrEqualTo(backButton.snp.trailing).offset(8)
            make.trailing.lessThanOrEqualTo(reloadButton.snp.leading).offset(-8)
        }
        
        reloadButton.snp.makeConstraints{ make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(10)
            make.trailing.equalToSuperview().inset(16)
            make.size.equalTo(24)
        }
        
        progressView.snp.makeConstraints{ make in
            make.top.equalTo(backButton.snp.bottom)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(2)
        }
        
        webView.snp.makeConstraints{ make in
            make.top.equalTo(progressView.snp.bottom)
            make.leading.trailing.bottom.equalTo(view.safeAreaLayoutGuide)
        }
        
        if let localURL = localHTMLURL {
            webView.loadFileURL(localURL, allowingReadAccessTo: localURL.deletingLastPathComponent())
        } else if let urlStr = urlString, let url = URL(string: urlStr) {
            webView.load(URLRequest(url: url))
        }
    }
    
    private func setupKVO() {
        progressObservation = webView.observe(\.estimatedProgress, options: [.new] ) { [weak self] _, _ in
            guard let self = self else { return }
            
            //让网页进度同步给进度条控件
            let newProgress = Float(self.webView.estimatedProgress)
            self.progressView.setProgress(newProgress, animated: true)
            
            if newProgress >= 1.0 {
                UIView.animate(withDuration: 0.3, animations: {
                    self.progressView.alpha = 0
                })
            } else {
                self.progressView.alpha = 1
            }
        }
    }
    
    @objc private func handleRefresh() {
        if localHTMLURL != nil, let localURL = localHTMLURL {
            webView.loadFileURL(localURL, allowingReadAccessTo: localURL.deletingLastPathComponent())
        } else {
            webView.reload()
        }
    }
    
    deinit {
        progressObservation = nil
    }
    
    @objc private func onBackButtonTapped() {
        self.navigationController?.popViewController(animated: true)
    }

    
}

extension BaseWebViewController: WKNavigationDelegate {
    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard navigationAction.navigationType == .linkActivated,
              let url = navigationAction.request.url else {
            decisionHandler(.allow)
            return
        }

        if url.scheme == "mailto" || url.scheme == "tel" {
            UIApplication.shared.open(url)
            decisionHandler(.cancel)
            return
        }

        decisionHandler(.allow)
    }

    //网页加载完成时调用
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        //停止下拉刷新
        refreshControl.endRefreshing()
    }
    
    //网页加载失败时也要停止，否则菊花会死循环
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: any Error) {
        refreshControl.endRefreshing()
    }
}
