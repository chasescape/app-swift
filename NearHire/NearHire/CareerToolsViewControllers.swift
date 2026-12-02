import UIKit
import SnapKit
import QuickLook
import PDFKit

private final class ToolPageHeader: UIView {
    init(title: String, target: Any?, action: Selector) {
        super.init(frame: .zero)
        let back = UIButton.symbol("chevron.left", tint: AppTheme.current.foreground)
        back.backgroundColor = AppTheme.current.surface; back.round(20); back.accessibilityLabel = "返回"
        back.addTarget(target, action: action, for: .touchUpInside); back.snp.makeConstraints { $0.size.equalTo(40) }
        let label = UILabel.make(title, size: 22, weight: .bold, color: AppTheme.current.foreground)
        let row = UIStackView(arrangedSubviews: [back, label, UIView()]); row.alignment = .center; row.spacing = 10
        addSubview(row); row.snp.makeConstraints { $0.edges.equalToSuperview() }
    }
    required init?(coder: NSCoder) { fatalError() }
}

final class SalaryReferenceViewController: ThemedViewController {
    override func viewDidLoad() {
        super.viewDidLoad(); hidesBottomBarWhenPushed = true
        let scroll = UIScrollView(); let stack = UIStackView(); stack.axis = .vertical; stack.spacing = 12
        view.addSubview(scroll); scroll.addSubview(stack)
        scroll.snp.makeConstraints { $0.edges.equalToSuperview() }
        stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 18, left: 20, bottom: 36, right: 20)); $0.width.equalToSuperview().offset(-40) }
        stack.addArrangedSubview(ToolPageHeader(title: "薪资参考", target: self, action: #selector(close)))
        let note = UILabel.make("国家统计局 · 2025 年城镇单位就业人员年平均工资", size: 11, color: AppTheme.current.secondaryText); note.numberOfLines = 0; stack.addArrangedSubview(note)

        stack.addArrangedSubview(highlight(title: "城镇非私营单位", annual: "¥129,441", monthly: "月均约 ¥10,787", color: .nhPurple))
        stack.addArrangedSubview(highlight(title: "城镇私营单位", annual: "¥71,590", monthly: "月均约 ¥5,966", color: .nhBlue))
        stack.addArrangedSubview(UILabel.make("规模以上企业 · 分岗位类型", size: 17, weight: .bold, color: AppTheme.current.foreground))
        [("中层及以上管理人员", "¥210,016"), ("专业技术人员", "¥155,491"), ("办事人员和有关人员", "¥94,936"), ("生产生活服务人员", "¥79,857"), ("生产制造及有关人员", "¥80,739")].forEach { stack.addArrangedSubview(row(title: $0.0, value: $0.1)) }
        let footnote = UILabel.make("说明：以上是全国年度平均工资统计口径，月均值为年平均工资 ÷ 12，仅供比较，不代表具体城市、公司或岗位报价。", size: 11, color: AppTheme.current.secondaryText); footnote.numberOfLines = 0; stack.addArrangedSubview(footnote)
        let source = UIButton(type: .system); source.setTitle("查看国家统计局原始数据", for: .normal); source.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold); source.setTitleColor(.nhBlack, for: .normal); source.backgroundColor = .nhPurple; source.round(15); source.addTarget(self, action: #selector(openSource), for: .touchUpInside); source.snp.makeConstraints { $0.height.equalTo(50) }; stack.addArrangedSubview(source)
    }

    private func highlight(title: String, annual: String, monthly: String, color: UIColor) -> UIView { let card = UIView(); card.backgroundColor = color; card.round(19); card.snp.makeConstraints { $0.height.equalTo(118) }; let titleLabel = UILabel.make(title, size: 12, weight: .semibold, color: .nhBlack); let annualLabel = UILabel.make(annual, size: 29, weight: .bold, color: .nhBlack); let monthlyLabel = UILabel.make(monthly, size: 11, color: UIColor.nhBlack.withAlphaComponent(0.58)); [titleLabel, annualLabel, monthlyLabel].forEach(card.addSubview); titleLabel.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(17) }; annualLabel.snp.makeConstraints { $0.leading.equalTo(titleLabel); $0.top.equalTo(titleLabel.snp.bottom).offset(9) }; monthlyLabel.snp.makeConstraints { $0.leading.equalTo(annualLabel.snp.trailing).offset(10); $0.lastBaseline.equalTo(annualLabel) }; return card }
    private func row(title: String, value: String) -> UIView { let card = UIView(); card.backgroundColor = AppTheme.current.surface; card.round(15); card.snp.makeConstraints { $0.height.equalTo(58) }; let left = UILabel.make(title, size: 13, weight: .semibold, color: AppTheme.current.foreground); let right = UILabel.make(value, size: 14, weight: .bold, color: .nhPurple); card.addSubview(left); card.addSubview(right); left.snp.makeConstraints { $0.leading.equalToSuperview().inset(15); $0.centerY.equalToSuperview() }; right.snp.makeConstraints { $0.trailing.equalToSuperview().inset(15); $0.centerY.equalToSuperview() }; return card }
    @objc private func openSource() { guard let url = URL(string: "https://www.stats.gov.cn/sj/zxfb/202605/t20260515_1963707.html") else { return }; navigationController?.pushViewController(WebContentViewController(pageTitle: "国家统计局工资数据", url: url), animated: true) }
    @objc private func close() { navigationController?.popViewController(animated: true) }
}

