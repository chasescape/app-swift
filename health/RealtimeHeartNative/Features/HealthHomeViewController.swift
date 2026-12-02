import SnapKit
import UIKit

/// 健康模块首页：空态 / 非空态（有测量报告）。
final class HealthHomeViewController: UIViewController {
    /// 临时强制非空态预览；看完改回 `false`
    static let isForceFilledPreview = false
    private static var forceFilledPreview: Bool { isForceFilledPreview }
    static var previewReportsForUI: [HealthScanReport] { previewReports }

    private let scrollView = UIScrollView()
    private let refreshControl = UIRefreshControl()
    private let contentStack = UIStackView()
    private var cloudSyncObserver: NSObjectProtocol?
    private var membershipObserver: NSObjectProtocol?
    private var topBarTopConstraint: Constraint?
    private let scanLineView = UIImageView()
    private var scanLineTopConstraint: Constraint?
    private var scanRegionHeight: CGFloat = 0
    private var isScanAnimating = false
    private var isHomeVisible = false
    private static let scanAnimationKey = "health.home.scanLoop"
    /// 历史血压趋势：7 / 30 / 90 天（仅本地筛 `displayReports`，不改列表接口）
    private var bloodPressureTrendDays = 7
    private weak var bloodPressureTrendChart: HealthBPTrendScrollChartView?
    private weak var bloodPressureTrendBlurMask: MembershipReportBlurMaskView?
    private var isShowingTrialPreview: Bool {
        !HGMemberCenter.shared.isVip
            && HGMembershipGate.hasCompletedOneTimeHealthMeasurementTrial
            && HealthStore.shared.scanReports.isEmpty
    }
    private var usesPreviewReports: Bool { Self.forceFilledPreview || isShowingTrialPreview }
    private var latestReport: HealthScanReport? {
        if usesPreviewReports { return Self.previewReports.first }
        return HealthStore.shared.latestScanReport
    }
    private var displayReports: [HealthScanReport] {
        if usesPreviewReports { return Self.previewReports }
        return HealthStore.shared.scanReports
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColor.background
        edgesForExtendedLayout = .all
        extendedLayoutIncludesOpaqueBars = true
        navigationController?.view.backgroundColor = AppColor.background
        configureScroll()
        cloudSyncObserver = NotificationCenter.default.addObserver(
            forName: .healthCloudReportsDidSync,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.applyHealthDataFromStore()
        }
        membershipObserver = NotificationCenter.default.addObserver(
            forName: .hgMembershipDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.applyHealthDataFromStore()
        }
        reloadContent()
    }

    deinit {
        if let cloudSyncObserver {
            NotificationCenter.default.removeObserver(cloudSyncObserver)
        }
        if let membershipObserver {
            NotificationCenter.default.removeObserver(membershipObserver)
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.view.backgroundColor = AppColor.background
        applyHealthDataFromStore()
        syncCloudMeasurementsIfNeeded()
    }

    /// 本地 / 云端合并后的数据刷新 UI（不发起网络）
    private func applyHealthDataFromStore() {
        reloadContent()
        refreshBloodPressureTrendChart()
    }

    private func syncCloudMeasurementsIfNeeded() {
        guard !usesPreviewReports else { return }
        HealthStore.shared.refreshCloudMeasurements { [weak self] _ in
            self?.applyHealthDataFromStore()
        }
    }

    @objc private func pullToRefreshHealthHome() {
        guard !usesPreviewReports else {
            refreshControl.endRefreshing()
            return
        }
        HealthStore.shared.refreshCloudMeasurements(force: true) { [weak self] _ in
            self?.applyHealthDataFromStore()
            self?.refreshControl.endRefreshing()
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        isHomeVisible = true
        view.layoutIfNeeded()
        HGAnalytics.BloodPressureTab.track(HGAnalyticsState.BloodTab.tabShow)
        startScanAnimationIfNeeded()
        // 健康 Tab 再次尝试（主 Tab 壳层已触发；此处仅兜底）
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            guard let self else { return }
            HealthRatePromptPresenter.presentIfNeeded(from: self)
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        topBarTopConstraint?.update(offset: max(view.safeAreaInsets.top, 20) + 4)
        // 顶部手动贴顶；底部避开 TabBar / Home Indicator
        let bottom = view.safeAreaInsets.bottom + 12
        if scrollView.contentInset.bottom != bottom {
            scrollView.contentInset.bottom = bottom
            scrollView.verticalScrollIndicatorInsets.bottom = bottom
        }
        if let region = scanLineView.superview {
            let height = region.bounds.height
            if isHomeVisible, height > 40,
               (abs(height - scanRegionHeight) > 1 || scanLineView.layer.animation(forKey: Self.scanAnimationKey) == nil) {
                startScanAnimationIfNeeded()
            }
        }
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .darkContent }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        isHomeVisible = false
        stopScanAnimation()
    }

    // MARK: - Layout shell

    private func configureScroll() {
        scrollView.alwaysBounceVertical = true
        refreshControl.addTarget(self, action: #selector(pullToRefreshHealthHome), for: .valueChanged)
        scrollView.refreshControl = refreshControl
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.contentInset = .zero
        scrollView.scrollIndicatorInsets = .zero
        scrollView.backgroundColor = AppColor.background
        contentStack.axis = .vertical
        contentStack.alignment = .fill
        contentStack.spacing = 0
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }
        contentStack.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.leading.trailing.equalTo(view)
            $0.width.equalTo(view)
        }
    }

    private func reloadContent() {
        stopScanAnimation()
        scanLineView.removeFromSuperview()
        contentStack.arrangedSubviews.forEach {
            contentStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        if !usesPreviewReports, HealthStore.shared.shouldDeferHealthHomeEmptyState {
            contentStack.addArrangedSubview(makeCloudListLoadingPlaceholder())
            return
        }
        let report = latestReport
        contentStack.addArrangedSubview(makeHeroSection(report: report))
        contentStack.setCustomSpacing(28, after: contentStack.arrangedSubviews.last!)
        if let report {
            contentStack.addArrangedSubview(makeSectionTitle("历史血压趋势"))
            contentStack.setCustomSpacing(12, after: contentStack.arrangedSubviews.last!)
            contentStack.addArrangedSubview(makeBloodPressureTrendCard())
            contentStack.setCustomSpacing(28, after: contentStack.arrangedSubviews.last!)
            contentStack.addArrangedSubview(makeSectionTitle("最后一次测量", trailing: updatedTimeText(report.measuredAt)))
            contentStack.setCustomSpacing(12, after: contentStack.arrangedSubviews.last!)
            contentStack.addArrangedSubview(makeLastMeasurementCard(report: report))
            contentStack.setCustomSpacing(16, after: contentStack.arrangedSubviews.last!)
            contentStack.addArrangedSubview(makeWellbeingCard(report: report))
            contentStack.setCustomSpacing(28, after: contentStack.arrangedSubviews.last!)
            contentStack.addArrangedSubview(makeHistoryHeader())
            contentStack.setCustomSpacing(12, after: contentStack.arrangedSubviews.last!)
            contentStack.addArrangedSubview(makeHistoryListSection())
        } else {
            contentStack.addArrangedSubview(makeSectionTitle("最后一次测量"))
            contentStack.setCustomSpacing(12, after: contentStack.arrangedSubviews.last!)
            contentStack.addArrangedSubview(makeLastMeasurementCard(report: nil))
            contentStack.setCustomSpacing(16, after: contentStack.arrangedSubviews.last!)
            contentStack.addArrangedSubview(makeWellbeingCard(report: nil))
            contentStack.setCustomSpacing(28, after: contentStack.arrangedSubviews.last!)
            contentStack.addArrangedSubview(makeHistoryHeader())
            contentStack.setCustomSpacing(12, after: contentStack.arrangedSubviews.last!)
            contentStack.addArrangedSubview(makeHistoryEmptyCard())
        }
    }

    private func updatedTimeText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy.MM.dd HH:mm更新"
        return formatter.string(from: date)
    }

    // MARK: - Hero

    /// 图内渐变顶边（设计稿 y=444），约在图高 1332/1581
    private static let renxiangButtonLineRatio: CGFloat = 1332.0 / 1581.0
    /// 设计稿 hero：375×527（与整图 1125×1581 同比例）
    private static let heroDesignHeight: CGFloat = 527
    private static let heroDesignWidth: CGFloat = 375

