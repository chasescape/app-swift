import UIKit

final class HealthRecordsViewController: UITableViewController {
    enum Kind: Int {
        case bloodPressure
        case bloodSugar
        case pulse
    }

    private let kind: Kind

    init(kind: Kind) {
        self.kind = kind
        super.init(style: .insetGrouped)
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = titleForKind
        tableView.backgroundColor = AppColor.background
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "record")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        recordsCount
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        recordsCount == 0 ? nil : "仅保留最近 30 天记录"
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "record", for: indexPath)
        cell.accessoryType = .none
        var content = cell.defaultContentConfiguration()
        content.textProperties.font = .systemFont(ofSize: 17, weight: .medium)
        content.secondaryTextProperties.color = .secondaryLabel

        switch kind {
        case .bloodPressure:
            let record = HealthStore.shared.bloodPressureRecords[indexPath.row]
            content.text = "\(record.systolic) / \(record.diastolic) mmHg"
            content.secondaryText = dateFormatter.string(from: record.measuredAt)
        case .bloodSugar:
            let record = HealthStore.shared.bloodSugarRecords[indexPath.row]
            content.text = String(format: "%@  %.1f mmol/L", record.kind.rawValue, record.value)
            content.secondaryText = dateFormatter.string(from: record.measuredAt)
        case .pulse:
            let record = HealthStore.shared.pulseRecords[indexPath.row]
            content.text = "估算脉率 \(record.bpm) 次/分钟"
            content.secondaryText = dateFormatter.string(from: record.measuredAt)
            cell.accessoryType = .disclosureIndicator
        }
        cell.contentConfiguration = content
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard kind == .pulse else { return }
        navigationController?.pushViewController(PulseReportViewController(estimate: HealthStore.shared.pulseRecords[indexPath.row]), animated: true)
    }

    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete else { return }
        switch kind {
        case .bloodPressure:
            let record = HealthStore.shared.bloodPressureRecords[indexPath.row]
            HealthStore.shared.delete(record)
        case .bloodSugar:
            let record = HealthStore.shared.bloodSugarRecords[indexPath.row]
            HealthStore.shared.delete(record)
        case .pulse:
            let record = HealthStore.shared.pulseRecords[indexPath.row]
            HealthStore.shared.delete(record)
        }
        tableView.deleteRows(at: [indexPath], with: .automatic)
    }

    private var titleForKind: String {
        switch kind {
        case .bloodPressure: return "全部血压记录"
        case .bloodSugar: return "全部血糖记录"
        case .pulse: return "全部脉率估算记录"
        }
    }

    private var recordsCount: Int {
        switch kind {
        case .bloodPressure: return HealthStore.shared.bloodPressureRecords.count
        case .bloodSugar: return HealthStore.shared.bloodSugarRecords.count
        case .pulse: return HealthStore.shared.pulseRecords.count
        }
    }

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日 HH:mm"
        return formatter
    }
}