final class InterviewChecklistViewController: ThemedViewController {
    private let stack = UIStackView()
    override func viewDidLoad() { super.viewDidLoad(); hidesBottomBarWhenPushed = true; let scroll = UIScrollView(); view.addSubview(scroll); scroll.addSubview(stack); stack.axis = .vertical; stack.spacing = 12; scroll.snp.makeConstraints { $0.edges.equalToSuperview() }; stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 18, left: 20, bottom: 36, right: 20)); $0.width.equalToSuperview().offset(-40) }; NotificationCenter.default.addObserver(self, selector: #selector(reload), name: .storeDidChange, object: nil); reload() }
    @objc private func reload() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        stack.addArrangedSubview(ToolPageHeader(title: "面试清单", target: self, action: #selector(close)))
        let jobs = AppStore.shared.records.compactMap { record in AppStore.shared.allJobs.first { $0.id == record.key } }
        stack.addArrangedSubview(UILabel.make("已报名 / 投递岗位 · \(jobs.count)", size: 17, weight: .bold, color: AppTheme.current.foreground))
        if jobs.isEmpty {
            let empty = UILabel.make("暂时没有已投递岗位\n可以先从首页选择合适的工作并完成投递", size: 13, color: AppTheme.current.secondaryText); empty.numberOfLines = 0; empty.textAlignment = .center; empty.backgroundColor = AppTheme.current.surface; empty.round(18); empty.snp.makeConstraints { $0.height.equalTo(120) }; stack.addArrangedSubview(empty)
        } else {
            jobs.forEach { job in let card = JobCardView(job: job); card.addAction(UIAction { [weak self] _ in self?.navigationController?.pushViewController(JobDetailViewController(job: job), animated: true) }, for: .touchUpInside); stack.addArrangedSubview(card) }
        }
        stack.addArrangedSubview(UILabel.make("面试前准备", size: 17, weight: .bold, color: AppTheme.current.foreground))
        ["确认面试时间、地点与联系人", "准备 2–3 个代表项目案例", "了解公司业务和岗位要求", "整理想向面试官提问的问题", "提前测试网络、摄像头与麦克风"].enumerated().forEach { index, text in stack.addArrangedSubview(checkRow(index: index + 1, text: text)) }
    }
    private func checkRow(index: Int, text: String) -> UIView { let row = UIView(); row.backgroundColor = AppTheme.current.surface; row.round(15); row.snp.makeConstraints { $0.height.equalTo(58) }; let number = UILabel.make("\(index)", size: 12, weight: .bold, color: .nhBlack); number.backgroundColor = .nhPurple; number.textAlignment = .center; number.round(15); let label = UILabel.make(text, size: 13, weight: .medium, color: AppTheme.current.foreground); row.addSubview(number); row.addSubview(label); number.snp.makeConstraints { $0.leading.equalToSuperview().inset(14); $0.centerY.equalToSuperview(); $0.size.equalTo(30) }; label.snp.makeConstraints { $0.leading.equalTo(number.snp.trailing).offset(12); $0.centerY.equalToSuperview(); $0.trailing.equalToSuperview().inset(14) }; return row }
    @objc private func close() { navigationController?.popViewController(animated: true) }
}

private struct PartTimeIncomeRecord: Codable {
    let id: UUID
    let source: String
    let amount: Double
    let date: Date
}

private enum PartTimeIncomeStore {
    private static let key = "nearhire.partTimeIncome.records"
    static var records: [PartTimeIncomeRecord] {
        get {
            guard let data = UserDefaults.standard.data(forKey: key),
                  let records = try? JSONDecoder().decode([PartTimeIncomeRecord].self, from: data) else { return [] }
            return records
        }
        set {
            guard let data = try? JSONEncoder().encode(newValue) else { return }
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

final class PartTimeIncomeViewController: ThemedViewController {
    private let stack = UIStackView()
    private let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "¥"
        formatter.maximumFractionDigits = 2
        return formatter
    }()
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M 月 d 日"
        return formatter
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        hidesBottomBarWhenPushed = true
        let scroll = UIScrollView()
        view.addSubview(scroll)
        scroll.addSubview(stack)
        stack.axis = .vertical
        stack.spacing = 12
        scroll.snp.makeConstraints { $0.edges.equalToSuperview() }
        stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 18, left: 20, bottom: 36, right: 20)); $0.width.equalToSuperview().offset(-40) }
        reload()
    }

    private func reload() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        stack.addArrangedSubview(ToolPageHeader(title: "兼职收入", target: self, action: #selector(close)))

        let records = PartTimeIncomeStore.records.sorted { $0.date > $1.date }
        let calendar = Calendar.current
        let monthlyRecords = records.filter { calendar.isDate($0.date, equalTo: Date(), toGranularity: .month) }
        let monthlyTotal = monthlyRecords.reduce(0) { $0 + $1.amount }
        let total = records.reduce(0) { $0 + $1.amount }

        let summary = UIView()
        summary.backgroundColor = .nhPurple
        summary.round(20)
        summary.snp.makeConstraints { $0.height.equalTo(154) }
        let caption = UILabel.make("本月兼职收入", size: 12, weight: .semibold, color: UIColor.nhBlack.withAlphaComponent(0.62))
        let amount = UILabel.make(currency(monthlyTotal), size: 34, weight: .bold, color: .nhBlack)
        let detail = UILabel.make("\(monthlyRecords.count) 笔收入  ·  累计 \(currency(total))", size: 11, color: UIColor.nhBlack.withAlphaComponent(0.58))
        [caption, amount, detail].forEach(summary.addSubview)
        caption.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(20) }
        amount.snp.makeConstraints { $0.leading.equalTo(caption); $0.top.equalTo(caption.snp.bottom).offset(12) }
        detail.snp.makeConstraints { $0.leading.equalTo(caption); $0.bottom.equalToSuperview().inset(20) }
        stack.addArrangedSubview(summary)

        let add = UIButton(type: .system)
        add.setTitle("＋ 记录一笔收入", for: .normal)
        add.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold)
        add.setTitleColor(AppTheme.current == .light ? .white : .nhBlack, for: .normal)
        add.backgroundColor = AppTheme.current == .light ? .nhBlack : .white
        add.round(15)
        add.addTarget(self, action: #selector(addIncome), for: .touchUpInside)
        add.snp.makeConstraints { $0.height.equalTo(52) }
        stack.addArrangedSubview(add)

        let heading = UILabel.make("收入明细", size: 17, weight: .bold, color: AppTheme.current.foreground)
        stack.addArrangedSubview(heading)
        if records.isEmpty {
            let empty = UILabel.make("还没有收入记录\n完成兼职后，把实际到账金额记在这里", size: 13, color: AppTheme.current.secondaryText)
            empty.numberOfLines = 0
            empty.textAlignment = .center
            empty.backgroundColor = AppTheme.current.surface
            empty.round(18)
            empty.snp.makeConstraints { $0.height.equalTo(130) }
            stack.addArrangedSubview(empty)
        } else {
            records.forEach { stack.addArrangedSubview(incomeRow($0)) }
        }
    }

    private func incomeRow(_ record: PartTimeIncomeRecord) -> UIView {
        let row = UIView()
        row.backgroundColor = AppTheme.current.surface
        row.round(16)
        row.snp.makeConstraints { $0.height.equalTo(74) }
        let source = UILabel.make(record.source, size: 14, weight: .semibold, color: AppTheme.current.foreground)
        let date = UILabel.make(dateFormatter.string(from: record.date), size: 10, color: AppTheme.current.secondaryText)
        let labels = UIStackView(arrangedSubviews: [source, date])
        labels.axis = .vertical
        labels.spacing = 5
        let amount = UILabel.make(currency(record.amount), size: 16, weight: .bold, color: .nhPurple)
        let more = UIButton.symbol("ellipsis", pointSize: 15, tint: AppTheme.current.secondaryText)
        more.showsMenuAsPrimaryAction = true
        more.menu = UIMenu(children: [UIAction(title: "删除记录", image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] _ in
            var records = PartTimeIncomeStore.records
            records.removeAll { $0.id == record.id }
            PartTimeIncomeStore.records = records
            self?.reload()
        }])
        [labels, amount, more].forEach(row.addSubview)
        labels.snp.makeConstraints { $0.leading.equalToSuperview().inset(16); $0.centerY.equalToSuperview() }
        more.snp.makeConstraints { $0.trailing.equalToSuperview().inset(8); $0.centerY.equalToSuperview(); $0.size.equalTo(34) }
        amount.snp.makeConstraints { $0.trailing.equalTo(more.snp.leading).offset(-6); $0.centerY.equalToSuperview() }
        return row
    }

    private func currency(_ value: Double) -> String {
        currencyFormatter.string(from: NSNumber(value: value)) ?? String(format: "¥%.2f", value)
    }

    @objc private func addIncome() {
        let alert = UIAlertController(title: "记录兼职收入", message: "填写实际到账金额", preferredStyle: .alert)
        alert.addTextField { field in field.placeholder = "收入来源，例如：活动执行" }
        alert.addTextField { field in field.placeholder = "金额"; field.keyboardType = .decimalPad }
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "保存", style: .default) { [weak self, weak alert] _ in
            guard let self, let fields = alert?.textFields else { return }
            let source = fields[0].text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let amountText = fields[1].text?.replacingOccurrences(of: ",", with: ".") ?? ""
            guard !source.isEmpty, let amount = Double(amountText), amount > 0 else {
                self.showInvalidIncome()
                return
            }
            var records = PartTimeIncomeStore.records
            records.append(.init(id: UUID(), source: source, amount: amount, date: Date()))
            PartTimeIncomeStore.records = records
            self.reload()
        })
        present(alert, animated: true)
    }

    private func showInvalidIncome() {
        let alert = UIAlertController(title: "无法保存", message: "请填写收入来源和大于 0 的金额。", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "知道了", style: .default))
        present(alert, animated: true)
    }

    @objc private func close() { navigationController?.popViewController(animated: true) }
}