    /// 空态男女均使用居中人物图；非空态继续使用右侧人物图。
    private static func heroBackgroundImageName(isEmpty: Bool, isFemale: Bool) -> String {
        if isEmpty {
            return isFemale ? "health_home_renxiang_bg" : "health_home_renxiang_man_centered"
        }
        return isFemale ? "health_home_renxiang2_bg" : "health_home_renxiang2_man"
    }

    private static func scanLayout(isCentered: Bool) -> (topRatio: CGFloat, heightRatio: CGFloat, leadingRatio: CGFloat, widthRatio: CGFloat) {
        if isCentered {
            // 男女空态：扫光 x=34 w=307；取景框 y=210…404
            return (
                topRatio: 210 / heroDesignHeight,
                heightRatio: (404 - 210) / heroDesignHeight,
                leadingRatio: 34 / heroDesignWidth,
                widthRatio: 307 / heroDesignWidth
            )
        } else {
            // 非空态：扫光 x=99 w=307；取景框 y=210…381（人像右移）
            return (
                topRatio: 210 / heroDesignHeight,
                heightRatio: (381 - 210) / heroDesignHeight,
                leadingRatio: 99 / heroDesignWidth,
                widthRatio: 307 / heroDesignWidth
            )
        }
    }

    private func makeHeroSection(report: HealthScanReport?) -> UIView {
        let container = UIView()
        let isEmpty = report == nil
        let isFemale = HealthStore.shared.profile.gender == "女"
        let imageName = Self.heroBackgroundImageName(isEmpty: isEmpty, isFemale: isFemale)

        let heroImage = UIImageView(image: UIImage(named: imageName))
        heroImage.contentMode = .scaleAspectFill
        heroImage.clipsToBounds = true
        container.addSubview(heroImage)
        heroImage.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(heroImage.snp.width).multipliedBy(1581.0 / 1125.0)
            $0.bottom.equalToSuperview()
        }

        // 扫光跟随实际人物图：男女空态居中，非空态右移。
        let scanLayout = Self.scanLayout(isCentered: isEmpty)

        let scanTopGuide = UILayoutGuide()
        container.addLayoutGuide(scanTopGuide)
        scanTopGuide.snp.makeConstraints {
            $0.top.leading.trailing.equalTo(heroImage)
            $0.height.equalTo(heroImage.snp.height).multipliedBy(scanLayout.topRatio)
        }

        let scanLeadingGuide = UILayoutGuide()
        container.addLayoutGuide(scanLeadingGuide)
        scanLeadingGuide.snp.makeConstraints {
            $0.leading.equalTo(heroImage)
            $0.width.equalTo(heroImage.snp.width).multipliedBy(scanLayout.leadingRatio)
        }

        let scanRegion = UIView()
        scanRegion.clipsToBounds = true
        scanRegion.isUserInteractionEnabled = false
        container.addSubview(scanRegion)
        scanRegion.snp.makeConstraints {
            $0.top.equalTo(scanTopGuide.snp.bottom)
            $0.leading.equalTo(scanLeadingGuide.snp.trailing)
            $0.width.equalTo(heroImage.snp.width).multipliedBy(scanLayout.widthRatio)
            $0.height.equalTo(heroImage.snp.height).multipliedBy(scanLayout.heightRatio)
        }

        scanLineView.image = UIImage(named: "health_module_scan_line")
        scanLineView.contentMode = .scaleAspectFit
        scanLineView.alpha = 0
        scanRegion.addSubview(scanLineView)
        scanLineView.snp.makeConstraints {
            scanLineTopConstraint = $0.top.equalToSuperview().constraint
            $0.centerX.equalToSuperview()
            $0.width.equalToSuperview()
            $0.height.equalTo(36)
        }

        let topBar = makeTopBar()
        container.addSubview(topBar)
        topBar.snp.makeConstraints {
            topBarTopConstraint = $0.top.equalToSuperview().offset(54).constraint
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(30)
        }

        var scoreCard: UIView?
        if let report {
            let card = makeScoreCard(report)
            scoreCard = card
            container.addSubview(card)
            card.snp.makeConstraints {
                $0.leading.equalToSuperview().inset(16)
                $0.centerY.equalTo(scanRegion)
                $0.width.equalTo(120)
            }
        }

        let lineGuide = UILayoutGuide()
        container.addLayoutGuide(lineGuide)
        lineGuide.snp.makeConstraints {
            $0.top.leading.trailing.equalTo(heroImage)
            $0.height.equalTo(heroImage.snp.height).multipliedBy(Self.renxiangButtonLineRatio)
        }

        let measureButton: UIButton = {
            if report == nil {
                return PrimaryShineButton(title: "立即测量", enablesBreathing: true)
            }
            return PrimaryShineButton(title: "重新测量")
        }()
        measureButton.addTarget(self, action: #selector(startMeasure), for: .touchUpInside)
        container.addSubview(measureButton)
        measureButton.snp.makeConstraints {
            $0.top.equalTo(lineGuide.snp.bottom)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(56)
        }

        let disclaimer = UILabel()
        disclaimer.text = "本内容不用于医疗诊断与处方，仅供日常健康参考"
        disclaimer.font = .systemFont(ofSize: 12)
        disclaimer.textColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)
        disclaimer.textAlignment = .center
        container.addSubview(disclaimer)
        disclaimer.snp.makeConstraints {
            $0.top.equalTo(measureButton.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.bottom.lessThanOrEqualTo(heroImage.snp.bottom).offset(-8)
        }

        container.bringSubviewToFront(topBar)
        if let scoreCard { container.bringSubviewToFront(scoreCard) }
        container.bringSubviewToFront(measureButton)
        container.bringSubviewToFront(disclaimer)
        return container
    }

    private func makeScoreCard(_ report: HealthScanReport) -> UIView {
        let card = UIView()
        card.backgroundColor = UIColor.white.withAlphaComponent(isShowingTrialPreview ? 0.28 : 0.55)
        card.layer.cornerRadius = 20
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor.white.cgColor

        let caption = UILabel()
        caption.text = "上次测量得分"
        caption.font = .systemFont(ofSize: 15)
        caption.textColor = UIColor.black.withAlphaComponent(0.7)

        let score = UILabel()
        score.text = "\(report.score)"
        score.font = UIFont(name: "DINAlternate-Bold", size: 50) ?? .systemFont(ofSize: 50, weight: .bold)
        score.textColor = report.scoreTone.uiColor

        let unit = UILabel()
        unit.text = "分"
        unit.font = .systemFont(ofSize: 18)
        unit.textColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)

        let scoreRow = UIView()
        scoreRow.addSubview(score)
        scoreRow.addSubview(unit)
        score.snp.makeConstraints { $0.leading.top.bottom.equalToSuperview() }
        unit.snp.makeConstraints { $0.leading.equalTo(score.snp.trailing).offset(2); $0.bottom.equalTo(score).offset(-6) }

        let level = attributedPair(prefix: "整体状态: ", value: report.scoreLevel)

