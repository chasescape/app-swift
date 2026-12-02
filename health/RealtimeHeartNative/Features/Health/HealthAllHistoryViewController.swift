import SnapKit
import UIKit

/// 全部历史记录（Figma `1618:53010`）
final class HealthAllHistoryViewController: UIViewController {
    private let gradientLayer = CAGradientLayer()
    private let scrollView = UIScrollView()
    private let stack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "全部历史记录"
        view.backgroundColor = AppColor.background
        navigationItem.largeTitleDisplayMode = .never
        // iOS 26：系统返回按钮的 Liquid Glass 底板无法关掉；用 leftItem + hidesSharedBackground
        let back = UIBarButtonItem(
            image: UIImage(systemName: "chevron.left"),
            style: .plain,
            target: self,
            action: #selector(popBack)
        )
        if #available(iOS 26.0, *) {
            back.hidesSharedBackground = true
        }
        navigationItem.leftBarButtonItem = back
        configureBackground()
        configureScroll()
        reload()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        HGAnalytics.BloodPressureTab.track(HGAnalyticsState.BloodTab.historyShow)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.navigationBar.tintColor = AppColor.text
        // 自定义 leftItem 后保留侧滑返回
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
        navigationController?.interactivePopGestureRecognizer?.delegate = nil
        guard !HealthHomeViewController.isForceFilledPreview else {
            reload()
            return
        }
        HealthStore.shared.refreshCloudMeasurements { [weak self] _ in
            self?.reload()
        }
    }

    @objc private func popBack() {
        navigationController?.popViewController(animated: true)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    private func configureBackground() {
        // Figma：顶部 #CBE7EA → 底部 #E8EEEE
        gradientLayer.colors = [
            UIColor(red: 203 / 255, green: 231 / 255, blue: 234 / 255, alpha: 1).cgColor,
            UIColor(red: 232 / 255, green: 238 / 255, blue: 238 / 255, alpha: 1).cgColor
        ]
        gradientLayer.locations = [0, 1]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(gradientLayer, at: 0)
    }

    private func configureScroll() {
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.backgroundColor = .clear
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .fill
        view.addSubview(scrollView)
        scrollView.addSubview(stack)
        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }
        stack.snp.makeConstraints {
            $0.top.equalToSuperview().offset(8)
            $0.leading.trailing.equalTo(view).inset(16)
            $0.bottom.equalToSuperview().inset(24)
            $0.width.equalTo(view).offset(-32)
        }
    }

    private func reload() {
        stack.arrangedSubviews.forEach {
            stack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        let reports: [HealthScanReport]
        if HealthHomeViewController.isForceFilledPreview {
            reports = HealthHomeViewController.previewReportsForUI
        } else {
            reports = HealthStore.shared.scanReports
        }
        if reports.isEmpty {
            let empty = UILabel()
            empty.text = "暂无历史记录"
            empty.font = .systemFont(ofSize: 14)
            empty.textColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)
            empty.textAlignment = .center
            stack.addArrangedSubview(empty)
            return
        }
        reports.forEach { stack.addArrangedSubview(makeCard($0)) }
    }

    private func makeCard(_ report: HealthScanReport) -> UIView {
        let card = UIView()
        card.backgroundColor = UIColor.white.withAlphaComponent(0.72)
        card.layer.cornerRadius = 20
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor.white.cgColor
        card.snp.makeConstraints { $0.height.equalTo(122) }
        let hit = UIControl()
        hit.addAction(UIAction { [weak self] _ in
            self?.navigationController?.pushViewController(
                HealthReportViewController(report: report),
                animated: true
            )
        }, for: .touchUpInside)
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
        time.text = Self.relativeTimeText(report.measuredAt)
        time.font = .systemFont(ofSize: 13)
        time.textColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)
        card.addSubview(time)
        time.snp.makeConstraints { $0.centerY.equalTo(title); $0.trailing.equalToSuperview().inset(16) }

        let divider = UIView()
        divider.backgroundColor = UIColor.black.withAlphaComponent(0.06)
        card.addSubview(divider)
        divider.snp.makeConstraints {
            $0.top.equalToSuperview().offset(57)
            $0.leading.trailing.equalToSuperview().inset(15)
            $0.height.equalTo(1)
        }

        let hrStack = Self.metricStack(
            caption: "心率:",
            value: "\(report.heartRate)",
            unit: "次 / 分"
        )
        let bpStack = Self.metricStack(
            caption: "血压:",
            value: report.bloodPressureText,
            unit: "mmHg"
        )
        card.addSubview(hrStack)
        card.addSubview(bpStack)
        hrStack.snp.makeConstraints {
            $0.leading.equalToSuperview().inset(15)
            $0.top.equalTo(divider.snp.bottom).offset(16)
        }
        bpStack.snp.makeConstraints {
            $0.leading.equalToSuperview().inset(143)
            $0.centerY.equalTo(hrStack)
        }
        card.bringSubviewToFront(hit)
        return card
    }

    private static func metricStack(caption: String, value: String, unit: String) -> UIStackView {
        let c = UILabel()
        c.text = caption
        c.font = .systemFont(ofSize: 13)
        c.textColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)

        let v = UILabel()
        v.text = value
        v.font = UIFont(name: "DINAlternate-Bold", size: 24) ?? .systemFont(ofSize: 24, weight: .bold)
        v.textColor = AppColor.text

        let u = UILabel()
        u.text = unit
        u.font = .systemFont(ofSize: 13)
        u.textColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 1)

        let stack = UIStackView(arrangedSubviews: [c, v, u])
        stack.axis = .horizontal
        stack.alignment = .lastBaseline
        stack.spacing = 4
        return stack
    }

    private static func relativeTimeText(_ date: Date) -> String {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let time = formatter.string(from: date)
        if calendar.isDateInToday(date) { return "今天 \(time)" }
        if calendar.isDateInYesterday(date) { return "昨天 \(time)" }
        formatter.dateFormat = "MM.dd HH:mm"
        return formatter.string(from: date)
    }
}
