//
//  MapSourceWebView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/6/26.
//

import UIKit
import WebKit
import SnapKit
import dsBridge

// MARK: - 委托协议
protocol MapSourceWebAPIDelegate: AnyObject {
    func onMapLoadStatusChanged(success: Bool)
    
    func mapMoveChange()
    
    func notifyQuotaLimitExceeded(message: String)
}

// MARK: - 地图 API 处理器
class MapSourceWebAPI: NSObject{
    weak var delegate: MapSourceWebAPIDelegate?
    
    /// 接收地图加载状态通知
    @objc func mapLoadStatus(_ params: [String: Any]) -> String {
        print("收到地图加载状态: \(params)")
        if let success = params[/*success*/"ZFEeSsRFprKzlT8QpcIvdQ==".dm_decrypt()] as? Bool {
            DispatchQueue.main.async {
                self.delegate?.onMapLoadStatusChanged(success: success)
            }
        }
        return ""
    }
    
    /// 通知客户客户端增加次数
    @objc func notifyUseCount(_ params: [String: Any]) -> String{
        print("收到地图发生变化")
        DispatchQueue.main.async {
            self.delegate?.mapMoveChange()
        }
        return ""
    }
    
    ///通知客户端今日配额已经超出 message是错误信息。
    @objc func notifyQuotaLimitExceeded(_ message: String) -> String{
        print("通知客户端今日配额已经超出 message是错误信息。")
        DispatchQueue.main.async {
            self.delegate?.notifyQuotaLimitExceeded(message: message)
        }
        return ""
    }
}

/// 地图源 WebView 组件
/// 使用 dsBridge 实现 Swift 与 JavaScript 之间的桥接通信
class MapSourceWebView: UIView {
    
    // MARK: - Properties
    
    /// WebView 配置
    private lazy var webViewConfiguration: WKWebViewConfiguration = {
        let config = WKWebViewConfiguration()
        
        // 允许内联媒体播放
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        
        let script = WKUserScript(source: self.disableContextMenuScript(),
                                  injectionTime: .atDocumentEnd,
                                  forMainFrameOnly: true)
        config.userContentController.addUserScript(script)
        
        return config
    }()
    
    /// WebView（使用 dsBridge 的 DWKWebView）
    private lazy var webView: DWKWebView = {
        let webView = DWKWebView(frame: .zero, configuration: webViewConfiguration)
        webView.navigationDelegate = self
        webView.dsuiDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        // 设置调试模式（可选）
        webView.setDebugMode(false)
        
        // 添加 JavaScript 对象（Swift 方法可以被 JS 调用）
        let api = MapSourceWebAPI()
        api.delegate = self
        webView.addJavascriptObject(api, namespace: nil)
        
        if #available(iOS 16.4, *) {
            webView.isInspectable = true
        } else {
            
        }
        