        let stack = UIStackView(arrangedSubviews: [caption, scoreRow, level])
        stack.axis = .vertical
        stack.alignment = .leading
        stack.spacing = 6
        stack.setCustomSpacing(10, after: caption)
        stack.setCustomSpacing(12, after: scoreRow)
        card.addSubview(stack)
        stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 16, left: 14, bottom: 14, right: 10)) }
        addTrialBlurMask(
            to: card,
            topOffset: 40,
            backdropColor: UIColor(red: 210 / 255, green: 239 / 255, blue: 241 / 255, alpha: 1),
            entrance: .homeScoreMask
        )
        return card
    }

    private func attributedPair(prefix: String, value: String) -> UILabel {
        let label = UILabel()
        let text = NSMutableAttributedString(
            string: prefix,
            attributes: [
                .font: UIFont.systemFont(ofSize: 13),
                .foregroundColor: UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
            ]
        )
        text.append(NSAttributedString(
            string: value,
            attributes: [
                .font: UIFont.systemFont(ofSize: 13, weight: .medium),
                .foregroundColor: AppColor.text
            ]
        ))
        label.attributedText = text
        return label
    }

    private func makeTopBar() -> UIView {
        let bar = UIView()

        let help = UIButton(type: .system)
        help.setImage(UIImage(systemName: "questionmark.circle"), for: .normal)
        help.tintColor = AppColor.text
        help.backgroundColor = UIColor.white.withAlphaComponent(0.8)
        help.layer.cornerRadius = 15
        help.layer.borderWidth = 1
        help.layer.borderColor = UIColor.white.cgColor
        help.addTarget(self, action: #selector(openHelp), for: .touchUpInside)
        bar.addSubview(help)
        help.snp.makeConstraints {
            $0.trailing.centerY.equalToSuperview()
            $0.size.equalTo(30)
        }

        HGMemberCenter.shared.applyLocalExpiryIfNeeded()
        guard !HGMemberCenter.shared.isVip else { return bar }

        let vip = UIButton(type: .custom)
        vip.setImage(UIImage(named: "health_home_vip_badge"), for: .normal)
        vip.imageView?.contentMode = .scaleAspectFit
        vip.adjustsImageWhenHighlighted = true
        vip.addTarget(self, action: #selector(openVIP), for: .touchUpInside)
        bar.addSubview(vip)
        // 切图 210×90@3x → 70×30pt
        vip.snp.makeConstraints {
            $0.trailing.equalTo(help.snp.leading).offset(-8)
            $0.centerY.equalToSuperview()
            $0.width.equalTo(70)
            $0.height.equalTo(30)
        }

        return bar
    }

    // MARK: - Last measurement (empty)

    private func makeSectionTitle(_ text: String, trailing: String? = nil) -> UIView {
        let wrap = UIView()
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.textColor = AppColor.text
        wrap.addSubview(label)
        label.snp.makeConstraints { $0.leading.equalToSuperview().inset(17); $0.top.bottom.equalToSuperview() }
        if let trailing {
            let trail = UILabel()
            trail.text = trailing
            trail.font = .systemFont(ofSize: 14)
            trail.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
            wrap.addSubview(trail)
            trail.snp.makeConstraints { $0.trailing.equalToSuperview().inset(16); $0.centerY.equalToSuperview() }
        }
        return wrap
    }

    private func padded(_ view: UIView, insets: UIEdgeInsets = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)) -> UIView {
        let wrap = UIView()
        wrap.addSubview(view)
        view.snp.makeConstraints { $0.edges.equalToSuperview().inset(insets) }
        return wrap
    }

    private func makeGlassCard() -> UIView {
        let card = HealthHomeGlassCardView(usesTrialGradient: isShowingTrialPreview)
        if !isShowingTrialPreview {
            card.backgroundColor = UIColor.white.withAlphaComponent(0.72)
        }
        card.layer.cornerRadius = 20
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor.white.cgColor
        return card
    }

    private func makeBloodPressureTrendCard() -> UIView {
        let card = makeGlassCard()
        card.snp.makeConstraints { $0.height.equalTo(240) }

        let unit = UILabel()
        unit.text = "单位: mmHg"
        unit.font = .systemFont(ofSize: 13)
        unit.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        card.addSubview(unit)
        unit.snp.makeConstraints { $0.top.equalToSuperview().offset(28); $0.trailing.equalToSuperview().inset(16) }

        let segment = UISegmentedControl(items: ["7天", "30天", "90天"])
        segment.selectedSegmentIndex = Self.trendSegmentIndex(for: bloodPressureTrendDays)
        segment.setTitleTextAttributes([.font: UIFont.systemFont(ofSize: 12, weight: .medium)], for: .normal)
        segment.addTarget(self, action: #selector(bloodPressureTrendRangeChanged(_:)), for: .valueChanged)
        card.addSubview(segment)
        segment.snp.makeConstraints {
            $0.leading.equalToSuperview().inset(16)
            $0.centerY.equalTo(unit)
            $0.width.equalTo(168)
        }

        let chart = HealthBPTrendScrollChartView()
        chart.configure(
            points: trendPoints(days: bloodPressureTrendDays),
            latestTipText: latestReport.map { "最后一次\n\($0.bloodPressureText) mmHg" }
        )
        bloodPressureTrendChart = chart
        card.addSubview(chart)
        chart.snp.makeConstraints {
            $0.top.equalToSuperview().offset(63)
            $0.leading.trailing.equalToSuperview().inset(12)
            $0.bottom.equalToSuperview().inset(16)
        }
        bloodPressureTrendBlurMask = addTrialBlurMask(
            to: card, topOffset: 61, entrance: .homeBloodPressureTrendMask
        )
        return padded(card)
    }

    private static let bloodPressureTrendDayOptions = [7, 30, 90]

    private static func trendSegmentIndex(for days: Int) -> Int {
        bloodPressureTrendDayOptions.firstIndex(of: days) ?? 0
    }

    @objc private func bloodPressureTrendRangeChanged(_ sender: UISegmentedControl) {
        let index = sender.selectedSegmentIndex
        guard index >= 0, index < Self.bloodPressureTrendDayOptions.count else { return }
        bloodPressureTrendDays = Self.bloodPressureTrendDayOptions[index]
        refreshBloodPressureTrendChart()
    }

    private func refreshBloodPressureTrendChart() {
        bloodPressureTrendChart?.configure(
            points: trendPoints(days: bloodPressureTrendDays),
            latestTipText: latestReport.map { "最后一次\n\($0.bloodPressureText) mmHg" }
        )
        bloodPressureTrendBlurMask?.refreshBlurredContent()
    }

    /// 每次测量一根柱（时间升序）；横轴可左右拖动查看
    private func trendPoints(days: Int) -> [(sys: Int, dia: Int, label: String)] {
        let windowDays = max(days, 1)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let start = calendar.date(byAdding: .day, value: -(windowDays - 1), to: today) ?? .distantPast
        let reports = displayReports
            .filter { $0.measuredAt >= start }
            .sorted { $0.measuredAt < $1.measuredAt }
        if reports.isEmpty, let latest = latestReport {
            return [
                (
                    latest.systolic,
                    latest.diastolic,
                    trendAxisLabel(for: latest.measuredAt, windowDays: windowDays, compact: false)
                ),
            ]
        }
        let compact = reports.count > 12
        return reports.map { report in
            (
                report.systolic,
                report.diastolic,
                trendAxisLabel(for: report.measuredAt, windowDays: windowDays, compact: compact)
            )
        }
    }

    private func trendAxisLabel(for date: Date, windowDays: Int, compact: Bool) -> String {
        let calendar = Calendar.current
        let time = DateFormatter()
        time.dateFormat = "HH:mm"
        if calendar.isDateInToday(date) {
            return time.string(from: date)
        }
        let day = DateFormatter()
        day.dateFormat = "M/d"
        if compact || windowDays > 14 {
            return day.string(from: date)
        }
        return "\(day.string(from: date)) \(time.string(from: date))"
    }

    private func makeLastMeasurementCard(report: HealthScanReport?) -> UIView {
        let card = makeGlassCard()
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 0
        card.addSubview(stack)
        stack.snp.makeConstraints { $0.edges.equalToSuperview() }

        stack.addArrangedSubview(makeBloodPressureHeader(report: report))
        stack.addArrangedSubview(makeDivider())
        stack.addArrangedSubview(makeMetricPairRow(
            left: metricTuple("HRV", report.map { "\($0.hrv)" }, "ms", "高 HRV，自主神经调节佳", "health_home_metric_hrv", report.map { HealthMetricBands.evaluate(.hrv, value: Double($0.hrv)).tone }),
            right: metricTuple("心率", report.map { "\($0.heartRate)" }, "bpm", "心率参考：60～100 次 / 分", "health_home_metric_heart", report.map { HealthMetricBands.evaluate(.heartRate, value: Double($0.heartRate)).tone })
        ))
        stack.addArrangedSubview(makeDivider())
        stack.addArrangedSubview(makeMetricPairRow(
            left: metricTuple("心律不齐", report.map { "\($0.arrhythmia)" }, "次", "焦虑或咖啡因都会影响该值", "health_home_metric_arrhythmia", .neutral),
            right: metricTuple("呼吸频率", report.map { "\($0.breathRate)" }, "次/分", "呼吸参考：12～25 次 / 分", "health_home_metric_breath", report.map { HealthMetricBands.evaluate(.breathRate, value: Double($0.breathRate)).tone })
        ))
        stack.addArrangedSubview(makeDivider())
        stack.addArrangedSubview(makeMetricPairRow(
            left: metricTuple("心脏负荷", report.map { "\($0.heartLoad)" }, "dE", "反映心肌负荷，运动后会升高", "health_home_metric_load", report.map { HealthMetricBands.evaluate(.cardiacWorkload, value: Double($0.heartLoad)).tone }),
            right: metricTuple("血管容量", report.map { "\($0.vesselVolume)" }, "秒", "血液弹性指标，烟酒影响结果", "health_home_metric_vessel", report.map { HealthMetricBands.evaluate(.vascularCapacity, value: Double($0.vesselVolume)).tone })
        ))

        addTrialBlurMask(to: card, topOffset: 42, entrance: .homeBloodPressureMask)
        return padded(card)
    }

    private func makeBloodPressureHeader(report: HealthScanReport?) -> UIView {
        let row = UIView()
        row.snp.makeConstraints { $0.height.equalTo(105) }

        let title = UILabel()
        title.text = "血压"
        title.font = .systemFont(ofSize: 16, weight: .medium)
        title.textColor = AppColor.text
        row.addSubview(title)
        title.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(15) }

        let value = UILabel()
        value.text = report?.bloodPressureText ?? "--/--"
        value.font = UIFont(name: "DINAlternate-Bold", size: 28) ?? .systemFont(ofSize: 28, weight: .bold)
        if let report {
            let sys = HealthMetricBands.evaluate(.systolic, value: Double(report.systolic)).tone
            let dia = HealthMetricBands.evaluate(.diastolic, value: Double(report.diastolic)).tone
            value.textColor = HealthMetricBands.worse(sys, dia).uiColor
        } else {
            value.textColor = AppColor.text
        }
        row.addSubview(value)
        value.snp.makeConstraints { $0.leading.equalToSuperview().inset(16); $0.top.equalTo(title.snp.bottom).offset(12) }

        let unit = UILabel()
        unit.text = "mmHg"
        unit.font = .systemFont(ofSize: 14)
        unit.textColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)
        row.addSubview(unit)
        unit.snp.makeConstraints { $0.leading.equalTo(value.snp.trailing).offset(4); $0.bottom.equalTo(value).offset(-2) }

        let spectrum = UIImageView(image: UIImage(named: "health_home_bp_scale"))
        spectrum.contentMode = .scaleAspectFit
        row.addSubview(spectrum)
        spectrum.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(16)
            $0.centerY.equalTo(value)
            $0.width.equalTo(146)
            $0.height.equalTo(7)
        }

        if let report {
            let arrow = UIImageView(image: UIImage(named: "health_home_bp_arrow"))
            arrow.contentMode = .scaleAspectFit
            row.addSubview(arrow)
            let progress = CGFloat(report.bloodPressureScaleProgress)
            arrow.snp.makeConstraints {
                // 下调 5pt，箭头尖与色条略重叠
                $0.bottom.equalTo(spectrum.snp.top).offset(3)
                $0.centerX.equalTo(spectrum.snp.leading).offset(146 * progress)
                $0.size.equalTo(CGSize(width: 13, height: 12))
            }
        }
        return row
    }

    private func metricTuple(
        _ title: String,
        _ value: String?,
        _ unit: String,
        _ tip: String,
        _ imageName: String,
        _ tone: HealthMetricTone?
    ) -> (String, String, String, String, String, HealthMetricTone?) {
        (title, value ?? "--", unit, tip, imageName, tone)
    }

    private func makeMetricPairRow(
        left: (String, String, String, String, String, HealthMetricTone?),
        right: (String, String, String, String, String, HealthMetricTone?)
    ) -> UIView {
        let row = UIView()
        row.snp.makeConstraints { $0.height.equalTo(127) }

        let leftCell = makeMetricCell(title: left.0, value: left.1, unit: left.2, tip: left.3, imageName: left.4, tone: left.5)
        let rightCell = makeMetricCell(title: right.0, value: right.1, unit: right.2, tip: right.3, imageName: right.4, tone: right.5)
        row.addSubview(leftCell)
        row.addSubview(rightCell)
        leftCell.snp.makeConstraints {
            $0.leading.top.bottom.equalToSuperview()
            $0.width.equalToSuperview().multipliedBy(0.5)
        }
        rightCell.snp.makeConstraints {
            $0.trailing.top.bottom.equalToSuperview()
            $0.width.equalToSuperview().multipliedBy(0.5)
        }
        return row
    }

    private func makeMetricCell(title: String, value: String, unit: String, tip: String, imageName: String, tone: HealthMetricTone?) -> UIView {
        let cell = UIView()
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        titleLabel.textColor = AppColor.text
        cell.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { $0.top.equalToSuperview().offset(24); $0.leading.equalToSuperview().inset(16) }

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = UIFont(name: "DINAlternate-Bold", size: 28) ?? .systemFont(ofSize: 28, weight: .bold)
        valueLabel.textColor = (tone ?? .neutral).uiColor
        cell.addSubview(valueLabel)
        valueLabel.snp.makeConstraints { $0.leading.equalTo(titleLabel); $0.top.equalTo(titleLabel.snp.bottom).offset(12) }

        let unitLabel = UILabel()
        unitLabel.text = unit
        unitLabel.font = .systemFont(ofSize: 14)
        unitLabel.textColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)
        cell.addSubview(unitLabel)
        unitLabel.snp.makeConstraints { $0.leading.equalTo(valueLabel.snp.trailing).offset(4); $0.bottom.equalTo(valueLabel).offset(-2) }

        let tipLabel = UILabel()
        tipLabel.text = tip
        tipLabel.font = .systemFont(ofSize: 11)
        tipLabel.textColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)
        tipLabel.numberOfLines = 2
        cell.addSubview(tipLabel)
        tipLabel.snp.makeConstraints {
            $0.leading.equalTo(titleLabel)
            $0.trailing.equalToSuperview().inset(8)
            $0.top.equalTo(valueLabel.snp.bottom).offset(10)
        }

        let deco = UIImageView(image: UIImage(named: imageName))
        deco.contentMode = .scaleAspectFit
        cell.addSubview(deco)
        deco.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(32)
            $0.centerY.equalTo(valueLabel)
            $0.width.equalTo(55)
            $0.height.equalTo(32)
        }
        return cell
    }

    private func makeDivider() -> UIView {
        let wrap = UIView()
        let line = UIView()
        line.backgroundColor = UIColor.black.withAlphaComponent(0.06)
        wrap.addSubview(line)
        line.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.centerY.equalToSuperview()
            $0.height.equalTo(1)
        }
        wrap.snp.makeConstraints { $0.height.equalTo(1) }
        return wrap
    }

    // MARK: - Wellbeing

    private func makeWellbeingCard(report: HealthScanReport?) -> UIView {
        let card = makeGlassCard()
        card.snp.makeConstraints { $0.height.equalTo(report == nil ? 151 : 219) }

        let title = UILabel()
        title.text = "身心评估"
        title.font = .systemFont(ofSize: 16, weight: .medium)
        title.textColor = AppColor.text
        card.addSubview(title)
        title.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(15) }

        let gauges = UIStackView()
        gauges.axis = .horizontal
        gauges.distribution = .fillEqually
        gauges.spacing = 8
        let items: [(String, Int?, HealthMetricKind?)] = [
            ("压力", report?.stress, .stressIndex),
            ("精力", report?.energy, nil),
            ("活力", report?.vitality, .vitalityIndex)
        ]
        items.forEach { gauges.addArrangedSubview(makeGauge(title: $0.0, percent: $0.1, kind: $0.2)) }
        card.addSubview(gauges)
        gauges.snp.makeConstraints {
            $0.top.equalTo(title.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(12)
            if report == nil {
                $0.bottom.equalToSuperview().inset(12)
            } else {
                $0.height.equalTo(80)
            }
        }

        if report != nil {
            let assessment = UILabel()
            assessment.numberOfLines = 0
            let paragraph = NSMutableParagraphStyle()
            paragraph.lineSpacing = 3
            assessment.attributedText = NSAttributedString(
                string: "压力、焦虑、活力为自我评估百分比：压力、焦虑数值越低身心越放松；活力越高精力越充沛。结果受情绪、休息、生活节奏影响，建议和自身长期数据对比。",
                attributes: [
                    .font: UIFont.systemFont(ofSize: 11),
                    .foregroundColor: UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1),
                    .paragraphStyle: paragraph,
                ]
            )
            card.addSubview(assessment)
            assessment.snp.makeConstraints {
                $0.top.equalTo(gauges.snp.bottom).offset(12)
                $0.leading.trailing.equalToSuperview().inset(15)
                $0.bottom.lessThanOrEqualToSuperview().inset(15)
            }
        }
        addTrialBlurMask(to: card, topOffset: 42, entrance: .homeWellbeingMask)
        return padded(card)
    }

    private func makeGauge(title: String, percent: Int?, kind: HealthMetricKind?) -> UIView {
        let wrap = UIView()
        let gauge = UIImageView(image: UIImage(named: "health_home_gauge_line"))
        gauge.contentMode = .scaleAspectFit
        wrap.addSubview(gauge)
        gauge.snp.makeConstraints {
            $0.top.centerX.equalToSuperview()
            $0.width.equalTo(89)
            $0.height.equalTo(49)
        }

        if let percent {
            HealthGaugeNeedle.attach(to: wrap, gauge: gauge, percent: percent)
        }

        let value = UILabel()
        let tone: HealthMetricTone? = {
            guard let percent, let kind else { return nil }
            return HealthMetricBands.evaluate(kind, value: Double(percent)).tone
        }()
        value.attributedText = Self.wellbeingPercentText(percent.map { "\($0)" } ?? "--", tone: tone)
        value.textAlignment = .center
        wrap.addSubview(value)
        value.snp.makeConstraints {
            $0.centerX.equalTo(gauge)
            $0.bottom.equalTo(gauge).offset(-2)
        }
        if percent != nil {
            wrap.bringSubviewToFront(value)
        }

        let label = UILabel()
        label.text = title
        label.font = .systemFont(ofSize: 14)
        label.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        label.textAlignment = .center
        wrap.addSubview(label)
        label.snp.makeConstraints {
            $0.top.equalTo(gauge.snp.bottom).offset(6)
            $0.centerX.equalToSuperview()
            $0.bottom.lessThanOrEqualToSuperview()
        }
        return wrap
    }

    // MARK: - History empty

    private func makeHistoryHeader() -> UIView {
        let wrap = UIView()
        let title = UILabel()
        title.text = "历史记录"
        title.font = .systemFont(ofSize: 18, weight: .semibold)
        title.textColor = AppColor.text
        wrap.addSubview(title)
        title.snp.makeConstraints { $0.leading.equalToSuperview().inset(17); $0.top.bottom.equalToSuperview() }

        let all = UIControl()
        all.addTarget(self, action: #selector(openAllReports), for: .touchUpInside)
        let allTitle = UILabel()
        allTitle.text = "全部报告"
        allTitle.font = .systemFont(ofSize: 14)
        allTitle.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        let arrow = UIImageView(image: UIImage(named: "health_home_arrow") ?? UIImage(systemName: "chevron.right"))
        arrow.tintColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)
        arrow.contentMode = .scaleAspectFit
        all.addSubview(allTitle)
        all.addSubview(arrow)
        allTitle.snp.makeConstraints {
            $0.leading.top.bottom.equalToSuperview()
        }
        arrow.snp.makeConstraints {
            $0.leading.equalTo(allTitle.snp.trailing).offset(2)
            $0.trailing.equalToSuperview()
            $0.centerY.equalToSuperview()
            $0.size.equalTo(12)
        }
        wrap.addSubview(all)
        all.snp.makeConstraints { $0.trailing.equalToSuperview().inset(16); $0.centerY.equalToSuperview() }
        return wrap
    }

    /// 冷启动预拉云端列表期间占位，避免先渲染「空空如也」再切非空态
    private func makeCloudListLoadingPlaceholder() -> UIView {
        let wrap = UIView()
        wrap.snp.makeConstraints { $0.height.equalTo(360) }
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.color = AppColor.primary
        spinner.startAnimating()
        wrap.addSubview(spinner)
        spinner.snp.makeConstraints { $0.center.equalToSuperview() }
        return wrap
    }

    private func makeHistoryEmptyCard() -> UIView {
        let card = makeGlassCard()
        card.snp.makeConstraints { $0.height.equalTo(250) }

        let box = UIImageView(image: UIImage(named: "health_module_empty_box"))
        box.contentMode = .scaleAspectFit
        box.alpha = 0.35
        card.addSubview(box)
        box.snp.makeConstraints {
            $0.top.equalToSuperview().offset(28)
            $0.centerX.equalToSuperview()
            $0.width.equalTo(99)
            $0.height.equalTo(70)
        }

        let emptyTitle = UILabel()
        emptyTitle.text = "空空如也"
        emptyTitle.font = .systemFont(ofSize: 14, weight: .medium)
        emptyTitle.textColor = AppColor.text
        emptyTitle.textAlignment = .center
        card.addSubview(emptyTitle)
        emptyTitle.snp.makeConstraints { $0.top.equalTo(box.snp.bottom).offset(8); $0.centerX.equalToSuperview() }

        let emptyTip = UILabel()
        emptyTip.text = "点下方按钮开启第一次测量"
        emptyTip.font = .systemFont(ofSize: 12)
        emptyTip.textColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)
        emptyTip.textAlignment = .center
        card.addSubview(emptyTip)
        emptyTip.snp.makeConstraints { $0.top.equalTo(emptyTitle.snp.bottom).offset(10); $0.centerX.equalToSuperview() }

        let start = UIButton(type: .system)
        start.setTitle("立即开始测量", for: .normal)
        start.setTitleColor(.white, for: .normal)
        start.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
        start.backgroundColor = AppColor.primary
        start.layer.cornerRadius = 22
        start.addTarget(self, action: #selector(startMeasure), for: .touchUpInside)
        card.addSubview(start)
        start.snp.makeConstraints {
            $0.bottom.equalToSuperview().inset(28)
            $0.centerX.equalToSuperview()
            $0.width.equalTo(185)
            $0.height.equalTo(44)
        }

        return padded(card, insets: UIEdgeInsets(top: 0, left: 16, bottom: 24, right: 16))
    }

    private func makeHistoryListSection() -> UIView {
        let wrap = UIStackView()
        wrap.axis = .vertical
        wrap.spacing = 12
        let reports = Array(displayReports.prefix(2))
        reports.forEach { wrap.addArrangedSubview(makeHistoryCard($0)) }
        return padded(wrap, insets: UIEdgeInsets(top: 0, left: 16, bottom: 24, right: 16))
    }

    private func openReport(_ report: HealthScanReport) {
        if isShowingTrialPreview {
            presentPaywall(entrance: .homeHistoryMask)
        } else {
            navigationController?.pushViewController(HealthReportViewController(report: report), animated: true)
        }
    }

    private func makeHistoryCard(_ report: HealthScanReport) -> UIView {
        let card = makeGlassCard()
        card.snp.makeConstraints { $0.height.equalTo(122) }
        let hit = UIControl()
        hit.addAction(UIAction { [weak self] _ in self?.openReport(report) }, for: .touchUpInside)
        card.addSubview(hit)
        hit.snp.makeConstraints { $0.edges.equalToSuperview() }

        let emoji = report.scoreTone.scoreLevelEmoji
        let title = UILabel()
        title.text = "\(emoji) 整体状态\(report.scoreLevel)"
        title.font = .systemFont(ofSize: 14)
        title.textColor = AppColor.text
        card.addSubview(title)
        title.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(16) }

        let time = UILabel()
        time.text = relativeTimeText(report.measuredAt)
        time.font = .systemFont(ofSize: 13)
        time.textColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)
        card.addSubview(time)
        time.snp.makeConstraints { $0.centerY.equalTo(title); $0.trailing.equalToSuperview().inset(36) }

        let arrow = UIImageView(image: UIImage(named: "health_home_arrow") ?? UIImage(systemName: "chevron.right"))
        arrow.contentMode = .scaleAspectFit
        card.addSubview(arrow)
        arrow.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(15)
            $0.centerY.equalTo(title)
            $0.size.equalTo(12)
        }

        let divider = UIView()
        divider.backgroundColor = UIColor.black.withAlphaComponent(0.06)
        card.addSubview(divider)
        divider.snp.makeConstraints {
            $0.top.equalToSuperview().offset(57)
            $0.leading.trailing.equalToSuperview().inset(15)
            $0.height.equalTo(1)
        }

        let hrCaption = UILabel()
        hrCaption.text = "心率:"
        hrCaption.font = .systemFont(ofSize: 13)
        hrCaption.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)

        let hrValue = UILabel()
        hrValue.text = "\(report.heartRate)"
        hrValue.font = UIFont(name: "DINAlternate-Bold", size: 24) ?? .systemFont(ofSize: 24, weight: .bold)
        hrValue.textColor = AppColor.text

        let hrUnit = UILabel()
        hrUnit.text = "次 / 分"
        hrUnit.font = .systemFont(ofSize: 13)
        hrUnit.textColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)

        let hrStack = UIStackView(arrangedSubviews: [hrCaption, hrValue, hrUnit])
        hrStack.axis = .horizontal
        hrStack.alignment = .lastBaseline
        hrStack.spacing = 4

        let bpCaption = UILabel()
        bpCaption.text = "血压:"
        bpCaption.font = .systemFont(ofSize: 13)
        bpCaption.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)

        let bpValue = UILabel()
        bpValue.text = report.bloodPressureText
        bpValue.font = UIFont(name: "DINAlternate-Bold", size: 24) ?? .systemFont(ofSize: 24, weight: .bold)
        bpValue.textColor = AppColor.text

        let bpUnit = UILabel()
        bpUnit.text = "mmHg"
        bpUnit.font = .systemFont(ofSize: 13)
        bpUnit.textColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)

        let bpStack = UIStackView(arrangedSubviews: [bpCaption, bpValue, bpUnit])
        bpStack.axis = .horizontal
        bpStack.alignment = .lastBaseline
        bpStack.spacing = 4

        card.addSubview(hrStack)
        card.addSubview(bpStack)
        hrStack.snp.makeConstraints { $0.leading.equalToSuperview().inset(15); $0.top.equalTo(divider.snp.bottom).offset(16) }
        bpStack.snp.makeConstraints { $0.leading.equalToSuperview().inset(143); $0.centerY.equalTo(hrStack) }
        card.bringSubviewToFront(hit)
        addTrialBlurMask(to: card, topOffset: 0, entrance: .homeHistoryMask)
        return card
    }

    @discardableResult
    private func addTrialBlurMask(
        to card: UIView,
        topOffset: CGFloat,
        backdropColor: UIColor = AppColor.background,
        entrance: HGAnalyticsPaywallEntrance
    ) -> MembershipReportBlurMaskView? {
        guard isShowingTrialPreview else { return nil }
        card.clipsToBounds = true
        let mask = MembershipReportBlurMaskView(showsUnlockButton: true, backdropColor: backdropColor)
        mask.addAction(UIAction { [weak self] _ in
            self?.presentPaywall(entrance: entrance)
        }, for: .touchUpInside)
        card.addSubview(mask)
        mask.snp.makeConstraints {
            $0.top.equalToSuperview().offset(topOffset)
            $0.leading.trailing.bottom.equalToSuperview()
        }
        return mask
    }

    private func relativeTimeText(_ date: Date) -> String {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let time = formatter.string(from: date)
        if calendar.isDateInToday(date) { return "今天 \(time)" }
        if calendar.isDateInYesterday(date) { return "昨天 \(time)" }
        formatter.dateFormat = "MM.dd HH:mm"
        return formatter.string(from: date)
    }

    // MARK: - Scan animation

    private func startScanAnimationIfNeeded() {
        guard isHomeVisible, let region = scanLineView.superview, region.window != nil else { return }
        let height = region.bounds.height
        guard height > 40 else { return }
        if isScanAnimating, abs(height - scanRegionHeight) <= 1,
           scanLineView.layer.animation(forKey: Self.scanAnimationKey) != nil { return }
        stopScanAnimation()
        scanRegionHeight = height
        scanLineTopConstraint?.update(offset: 0)
        scanLineView.alpha = 0
        scanLineView.transform = .identity
        region.layoutIfNeeded()

        let duration: CFTimeInterval = 2.85
        let maxY = max(height - 36, 40)
        let times: [NSNumber] = [0, 0.14, 0.55, 0.70, 1]
        let travel = CAKeyframeAnimation(keyPath: "transform.translation.y")
        travel.values = [0, maxY * 0.2, maxY, maxY, maxY]
        travel.keyTimes = times
        travel.duration = duration
        let opacity = CAKeyframeAnimation(keyPath: "opacity")
        opacity.values = [0, 0.95, 0.95, 0, 0]
        opacity.keyTimes = times
        opacity.duration = duration
        let width = CAKeyframeAnimation(keyPath: "transform.scale.x")
        width.values = [0.28, 1, 1, 0.28, 0.28]
        width.keyTimes = times
        width.duration = duration
        let loop = CAAnimationGroup()
        loop.animations = [travel, opacity, width]
        loop.duration = duration
        loop.repeatCount = .greatestFiniteMagnitude
        loop.isRemovedOnCompletion = false
        isScanAnimating = true
        scanLineView.layer.add(loop, forKey: Self.scanAnimationKey)
    }

    private func stopScanAnimation() {
        isScanAnimating = false
        scanRegionHeight = 0
        scanLineView.layer.removeAnimation(forKey: Self.scanAnimationKey)
        scanLineView.alpha = 0
        scanLineView.transform = .identity
    }

    /// 身心评估数值：数字 24pt Bold，`%` 12pt Bold（DIN Alternate，缺失时回退系统字体）
    private static func wellbeingPercentText(_ number: String, tone: HealthMetricTone?) -> NSAttributedString {
        let numberFont = UIFont(name: "DINAlternate-Bold", size: 24)
            ?? .systemFont(ofSize: 24, weight: .bold)
        let percentFont = UIFont(name: "DINAlternate-Bold", size: 12)
            ?? .systemFont(ofSize: 12, weight: .bold)
        let numberColor = tone?.uiColor ?? AppColor.text
        let text = NSMutableAttributedString(
            string: number,
            attributes: [
                .font: numberFont,
                .foregroundColor: numberColor
            ]
        )
        text.append(NSAttributedString(
            string: "%",
            attributes: [
                .font: percentFont,
                .foregroundColor: UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)
            ]
        ))
        return text
    }

    // MARK: - Actions

    @objc private func startMeasure() {
        let access = SubscriptionFlowPresenter.requestHealthMeasurementAccess(
            from: self,
            allowsOneTimeTrial: true
        )
        guard access.isAllowed else { return }
        if access.usesLocalTrialReport {
            HGAnalytics.FakeTrial.track(HGAnalyticsState.FakeTrial.startMeasureTap)
        } else {
            HGAnalytics.BloodPressureTab.track(HGAnalyticsState.BloodTab.startMeasureTap)
        }
        let destination: UIViewController
        if StartupStore.shared.shouldSkipHealthGuide {
            destination = HealthMeasuringViewController(
                usesLocalTrialReport: access.usesLocalTrialReport
            )
        } else {
            destination = HealthGuideViewController(
                usesLocalTrialReport: access.usesLocalTrialReport
            )
        }
        destination.hidesBottomBarWhenPushed = true
        // 触发 viewDidLoad，让返回键在 push 动画前装好（关掉玻璃底板）
        destination.loadViewIfNeeded()
        navigationController?.pushViewController(destination, animated: true)
    }

    @objc private func openHelp() {
        navigationController?.pushViewController(HealthTOIPrincipleViewController(), animated: true)
    }

    @objc private func openVIP() {
        presentPaywall(entrance: .vipIcon)
    }

    private func presentPaywall(entrance: HGAnalyticsPaywallEntrance) {
        SubscriptionFlowPresenter.present(from: self, entrance: entrance)
    }

    @objc private func openAllReports() {
        if isShowingTrialPreview {
            presentPaywall(entrance: .homeHistoryMask)
            return
        }
        HGAnalytics.BloodPressureTab.track(HGAnalyticsState.BloodTab.historyViewAll)
        navigationController?.pushViewController(HealthAllHistoryViewController(), animated: true)
    }

    /// 一次假测量只对应一条本地示例记录（不落盘）
    private static let previewReports: [HealthScanReport] = {
        let now = Date()
        let score = 87
        let presentation = HealthScanReport.scorePresentation(for: score)
        return [
            HealthScanReport(
                id: UUID(), measuredAt: now, score: score,
                scoreLevel: presentation.level, scoreTip: presentation.tip,
                systolic: 120, diastolic: 88, hrv: 80, heartRate: 79, arrhythmia: 2,
                breathRate: 16, heartLoad: 48, vesselVolume: 98,
                stress: 80, energy: 78, vitality: 56
            )
        ]
    }()
}

