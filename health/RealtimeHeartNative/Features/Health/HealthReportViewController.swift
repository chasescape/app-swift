import CoreImage
import SnapKit
import UIKit

/// 健康报告 / 结果分析（Figma `1709:39123`）
final class HealthReportViewController: UIViewController {
    private let report: HealthScanReport
    private let usesLocalTrialReport: Bool
    var isLocalTrialReport: Bool { usesLocalTrialReport }
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let retestButton = UIButton(type: .system)
    private var membershipMaskViews: [UIView] = []
    private var membershipObserver: NSObjectProtocol?
    private var isPurchasingFromReport = false

    private static let accent = UIColor(red: 7 / 255, green: 162 / 255, blue: 150 / 255, alpha: 1)
    private static let blueSeg = UIColor(red: 77 / 255, green: 177 / 255, blue: 236 / 255, alpha: 1)
    private static let greenSeg = UIColor(red: 163 / 255, green: 229 / 255, blue: 1 / 255, alpha: 1)
    private static let yellowSeg = UIColor(red: 1, green: 0.733, blue: 0, alpha: 1)
    private static let orangeSeg = UIColor(red: 254 / 255, green: 112 / 255, blue: 22 / 255, alpha: 1)
    private static let tertiary = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)
    private static let secondary = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)

    init(report: HealthScanReport, usesLocalTrialReport: Bool = false) {
        self.report = report
        self.usesLocalTrialReport = usesLocalTrialReport
        super.init(nibName: nil, bundle: nil)
        hidesBottomBarWhenPushed = true
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColor.background
        navigationItem.largeTitleDisplayMode = .never
        HealthNavigationController.installPlainBackButton(
            on: self,
            target: self,
            action: #selector(popBack)
        )
        configureNavTitle()
        build()
        membershipObserver = NotificationCenter.default.addObserver(
            forName: .hgMembershipDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.removeMembershipMasksIfUnlocked()
        }
    }

    deinit {
        if let membershipObserver {
            NotificationCenter.default.removeObserver(membershipObserver)
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if usesLocalTrialReport {
            HGAnalytics.FakeTrial.track(HGAnalyticsState.FakeTrial.reportShow)
        } else {
            HGAnalytics.BloodPressureTab.track(HGAnalyticsState.BloodTab.reportShow)
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        removeMembershipMasksIfUnlocked()
        navigationController?.navigationBar.tintColor = AppColor.text
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
        navigationController?.interactivePopGestureRecognizer?.delegate = nil
        if #available(iOS 15.0, *) {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithTransparentBackground()
            appearance.titleTextAttributes = [.foregroundColor: AppColor.text]
            navigationController?.navigationBar.standardAppearance = appearance
            navigationController?.navigationBar.scrollEdgeAppearance = appearance
        }
    }

    @objc private func popBack() {
        if usesLocalTrialReport {
            HGAnalytics.FakeTrial.track(HGAnalyticsState.FakeTrial.reportBackHome)
        } else if (navigationController?.viewControllers.count ?? 0) <= 2 {
            HGAnalytics.BloodPressureTab.track(HGAnalyticsState.BloodTab.reportBackHome)
        }
        navigationController?.popViewController(animated: true)
    }

    @objc private func retestTapped() {
        if usesLocalTrialReport {
            HGAnalytics.FakeTrial.track(HGAnalyticsState.FakeTrial.reportRetest)
        } else {
            HGAnalytics.BloodPressureTab.track(HGAnalyticsState.BloodTab.reportRetest)
        }
        guard SubscriptionFlowPresenter.requireVipForHealthMeasurement(from: self) else { return }
        let destination: UIViewController
        if StartupStore.shared.shouldSkipHealthGuide {
            destination = HealthMeasuringViewController()
        } else {
            destination = HealthGuideViewController()
        }
        destination.hidesBottomBarWhenPushed = true
        destination.loadViewIfNeeded()
        navigationController?.setViewControllers(
            [navigationController?.viewControllers.first].compactMap { $0 } + [destination],
            animated: true
        )
    }

    private func configureNavTitle() {
        let title = UILabel()
        title.text = "健康报告"
        title.font = .systemFont(ofSize: 18, weight: .semibold)
        title.textColor = AppColor.text
        title.textAlignment = .center

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy/M/d HH:mm"
        let sub = UILabel()
        sub.text = "检测时间:\(formatter.string(from: report.measuredAt))"
        sub.font = .systemFont(ofSize: 14)
        sub.textColor = Self.secondary
        sub.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [title, sub])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 2
        navigationItem.titleView = stack
    }

    private func build() {
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }

        contentStack.axis = .vertical
        contentStack.spacing = 12
        contentStack.alignment = .fill
        scrollView.addSubview(contentStack)
        contentStack.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.leading.trailing.equalTo(view)
            $0.bottom.equalToSuperview().inset(34)
        }

        retestButton.setTitle("再测一次", for: .normal)
        retestButton.setTitleColor(.white, for: .normal)
        retestButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        retestButton.backgroundColor = AppColor.primary
        retestButton.layer.cornerRadius = 24
        retestButton.addTarget(self, action: #selector(retestTapped), for: .touchUpInside)

        contentStack.addArrangedSubview(makeHeroSection())
        contentStack.setCustomSpacing(24, after: contentStack.arrangedSubviews.last!)
        contentStack.addArrangedSubview(padded(sectionTitle("生命体征")))
        contentStack.setCustomSpacing(12, after: contentStack.arrangedSubviews.last!)
        contentStack.addArrangedSubview(padded(makeBloodPressureCard()))
        contentStack.addArrangedSubview(padded(makeHRVHeartCard()))
        contentStack.setCustomSpacing(24, after: contentStack.arrangedSubviews.last!)
        contentStack.addArrangedSubview(padded(sectionTitle("压力")))
        contentStack.setCustomSpacing(12, after: contentStack.arrangedSubviews.last!)
        contentStack.addArrangedSubview(padded(makeStressCard()))
        contentStack.setCustomSpacing(24, after: contentStack.arrangedSubviews.last!)
        contentStack.addArrangedSubview(padded(sectionTitle("心血管健康")))
        contentStack.setCustomSpacing(12, after: contentStack.arrangedSubviews.last!)
        contentStack.addArrangedSubview(padded(makeCardioCard()))
        contentStack.setCustomSpacing(16, after: contentStack.arrangedSubviews.last!)
        contentStack.addArrangedSubview(padded(makeFooterNote()))
        contentStack.setCustomSpacing(24, after: contentStack.arrangedSubviews.last!)
        contentStack.addArrangedSubview(padded(retestButton))
        retestButton.snp.makeConstraints { $0.height.equalTo(48) }
    }

    // MARK: - Membership masks

    private func addMembershipMask(
        to card: UIView,
        topOffset: CGFloat = 0,
        bottomInset: CGFloat = 0,
        showsUnlockButton: Bool = true,
        fakeTrialUnlockState: String? = nil
    ) {
        guard !HGCommerceSDK.isVip else { return }
        card.clipsToBounds = true
        let mask = MembershipReportBlurMaskView(showsUnlockButton: showsUnlockButton)
        mask.addAction(UIAction { [weak self] _ in
            self?.membershipMaskTapped(unlockState: fakeTrialUnlockState)
        }, for: .touchUpInside)
        card.addSubview(mask)
        mask.snp.makeConstraints {
            $0.top.equalToSuperview().offset(topOffset)
            $0.leading.trailing.equalToSuperview()
            $0.bottom.equalToSuperview().inset(bottomInset)
        }
        membershipMaskViews.append(mask)
    }

    private func removeMembershipMasksIfUnlocked() {
        // 试测报告是本地假数据，购买确认后也不能在报告页露出原始数值。
        guard !usesLocalTrialReport, HGCommerceSDK.isVip else { return }
        membershipMaskViews.forEach { $0.removeFromSuperview() }
        membershipMaskViews.removeAll()
    }

    private func membershipMaskTapped(unlockState: String?) {
        guard !isPurchasingFromReport else { return }
        guard !HGCommerceSDK.isVip else {
            removeMembershipMasksIfUnlocked()
            return
        }
        if usesLocalTrialReport, let unlockState {
            HGAnalytics.FakeTrial.track(unlockState)
        }
        isPurchasingFromReport = true
        Task { @MainActor [weak self] in
            guard let self else { return }
            let group = HGProductStrategyGroup.defaultGroup
            if HGProductStrategyCatalog.weekAndYearCommodities(for: group).week == nil,
               HGCommerceSDK.isConfigured {
                HGSubscriptionCommerce.setLoading(true, on: self)
                _ = await HGCommerceSDK.prefetchProductStrategy()
                HGSubscriptionCommerce.setLoading(false, on: self)
            }
            let week = HGProductStrategyCatalog.weekAndYearCommodities(for: group).week
            guard let commodityId = HGProductStrategyCatalog.commodityId(week) else {
                self.isPurchasingFromReport = false
                let alert = UIAlertController(title: nil, message: "商品信息加载中，请稍后再试", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "知道了", style: .default))
                self.present(alert, animated: true)
                return
            }
            if HGProductStrategyCatalog.protocolDefaultAgreed(for: group) {
                self.purchaseReportUnlock(commodityId: commodityId)
            } else {
                let sheet = SubscriptionAgreementSheet { [weak self] outcome in
                    guard let self else { return }
                    guard outcome == .agreed else {
                        self.isPurchasingFromReport = false
                        return
                    }
                    self.purchaseReportUnlock(commodityId: commodityId)
                }
                self.present(sheet, animated: true)
            }
        }
    }

    private func purchaseReportUnlock(commodityId: String) {
        HGSubscriptionCommerce.purchase(
            commodityId: commodityId,
            from: self,
            onSuccess: { [weak self] in
                guard let self else { return }
                self.isPurchasingFromReport = false
                if self.usesLocalTrialReport {
                    // 测量流程已将导航栈收成 [健康首页, 假报告]；返回时首页会重新加载会员和测量状态。
                    self.navigationController?.popToRootViewController(animated: true)
                } else {
                    self.removeMembershipMasksIfUnlocked()
                }
            },
            onFailure: { [weak self] in
                self?.isPurchasingFromReport = false
            }
        )
    }

    // MARK: - Hero
    // 页面背景(yemianbeijing 476@375) → 指标卡高 82、底相对背景 -20；人物底相对卡顶 +32 重叠

    private func makeHeroSection() -> UIView {
        let wrap = UIView()
        wrap.clipsToBounds = true

        let bg = UIImageView(image: UIImage(named: "health_report_page_bg"))
        bg.contentMode = .scaleAspectFill
        bg.clipsToBounds = true
        wrap.addSubview(bg)
        bg.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(bg.snp.width).multipliedBy(476.0 / 375.0)
        }

        let overview = makeOverviewCard()
        wrap.addSubview(overview)
        overview.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(82)
            // 卡片底相对背景底 -50（原 -20，人像与指标卡统一上移 30）
            $0.bottom.equalTo(bg.snp.bottom).offset(-50)
            $0.bottom.equalToSuperview()
        }

        let isFemale = HealthStore.shared.profile.gender == "女"
        let heroName = isFemale ? "health_report_hero_girl" : "health_report_hero_man"
        let heroAspect: CGFloat = isFemale ? (289.0 / 236.0) : (281.0 / 236.0)
        let hero = UIImageView(image: UIImage(named: heroName))
        hero.contentMode = .scaleAspectFit
        hero.clipsToBounds = true
        wrap.insertSubview(hero, belowSubview: overview)
        hero.snp.makeConstraints {
            $0.trailing.equalToSuperview().offset(4) // 原 +20，左移 16
            $0.width.equalToSuperview().multipliedBy(236.0 / 375.0)
            $0.height.equalTo(hero.snp.width).multipliedBy(heroAspect)
            // 人物底相对卡片顶 -32（重叠 32）
            $0.bottom.equalTo(overview.snp.top).offset(32)
        }

        let scoreCard = makeScoreCard()
        wrap.insertSubview(scoreCard, belowSubview: overview)
        scoreCard.setContentHuggingPriority(.required, for: .vertical)
        scoreCard.setContentCompressionResistancePriority(.required, for: .vertical)
        scoreCard.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(24)
            $0.top.equalToSuperview().offset(140)
            $0.width.equalTo(133)
            $0.height.equalTo(197) // 稿面：人像旁得分卡 133×197
        }
        return wrap
    }

    private func makeScoreCard() -> UIView {
        let card = ReportGlassCard()
        let title = UILabel()
        title.text = "上次测量得分"
        title.font = .systemFont(ofSize: 15)
        title.textColor = UIColor.black.withAlphaComponent(0.7)

        let score = UILabel()
        score.text = "\(report.score)"
        score.font = UIFont(name: "DINAlternate-Bold", size: 50) ?? .systemFont(ofSize: 50, weight: .bold)
        score.textColor = Self.accent

        let unit = UILabel()
        unit.text = "分"
        unit.font = .systemFont(ofSize: 18)
        unit.textColor = Self.tertiary

        let scoreRow = UIStackView(arrangedSubviews: [score, unit])
        scoreRow.axis = .horizontal
        scoreRow.alignment = .lastBaseline
        scoreRow.spacing = 2

        let profile = HealthStore.shared.profile
        let age = max(Calendar.current.component(.year, from: .now) - profile.birthYear, 0)

        card.addSubview(title)
        card.addSubview(scoreRow)
        title.snp.makeConstraints {
            $0.top.equalToSuperview().offset(18)
            $0.leading.equalToSuperview().offset(21)
        }
        scoreRow.snp.makeConstraints {
            $0.top.equalToSuperview().offset(47)
            $0.leading.equalToSuperview().offset(31)
        }

        var last: UIView = scoreRow
        let rows: [(String, String)] = [
            ("整体状态: ", report.scoreLevel),
            ("身高体重: ", "\(profile.height)/\(profile.weight)"),
            ("年龄: ", "\(age)"),
        ]
        for (index, item) in rows.enumerated() {
            let row = mixedLabel(prefix: item.0, value: item.1)
            card.addSubview(row)
            row.snp.makeConstraints {
                $0.top.equalTo(last.snp.bottom).offset(index == 0 ? 18 : 10)
                $0.leading.equalToSuperview().offset(15)
            }
            last = row
        }
        // 标题留在毛玻璃上方，分数与描述仍在卡片里，透过遮罩可见轮廓。
        addMembershipMask(to: card, topOffset: 45, fakeTrialUnlockState: HGAnalyticsState.FakeTrial.unlockScore)
        return card
    }

    // MARK: - Overview

    private func makeOverviewCard() -> UIView {
        // Figma：高 82；顶 20 / 色条顶 54 / 色条高 8
        let card = ReportGlassCard()
        let counts = metricToneCounts()
        let title = UILabel()
        title.text = "本次测量指标共10个"
        title.font = .systemFont(ofSize: 14, weight: .medium)
        title.textColor = AppColor.text

        let legend = UIStackView()
        legend.axis = .horizontal
        legend.spacing = 12
        legend.addArrangedSubview(legendItem(color: Self.blueSeg, text: "\(counts.blue)个"))
        legend.addArrangedSubview(legendItem(color: Self.greenSeg, text: "\(counts.green)个"))
        legend.addArrangedSubview(legendItem(color: Self.orangeSeg, text: "\(counts.orange)个"))

        let bar = segmentedBar(
            segments: [
                (Self.blueSeg, CGFloat(counts.blue)),
                (Self.greenSeg, CGFloat(counts.green)),
                (Self.orangeSeg, CGFloat(counts.orange)),
            ],
            height: 8
        )

        card.addSubview(title)
        card.addSubview(legend)
        card.addSubview(bar)
        title.snp.makeConstraints {
            $0.top.equalToSuperview().offset(20)
            $0.leading.equalToSuperview().offset(18)
        }
        legend.snp.makeConstraints {
            $0.centerY.equalTo(title)
            $0.trailing.equalToSuperview().inset(18)
        }
        bar.snp.makeConstraints {
            $0.top.equalToSuperview().offset(54)
            $0.leading.trailing.equalToSuperview().inset(18)
            $0.height.equalTo(8)
        }
        return card
    }

    // MARK: - Blood pressure

    private func makeBloodPressureCard() -> UIView {
        let card = ReportGlassCard()

        let title = UILabel()
        title.text = "血压区域"
        title.font = .systemFont(ofSize: 16, weight: .medium)
        title.textColor = AppColor.text

        let value = UILabel()
        value.text = report.bloodPressureText
        value.font = UIFont(name: "DINAlternate-Bold", size: 28) ?? .systemFont(ofSize: 28, weight: .bold)
        value.textColor = AppColor.text

        let unit = UILabel()
        unit.text = "mmHg"
        unit.font = .systemFont(ofSize: 14)
        unit.textColor = Self.tertiary

        let trend = UIImageView(image: UIImage(named: "health_report_bp_trend"))
        trend.contentMode = .scaleAspectFit

        let divider = UIView()
        divider.backgroundColor = UIColor.black.withAlphaComponent(0.06)

        let sysScale = makeBPScale(
            title: "收缩压",
            marks: [("90", 0.25), ("120", 0.5), ("140", 0.75)],
            progress: CGFloat(HealthMetricBands.bloodPressureScaleProgress(systolic: report.systolic))
        )
        let diaScale = makeBPScale(
            title: "舒张压",
            marks: [("60", 0.25), ("80", 0.5), ("90", 0.75)],
            progress: CGFloat(diastolicProgress(report.diastolic))
        )

        let tip1 = bodyLabel("收缩压是心脏泵血时动脉压力的最高值，舒张压是两次泵血之间压力的最低值，单位均为mmHg。")
        let tip2 = bodyLabel("成人正常约 90-120/60-80mmHg。血压偏高，心脏泵血阻力与血管壁压力更大；偏低可能脑部供血偏慢，有些人起身短暂头晕、乏力。")
        let disclaimer = UILabel()
        disclaimer.text = "* 以上为健康科普, 不构成诊疗建议, 有疑问请咨询专业医师"
        disclaimer.font = .systemFont(ofSize: 12)
        disclaimer.textColor = Self.tertiary
        disclaimer.numberOfLines = 0

        card.addSubview(title)
        card.addSubview(value)
        card.addSubview(unit)
        card.addSubview(trend)
        card.addSubview(divider)
        card.addSubview(sysScale)
        card.addSubview(diaScale)
        card.addSubview(tip1)
        card.addSubview(tip2)
        card.addSubview(disclaimer)

        title.snp.makeConstraints {
            $0.top.equalToSuperview().offset(23)
            $0.leading.equalToSuperview().offset(15)
        }
        value.snp.makeConstraints {
            $0.top.equalToSuperview().offset(60)
            $0.leading.equalToSuperview().offset(16)
        }
        unit.snp.makeConstraints {
            $0.leading.equalTo(value.snp.trailing).offset(6)
            $0.bottom.equalTo(value).offset(-2)
        }
        trend.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(17)
            $0.centerY.equalTo(value)
            $0.width.equalTo(116)
            $0.height.equalTo(40)
        }
        divider.snp.makeConstraints {
            $0.top.equalToSuperview().offset(107)
            $0.leading.trailing.equalToSuperview().inset(15)
            $0.height.equalTo(1)
        }
        sysScale.snp.makeConstraints {
            $0.top.equalTo(divider.snp.bottom).offset(20)
            $0.leading.trailing.equalToSuperview().inset(15)
        }
        diaScale.snp.makeConstraints {
            $0.top.equalTo(sysScale.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview().inset(15)
        }
        tip1.snp.makeConstraints {
            $0.top.equalTo(diaScale.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview().inset(14)
        }
        tip2.snp.makeConstraints {
            $0.top.equalTo(tip1.snp.bottom).offset(8)
            $0.leading.trailing.equalToSuperview().inset(14)
        }
        disclaimer.snp.makeConstraints {
            $0.top.equalTo(tip2.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.bottom.equalToSuperview().inset(20)
        }
        // 血压数值、趋势、色条和科普文字都在模糊层下；底部免责声明清晰可读。
        addMembershipMask(
            to: card, topOffset: 53, bottomInset: 43,
            fakeTrialUnlockState: HGAnalyticsState.FakeTrial.unlockBloodPressure
        )
        return card
    }

    /// marks: (文案, 相对色条宽度的位置 0...1)
    private func makeBPScale(title: String, marks: [(String, CGFloat)], progress: CGFloat) -> UIView {
        let wrap = UIView()
        let label = UILabel()
        label.text = title
        label.font = .systemFont(ofSize: 14)
        label.textColor = AppColor.text

        let track = segmentedBar(
            segments: [
                (Self.blueSeg, 1),
                (Self.greenSeg, 1),
                (Self.yellowSeg, 1),
                (Self.orangeSeg, 1),
            ],
            height: 7
        )

        let pointer = UIImageView(image: UIImage(named: "health_report_bp_pointer") ?? UIImage(named: "health_home_bp_arrow"))
        pointer.contentMode = .scaleAspectFit

        wrap.addSubview(label)
        wrap.addSubview(track)
        wrap.addSubview(pointer)
        label.snp.makeConstraints { $0.top.leading.equalToSuperview() }
        track.snp.makeConstraints {
            $0.top.equalTo(label.snp.bottom).offset(22)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(7)
        }

        let clamped = min(max(progress, 0.02), 0.98)
        let guide = UILayoutGuide()
        wrap.addLayoutGuide(guide)
        guide.snp.makeConstraints {
            $0.leading.equalTo(track)
            $0.width.equalTo(track).multipliedBy(clamped)
            $0.height.equalTo(1)
            $0.centerY.equalTo(track)
        }
        pointer.snp.makeConstraints {
            $0.bottom.equalTo(track.snp.top).offset(2)
            $0.centerX.equalTo(guide.snp.trailing)
            $0.size.equalTo(14)
        }

        for (index, item) in marks.enumerated() {
            let mark = UILabel()
            mark.text = item.0
            mark.font = .systemFont(ofSize: 10)
            mark.textColor = Self.tertiary
            wrap.addSubview(mark)
            let markGuide = UILayoutGuide()
            wrap.addLayoutGuide(markGuide)
            markGuide.snp.makeConstraints {
                $0.leading.equalTo(track)
                $0.width.equalTo(track).multipliedBy(item.1)
                $0.height.equalTo(1)
                $0.top.equalTo(track.snp.bottom)
            }
            mark.snp.makeConstraints {
                $0.top.equalTo(track.snp.bottom).offset(8)
                $0.centerX.equalTo(markGuide.snp.trailing)
                if index == marks.count - 1 {
                    $0.bottom.equalToSuperview()
                }
            }
        }
        return wrap
    }

    // MARK: - HRV / Heart

    private func makeHRVHeartCard() -> UIView {
        let card = ReportGlassCard()
        let hrvTip: String = {
            if report.hrv >= 50 { return "高 HRV，自主神经调节佳" }
            if report.hrv >= 30 { return "HRV 正常，注意休息调节" }
            return "HRV 偏低，建议放松减压"
        }()
        let left = makeMetricCell(
            title: "HRV",
            value: "\(report.hrv)",
            unit: "ms",
            tip: hrvTip,
            chartName: "health_home_metric_hrv",
            tone: HealthMetricBands.evaluate(.hrv, value: Double(report.hrv)).tone
        )
        let right = makeMetricCell(
            title: "心率",
            value: "\(report.heartRate)",
            unit: "bpm",
            tip: "心率参考：60～100 次 / 分",
            chartName: "health_report_hr_wave",
            tone: HealthMetricBands.evaluate(.heartRate, value: Double(report.heartRate)).tone
        )
        let divider = UIView()
        divider.backgroundColor = UIColor.black.withAlphaComponent(0.06)

        card.addSubview(left)
        card.addSubview(right)
        card.addSubview(divider)
        left.snp.makeConstraints {
            $0.leading.top.bottom.equalToSuperview()
            $0.width.equalToSuperview().multipliedBy(0.5)
            $0.height.equalTo(127)
        }
        right.snp.makeConstraints {
            $0.trailing.top.bottom.equalToSuperview()
            $0.width.equalToSuperview().multipliedBy(0.5)
        }
        divider.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.top.bottom.equalToSuperview().inset(20)
            $0.width.equalTo(1)
        }
        addMembershipMask(to: card, topOffset: 48, showsUnlockButton: false)
        return card
    }

    // MARK: - Stress

    private func makeStressCard() -> UIView {
        let card = ReportGlassCard()
        let gauges = UIStackView()
        gauges.axis = .horizontal
        gauges.distribution = .fillEqually
        gauges.spacing = 8
        [
            ("压力", report.stress),
            ("精力", report.energy),
            ("活力", report.vitality),
        ].forEach { gauges.addArrangedSubview(makeGauge(title: $0.0, percent: $0.1)) }

        let tip = bodyLabel("压力、焦虑、活力为自我评估百分比：压力、焦虑数值越低身心越放松；活力越高精力越充沛。结果受情绪、休息、生活节奏影响，建议和自身长期数据对比。")
        card.addSubview(gauges)
        card.addSubview(tip)
        gauges.snp.makeConstraints {
            $0.top.equalToSuperview().offset(23)
            $0.leading.trailing.equalToSuperview().inset(12)
            $0.height.equalTo(80)
        }
        tip.snp.makeConstraints {
            $0.top.equalTo(gauges.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(15)
            $0.bottom.equalToSuperview().inset(20)
        }
        addMembershipMask(to: card, fakeTrialUnlockState: HGAnalyticsState.FakeTrial.unlockStress)
        return card
    }

    private func makeGauge(title: String, percent: Int) -> UIView {
        let wrap = UIView()
        let gauge = UIImageView(image: UIImage(named: "health_home_gauge_line"))
        gauge.contentMode = .scaleAspectFit
        wrap.addSubview(gauge)
        gauge.snp.makeConstraints {
            $0.top.centerX.equalToSuperview()
            $0.width.equalTo(89)
            $0.height.equalTo(49)
        }

        HealthGaugeNeedle.attach(to: wrap, gauge: gauge, percent: percent)

        let value = UILabel()
        let text = NSMutableAttributedString(
            string: "\(percent)",
            attributes: [
                .font: UIFont(name: "DINAlternate-Bold", size: 24) ?? .systemFont(ofSize: 24, weight: .bold),
                .foregroundColor: AppColor.text,
            ]
        )
        text.append(NSAttributedString(
            string: "%",
            attributes: [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: Self.tertiary,
            ]
        ))
        value.attributedText = text
        value.textAlignment = .center
        wrap.addSubview(value)
        value.snp.makeConstraints {
            $0.centerX.equalTo(gauge)
            $0.bottom.equalTo(gauge).offset(-2)
        }
        wrap.bringSubviewToFront(value)

        let label = UILabel()
        label.text = title
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = AppColor.text
        label.textAlignment = .center
        wrap.addSubview(label)
        label.snp.makeConstraints {
            $0.top.equalTo(gauge.snp.bottom).offset(8)
            $0.centerX.bottom.equalToSuperview()
        }
        return wrap
    }

    // MARK: - Cardio

    private func makeCardioCard() -> UIView {
        let card = ReportGlassCard()
        let rows: [[(String, String, String, String, String, HealthMetricTone?)]] = [
            [
                ("心律不齐", "\(report.arrhythmia)", "次", "心跳整齐度，反映自主神经调节", "health_report_arrhythmia_wave",
                 HealthMetricBands.evaluate(.irregularHeartbeat, value: Double(report.arrhythmia)).tone),
                ("呼吸频率", "\(report.breathRate)", "次/分", "呼吸频率：反映节律与代谢", "health_home_metric_breath",
                 HealthMetricBands.evaluate(.breathRate, value: Double(report.breathRate)).tone),
            ],
            [
                ("心脏负荷", "\(report.heartLoad)", "dB", "血管阻力，数值越低负担越小", "health_home_metric_load",
                 HealthMetricBands.evaluate(.cardiacWorkload, value: Double(report.heartLoad)).tone),
                ("血管容量", "\(report.vesselVolume)", "SI", "血管血容量，反映外周充盈度", "health_report_vessel_wave",
                 HealthMetricBands.evaluate(.vascularCapacity, value: Double(report.vesselVolume)).tone),
            ],
        ]

        var previous: UIView?
        for (index, pair) in rows.enumerated() {
            let row = UIView()
            let left = makeMetricCell(
                title: pair[0].0, value: pair[0].1, unit: pair[0].2,
                tip: pair[0].3, chartName: pair[0].4, tone: pair[0].5
            )
            let right = makeMetricCell(
                title: pair[1].0, value: pair[1].1, unit: pair[1].2,
                tip: pair[1].3, chartName: pair[1].4, tone: pair[1].5
            )
            row.addSubview(left)
            row.addSubview(right)
            left.snp.makeConstraints {
                $0.leading.top.bottom.equalToSuperview()
                $0.width.equalToSuperview().multipliedBy(0.5)
                $0.height.equalTo(127)
            }
            right.snp.makeConstraints {
                $0.trailing.top.bottom.equalToSuperview()
                $0.width.equalToSuperview().multipliedBy(0.5)
            }
            card.addSubview(row)
            row.snp.makeConstraints {
                if let previous {
                    $0.top.equalTo(previous.snp.bottom)
                } else {
                    $0.top.equalToSuperview()
                }
                $0.leading.trailing.equalToSuperview()
            }
            previous = row

            if index == 0 {
                let divider = UIView()
                divider.backgroundColor = UIColor.black.withAlphaComponent(0.06)
                card.addSubview(divider)
                divider.snp.makeConstraints {
                    $0.top.equalTo(row.snp.bottom)
                    $0.leading.trailing.equalToSuperview().inset(16)
                    $0.height.equalTo(1)
                }
                previous = divider
            }
        }
        previous?.snp.makeConstraints { $0.bottom.equalToSuperview() }
        addMembershipMask(to: card, fakeTrialUnlockState: HGAnalyticsState.FakeTrial.unlockCardio)
        return card
    }

    private func makeMetricCell(
        title: String,
        value: String,
        unit: String,
        tip: String,
        chartName: String,
        tone: HealthMetricTone?
    ) -> UIView {
        let cell = UIView()
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        titleLabel.textColor = AppColor.text

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = UIFont(name: "DINAlternate-Bold", size: 28) ?? .systemFont(ofSize: 28, weight: .bold)
        valueLabel.textColor = (tone ?? .neutral).uiColor

        let unitLabel = UILabel()
        unitLabel.text = unit
        unitLabel.font = .systemFont(ofSize: 14)
        unitLabel.textColor = Self.tertiary

        let tipLabel = UILabel()
        tipLabel.text = tip
        tipLabel.font = .systemFont(ofSize: 11)
        tipLabel.textColor = Self.tertiary
        tipLabel.numberOfLines = 2

        let chart = UIImageView(image: UIImage(named: chartName))
        chart.contentMode = .scaleAspectFit

        cell.addSubview(titleLabel)
        cell.addSubview(valueLabel)
        cell.addSubview(unitLabel)
        cell.addSubview(tipLabel)
        cell.addSubview(chart)

        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(24)
            $0.leading.equalToSuperview().inset(16)
        }
        valueLabel.snp.makeConstraints {
            $0.leading.equalTo(titleLabel)
            $0.top.equalTo(titleLabel.snp.bottom).offset(12)
        }
        unitLabel.snp.makeConstraints {
            $0.leading.equalTo(valueLabel.snp.trailing).offset(4)
            $0.bottom.equalTo(valueLabel).offset(-2)
        }
        tipLabel.snp.makeConstraints {
            $0.leading.equalTo(titleLabel)
            $0.trailing.equalToSuperview().inset(8)
            $0.top.equalTo(valueLabel.snp.bottom).offset(10)
        }
        chart.snp.makeConstraints {
            // 与首页指标格一致：右侧图距 cell 右缘 32
            $0.trailing.equalToSuperview().inset(32)
            $0.centerY.equalTo(valueLabel)
            $0.width.equalTo(55)
            $0.height.equalTo(32)
        }
        return cell
    }

    private func makeFooterNote() -> UIView {
        let label = UILabel()
        label.text = "* 本报告结果为基于面部血流特征与生物光学算法的估算，仅供日常身心健康自我追踪与生活作息参考，不作为任何疾病的临床诊断依据或医疗用途。"
        label.font = .systemFont(ofSize: 12)
        label.textColor = Self.tertiary
        label.numberOfLines = 0
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineHeightMultiple = 1.5
        label.attributedText = NSAttributedString(
            string: label.text ?? "",
            attributes: [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: Self.tertiary,
                .paragraphStyle: paragraph,
            ]
        )
        return label
    }

    // MARK: - Helpers

    private func sectionTitle(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.textColor = AppColor.text
        return label
    }

    private func bodyLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.numberOfLines = 0
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineHeightMultiple = 1.5
        label.attributedText = NSAttributedString(
            string: text,
            attributes: [
                .font: UIFont.systemFont(ofSize: 14),
                .foregroundColor: Self.secondary,
                .paragraphStyle: paragraph,
            ]
        )
        return label
    }

    private func mixedLabel(prefix: String, value: String) -> UILabel {
        let label = UILabel()
        let text = NSMutableAttributedString(
            string: prefix,
            attributes: [
                .font: UIFont.systemFont(ofSize: 13),
                .foregroundColor: Self.secondary,
            ]
        )
        text.append(NSAttributedString(
            string: value,
            attributes: [
                .font: UIFont.systemFont(ofSize: 13, weight: .medium),
                .foregroundColor: AppColor.text,
            ]
        ))
        label.attributedText = text
        return label
    }

    private func legendItem(color: UIColor, text: String) -> UIView {
        let wrap = UIView()
        let dot = UIView()
        dot.backgroundColor = color
        dot.layer.cornerRadius = 3
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 13)
        label.textColor = Self.secondary
        wrap.addSubview(dot)
        wrap.addSubview(label)
        dot.snp.makeConstraints {
            $0.leading.centerY.equalToSuperview()
            $0.size.equalTo(6)
        }
        label.snp.makeConstraints {
            $0.leading.equalTo(dot.snp.trailing).offset(4)
            $0.trailing.top.bottom.equalToSuperview()
        }
        return wrap
    }

    /// 色条分段；段间距默认 5（稿面蓝/绿/黄/橙柱之间留白）
    private func segmentedBar(segments: [(UIColor, CGFloat)], height: CGFloat, spacing: CGFloat = 5) -> UIView {
        let total = max(segments.reduce(0) { $0 + $1.1 }, 1)
        let gapTotal = spacing * CGFloat(max(segments.count - 1, 0))
        let container = UIView()
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .fill
        stack.distribution = .fill
        stack.spacing = spacing
        container.addSubview(stack)
        stack.snp.makeConstraints { $0.edges.equalToSuperview() }

        for seg in segments {
            let v = UIView()
            v.backgroundColor = seg.0
            v.layer.cornerRadius = height / 2
            v.clipsToBounds = true
            stack.addArrangedSubview(v)
            // width_i = r_i * (W - gaps)，保证比例 + 间距
            let ratio = seg.1 / total
            v.snp.makeConstraints {
                $0.height.equalTo(height)
                $0.width.equalTo(container.snp.width).multipliedBy(ratio).offset(-gapTotal * ratio)
            }
        }
        return container
    }

    private func padded(_ view: UIView) -> UIView {
        let wrap = UIView()
        wrap.addSubview(view)
        view.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16))
        }
        return wrap
    }

    private func diastolicProgress(_ diastolic: Int) -> Double {
        let x = Double(diastolic)
        if x < 60 { return max(0, (x - 40) / 20 * 0.25) }
        if x < 80 { return 0.25 + (x - 60) / 20 * 0.25 }
        if x < 90 { return 0.5 + (x - 80) / 10 * 0.25 }
        return min(1, 0.75 + (x - 90) / 30 * 0.25)
    }

    private func metricToneCounts() -> (blue: Int, green: Int, orange: Int) {
        let kinds: [(HealthMetricKind, Double)] = [
            (.systolic, Double(report.systolic)),
            (.diastolic, Double(report.diastolic)),
            (.hrv, Double(report.hrv)),
            (.heartRate, Double(report.heartRate)),
            (.stressIndex, Double(report.stress)),
            (.vitalityIndex, Double(report.vitality)),
            (.breathRate, Double(report.breathRate)),
            (.irregularHeartbeat, Double(report.arrhythmia)),
            (.cardiacWorkload, Double(report.heartLoad)),
            (.vascularCapacity, Double(report.vesselVolume)),
        ]
        var blue = 0, green = 0, orange = 0
        for (kind, value) in kinds {
            switch HealthMetricBands.evaluate(kind, value: value).tone {
            case .yellow: blue += 1
            case .green, .lightGreen: green += 1
            case .red, .lightRed: orange += 1
            case .neutral: green += 1
            }
        }
        return (max(blue, 1), max(green, 1), max(orange, 1))
    }
}

