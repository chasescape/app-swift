import SnapKit
import UIKit

/// 始终不可见的系统 TabBar。
/// `hidesBottomBarWhenPushed` 在 pop 时会把原生毛玻璃条动画回来，叠在自定义 FloatingTabBar 上形成「双 TabBar」。
private final class InvisibleSystemTabBar: UITabBar {
    override var isHidden: Bool {
        get { true }
        set { super.isHidden = true }
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        var fitted = super.sizeThatFits(size)
        fitted.height = 0
        return fitted
    }

    override var frame: CGRect {
        get { super.frame }
        set {
            var next = newValue
            next.size.height = 0
            if let superview {
                next.origin.y = superview.bounds.maxY
            }
            super.frame = next
        }
    }
}

final class RootTabBarController: UITabBarController {
    /// 过审态默认「脉率」；非过审默认「健康」
    private static var defaultLaunchTab: FloatingTabBar.Tab {
        HGCommerceSDK.isInAppStoreReview ? .pulse : .health
    }

    private var isApplyingInitialTab = false

    private let floatingTabBar: FloatingTabBar = {
        let view = FloatingTabBar()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private var floatingBottomConstraint: NSLayoutConstraint?

    convenience init() {
        self.init(nibName: nil, bundle: nil)
    }

    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        setValue(InvisibleSystemTabBar(), forKey: "tabBar")
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        HealthRatePromptPresenter.resetForDebuggingIfNeeded()
        if #available(iOS 18.0, *) {
            traitOverrides.horizontalSizeClass = .compact
        }
        view.backgroundColor = AppColor.background
        view.isOpaque = true

        setupViewControllers()
        setupSystemTabBar()
        setupFloatingTabBar()
        // 系统 Tab 已压成 0 高；常驻底部 inset，显隐只改 alpha，避免二次布局
        additionalSafeAreaInsets.bottom = FloatingTabBar.contentBottomInset

        let debugTap = UITapGestureRecognizer(target: self, action: #selector(openCommerceDebugPanel))
        debugTap.numberOfTouchesRequired = 4
        debugTap.numberOfTapsRequired = 1
        debugTap.cancelsTouchesInView = false
        view.addGestureRecognizer(debugTap)
    }

    @objc private func openCommerceDebugPanel() {
        HGDebugPanelPresenter.present(from: self)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        suppressSystemTabBar()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // 好评引导挂在主壳层，避免只进健康 Tab 才触发
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self else { return }
            HealthRatePromptPresenter.presentIfNeeded(from: self)
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        suppressSystemTabBar()
        view.bringSubviewToFront(floatingTabBar)
        // additionalSafeAreaInsets 会抬高 safeArea；悬浮条要贴真实 Home Indicator
        let homeIndicator = max(0, view.safeAreaInsets.bottom - additionalSafeAreaInsets.bottom)
        let constant = -(homeIndicator + 4)
        if floatingBottomConstraint?.constant != constant {
            floatingBottomConstraint?.constant = constant
        }
    }

    /// 对齐优雅相机：只动悬浮条 alpha / 位移，不改 isHidden、不改 safeArea
    func setFloatingTabBarHidden(_ hidden: Bool, animated: Bool = true) {
        suppressSystemTabBar()
        let changes = {
            self.floatingTabBar.alpha = hidden ? 0 : 1
            self.floatingTabBar.transform = hidden
                ? CGAffineTransform(translationX: 0, y: 20)
                : .identity
        }
        floatingTabBar.isUserInteractionEnabled = !hidden
        if animated {
            UIView.animate(withDuration: 0.2, animations: changes)
        } else {
            changes()
        }
    }

    /// 供导航转场全程调用，防止系统条在 push/pop 动画中露出来
    func suppressSystemTabBar() {
        tabBar.isHidden = true
        tabBar.alpha = 0
        tabBar.isUserInteractionEnabled = false
        if tabBar.frame.height > 0.5 || tabBar.frame.width > 0.5 {
            tabBar.frame = CGRect(x: 0, y: view.bounds.maxY, width: view.bounds.width, height: 0)
        }
    }