        return webView
    }()
    
    private lazy var loadingIndicatorContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .black.withAlphaComponent(0.7)
        view.layer.cornerRadius = 10
        return view
    }()
    
    /// 加载指示器
    private lazy var loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.hidesWhenStopped = true
        indicator.color = .white
        return indicator
    }()
    
    private lazy var limitMaskView: UIView = {
        let view = UIView()
        let pinchGes = UIPinchGestureRecognizer(target: self, action: #selector(pinchAction(ges:)))
        let panGes = UIPanGestureRecognizer(target: self, action: #selector(swapAction(ges:)))
        view.isUserInteractionEnabled = true
        view.isMultipleTouchEnabled = true
        view.addGestureRecognizer(pinchGes)
        view.addGestureRecognizer(panGes)
        return view
    }()

    var limitCallback: (() -> Void)?
    
    /// 当前加载的 URL
    private var currentURLString: String?
    
    /// 页面加载完成回调
    var onPageLoadFinished: ((String?) -> Void)?
    
    /// 页面加载失败回调
    var onPageLoadFailed: ((Error) -> Void)?
    
    /// JS 消息回调（从 JS 发送消息到 Swift）
    var onJSMessage: ((String, [String: Any]?) -> Void)?
    
    /// 地图加载状态改变回调
    var onMapLoadStatusChangedCallback: ((Bool) -> Void)?
    
    /// 地图发生了变化，目前只支持中科地图
    var mapHaveChangeCallback: (() -> Void)?
    
    /// 通知客户端今日配额已经超出 message是错误信息。
    var notifyQuotaLimitExceededCallback: ((String) -> Void)?
    
    var delayHiddenLoadingSeconds: Int = 0
    
    private var namespace: String?
    
    // MARK: - Initialization
    
    init(namespace: String?){
        super.init(frame: .zero)
        self.namespace = namespace
        self.setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        addSubview(webView)
        addSubview(loadingIndicatorContainer)
        loadingIndicatorContainer.addSubview(loadingIndicator)
        
        webView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        loadingIndicatorContainer.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(60)
        }
        
        loadingIndicator.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }
    
    private func hiddenLoading(){
        DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(self.delayHiddenLoadingSeconds)) {
            self.loadingIndicatorContainer.isHidden = true
            self.loadingIndicator.stopAnimating()
        }
    }
    
    private func disableContextMenuScript() -> String {
        return """
        
        document.addEventListener('contextmenu', function(e) {
            e.preventDefault();
        });
        
        
        document.addEventListener('selectstart', function(e) {
            e.preventDefault();
        });
        
        
        document.addEventListener('longpress', function(e) {
            e.preventDefault();
        });
        
        
        var style = document.createElement('style');
        style.innerHTML = '* { -webkit-user-select: none; user-select: none; }';
        document.head.appendChild(style);
        
        
        document.addEventListener('touchstart', function(e) {
            if (e.touches.length > 1) {
                e.preventDefault();
            }
        }, { passive: false });
        
        
        var images = document.getElementsByTagName('img');
        for (var i = 0; i < images.length; i++) {
            images[i].addEventListener('contextmenu', function(e) {
                e.preventDefault();
            });
        }
        """
    }
    
    // MARK: - Public Methods
    
    /// 加载 URL
    /// - Parameter urlString: URL 字符串
    func loadURL(_ urlString: String) {
        guard URL(string: urlString) != nil else {
            print("❌ 无效的 URL: \(urlString)")
            return
        }
        print("jwtlseb load加载")
        currentURLString = urlString
        webView.loadUrl(urlString)
        loadingIndicatorContainer.isHidden = false
        loadingIndicator.startAnimating()
    }
    
    /// 重新加载当前页面
    func reload() {
        webView.reload()
        loadingIndicatorContainer.isHidden = false
        print("jwtlseb load重新加载")
        loadingIndicator.startAnimating()
    }
    
    /// 返回上一页
    func goBack() {
        if webView.canGoBack {
            webView.goBack()
        }
    }
    
    /// 前进下一页
    func goForward() {
        if webView.canGoForward {
            webView.goForward()
        }
    }
    
    /// 调用 JS 方法（使用 dsBridge）
    /// - Parameters:
    ///   - methodName: 方法名
    ///   - arguments: 参数数组
    ///   - completion: 完成回调，返回执行结果
    func callJSHandler(
        _ methodName: String,
        arguments: [Any]? = nil,
        completion: ((Any?) -> Void)? = nil
    ) {
        webView.callHandler(methodName, arguments: arguments) { result in
            completion?(result)
        }
    }
    
    /// 调用 JS 方法（无参数）
    /// - Parameters:
    ///   - methodName: 方法名
    ///   - completion: 完成回调
    func callJSHandler(
        _ methodName: String,
        completion: ((Any?) -> Void)? = nil
    ) {
        callJSHandler(methodName, arguments: nil, completion: completion)
    }
    
    /// 检查 JS 方法是否存在
    /// - Parameters:
    ///   - methodName: 方法名
    ///   - completion: 完成回调，返回是否存在
    func hasJSMethod(_ methodName: String, completion: @escaping (Bool) -> Void) {
        webView.hasJavascriptMethod(methodName) { exist in
            completion(exist)
        }
    }
    
    /// 添加 JavaScript 对象（Swift 方法可以被 JS 调用）
    /// - Parameters:
    ///   - object: 实现了 JavaScript 接口的对象
    ///   - namespace: 命名空间（可选）
    func addJSObject(_ object: Any, namespace: String? = nil) {
        webView.addJavascriptObject(object, namespace: namespace)
    }
    
    /// 移除 JavaScript 对象
    /// - Parameter namespace: 命名空间
    func removeJSObject(namespace: String?) {
        webView.removeJavascriptObject(namespace)
    }
    
    /// 设置 JavaScript 关闭窗口监听器
    /// - Parameter callback: 回调闭包
    func setJSCloseWindowListener(_ callback: (() -> Void)?) {
        webView.setJavascriptCloseWindowListener(callback)
    }
    
    /// 设置调试模式
    /// - Parameter debug: 是否开启调试模式
    func setDebugMode(_ debug: Bool) {
        webView.setDebugMode(debug)
    }
    
    /// 调用 JS 方法（兼容旧 API，使用 evaluateJavaScript）
    /// - Parameters:
    ///   - script: JS 代码字符串
    ///   - completion: 完成回调，返回执行结果或错误
    func evaluateJS(_ script: String, completion: ((Result<Any?, Error>) -> Void)? = nil) {
        webView.evaluateJavaScript(script) { result, error in
            if let error = error {
                print("❌ JS 执行错误: \(error.localizedDescription)")
                completion?(.failure(error))
            } else {
                completion?(.success(result))
            }
        }
    }
    
    /// 注入 JS 代码
    /// - Parameter script: JS 代码字符串
    func injectJS(_ script: String) {
        let userScript = WKUserScript(
            source: script,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: true
        )
        webViewConfiguration.userContentController.addUserScript(userScript)
    }
    
    /// 获取 WebView 实例（用于高级操作）
    var dwkWebView: DWKWebView {
        return webView
    }
    
    /// 清除缓存
    func clearCache() {
        let dataStore = WKWebsiteDataStore.default()
        let dataTypes = WKWebsiteDataStore.allWebsiteDataTypes()
        
        dataStore.fetchDataRecords(ofTypes: dataTypes) { records in
            dataStore.removeData(ofTypes: dataTypes, for: records) {
                print("✅ WebView 缓存已清除")
            }
        }
    }
    
    /// 获取当前页面 URL
    /// - Returns: 当前 URL 字符串
    func getCurrentURL() -> String? {
        return webView.url?.absoluteString
    }
    
    /// 获取页面标题
    /// - Parameter completion: 完成回调
    func getPageTitle(completion: @escaping (String?) -> Void) {
        evaluateJS("document.title") { result in
            switch result {
            case .success(let value):
                completion(value as? String)
            case .failure:
                completion(nil)
            }
        }
    }
    
    func addLimitMask(){
        self.addSubview(limitMaskView)
        limitMaskView.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    func removeLimitMask(){
        limitMaskView.snp.removeConstraints()
        limitMaskView.removeFromSuperview()
    }
    
    @objc private func pinchAction(ges: UIPinchGestureRecognizer) {
        if ges.state == .began{
            limitCallback?()
        }
    }
    
    @objc private func swapAction(ges: UIPanGestureRecognizer){
        if ges.state == .began{
            limitCallback?()
        }
    }
}