private final class HealthHomeGlassCardView: UIView {
    private let baseGradient = CAGradientLayer()
    private let whiteGradient = CAGradientLayer()

    init(usesTrialGradient: Bool) {
        super.init(frame: .zero)
        guard usesTrialGradient else { return }
        baseGradient.colors = [
            UIColor(red: 243 / 255, green: 246 / 255, blue: 246 / 255, alpha: 0.56).cgColor,
            UIColor(red: 244 / 255, green: 247 / 255, blue: 247 / 255, alpha: 0.56).cgColor
        ]
        whiteGradient.colors = [
            UIColor.white.withAlphaComponent(0.22).cgColor,
            UIColor.white.withAlphaComponent(0.42).cgColor
        ]
        layer.insertSublayer(baseGradient, at: 0)
        layer.insertSublayer(whiteGradient, at: 1)
    }

    required init?(coder: NSCoder) { nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        baseGradient.frame = bounds
        whiteGradient.frame = bounds
    }
}

/// 历史血压趋势：Y 轴 / 网格固定，柱子在横向 ScrollView 内滑动
private final class HealthBPTrendScrollChartView: UIView {
    fileprivate static let yAxisWidth: CGFloat = 40

    private let axisGridView = HealthBPTrendFixedAxisGridView()
    private let scrollView = UIScrollView()
    private let barsView = HealthBPTrendBarsView(style: .scrollablePlot)
    private var pendingScrollToLatest = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = true
        axisGridView.isUserInteractionEnabled = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.alwaysBounceHorizontal = true
        scrollView.clipsToBounds = true
        addSubview(axisGridView)
        addSubview(scrollView)
        scrollView.addSubview(barsView)
    }

    required init?(coder: NSCoder) { nil }

    func configure(
        points: [(sys: Int, dia: Int, label: String)],
        latestTipText: String?
    ) {
        barsView.points = points
        barsView.latestTipText = latestTipText
        pendingScrollToLatest = true
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        axisGridView.frame = bounds
        let plotFrame = CGRect(
            x: Self.yAxisWidth,
            y: 0,
            width: max(0, bounds.width - Self.yAxisWidth),
            height: bounds.height
        )
        scrollView.frame = plotFrame
        let contentWidth = max(
            plotFrame.width,
            barsView.preferredContentWidth(forHeight: plotFrame.height)
        )
        barsView.frame = CGRect(x: 0, y: 0, width: contentWidth, height: plotFrame.height)
        scrollView.contentSize = CGSize(width: contentWidth, height: plotFrame.height)
        if pendingScrollToLatest {
            pendingScrollToLatest = false
            scrollToLatest(animated: false)
        }
    }

    private func scrollToLatest(animated: Bool) {
        let maxX = max(0, scrollView.contentSize.width - scrollView.bounds.width)
        scrollView.setContentOffset(CGPoint(x: maxX, y: 0), animated: animated)
    }
}