    private func setupViewControllers() {
        let controllers: [(UIViewController, FloatingTabBar.Tab, String, String)] = [
            (HomeViewController(), .pulse, "脉率", "heart.fill"),
            (HealthHomeViewController(), .health, "健康", "drop.fill"),
            (ReminderViewController(), .reminder, "提醒", "calendar"),
            (RelaxationViewController(), .relax, "放松", "wind"),
            (ProfileViewController(), .profile, "我的", "person.fill"),
        ]
        viewControllers = controllers.map { controller, _, title, image in
            let navigation: UINavigationController
            if controller is HealthHomeViewController {
                navigation = HealthNavigationController(rootViewController: controller)
            } else {
                navigation = AppNavigationController(rootViewController: controller)
            }
            // 系统 item 仍需存在（选中态同步），但系统条已隐藏
            navigation.tabBarItem = UITabBarItem(title: title, image: UIImage(systemName: image), selectedImage: nil)
            return navigation
        }
    }

    private func setupSystemTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = .clear
        appearance.shadowColor = .clear
        appearance.shadowImage = UIImage()
        appearance.backgroundImage = UIImage()
        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
        tabBar.isTranslucent = true
        tabBar.backgroundColor = .clear
        tabBar.barTintColor = .clear
        tabBar.shadowImage = UIImage()
        tabBar.backgroundImage = UIImage()
        suppressSystemTabBar()
    }

    private func setupFloatingTabBar() {
        view.addSubview(floatingTabBar)
        view.clipsToBounds = false
        floatingTabBar.clipsToBounds = false
        let bottom = floatingTabBar.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -34)
        floatingBottomConstraint = bottom
        NSLayoutConstraint.activate([
            floatingTabBar.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            floatingTabBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            floatingTabBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            bottom,
            floatingTabBar.heightAnchor.constraint(equalToConstant: FloatingTabBar.preferredSize.height),
        ])
        floatingTabBar.onTabSelected = { [weak self] tab in
            self?.selectedIndex = tab.rawValue
        }
        isApplyingInitialTab = true
        selectedIndex = Self.defaultLaunchTab.rawValue
        isApplyingInitialTab = false
    }

    override var selectedIndex: Int {
        didSet {
            if let tab = FloatingTabBar.Tab(rawValue: selectedIndex) {
                floatingTabBar.setSelectedTab(tab, animated: !isApplyingInitialTab)
            }
        }
    }
}

final class HomeViewController: UIViewController {
    private let latestRate = UILabel()
    private let reportSummaryLabel = UILabel()
    private let weeklyRateLabel = UILabel()
    private let rateTrendView = MiniTrendView(tintColor: .systemRed)

