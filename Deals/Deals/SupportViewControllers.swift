import UIKit
import SnapKit
import WebKit

private final class SupportHeaderView: UIView {
    let backButton = UIButton(type: .system)

    init(eyebrow: String, title: String) {
        super.init(frame: .zero)

        backButton.setImage(.symbol("chevron.left", size: 16, weight: .semibold), for: .normal)
        backButton.tintColor = AppTheme.goldPale
        backButton.backgroundColor = AppTheme.surface
        backButton.layer.cornerRadius = 20
        backButton.layer.borderWidth = 1
        backButton.layer.borderColor = AppTheme.line.cgColor

        let eyebrowLabel = UILabel()
        eyebrowLabel.text = eyebrow
        eyebrowLabel.textColor = AppTheme.gold
        eyebrowLabel.useAppFont(AppTheme.Typography.eyebrow)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.textColor = AppTheme.cream
        titleLabel.useAppFont(AppTheme.Typography.screenTitle)

        let labels = UIStackView(arrangedSubviews: [eyebrowLabel, titleLabel])
        labels.axis = .vertical
        labels.spacing = AppTheme.Spacing.xs

        addSubview(backButton)
        addSubview(labels)
        backButton.snp.makeConstraints { $0.leading.centerY.equalToSuperview(); $0.size.equalTo(40) }
        labels.snp.makeConstraints { $0.leading.equalTo(backButton.snp.trailing).offset(14); $0.centerY.trailing.lessThanOrEqualToSuperview() }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

final class WebPageViewController: SecondaryDarkViewController, WKNavigationDelegate {
    private let pageTitle: String
    private let url: URL
    private let progressView = UIProgressView(progressViewStyle: .bar)
    private lazy var webView: WKWebView = {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.navigationDelegate = self
        view.allowsBackForwardNavigationGestures = true
        view.backgroundColor = AppTheme.background
        view.isOpaque = false
        return view
    }()

    init(title: String, url: URL) {
        pageTitle = title
        self.url = url
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()

        let header = SupportHeaderView(eyebrow: "JINGDUO WEB", title: pageTitle)
        header.backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        view.addSubview(header)
        header.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(10)
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.height.equalTo(54)
        }

        progressView.progressTintColor = AppTheme.gold
        progressView.trackTintColor = AppTheme.surface2
        view.addSubview(progressView)
        progressView.snp.makeConstraints {
            $0.top.equalTo(header.snp.bottom).offset(10)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(2)
        }

        view.addSubview(webView)
        webView.snp.makeConstraints {
            $0.top.equalTo(progressView.snp.bottom)
            $0.leading.trailing.bottom.equalToSuperview()
        }

        webView.load(URLRequest(url: url, cachePolicy: .reloadRevalidatingCacheData, timeoutInterval: 20))
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        progressView.isHidden = false
        progressView.setProgress(0.2, animated: false)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        progressView.setProgress(1, animated: true)
        progressView.isHidden = true
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        showLoadError()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        showLoadError()
    }

    private func showLoadError() {
        progressView.isHidden = true
        let alert = UIAlertController(title: "页面加载失败", message: "请检查网络后重试。", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "重试", style: .default) { [weak self] _ in
            guard let self else { return }
            self.webView.load(URLRequest(url: self.url))
        })
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        present(alert, animated: true)
    }

    @objc private func goBack() {
        if webView.canGoBack {
            webView.goBack()
        } else {
            navigationController?.popViewController(animated: true)
        }
    }
}