final class ResumeReaderViewController: ThemedViewController, QLPreviewControllerDataSource {
    private let preview = QLPreviewController()
    override func viewDidLoad() {
        super.viewDidLoad(); hidesBottomBarWhenPushed = true
        let header = ToolPageHeader(title: "简历检查", target: self, action: #selector(close)); view.addSubview(header); header.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide).offset(18); $0.leading.trailing.equalToSuperview().inset(20) }
        guard let resumeURL = AppStore.shared.resumeURL else { showEmpty(below: header); return }
        if resumeURL.pathExtension.lowercased() == "pdf" {
            showPDF(at: resumeURL, below: header)
        } else {
            preview.dataSource = self; addChild(preview); view.addSubview(preview.view); preview.view.snp.makeConstraints { $0.top.equalTo(header.snp.bottom).offset(14); $0.leading.trailing.bottom.equalToSuperview() }; preview.didMove(toParent: self)
        }
    }
    private func showPDF(at url: URL, below header: UIView) {
        guard let document = PDFDocument(url: url) else { showFailure(below: header); return }
        let pdfView = PDFView(); pdfView.document = document; pdfView.autoScales = true; pdfView.displayMode = .singlePageContinuous; pdfView.displayDirection = .vertical; pdfView.backgroundColor = AppTheme.current.background
        view.addSubview(pdfView); pdfView.snp.makeConstraints { $0.top.equalTo(header.snp.bottom).offset(14); $0.leading.trailing.bottom.equalToSuperview() }
    }
    private func showEmpty(below header: UIView) { let message = UILabel.make("还没有上传简历\n请先在“我的”页面上传 PDF、DOC 或 DOCX 文件", size: 14, color: AppTheme.current.secondaryText); message.numberOfLines = 0; message.textAlignment = .center; let button = UIButton(type: .system); button.setTitle("去上传简历", for: .normal); button.titleLabel?.font = .systemFont(ofSize: 14, weight: .bold); button.setTitleColor(.nhBlack, for: .normal); button.backgroundColor = .nhPurple; button.round(15); button.addTarget(self, action: #selector(openProfile), for: .touchUpInside); view.addSubview(message); view.addSubview(button); message.snp.makeConstraints { $0.top.equalTo(header.snp.bottom).offset(100); $0.centerX.equalToSuperview(); $0.leading.trailing.equalToSuperview().inset(32) }; button.snp.makeConstraints { $0.top.equalTo(message.snp.bottom).offset(22); $0.centerX.equalToSuperview(); $0.width.equalTo(150); $0.height.equalTo(48) } }
    private func showFailure(below header: UIView) { let message = UILabel.make("这个 PDF 无法读取\n文件可能已损坏、加密或尚未完整保存，请重新上传后再试。", size: 14, color: AppTheme.current.secondaryText); message.numberOfLines = 0; message.textAlignment = .center; view.addSubview(message); message.snp.makeConstraints { $0.top.equalTo(header.snp.bottom).offset(100); $0.leading.trailing.equalToSuperview().inset(32) } }
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int { AppStore.shared.resumeURL == nil ? 0 : 1 }
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem { AppStore.shared.resumeURL! as NSURL }
    @objc private func openProfile() {
        tabBarController?.selectedIndex = 3
        navigationController?.popToRootViewController(animated: false)
    }
    @objc private func close() { navigationController?.popViewController(animated: true) }
}
