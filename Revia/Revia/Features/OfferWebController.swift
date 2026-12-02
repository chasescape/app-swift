import UIKit
import WebKit
import SnapKit

final class OfferWebController: UIViewController, WKNavigationDelegate {
    private let url: URL
    private let webView = WKWebView()
    private let spinner = UIActivityIndicatorView(style: .medium)
    private let errorView = UIStackView()
    init(url: URL) { self.url = url; super.init(nibName: nil, bundle: nil); title = "商品优惠" }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() {
        super.viewDidLoad(); view.backgroundColor = .white
        webView.navigationDelegate = self; webView.allowsBackForwardNavigationGestures = true
        view.addSubview(webView); webView.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }
        spinner.color = Palette.brand; spinner.hidesWhenStopped = true; view.addSubview(spinner)
        spinner.snp.makeConstraints { $0.center.equalToSuperview() }
        let a = UIAdapter(size: view.bounds.size)
        errorView.axis = .vertical; errorView.alignment = .center; errorView.spacing = a.h(14)
        errorView.addArrangedSubview(label("页面暂时无法打开", 14, a, color: Palette.secondary))
        errorView.addArrangedSubview(primary("重新加载", a) { [weak self] in self?.load() })
        view.addSubview(errorView); errorView.snp.makeConstraints { $0.center.equalToSuperview(); $0.leading.greaterThanOrEqualToSuperview().offset(20); $0.trailing.lessThanOrEqualToSuperview().offset(-20) }
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .refresh, target: self, action: #selector(load))
        load()
    }
    @objc private func load() { errorView.isHidden = true; webView.isHidden = false; spinner.startAnimating(); webView.load(URLRequest(url: url)) }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { spinner.stopAnimating() }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { failed(error) }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) { failed(error) }
    private func failed(_ error: Error) {
        guard (error as NSError).code != NSURLErrorCancelled else { return }
        spinner.stopAnimating(); webView.isHidden = true; errorView.isHidden = false
    }
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = navigationAction.request.url else { decisionHandler(.cancel); return }
        decisionHandler(["https", "http", "about"].contains(url.scheme?.lowercased() ?? "") ? .allow : .cancel)
    }
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { load() }
}