final class FeedbackViewController: SecondaryDarkViewController, UITextViewDelegate {
    private let categoryStack = UIStackView()
    private let messageView = UITextView()
    private let placeholder = "请描述你遇到的问题或想法（至少 5 个字）"
    private var selectedCategory = 0
    private var categoryButtons: [UIButton] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        let scrollView = UIScrollView()
        let content = UIView()
        view.addSubview(scrollView)
        scrollView.addSubview(content)
        scrollView.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }
        content.snp.makeConstraints { $0.edges.equalTo(scrollView.contentLayoutGuide); $0.width.equalTo(scrollView.frameLayoutGuide); $0.height.greaterThanOrEqualTo(scrollView.frameLayoutGuide) }

        let header = SupportHeaderView(eyebrow: "HELP US IMPROVE", title: "意见反馈")
        header.backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        content.addSubview(header)
        header.snp.makeConstraints { $0.top.equalToSuperview().offset(14); $0.leading.trailing.equalToSuperview().inset(20); $0.height.equalTo(58) }

        let intro = UILabel()
        intro.text = "你的每一条建议，都会帮助我们把优惠做得更清楚、更好用。"
        intro.textColor = AppTheme.muted
        intro.useAppFont(AppTheme.Typography.body, lines: 0)
        intro.numberOfLines = 0
        content.addSubview(intro)
        intro.snp.makeConstraints { $0.top.equalTo(header.snp.bottom).offset(22); $0.leading.trailing.equalToSuperview().inset(20) }

        let typeLabel = sectionLabel("反馈类型")
        content.addSubview(typeLabel)
        typeLabel.snp.makeConstraints { $0.top.equalTo(intro.snp.bottom).offset(28); $0.leading.equalToSuperview().inset(20) }

        categoryStack.axis = .horizontal
        categoryStack.distribution = .fillEqually
        categoryStack.spacing = 8
        ["功能建议", "内容问题", "体验问题"].enumerated().forEach { index, title in
            let button = UIButton(type: .system)
            button.tag = index
            button.setTitle(title, for: .normal)
            button.titleLabel?.font = AppTheme.Typography.captionStrong
            button.layer.cornerRadius = 17
            button.layer.cornerCurve = .continuous
            button.layer.borderWidth = 1
            button.addTarget(self, action: #selector(categoryPressed(_:)), for: .touchUpInside)
            categoryStack.addArrangedSubview(button)
            categoryButtons.append(button)
        }
        content.addSubview(categoryStack)
        categoryStack.snp.makeConstraints { $0.top.equalTo(typeLabel.snp.bottom).offset(12); $0.leading.trailing.equalToSuperview().inset(20); $0.height.equalTo(36) }
        updateCategories()

        let messageLabel = sectionLabel("反馈内容")
        content.addSubview(messageLabel)
        messageLabel.snp.makeConstraints { $0.top.equalTo(categoryStack.snp.bottom).offset(28); $0.leading.equalToSuperview().inset(20) }

        messageView.delegate = self
        messageView.text = placeholder
        messageView.textColor = AppTheme.muted
        messageView.font = AppTheme.Typography.body
        messageView.backgroundColor = AppTheme.surface
        messageView.tintColor = AppTheme.gold
        messageView.layer.cornerRadius = 22
        messageView.layer.cornerCurve = .continuous
        messageView.layer.borderWidth = 1
        messageView.layer.borderColor = AppTheme.line.cgColor
        messageView.textContainerInset = UIEdgeInsets(top: 16, left: 14, bottom: 16, right: 14)
        content.addSubview(messageView)
        messageView.snp.makeConstraints { $0.top.equalTo(messageLabel.snp.bottom).offset(12); $0.leading.trailing.equalToSuperview().inset(20); $0.height.equalTo(190) }

        let privacyNote = UILabel()
        privacyNote.text = "反馈内容仅保存在本机；请勿填写账号、密码或支付信息。"
        privacyNote.textColor = AppTheme.muted
        privacyNote.useAppFont(AppTheme.Typography.caption, lines: 0)
        privacyNote.numberOfLines = 0
        content.addSubview(privacyNote)
        privacyNote.snp.makeConstraints { $0.top.equalTo(messageView.snp.bottom).offset(11); $0.leading.trailing.equalToSuperview().inset(24) }

        let submit = UIButton(type: .system)
        submit.setTitle("提交反馈", for: .normal)
        submit.setTitleColor(AppTheme.ink, for: .normal)
        submit.titleLabel?.font = AppTheme.Typography.bodyStrong
        submit.backgroundColor = AppTheme.gold
        submit.layer.cornerRadius = 23
        submit.layer.cornerCurve = .continuous
        submit.addTarget(self, action: #selector(submitFeedback), for: .touchUpInside)
        content.addSubview(submit)
        submit.snp.makeConstraints { $0.top.equalTo(privacyNote.snp.bottom).offset(24); $0.leading.trailing.equalToSuperview().inset(20); $0.height.equalTo(50); $0.bottom.lessThanOrEqualToSuperview().inset(24) }

        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    private func sectionLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = AppTheme.cream
        label.useAppFont(AppTheme.Typography.supportingStrong)
        return label
    }

    @objc private func categoryPressed(_ sender: UIButton) {
        selectedCategory = sender.tag
        updateCategories()
        UISelectionFeedbackGenerator().selectionChanged()
    }

    private func updateCategories() {
        categoryButtons.enumerated().forEach { index, button in
            let selected = index == selectedCategory
            button.backgroundColor = selected ? AppTheme.gold : AppTheme.surface
            button.setTitleColor(selected ? AppTheme.ink : AppTheme.muted, for: .normal)
            button.layer.borderColor = (selected ? AppTheme.gold : AppTheme.line).cgColor
        }
    }

    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.text == placeholder {
            textView.text = ""
            textView.textColor = AppTheme.cream
        }
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            textView.text = placeholder
            textView.textColor = AppTheme.muted
        }
    }

    @objc private func submitFeedback() {
        dismissKeyboard()
        let message = messageView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard message != placeholder, message.count >= 5 else {
            showAlert(title: "再多写一点", message: "请至少输入 5 个字，方便我们理解你的建议。")
            return
        }
        let categories = ["功能建议", "内容问题", "体验问题"]
        let entry = "\(categories[selectedCategory])｜\(message)｜\(ISO8601DateFormatter().string(from: Date()))"
        var feedback = UserDefaults.standard.stringArray(forKey: "local_feedback") ?? []
        feedback.append(entry)
        UserDefaults.standard.set(feedback, forKey: "local_feedback")
        messageView.text = placeholder
        messageView.textColor = AppTheme.muted
        showAlert(title: "已收到", message: "感谢你的反馈，内容已安全保存在本机。")
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "好", style: .default))
        present(alert, animated: true)
    }

    @objc private func dismissKeyboard() { view.endEditing(true) }
    @objc private func goBack() { navigationController?.popViewController(animated: true) }
}