/// 固定在左侧的 Y 轴刻度 + 横向网格（不随 ScrollView 移动）
private final class HealthBPTrendFixedAxisGridView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
        contentMode = .redraw
    }

    required init?(coder: NSCoder) { nil }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        let axisWidth = HealthBPTrendScrollChartView.yAxisWidth
        let bottomPad: CGFloat = 22
        let topPad: CGFloat = 16
        let chartRect = CGRect(
            x: axisWidth,
            y: topPad,
            width: rect.width - axisWidth,
            height: rect.height - topPad - bottomPad
        )
        let axisColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)
        let gridColor = UIColor.black.withAlphaComponent(0.08)
        let axisAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10, weight: .medium),
            .foregroundColor: axisColor,
        ]
        for step in [0, 50, 100, 150, 200] {
            let t = CGFloat(step) / 200
            let y = chartRect.maxY - chartRect.height * t
            context.setStrokeColor(gridColor.cgColor)
            context.setLineWidth(0.5)
            context.setLineDash(phase: 0, lengths: step == 0 ? [] : [2, 2])
            context.move(to: CGPoint(x: chartRect.minX, y: y))
            context.addLine(to: CGPoint(x: chartRect.maxX, y: y))
            context.strokePath()
            context.setLineDash(phase: 0, lengths: [])

            let label = "\(step)" as NSString
            let size = label.size(withAttributes: axisAttrs)
            label.draw(
                at: CGPoint(x: axisWidth - 8 - size.width, y: y - size.height / 2),
                withAttributes: axisAttrs
            )
        }
    }
}