// MARK: - MapSourceWebAPIDelegate

extension MapSourceWebView: MapSourceWebAPIDelegate{
    
    func onMapLoadStatusChanged(success: Bool) {
        self.onMapLoadStatusChangedCallback?(success)
    }
    
    func mapMoveChange() {
        self.mapHaveChangeCallback?()
    }
    
    func notifyQuotaLimitExceeded(message: String) {
        self.notifyQuotaLimitExceededCallback?(message)
    }
    
}

// MARK: - WKNavigationDelegate

extension MapSourceWebView: WKNavigationDelegate {
    
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        print("jwtlseb load⏳ 页面加载中....")
        loadingIndicator.startAnimating()
        loadingIndicatorContainer.isHidden = false
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        print("jwtlseb load✅ 页面加载完成")
        self.hiddenLoading()
        onPageLoadFinished?(webView.url?.absoluteString)
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        self.hiddenLoading()
        print("jwtlseb load❌ 页面加载失败: \(error.localizedDescription)")
        onPageLoadFailed?(error)
    }
    
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        self.hiddenLoading()
        print("jwtlseb load❌ 页面加载失败: \(error.localizedDescription)")
        onPageLoadFailed?(error)
    }
    
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        // 可以在这里处理导航策略，比如拦截某些 URL
        TLLog("jwtlseb load加载请求URL：\(navigationAction.request.url?.absoluteString ?? "")")
        decisionHandler(.allow)
    }
}