final class LegalViewController: SecondaryDarkViewController {
    private let textView = UITextView()
    private lazy var documents = [agreementText, privacyText]
    private let initialIndex: Int

    init(initialIndex: Int = 0) {
        self.initialIndex = min(max(initialIndex, 0), 1)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()

        let header = SupportHeaderView(eyebrow: "TERMS & PRIVACY", title: "隐私与协议")
        header.backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        view.addSubview(header)
        header.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide).offset(14); $0.leading.trailing.equalToSuperview().inset(20); $0.height.equalTo(58) }

        let segmented = UISegmentedControl(items: ["用户协议", "隐私政策"])
        segmented.selectedSegmentIndex = initialIndex
        segmented.selectedSegmentTintColor = AppTheme.gold
        segmented.backgroundColor = AppTheme.surface
        segmented.setTitleTextAttributes([.foregroundColor: AppTheme.muted, .font: AppTheme.Typography.captionStrong], for: .normal)
        segmented.setTitleTextAttributes([.foregroundColor: AppTheme.ink, .font: AppTheme.Typography.supportingStrong], for: .selected)
        segmented.addTarget(self, action: #selector(documentChanged(_:)), for: .valueChanged)
        view.addSubview(segmented)
        segmented.snp.makeConstraints { $0.top.equalTo(header.snp.bottom).offset(22); $0.leading.trailing.equalToSuperview().inset(20); $0.height.equalTo(38) }

        textView.isEditable = false
        textView.isSelectable = true
        textView.backgroundColor = AppTheme.surface
        textView.textColor = AppTheme.cream
        textView.font = AppTheme.Typography.body
        textView.layer.cornerRadius = 24
        textView.layer.cornerCurve = .continuous
        textView.layer.borderWidth = 1
        textView.layer.borderColor = AppTheme.line.cgColor
        textView.textContainerInset = UIEdgeInsets(top: 20, left: 16, bottom: 24, right: 16)
        textView.text = documents[initialIndex]
        view.addSubview(textView)
        textView.snp.makeConstraints { $0.top.equalTo(segmented.snp.bottom).offset(14); $0.leading.trailing.equalToSuperview().inset(20); $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(16) }
    }

    @objc private func documentChanged(_ sender: UISegmentedControl) {
        textView.text = documents[sender.selectedSegmentIndex]
        textView.setContentOffset(.zero, animated: false)
        UISelectionFeedbackGenerator().selectionChanged()
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }

    private let agreementText = """
    京多优惠用户协议
    更新日期：2026 年 10 月 20 日

    1. 服务说明
    京多优惠用于展示和整理品牌优惠信息。商品价格、库存、优惠条件与有效期以实际活动页面及商家说明为准。

    2. 使用规则
    你可以浏览、搜索、收藏和管理优惠信息。请勿利用本应用从事违法活动、干扰服务运行或侵犯他人权益。

    3. 购买与售后
    当前版本不在应用内完成交易。若未来提供合规购买入口，交易、付款、配送和售后责任将由对应商品或服务提供方承担，并在跳转前清晰提示。

    4. 内容准确性
    我们会尽力保持信息及时，但优惠可能因库存、地区或商家规则发生变化。请在决定购买前核对完整条件。

    5. 服务变更
    为改善体验，我们可能更新功能和本协议。重大变化会在应用内以清晰方式提示。

    6. 联系我们
    你可以通过“我的—意见反馈”提交问题与建议。
    """

    private let privacyText = """
    京多优惠隐私政策
    更新日期：2026 年 10 月 20 日

    1. 最小化收集
    当前版本无需注册账号，不收集姓名、手机号、精确位置、通讯录、照片或支付信息。

    2. 本地数据
    收藏、最近浏览、搜索偏好与反馈内容仅保存在你的设备中，用于恢复应用状态和提供个人化浏览体验。

    3. 权限使用
    当前版本可能在你主动设置“到期前提醒”时申请通知权限，仅用于本机优惠到期提醒。不申请相机、麦克风、相册、定位、通讯录或跟踪权限。

    4. 数据共享
    当前版本不向第三方出售、出租或共享你的个人数据，也不进行跨应用跟踪。

    5. 数据删除
    你可以在“我的—清除本地数据”中一键删除收藏、浏览、搜索历史与提醒，或卸载应用以删除保存在设备上的全部数据。

    6. 儿童隐私
    本应用不是专门面向儿童的服务，也不会主动收集儿童个人信息。

    7. 政策更新
    若数据处理方式发生变化，我们会同步更新本政策，并在需要时征得你的同意。

    如有疑问，请通过“我的—意见反馈”联系我们。
    """
}