/// 收缩压～舒张压区间柱
private final class HealthBPTrendBarsView: UIView {
    enum Style {
        /// 左侧 Y 轴 + 网格与柱子一体（旧用法）
        case standalone
        /// 仅柱子与 X 轴文案，配合 `HealthBPTrendFixedAxisGridView`
        case scrollablePlot
    }

    static let minimumSlotWidth: CGFloat = 44

    private let style: Style

    init(style: Style = .standalone) {
        self.style = style
        super.init(frame: .zero)
        backgroundColor = .clear
        contentMode = .redraw
        isOpaque = false
        clipsToBounds = false
        tipCallout.isUserInteractionEnabled = false
        tipCallout.isHidden = true
        addSubview(tipCallout)
    }

    var points: [(sys: Int, dia: Int, label: String)] = [] {
        didSet {
            setNeedsDisplay()
            setNeedsLayout()
        }
    }

    func preferredContentWidth(forHeight height: CGFloat) -> CGFloat {
        let horizontalPad = horizontalPadding
        let plotMin = CGFloat(max(points.count, 1)) * Self.minimumSlotWidth
        return horizontalPad.leading + horizontalPad.trailing + plotMin
    }

    private var horizontalPadding: (leading: CGFloat, trailing: CGFloat) {
        switch style {
        case .standalone: return (40, 8)
        case .scrollablePlot: return (12, 12)
        }
    }
    /// 两行文案；空则不显示气泡
    var latestTipText: String? {
        didSet {
            tipCallout.text = latestTipText
            tipCallout.isHidden = latestTipText == nil || latestTipText?.isEmpty == true
            setNeedsLayout()
        }
    }