// MARK: - Glass card（对齐稿：白边 + 上透下实渐变）

private final class ReportGlassCard: UIView {
    private let fill = CAGradientLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.cornerRadius = 20
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.cgColor
        clipsToBounds = true
        fill.colors = [
            UIColor.white.withAlphaComponent(0.43).cgColor,
            UIColor.white.withAlphaComponent(0.8).cgColor,
        ]
        fill.startPoint = CGPoint(x: 0.5, y: 0)
        fill.endPoint = CGPoint(x: 0.5, y: 1)
        layer.insertSublayer(fill, at: 0)
    }

    required init?(coder: NSCoder) { nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        fill.frame = bounds
    }
}

/// 非会员报告卡片遮罩：保留底层数据轮廓并用毛玻璃模糊，整块可点击跳订阅页。
final class MembershipReportBlurMaskView: UIControl {
    private static let blurContext = CIContext(options: [.cacheIntermediates: false])
    private let blurredContent = UIImageView()
    private let lightOverlay = UIView()
    private let tintGradient = CAGradientLayer()
    private let backdropColor: UIColor
    private var capturedSize = CGSize.zero
    private var captureQueued = false

    init(showsUnlockButton: Bool, backdropColor: UIColor = AppColor.background) {
        self.backdropColor = backdropColor
        super.init(frame: .zero)
        accessibilityLabel = "点击开通会员查看完整报告"

        blurredContent.isUserInteractionEnabled = false
        blurredContent.contentMode = .scaleToFill
        addSubview(blurredContent)
        blurredContent.snp.makeConstraints { $0.edges.equalToSuperview() }

        lightOverlay.isUserInteractionEnabled = false
        tintGradient.colors = [
            UIColor.white.withAlphaComponent(0.02).cgColor,
            UIColor(white: 0.84, alpha: 0.06).cgColor,
            UIColor.white.withAlphaComponent(0.03).cgColor
        ]
        tintGradient.locations = [0, 0.54, 1]
        lightOverlay.layer.addSublayer(tintGradient)
        addSubview(lightOverlay)
        lightOverlay.snp.makeConstraints { $0.edges.equalToSuperview() }

        guard showsUnlockButton else { return }
        let prompt = UIView()
        prompt.isUserInteractionEnabled = false
        prompt.backgroundColor = AppColor.primary
        prompt.layer.cornerRadius = 14
        prompt.layer.shadowColor = UIColor.black.withAlphaComponent(0.14).cgColor
        prompt.layer.shadowOpacity = 1
        prompt.layer.shadowRadius = 5
        prompt.layer.shadowOffset = CGSize(width: 0, height: 2)

        let lock = UIImageView(image: UIImage(systemName: "lock.fill"))
        lock.tintColor = .white
        lock.contentMode = .scaleAspectFit

        let label = UILabel()
        label.text = "解锁会员查看"
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .white

        addSubview(prompt)
        prompt.addSubview(lock)
        prompt.addSubview(label)
        prompt.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.height.equalTo(28)
        }
        lock.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(10)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(12)
        }
        label.snp.makeConstraints {
            $0.leading.equalTo(lock.snp.trailing).offset(5)
            $0.trailing.equalToSuperview().inset(10)
            $0.centerY.equalToSuperview()
        }
    }

    required init?(coder: NSCoder) { nil }

    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        refreshBlurredContent()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        tintGradient.frame = lightOverlay.bounds
        if bounds.size != capturedSize {
            refreshBlurredContent()
        }
    }

    func refreshBlurredContent() {
        guard !captureQueued else { return }
        captureQueued = true
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.captureQueued = false
            self.captureUnderlyingCard()
        }
    }

    private func captureUnderlyingCard() {
        guard let card = superview, bounds.width > 1, bounds.height > 1 else { return }
        let scale = min(UIScreen.main.scale, 2)
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        isHidden = true
        let image = UIGraphicsImageRenderer(size: bounds.size, format: format).image { context in
            context.cgContext.setFillColor(backdropColor.cgColor)
            context.cgContext.fill(CGRect(origin: .zero, size: bounds.size))
            context.cgContext.translateBy(x: -frame.minX, y: -frame.minY)
            card.layer.render(in: context.cgContext)
        }
        isHidden = false
        guard let source = CIImage(image: image) else { return }
        let blurred = source.clampedToExtent()
            .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: 7 * scale])
            .cropped(to: source.extent)
        guard let result = Self.blurContext.createCGImage(blurred, from: source.extent) else { return }
        blurredContent.image = UIImage(cgImage: result, scale: scale, orientation: .up)
        capturedSize = bounds.size
    }
}
