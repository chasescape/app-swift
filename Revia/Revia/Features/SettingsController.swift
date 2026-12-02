import UIKit
import WebKit
import SnapKit

var appVersion: String { "v" + (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0") }

// Replace these placeholder URLs when the published pages are available.
enum LegalWebDocument {
    case terms, privacy, feedback
    var title: String {
        switch self {
        case .terms: return "用户协议"
        case .privacy: return "隐私政策"
        case .feedback: return "意见反馈"
        }
    }
    var url: URL {
        switch self {
        case .terms: return URL(string: "https://www.baidu.com")!
        case .privacy: return URL(string: "https://www.baidu.com")!
        case .feedback: return URL(string: "https://www.baidu.com")!
        }
    }
}

final class LegalWebController: UIViewController, WKNavigationDelegate {
    private let document: LegalWebDocument
    private let webView = WKWebView()
    private let spinner = UIActivityIndicatorView(style: .medium)
    private let errorView = UIStackView()

    init(document: LegalWebDocument) {
        self.document = document
        super.init(nibName: nil, bundle: nil)
        title = document.title
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        webView.navigationDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        view.addSubview(webView)
        webView.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }
        spinner.color = Palette.brand
        spinner.hidesWhenStopped = true
        view.addSubview(spinner)
        spinner.snp.makeConstraints { $0.center.equalToSuperview() }

        let a = UIAdapter(size: view.bounds.size)
        errorView.axis = .vertical; errorView.alignment = .center; errorView.spacing = a.h(14)
        errorView.addArrangedSubview(label("网页暂时无法打开", 14, a, color: Palette.secondary))
        errorView.addArrangedSubview(primary("重新加载", a) { [weak self] in self?.loadPage() })
        view.addSubview(errorView)
        errorView.snp.makeConstraints { $0.center.equalToSuperview(); $0.leading.greaterThanOrEqualToSuperview().offset(20); $0.trailing.lessThanOrEqualToSuperview().offset(-20) }
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .refresh, target: self, action: #selector(loadPage))
        navigationItem.rightBarButtonItem?.accessibilityLabel = "重新加载网页"
        loadPage()
    }

    @objc private func loadPage() {
        errorView.isHidden = true
        webView.isHidden = false
        spinner.startAnimating()
        webView.load(URLRequest(url: document.url))
    }
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        errorView.isHidden = true; spinner.startAnimating()
    }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { spinner.stopAnimating() }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) { showError(error) }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { showError(error) }
    private func showError(_ error: Error) {
        guard (error as NSError).code != NSURLErrorCancelled else { return }
        spinner.stopAnimating(); webView.isHidden = true; errorView.isHidden = false
    }
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { loadPage() }
}