// MARK: - WKUIDelegate

extension MapSourceWebView: WKUIDelegate {
    
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        // 处理新窗口打开（target="_blank"）
        if navigationAction.targetFrame == nil {
            if let url = navigationAction.request.url {
                self.webView.loadUrl(url.absoluteString)
            }
        }
        return nil
    }
    
    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        // 处理 JS alert
        let alert = UIAlertController(title: "提示", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default) { _ in
            completionHandler()
        })
        
        if let viewController = self.findViewController() {
            viewController.present(alert, animated: true)
        } else {
            completionHandler()
        }
    }
    
    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        // 处理 JS confirm
        let alert = UIAlertController(title: "确认", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel) { _ in
            completionHandler(false)
        })
        alert.addAction(UIAlertAction(title: "确定", style: .default) { _ in
            completionHandler(true)
        })
        
        if let viewController = self.findViewController() {
            viewController.present(alert, animated: true)
        } else {
            completionHandler(false)
        }
    }
}

// MARK: - JavaScript Bridge Handler

/// JavaScript 可以调用的 Swift 方法
/// 使用 @objc 和 dynamic 关键字使方法可以被 JavaScript 调用
/// 注意：dsBridge 要求方法参数和返回值必须是可序列化的类型（String, Number, Array, Dictionary 等）
extension MapSourceWebView {
    
    /// JavaScript 调用 Swift 方法的示例
    /// 在 JavaScript 中可以通过 dsBridge.call("handleJSMessage", [message, data]) 调用
    /// - Parameters:
    ///   - message: 消息类型
    ///   - data: 消息数据（字典，可选）
    /// - Returns: 响应字典
    @objc dynamic func handleJSMessage(_ message: String, data: [String: Any]?) -> [String: Any] {
        print("📱 收到 JavaScript 消息: \(message), 数据: \(String(describing: data))")
        
        // 触发回调
        DispatchQueue.main.async { [weak self] in
            self?.onJSMessage?(message, data)
        }
        
        // 返回响应给 JavaScript
        return [/*status*/"36ZbrE0EfsVpFsv48lGJsA==".dm_decrypt(): /*success*/"ZFEeSsRFprKzlT8QpcIvdQ==".dm_decrypt(), /*message*/"/1X3aXGW1vXnnvFUifsx1A==".dm_decrypt(): "消息已接收"]
    }
    
    /// 获取设备信息
    /// 在 JavaScript 中可以通过 dsBridge.call("getDeviceInfo", []) 调用
    /// - Returns: 设备信息字典
    @objc dynamic func getDeviceInfo() -> [String: Any] {
        return [
            /*platform*/"kYBilDCiJztyGS3+mgEoiQ==".dm_decrypt(): "iOS",
            /*version*/"drT64xnV5pwiTT6ZJsdqKg==".dm_decrypt(): UIDevice.current.systemVersion,
            "model": UIDevice.current.model
        ]
    }
    
    /// 带回调的方法示例
    /// 在 JavaScript 中可以通过 dsBridge.call("methodWithCallback", [param], function(result) {...}) 调用
    /// - Parameter param: 参数
    /// - Returns: 结果
    @objc dynamic func methodWithCallback(_ param: String) -> String {
        return "处理结果: \(param)"
    }
}

// MARK: - Helper Extension

extension UIView {
    /// 查找当前视图所在的 ViewController
    func findViewController() -> UIViewController? {
        var responder: UIResponder? = self
        while responder != nil {
            responder = responder?.next
            if let viewController = responder as? UIViewController {
                return viewController
            }
        }
        return nil
    }
}