    private let tipCallout = HealthBPCalloutView()

    required init?(coder: NSCoder) { nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard !tipCallout.isHidden, !points.isEmpty else { return }
        let metrics = chartMetrics(in: bounds)
        let lastCenterX = metrics.barCenterX(at: points.count - 1)
        let size = tipCallout.sizeThatFits(CGSize(width: bounds.width - 24, height: 80))
        tipCallout.bounds = CGRect(origin: .zero, size: size)
        tipCallout.center = CGPoint(x: lastCenterX, y: size.height / 2 + 12)
        bringSubviewToFront(tipCallout)
    }

    private struct ChartMetrics {
        let chartRect: CGRect
        let slot: CGFloat
        func barCenterX(at index: Int) -> CGFloat {
            chartRect.minX + slot * (CGFloat(index) + 0.5)
        }
    }

    private func chartMetrics(in rect: CGRect) -> ChartMetrics {
        let pad = horizontalPadding
        let bottomPad: CGFloat = 22
        let topPad: CGFloat = 16
        let plotWidth = max(
            rect.width - pad.leading - pad.trailing,
            CGFloat(max(points.count, 1)) * Self.minimumSlotWidth
        )
        let chartRect = CGRect(
            x: pad.leading,
            y: topPad,
            width: plotWidth,
            height: rect.height - topPad - bottomPad
        )
        let slot = chartRect.width / max(CGFloat(points.count), 1)
        return ChartMetrics(chartRect: chartRect, slot: slot)
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext(), !points.isEmpty else { return }
        // 对齐 Figma 1594:49671：柱宽 6、圆角 2、Y 轴 0…200
        let metrics = chartMetrics(in: rect)
        let chartRect = metrics.chartRect
        let slot = metrics.slot
        let minY = 0
        let maxY = 200
        let barWidth: CGFloat = 6
        let barRadius: CGFloat = 2
        let axisColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)
        let valueColor = UIColor(red: 51 / 255, green: 51 / 255, blue: 51 / 255, alpha: 1)
        let gridColor = UIColor.black.withAlphaComponent(0.08)
        let axisAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10, weight: .medium),
            .foregroundColor: axisColor
        ]
        let valueAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 9, weight: .medium),
            .foregroundColor: valueColor
        ]

        if style == .standalone {
            for step in [0, 50, 100, 150, 200] {
                let t = CGFloat(step - minY) / CGFloat(maxY - minY)
                let y = chartRect.maxY - chartRect.height * t
                context.setStrokeColor(gridColor.cgColor)
                context.setLineWidth(0.5)
                context.setLineDash(phase: 0, lengths: step == 0 ? [] : [2, 2])
                context.move(to: CGPoint(x: chartRect.minX, y: y))
                context.addLine(to: CGPoint(x: chartRect.maxX, y: y))
                context.strokePath()
                context.setLineDash(phase: 0, lengths: [])

                let label = "\(step)" as NSString
                let size = label.size(withAttributes: axisAttrs)
                label.draw(at: CGPoint(x: chartRect.minX - 8 - size.width, y: y - size.height / 2), withAttributes: axisAttrs)
            }
        }

        let xLabelStride = xAxisLabelStride(slot: metrics.slot, attributes: axisAttrs)
        let xLabelAttrs: [NSAttributedString.Key: Any] = xLabelStride > 1
            ? [.font: UIFont.systemFont(ofSize: 9, weight: .medium), .foregroundColor: axisColor]
            : axisAttrs

        for (index, point) in points.enumerated() {
            let sys = min(max(point.sys, minY), maxY)
            let dia = min(max(point.dia, minY), maxY)
            let topT = CGFloat(sys - minY) / CGFloat(maxY - minY)
            let bottomT = CGFloat(dia - minY) / CGFloat(maxY - minY)
            let top = chartRect.maxY - chartRect.height * topT
            let bottom = chartRect.maxY - chartRect.height * bottomT
            let centerX = metrics.barCenterX(at: index)
            let x = centerX - barWidth / 2
            let barRect = CGRect(x: x, y: top, width: barWidth, height: max(bottom - top, 4))
            let color = bloodPressureBarColor(systolic: point.sys, diastolic: point.dia)
            let path = UIBezierPath(roundedRect: barRect, cornerRadius: barRadius)
            color.setFill()
            path.fill()

            let sysText = "\(point.sys)" as NSString
            let diaText = "\(point.dia)" as NSString
            let sysSize = sysText.size(withAttributes: valueAttrs)
            let diaSize = diaText.size(withAttributes: valueAttrs)
            sysText.draw(at: CGPoint(x: centerX - sysSize.width / 2, y: top - sysSize.height - 2), withAttributes: valueAttrs)
            diaText.draw(at: CGPoint(x: centerX - diaSize.width / 2, y: bottom + 2), withAttributes: valueAttrs)

            guard shouldDrawXAxisLabel(at: index, count: points.count, stride: xLabelStride) else { continue }
            let caption = xAxisCaptionText(point.label, stride: xLabelStride) as NSString
            let capSize = caption.size(withAttributes: xLabelAttrs)
            caption.draw(
                at: CGPoint(x: centerX - capSize.width / 2, y: chartRect.maxY + 6),
                withAttributes: xLabelAttrs
            )
        }
    }

    /// 收缩压 / 舒张压分别套产品区间表，取更差一档着色（红 > 浅红 > 黄 > 浅绿 > 绿）
    private func bloodPressureBarColor(systolic: Int, diastolic: Int) -> UIColor {
        let sysTone = HealthMetricBands.evaluate(.systolic, value: Double(systolic)).tone
        let diaTone = HealthMetricBands.evaluate(.diastolic, value: Double(diastolic)).tone
        return HealthMetricBands.worse(sysTone, diaTone).uiColor
    }

    /// 根据柱间距估算横轴标签步长，避免重叠
    private func xAxisLabelStride(
        slot: CGFloat,
        attributes: [NSAttributedString.Key: Any]
    ) -> Int {
        guard points.count > 1 else { return 1 }
        let sampleWidth = points.prefix(8).map { point in
            (point.label as NSString).size(withAttributes: attributes).width
        }.max() ?? 32
        let minSpacing: CGFloat = 6
        return max(1, Int(ceil((sampleWidth + minSpacing) / max(slot, 1))))
    }

    private func shouldDrawXAxisLabel(at index: Int, count: Int, stride: Int) -> Bool {
        if stride <= 1 { return true }
        if index == count - 1 { return true }
        return index % stride == 0
    }

    private func xAxisCaptionText(_ label: String, stride: Int) -> String {
        if stride <= 1 { return label }
        if stride <= 2, let space = label.firstIndex(of: " ") {
            return String(label[..<space])
        }
        if let slash = label.lastIndex(of: "/") {
            return String(label[label.index(after: slash)...])
        }
        return label
    }
}