    private let diseaseLinks = [
        DiseaseLink(title: "心血管疾病防控", subtitle: "控盐、戒烟、规律运动", symbol: "heart.text.square.fill", url: "https://www.who.int/news-room/fact-sheets/detail/cardiovascular-diseases-%28cvds%29"),
        DiseaseLink(title: "健康饮食", subtitle: "均衡膳食，少盐少糖少油", symbol: "fork.knife.circle.fill", url: "https://www.who.int/news-room/fact-sheets/detail/healthy-diet"),
        DiseaseLink(title: "科学运动", subtitle: "从适合自己的日常活动开始", symbol: "figure.walk.circle.fill", url: "https://www.who.int/news-room/fact-sheets/detail/physical-activity")
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        installBackground("rth_index_bg_top.png")
        let scroll = UIScrollView(); let content = UIStackView(); content.axis = .vertical; content.spacing = 16
        view.addSubview(scroll); scroll.addSubview(content)
        scroll.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }
        content.snp.makeConstraints { $0.edges.equalToSuperview().inset(16); $0.width.equalTo(scroll).offset(-32) }
        let greetingLabel = UILabel(); greetingLabel.text = "\(self.greeting)，今天也请关注自己的健康"; greetingLabel.font = .systemFont(ofSize: 20, weight: .bold); greetingLabel.textColor = AppColor.text
        content.addArrangedSubview(greetingLabel)
        let latest = card(title: "最近一次估算脉率", label: latestRate, unit: "次/分钟")
        content.addArrangedSubview(latest)
        latest.snp.makeConstraints { $0.height.equalTo(126) }
        let measure = PrimaryButton(title: "开始脉率估算"); measure.addTarget(self, action: #selector(openMeasurement), for: .touchUpInside); content.addArrangedSubview(measure); measure.snp.makeConstraints { $0.height.equalTo(56) }
        let information = HealthInformationButton(title: "脉率估算原理、局限与资料来源")
        information.addTarget(self, action: #selector(openPulseInformation), for: .touchUpInside)
        content.addArrangedSubview(information)
        information.snp.makeConstraints { $0.height.equalTo(48) }

        let report = reportCard()
        content.addArrangedSubview(report)

        let weeklyTrend = weeklyTrendCard()
        content.addArrangedSubview(weeklyTrend)

        let prevention = diseasePreventionCard()
        content.addArrangedSubview(prevention)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshHealthSummary()
    }

    private var greeting: String {
        switch Calendar.current.component(.hour, from: .now) {
        case ..<12: return "早上好"
        case 12..<18: return "下午好"
        default: return "晚上好"
        }
    }

    private func refreshHealthSummary() {
        let latest = HealthStore.shared.pulseRecords.first
        latestRate.text = latest.map { "\($0.bpm)" } ?? "--"
        reportSummaryLabel.text = latest.map { "最近一次：估算脉率 \($0.bpm) 次/分钟" } ?? "暂无记录，完成一次脉率估算后会显示在这里"

        let weekly = sevenDayRecords
        weeklyRateLabel.text = average(weekly.map(\.bpm)).map { "\($0) 次/分钟" } ?? "-- 次/分钟"
        rateTrendView.values = weekly.reversed().map { CGFloat($0.bpm) }
    }

    private var sevenDayRecords: [PulseEstimate] {
        let start = Calendar.current.date(byAdding: .day, value: -6, to: Calendar.current.startOfDay(for: .now)) ?? .distantPast
        return HealthStore.shared.pulseRecords.filter { $0.measuredAt >= start }
    }

    private func average(_ values: [Int]) -> Int? {
        guard !values.isEmpty else { return nil }
        return Int((Double(values.reduce(0, +)) / Double(values.count)).rounded())
    }

    private func card(title: String, label: UILabel, unit: String) -> UIView { label.font = .systemFont(ofSize: 34, weight: .bold); label.textColor = AppColor.text; let card = UIView(); card.backgroundColor = .white.withAlphaComponent(0.72); card.layer.cornerRadius = 20; let titleLabel = UILabel(); titleLabel.text = title; titleLabel.textColor = .secondaryLabel; let unitLabel = UILabel(); unitLabel.text = unit; unitLabel.textColor = .secondaryLabel; unitLabel.font = .systemFont(ofSize: 12); card.addSubview(titleLabel); card.addSubview(label); card.addSubview(unitLabel); titleLabel.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(16) }; label.snp.makeConstraints { $0.leading.bottom.equalToSuperview().inset(16) }; unitLabel.snp.makeConstraints { $0.leading.equalTo(label.snp.trailing).offset(4); $0.bottom.equalTo(label).offset(-4) }; return card }

    private func reportCard() -> UIControl {
        let card = UIControl()
        card.backgroundColor = .white.withAlphaComponent(0.82)
        card.layer.cornerRadius = 20
        card.addTarget(self, action: #selector(openReports), for: .touchUpInside)
        let icon = UIImageView(image: UIImage(systemName: "doc.text.image.fill"))
        icon.tintColor = AppColor.primary
        icon.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 25, weight: .semibold)
        let title = UILabel()
        title.text = "脉率估算记录"
        title.font = .systemFont(ofSize: 17, weight: .semibold)
        reportSummaryLabel.numberOfLines = 0
        reportSummaryLabel.font = .systemFont(ofSize: 14)
        reportSummaryLabel.textColor = .secondaryLabel
        let arrow = UIImageView(image: UIImage(systemName: "chevron.right"))
        arrow.tintColor = .tertiaryLabel
        card.addSubview(icon); card.addSubview(title); card.addSubview(reportSummaryLabel); card.addSubview(arrow)
        icon.snp.makeConstraints { $0.leading.equalToSuperview().inset(16); $0.centerY.equalToSuperview() }
        title.snp.makeConstraints { $0.top.equalToSuperview().inset(16); $0.leading.equalTo(icon.snp.trailing).offset(12); $0.trailing.lessThanOrEqualTo(arrow.snp.leading).offset(-8) }
        reportSummaryLabel.snp.makeConstraints { $0.top.equalTo(title.snp.bottom).offset(7); $0.leading.equalTo(title); $0.trailing.equalTo(arrow.snp.leading).offset(-12); $0.bottom.equalToSuperview().inset(16) }
        arrow.snp.makeConstraints { $0.trailing.equalToSuperview().inset(16); $0.centerY.equalToSuperview() }
        return card
    }