/// 血压趋势「最后一次」气泡：矢量绘制，宽度随两行文案自适应，底部尖角居中
private final class HealthBPCalloutView: UIView {
    var text: String? {
        didSet {
            if let text {
                label.attributedText = NSAttributedString(string: text, attributes: Self.labelAttributes)
            } else {
                label.attributedText = nil
            }
            setNeedsLayout()
            setNeedsDisplay()
            invalidateIntrinsicContentSize()
        }
    }

    private let label = UILabel()
    private let horizontalPadding: CGFloat = 5
    private let verticalPadding: CGFloat = 5
    private let pointerHeight: CGFloat = 5
    private let pointerWidth: CGFloat = 8
    private let cornerRadius: CGFloat = 5
    private let minWidth: CGFloat = 60

    override init(frame: CGRect) {
        super.init(frame: frame)
        isOpaque = false
        backgroundColor = .clear
        label.numberOfLines = 2
        label.textAlignment = .left
        label.lineBreakMode = .byWordWrapping
        addSubview(label)
    }

    required init?(coder: NSCoder) { nil }

    private static var labelAttributes: [NSAttributedString.Key: Any] {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .left
        paragraph.lineSpacing = 3
        return [
            .font: UIFont.systemFont(ofSize: 8, weight: .medium),
            .foregroundColor: UIColor.white,
            .paragraphStyle: paragraph
        ]
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let bodyHeight = bounds.height - pointerHeight
        label.frame = CGRect(
            x: horizontalPadding,
            y: verticalPadding,
            width: bounds.width - horizontalPadding * 2,
            height: max(0, bodyHeight - verticalPadding * 2)
        )
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let maxTextWidth = max(minWidth, size.width) - horizontalPadding * 2
        let raw = text ?? ""
        let textSize = (raw as NSString).boundingRect(
            with: CGSize(width: maxTextWidth, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: Self.labelAttributes,
            context: nil
        ).size
        let width = max(minWidth, ceil(textSize.width) + horizontalPadding * 2)
        let bodyHeight = ceil(textSize.height) + verticalPadding * 2
        return CGSize(width: width, height: bodyHeight + pointerHeight)
    }

    override func draw(_ rect: CGRect) {
        let fill = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 0.92)
        let path = Self.calloutPath(
            in: rect,
            cornerRadius: cornerRadius,
            pointerWidth: pointerWidth,
            pointerHeight: pointerHeight
        )
        fill.setFill()
        path.fill()
    }

    private static func calloutPath(
        in rect: CGRect,
        cornerRadius: CGFloat,
        pointerWidth: CGFloat,
        pointerHeight: CGFloat
    ) -> UIBezierPath {
        let w = rect.width
        let bodyBottom = rect.height - pointerHeight
        let r = min(cornerRadius, bodyBottom / 2, w / 2)
        let midX = w / 2
        let halfPtr = pointerWidth / 2

        let path = UIBezierPath()
        path.move(to: CGPoint(x: r, y: 0))
        path.addLine(to: CGPoint(x: w - r, y: 0))
        path.addArc(
            withCenter: CGPoint(x: w - r, y: r),
            radius: r,
            startAngle: -.pi / 2,
            endAngle: 0,
            clockwise: true
        )
        path.addLine(to: CGPoint(x: w, y: bodyBottom - r))
        path.addArc(
            withCenter: CGPoint(x: w - r, y: bodyBottom - r),
            radius: r,
            startAngle: 0,
            endAngle: .pi / 2,
            clockwise: true
        )
        path.addLine(to: CGPoint(x: midX + halfPtr, y: bodyBottom))
        path.addLine(to: CGPoint(x: midX, y: rect.height))
        path.addLine(to: CGPoint(x: midX - halfPtr, y: bodyBottom))
        path.addLine(to: CGPoint(x: r, y: bodyBottom))
        path.addArc(
            withCenter: CGPoint(x: r, y: bodyBottom - r),
            radius: r,
            startAngle: .pi / 2,
            endAngle: .pi,
            clockwise: true
        )
        path.addLine(to: CGPoint(x: 0, y: r))
        path.addArc(
            withCenter: CGPoint(x: r, y: r),
            radius: r,
            startAngle: .pi,
            endAngle: -.pi / 2,
            clockwise: true
        )
        path.close()
        return path
    }
}