    private func weeklyTrendCard() -> UIView {
        let card = UIView()
        card.backgroundColor = .white.withAlphaComponent(0.82)
        card.layer.cornerRadius = 20
        let title = UILabel()
        title.text = "近 7 天平均"
        title.font = .systemFont(ofSize: 17, weight: .semibold)
        let detail = UILabel()
        detail.text = "基于近 7 天内已保存的测量结果"
        detail.font = .systemFont(ofSize: 12)
        detail.textColor = .secondaryLabel
        let metrics = UIStackView(arrangedSubviews: [
            trendMetric(title: "平均估算脉率", value: weeklyRateLabel, symbol: "heart.fill", tint: .systemRed, trend: rateTrendView)
        ])
        metrics.axis = .horizontal
        metrics.spacing = 12
        metrics.distribution = .fillEqually
        card.addSubview(title); card.addSubview(detail); card.addSubview(metrics)
        title.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(16) }
        detail.snp.makeConstraints { $0.top.equalTo(title.snp.bottom).offset(4); $0.leading.trailing.equalToSuperview().inset(16) }
        metrics.snp.makeConstraints { $0.top.equalTo(detail.snp.bottom).offset(14); $0.leading.trailing.bottom.equalToSuperview().inset(16); $0.height.equalTo(88) }
        return card
    }

    private func trendMetric(title: String, value: UILabel, symbol: String, tint: UIColor, trend: MiniTrendView) -> UIView {
        let container = UIView()
        container.backgroundColor = AppColor.background.withAlphaComponent(0.52)
        container.layer.cornerRadius = 14
        let icon = UIImageView(image: UIImage(systemName: symbol))
        icon.tintColor = tint
        icon.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold)
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 12)
        titleLabel.textColor = .secondaryLabel
        value.font = .systemFont(ofSize: 19, weight: .bold)
        value.textColor = AppColor.text
        container.addSubview(icon); container.addSubview(titleLabel); container.addSubview(value); container.addSubview(trend)
        icon.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(12) }
        titleLabel.snp.makeConstraints { $0.leading.equalTo(icon.snp.trailing).offset(6); $0.centerY.equalTo(icon) }
        value.snp.makeConstraints { $0.leading.equalToSuperview().inset(12); $0.bottom.equalToSuperview().inset(12) }
        trend.snp.makeConstraints { $0.leading.equalTo(value.snp.trailing).offset(6); $0.trailing.equalToSuperview().inset(10); $0.centerY.equalTo(value); $0.height.equalTo(22) }
        return container
    }

    private func diseasePreventionCard() -> UIView {
        let card = UIView()
        card.backgroundColor = .white.withAlphaComponent(0.82)
        card.layer.cornerRadius = 20
        let title = UILabel()
        title.text = "疾病防控"
        title.font = .systemFont(ofSize: 17, weight: .semibold)
        let body = UILabel()
        body.text = "心血管疾病及部分慢性病风险与不健康饮食、缺乏运动、烟草和有害饮酒等因素相关。日常可从均衡饮食、规律运动、控制体重、戒烟限酒和定期关注血压、血糖开始。\n\n如持续出现身体不适或健康数据异常，请及时咨询医生。"
        body.numberOfLines = 0
        body.font = .systemFont(ofSize: 14)
        body.textColor = .secondaryLabel
        let citationTitle = UILabel()
        citationTitle.text = "引用链接"
        citationTitle.font = .systemFont(ofSize: 13, weight: .medium)
        citationTitle.textColor = .tertiaryLabel
        let links = UIStackView()
        links.axis = .vertical
        links.spacing = 2
        diseaseLinks.forEach { links.addArrangedSubview(citationLink($0)) }
        card.addSubview(title); card.addSubview(body); card.addSubview(citationTitle); card.addSubview(links)
        title.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(16) }
        body.snp.makeConstraints { $0.top.equalTo(title.snp.bottom).offset(10); $0.leading.trailing.equalToSuperview().inset(16) }
        citationTitle.snp.makeConstraints { $0.top.equalTo(body.snp.bottom).offset(14); $0.leading.trailing.equalToSuperview().inset(16) }
        links.snp.makeConstraints { $0.top.equalTo(citationTitle.snp.bottom).offset(5); $0.leading.trailing.bottom.equalToSuperview().inset(10) }
        return card
    }

    private func citationLink(_ link: DiseaseLink) -> UIButton {
        let button = UIButton(type: .system)
        button.contentHorizontalAlignment = .leading
        button.tag = diseaseLinks.firstIndex(of: link) ?? 0
        button.addTarget(self, action: #selector(openDiseaseLink(_:)), for: .touchUpInside)
        let text = UILabel()
        text.text = "WHO · \(link.title)"
        text.textColor = AppColor.primary
        text.font = .systemFont(ofSize: 13)
        let arrow = UIImageView(image: UIImage(systemName: "arrow.up.right"))
        arrow.tintColor = AppColor.primary
        arrow.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 11, weight: .semibold)
        button.addSubview(text); button.addSubview(arrow)
        button.snp.makeConstraints { $0.height.equalTo(27) }
        text.snp.makeConstraints { $0.leading.equalToSuperview().inset(8); $0.centerY.equalToSuperview() }
        arrow.snp.makeConstraints { $0.leading.equalTo(text.snp.trailing).offset(4); $0.centerY.equalToSuperview(); $0.trailing.lessThanOrEqualToSuperview().inset(8) }
        return button
    }

    @objc private func openMeasurement() {
        let destination: UIViewController = StartupStore.shared.hasCompletedFirstMeasurementGuide
            ? MeasurementViewController()
            : PulseGuideViewController()
        destination.hidesBottomBarWhenPushed = true

        navigationController?.pushViewController(destination, animated: true)
    }

    @objc private func openPulseInformation() {
        navigationController?.pushViewController(HealthInformationViewController(topic: .pulseEstimate), animated: true)
    }

    @objc private func openReports() {
        guard let latest = HealthStore.shared.pulseRecords.first else {
            navigationController?.pushViewController(HealthRecordsViewController(kind: .pulse), animated: true)
            return
        }
        navigationController?.pushViewController(PulseReportViewController(estimate: latest), animated: true)
    }

    @objc private func openDiseaseLink(_ sender: UIButton) {
        guard diseaseLinks.indices.contains(sender.tag) else { return }
        let link = diseaseLinks[sender.tag]
        navigationController?.pushViewController(WebViewController(title: link.title, url: link.url), animated: true)
    }
}

private struct DiseaseLink: Equatable {
    let title: String
    let subtitle: String
    let symbol: String
    let url: String
}

private final class MiniTrendView: UIView {
    var values: [CGFloat] = [] {
        didSet { setNeedsDisplay() }
    }

    private let tint: UIColor

    init(tintColor: UIColor) {
        tint = tintColor
        super.init(frame: .zero)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) { nil }

    override func draw(_ rect: CGRect) {
        guard values.count > 1, let context = UIGraphicsGetCurrentContext() else { return }
        let minimum = values.min() ?? 0
        let maximum = values.max() ?? 1
        let range = max(maximum - minimum, 1)
        let path = UIBezierPath()
        for (index, value) in values.enumerated() {
            let x = rect.minX + rect.width * CGFloat(index) / CGFloat(values.count - 1)
            let y = rect.maxY - ((value - minimum) / range) * rect.height
            index == 0 ? path.move(to: CGPoint(x: x, y: y)) : path.addLine(to: CGPoint(x: x, y: y))
        }
        context.setStrokeColor(tint.cgColor)
        context.setLineWidth(2)
        context.setLineCap(.round)
        context.addPath(path.cgPath)
        context.strokePath()
    }
}
