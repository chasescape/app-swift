import SnapKit
import UIKit

final class VitalsViewController: UIViewController {
    private let segmented = UISegmentedControl(items: ["血压", "血糖"])
    private let categoryLabel = UILabel(), latestCaptionLabel = UILabel()
    private let primaryValueLabel = UILabel(), secondaryValueLabel = UILabel(), separatorLabel = UILabel(), unitLabel = UILabel(), statusLabel = UILabel()
    private weak var latestIcon: UIImageView?
    private let countValueLabel = UILabel(), firstAverageLabel = UILabel(), secondAverageLabel = UILabel()
    private let firstAverageCaptionLabel = UILabel(), secondAverageCaptionLabel = UILabel()
    private let trendView = VitalTrendView()
    private let recordButton = PrimaryButton(title: "记录血压")

    override func viewDidLoad() {
        super.viewDidLoad()
        makeTitle("健康记录")
        view.backgroundColor = AppColor.background
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "全部记录", style: .plain, target: self, action: #selector(showAllRecords))
        configureView()
        refresh()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refresh()
    }

    private func configureView() {
        let scroll = UIScrollView()
        scroll.alwaysBounceVertical = true
        let content = UIStackView()
        content.axis = .vertical
        content.spacing = 16
        view.addSubview(scroll)
        scroll.addSubview(content)
        scroll.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }
        content.snp.makeConstraints { $0.edges.equalToSuperview().inset(16); $0.width.equalTo(scroll).offset(-32) }

        segmented.selectedSegmentIndex = 0
        segmented.selectedSegmentTintColor = AppColor.primary
        segmented.backgroundColor = .white.withAlphaComponent(0.8)
        segmented.setTitleTextAttributes([.foregroundColor: AppColor.text, .font: UIFont.systemFont(ofSize: 15, weight: .medium)], for: .normal)
        segmented.setTitleTextAttributes([.foregroundColor: UIColor.white, .font: UIFont.systemFont(ofSize: 15, weight: .semibold)], for: .selected)
        segmented.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
        content.addArrangedSubview(segmented)
        segmented.snp.makeConstraints { $0.height.equalTo(42) }

        let heading = UIStackView()
        heading.axis = .vertical
        heading.spacing = 5
        categoryLabel.font = .systemFont(ofSize: 24, weight: .bold)
        categoryLabel.textColor = AppColor.text
        latestCaptionLabel.font = .systemFont(ofSize: 14)
        latestCaptionLabel.textColor = .secondaryLabel
        heading.addArrangedSubview(categoryLabel)
        heading.addArrangedSubview(latestCaptionLabel)
        content.addArrangedSubview(heading)

        content.addArrangedSubview(latestCard())
        content.addArrangedSubview(summaryCard())
        content.addArrangedSubview(trendCard())
        let information = HealthInformationButton(title: "记录方式、使用限制与资料来源")
        information.addTarget(self, action: #selector(showHealthRecordInformation), for: .touchUpInside)
        content.addArrangedSubview(information)
        information.snp.makeConstraints { $0.height.equalTo(48) }
        recordButton.addTarget(self, action: #selector(record), for: .touchUpInside)
        content.addArrangedSubview(recordButton)
        recordButton.snp.makeConstraints { $0.height.equalTo(56) }

        let note = UILabel()
        note.text = "记录仅用于日常健康管理，不作为医疗诊断依据。"
        note.font = .systemFont(ofSize: 12)
        note.textColor = .tertiaryLabel
        note.textAlignment = .center
        content.addArrangedSubview(note)
        note.snp.makeConstraints { $0.bottom.equalToSuperview().inset(8) }
    }

    private func latestCard() -> UIView {
        let card = UIView()
        card.backgroundColor = .white.withAlphaComponent(0.9)
        card.layer.cornerRadius = 24
        card.layer.shadowColor = UIColor.black.cgColor
        card.layer.shadowOpacity = 0.05
        card.layer.shadowRadius = 12
        card.layer.shadowOffset = CGSize(width: 0, height: 5)
        let icon = UIImageView(image: UIImage(systemName: "heart.text.square.fill"))
        latestIcon = icon
        icon.tintColor = AppColor.primary
        icon.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 25, weight: .semibold)
        let caption = UILabel()
        caption.text = "最近一次记录"
        caption.font = .systemFont(ofSize: 14)
        caption.textColor = .secondaryLabel
        statusLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        statusLabel.textAlignment = .center
        statusLabel.textColor = AppColor.primary
        statusLabel.backgroundColor = AppColor.primary.withAlphaComponent(0.12)
        statusLabel.layer.cornerRadius = 11
        statusLabel.clipsToBounds = true
        primaryValueLabel.font = .systemFont(ofSize: 42, weight: .bold)
        primaryValueLabel.textColor = AppColor.text
        primaryValueLabel.textAlignment = .right
        secondaryValueLabel.font = .systemFont(ofSize: 42, weight: .bold)
        secondaryValueLabel.textColor = AppColor.text
        secondaryValueLabel.textAlignment = .left
        unitLabel.font = .systemFont(ofSize: 14, weight: .medium)
        unitLabel.textColor = .secondaryLabel
        separatorLabel.text = "/"
        separatorLabel.font = .systemFont(ofSize: 30, weight: .medium)
        separatorLabel.textColor = .tertiaryLabel
        card.addSubview(icon); card.addSubview(caption); card.addSubview(statusLabel)
        card.addSubview(primaryValueLabel); card.addSubview(separatorLabel); card.addSubview(secondaryValueLabel); card.addSubview(unitLabel)
        icon.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(18) }
        caption.snp.makeConstraints { $0.leading.equalTo(icon.snp.trailing).offset(9); $0.centerY.equalTo(icon) }
        statusLabel.snp.makeConstraints { $0.trailing.equalToSuperview().inset(18); $0.centerY.equalTo(icon); $0.height.equalTo(22); $0.width.greaterThanOrEqualTo(54) }
        primaryValueLabel.snp.makeConstraints { $0.top.equalTo(icon.snp.bottom).offset(16); $0.leading.equalToSuperview().inset(18); $0.width.equalToSuperview().multipliedBy(0.36) }
        separatorLabel.snp.makeConstraints { $0.centerX.equalToSuperview(); $0.centerY.equalTo(primaryValueLabel) }
        secondaryValueLabel.snp.makeConstraints { $0.leading.equalTo(separatorLabel.snp.trailing).offset(10); $0.centerY.equalTo(primaryValueLabel); $0.width.equalTo(primaryValueLabel) }
        unitLabel.snp.makeConstraints { $0.top.equalTo(primaryValueLabel.snp.bottom).offset(5); $0.centerX.equalToSuperview(); $0.bottom.equalToSuperview().inset(18) }
        return card
    }

    private func summaryCard() -> UIView {
        let card = UIView()
        card.backgroundColor = .white.withAlphaComponent(0.76)
        card.layer.cornerRadius = 20
        let title = UILabel()
        title.text = "近 7 天概览"
        title.font = .systemFont(ofSize: 16, weight: .semibold)
        let rows = UIStackView(arrangedSubviews: [
            statistic(title: label(text: "记录次数"), value: countValueLabel, tint: AppColor.primary),
            statistic(title: firstAverageCaptionLabel, value: firstAverageLabel, tint: .systemRed),
            statistic(title: secondAverageCaptionLabel, value: secondAverageLabel, tint: .systemBlue)
        ])
        rows.axis = .horizontal
        rows.distribution = .fillEqually
        card.addSubview(title); card.addSubview(rows)
        title.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview().inset(16) }
        rows.snp.makeConstraints { $0.top.equalTo(title.snp.bottom).offset(14); $0.leading.trailing.bottom.equalToSuperview().inset(12); $0.height.equalTo(64) }
        return card
    }

    private func statistic(title: UILabel, value: UILabel, tint: UIColor) -> UIView {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 5
        value.font = .systemFont(ofSize: 19, weight: .bold)
        value.textColor = tint
        title.font = .systemFont(ofSize: 12)
        title.textColor = .secondaryLabel
        title.textAlignment = .center
        stack.addArrangedSubview(value)
        stack.addArrangedSubview(title)
        return stack
    }

    private func trendCard() -> UIView {
        let card = UIView()
        card.backgroundColor = .white.withAlphaComponent(0.76)
        card.layer.cornerRadius = 20
        let title = UILabel()
        title.text = "近 7 天趋势"
        title.font = .systemFont(ofSize: 16, weight: .semibold)
        let caption = label(text: "数据越完整，趋势越有参考价值")
        caption.font = .systemFont(ofSize: 12)
        caption.textColor = .secondaryLabel
        card.addSubview(title); card.addSubview(caption); card.addSubview(trendView)
        title.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(16) }
        caption.snp.makeConstraints { $0.centerY.equalTo(title); $0.trailing.equalToSuperview().inset(16) }
        trendView.snp.makeConstraints { $0.top.equalTo(title.snp.bottom).offset(16); $0.leading.trailing.bottom.equalToSuperview().inset(16); $0.height.equalTo(104) }
        return card
    }

    private func label(text: String) -> UILabel { let label = UILabel(); label.text = text; return label }

    @objc private func segmentChanged() { refresh() }

    private func refresh() {
        segmented.selectedSegmentIndex == 0 ? configurePressureData() : configureSugarData()
    }

    private func configurePressureData() {
        let records = HealthStore.shared.bloodPressureRecords
        let weekly = pressureRecordsInLastSevenDays
        let latest = records.first
        categoryLabel.text = "血压记录"
        latestCaptionLabel.text = "记录收缩压与舒张压，观察日常变化"
        layoutLatestValues(isPressure: true)
        primaryValueLabel.text = latest.map { "\($0.systolic)" } ?? "--"
        secondaryValueLabel.text = latest.map { "\($0.diastolic)" } ?? "--"
        unitLabel.text = "mmHg"
        statusLabel.text = latest == nil ? "暂无数据" : "已记录"
        countValueLabel.text = "\(weekly.count) 次"
        firstAverageCaptionLabel.text = "平均收缩压"
        secondAverageCaptionLabel.text = "平均舒张压"
        firstAverageLabel.text = average(weekly.map(\.systolic)).map { "\($0)" } ?? "--"
        secondAverageLabel.text = average(weekly.map(\.diastolic)).map { "\($0)" } ?? "--"
        trendView.series = [weekly.reversed().map { CGFloat($0.systolic) }, weekly.reversed().map { CGFloat($0.diastolic) }]
        trendView.colors = [.systemRed, .systemBlue]
        recordButton.setTitle("记录血压", for: .normal)
    }

    private func configureSugarData() {
        let records = HealthStore.shared.bloodSugarRecords
        let weekly = sugarRecordsInLastSevenDays
        let latest = records.first
        categoryLabel.text = "血糖记录"
        latestCaptionLabel.text = "区分空腹与餐后记录，更好了解变化"
        layoutLatestValues(isPressure: false)
        primaryValueLabel.text = latest.map { String(format: "%.1f", $0.value) } ?? "--"
        secondaryValueLabel.text = ""
        unitLabel.text = "mmol/L"
        statusLabel.text = latest?.kind.rawValue ?? "暂无数据"
        countValueLabel.text = "\(weekly.count) 次"
        firstAverageCaptionLabel.text = "平均空腹"
        secondAverageCaptionLabel.text = "平均餐后"
        firstAverageLabel.text = average(weekly.filter { $0.kind == .fasting }.map(\.value)).map { String(format: "%.1f", $0) } ?? "--"
        secondAverageLabel.text = average(weekly.filter { $0.kind == .postprandial }.map(\.value)).map { String(format: "%.1f", $0) } ?? "--"
        trendView.series = [weekly.filter { $0.kind == .fasting }.reversed().map { CGFloat($0.value) }, weekly.filter { $0.kind == .postprandial }.reversed().map { CGFloat($0.value) }]
        trendView.colors = [.systemTeal, .systemOrange]
        recordButton.setTitle("记录血糖", for: .normal)
    }

    private func layoutLatestValues(isPressure: Bool) {
        guard let latestIcon else { return }
        separatorLabel.isHidden = !isPressure
        secondaryValueLabel.isHidden = !isPressure
        primaryValueLabel.textAlignment = isPressure ? .right : .center
        primaryValueLabel.snp.remakeConstraints {
            $0.top.equalTo(latestIcon.snp.bottom).offset(16)
            $0.leading.equalToSuperview().inset(18)
            if isPressure {
                $0.width.equalToSuperview().multipliedBy(0.36)
            } else {
                $0.trailing.equalToSuperview().inset(18)
            }
        }
    }

    private var pressureRecordsInLastSevenDays: [BloodPressureRecord] {
        let start = Calendar.current.date(byAdding: .day, value: -6, to: Calendar.current.startOfDay(for: .now)) ?? .distantPast
        return HealthStore.shared.bloodPressureRecords.filter { $0.measuredAt >= start }
    }

    private var sugarRecordsInLastSevenDays: [BloodSugarRecord] {
        let start = Calendar.current.date(byAdding: .day, value: -6, to: Calendar.current.startOfDay(for: .now)) ?? .distantPast
        return HealthStore.shared.bloodSugarRecords.filter { $0.measuredAt >= start }
    }

    private func average(_ values: [Int]) -> Int? {
        guard !values.isEmpty else { return nil }
        return Int((Double(values.reduce(0, +)) / Double(values.count)).rounded())
    }

    private func average(_ values: [Double]) -> Double? {
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }

    @objc private func record() {
        let sheet = HealthRecordEntryViewController(kind: segmented.selectedSegmentIndex == 0 ? .bloodPressure : .bloodSugar)
        sheet.onSave = { [weak self] entry in
            switch entry {
            case let .bloodPressure(systolic, diastolic, date):
                HealthStore.shared.save(BloodPressureRecord(systolic: systolic, diastolic: diastolic, measuredAt: date))
            case let .bloodSugar(kind, value, date):
                HealthStore.shared.save(BloodSugarRecord(kind: kind, value: value, measuredAt: date))
            }
            self?.refresh()
        }
        sheet.modalPresentationStyle = .pageSheet
        if let presentation = sheet.sheetPresentationController {
            presentation.detents = [.medium(), .large()]
            presentation.prefersGrabberVisible = true
            presentation.preferredCornerRadius = 28
        }
        present(sheet, animated: true)
    }

    @objc private func showAllRecords() {
        let kind: HealthRecordsViewController.Kind = segmented.selectedSegmentIndex == 0 ? .bloodPressure : .bloodSugar
        navigationController?.pushViewController(HealthRecordsViewController(kind: kind), animated: true)
    }

    @objc private func showHealthRecordInformation() {
        navigationController?.pushViewController(HealthInformationViewController(topic: .healthRecords), animated: true)
    }
}

private enum HealthRecordEntry {
    case bloodPressure(systolic: Int, diastolic: Int, date: Date)
    case bloodSugar(kind: BloodSugarKind, value: Double, date: Date)
}

private final class HealthRecordEntryViewController: UIViewController, UIGestureRecognizerDelegate {
    enum Kind { case bloodPressure, bloodSugar }
    var onSave: ((HealthRecordEntry) -> Void)?
    private let kind: Kind
    private let systolicField = RecordTextField(placeholder: "120", unit: "mmHg")
    private let diastolicField = RecordTextField(placeholder: "80", unit: "mmHg")
    private let sugarField = RecordTextField(placeholder: "5.6", unit: "mmol/L")
    private let sugarKind = UISegmentedControl(items: BloodSugarKind.allCases.map(\.rawValue))
    private let datePicker = UIDatePicker(), errorLabel = UILabel()

    init(kind: Kind) { self.kind = kind; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupLayout()
        let dismissKeyboardTap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        dismissKeyboardTap.cancelsTouchesInView = false
        dismissKeyboardTap.delegate = self
        view.addGestureRecognizer(dismissKeyboardTap)
    }

    private func setupLayout() {
        let title = UILabel(); title.text = kind == .bloodPressure ? "记录血压" : "记录血糖"; title.font = .systemFont(ofSize: 23, weight: .bold); title.textColor = AppColor.text
        let subtitle = UILabel(); subtitle.text = kind == .bloodPressure ? "请填写本次测量的收缩压与舒张压" : "请选择测量类型并填写本次数值"; subtitle.font = .systemFont(ofSize: 14); subtitle.textColor = .secondaryLabel
        let close = UIButton(type: .system); close.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal); close.tintColor = .tertiaryLabel; close.addTarget(self, action: #selector(closeSheet), for: .touchUpInside)
        let form = formContent()
        datePicker.datePickerMode = .dateAndTime; datePicker.locale = Locale(identifier: "zh_CN"); datePicker.preferredDatePickerStyle = .compact
        let timeRow = UIStackView(); timeRow.axis = .horizontal
        let timeLabel = UILabel(); timeLabel.text = "记录时间"; timeLabel.font = .systemFont(ofSize: 15, weight: .medium)
        timeRow.addArrangedSubview(timeLabel); timeRow.addArrangedSubview(UIView()); timeRow.addArrangedSubview(datePicker)
        errorLabel.font = .systemFont(ofSize: 13); errorLabel.textColor = .systemRed; errorLabel.numberOfLines = 0
        let save = PrimaryButton(title: "保存记录"); save.addTarget(self, action: #selector(saveRecord), for: .touchUpInside)
        [title, subtitle, close, form, timeRow, errorLabel, save].forEach(view.addSubview)
        title.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide).offset(18); $0.leading.equalToSuperview().inset(24) }
        subtitle.snp.makeConstraints { $0.top.equalTo(title.snp.bottom).offset(6); $0.leading.trailing.equalToSuperview().inset(24) }
        close.snp.makeConstraints { $0.trailing.equalToSuperview().inset(22); $0.centerY.equalTo(title); $0.width.height.equalTo(28) }
        form.snp.makeConstraints { $0.top.equalTo(subtitle.snp.bottom).offset(26); $0.leading.trailing.equalToSuperview().inset(24) }
        timeRow.snp.makeConstraints { $0.top.equalTo(form.snp.bottom).offset(24); $0.leading.trailing.equalToSuperview().inset(24); $0.height.equalTo(38) }
        errorLabel.snp.makeConstraints { $0.top.equalTo(timeRow.snp.bottom).offset(10); $0.leading.trailing.equalToSuperview().inset(24) }
        save.snp.makeConstraints { $0.top.greaterThanOrEqualTo(errorLabel.snp.bottom).offset(14); $0.leading.trailing.equalToSuperview().inset(24); $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(18); $0.height.equalTo(54) }
    }

    private func formContent() -> UIView {
        switch kind {
        case .bloodPressure:
            let stack = UIStackView(arrangedSubviews: [systolicField, diastolicField]); stack.axis = .horizontal; stack.spacing = 12; stack.distribution = .fillEqually
            systolicField.title = "收缩压"; diastolicField.title = "舒张压"; systolicField.keyboardType = .numberPad; diastolicField.keyboardType = .numberPad
            stack.snp.makeConstraints { $0.height.equalTo(104) }
            return stack
        case .bloodSugar:
            let stack = UIStackView(); stack.axis = .vertical; stack.spacing = 14
            sugarKind.selectedSegmentIndex = 0; sugarKind.selectedSegmentTintColor = AppColor.primary; sugarKind.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
            sugarField.title = "血糖数值"; sugarField.keyboardType = .decimalPad
            stack.addArrangedSubview(sugarKind); stack.addArrangedSubview(sugarField)
            sugarKind.snp.makeConstraints { $0.height.equalTo(38) }; sugarField.snp.makeConstraints { $0.height.equalTo(74) }
            return stack
        }
    }

    @objc private func closeSheet() { view.endEditing(true); dismiss(animated: true) }
    @objc private func dismissKeyboard() { view.endEditing(true) }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var touchedView: UIView? = touch.view
        while let currentView = touchedView {
            if currentView is UIControl || currentView is UITextField { return false }
            touchedView = currentView.superview
        }
        return true
    }

    @objc private func saveRecord() {
        view.endEditing(true)
        switch kind {
        case .bloodPressure:
            guard let systolic = Int(systolicField.text ?? ""), let diastolic = Int(diastolicField.text ?? ""), systolic > diastolic else { errorLabel.text = "请填写有效的血压值，且收缩压应大于舒张压。"; return }
            onSave?(.bloodPressure(systolic: systolic, diastolic: diastolic, date: datePicker.date))
        case .bloodSugar:
            guard let value = Double(sugarField.text ?? ""), value > 0 else { errorLabel.text = "请填写有效的血糖数值。"; return }
            onSave?(.bloodSugar(kind: BloodSugarKind.allCases[sugarKind.selectedSegmentIndex], value: value, date: datePicker.date))
        }
        dismiss(animated: true)
    }
}

private final class RecordTextField: UIView {
    var title: String = "" { didSet { titleLabel.text = title } }
    var text: String? { field.text }
    var keyboardType: UIKeyboardType { get { field.keyboardType } set { field.keyboardType = newValue } }
    private let titleLabel = UILabel(), field = UITextField()
    init(placeholder: String, unit: String) {
        super.init(frame: .zero)
        backgroundColor = AppColor.background.withAlphaComponent(0.65); layer.cornerRadius = 16
        titleLabel.font = .systemFont(ofSize: 13); titleLabel.textColor = .secondaryLabel
        field.placeholder = placeholder; field.font = .systemFont(ofSize: 26, weight: .bold); field.textColor = AppColor.text; field.borderStyle = .none
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        toolbar.items = [
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            UIBarButtonItem(barButtonSystemItem: .done, target: nil, action: #selector(UIResponder.resignFirstResponder))
        ]
        field.inputAccessoryView = toolbar
        let unitLabel = UILabel(); unitLabel.text = unit; unitLabel.font = .systemFont(ofSize: 12); unitLabel.textColor = .secondaryLabel
        addSubview(titleLabel); addSubview(field); addSubview(unitLabel)
        titleLabel.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(13) }
        field.snp.makeConstraints { $0.leading.bottom.equalToSuperview().inset(13); $0.trailing.equalTo(unitLabel.snp.leading).offset(-4) }
        unitLabel.snp.makeConstraints { $0.trailing.bottom.equalToSuperview().inset(13) }
    }
    required init?(coder: NSCoder) { nil }
}

private final class VitalTrendView: UIView {
    var series: [[CGFloat]] = [] { didSet { setNeedsDisplay() } }
    var colors: [UIColor] = [] { didSet { setNeedsDisplay() } }
    override init(frame: CGRect) { super.init(frame: frame); backgroundColor = AppColor.background.withAlphaComponent(0.45); layer.cornerRadius = 14 }
    required init?(coder: NSCoder) { nil }
    override func draw(_ rect: CGRect) {
        let allValues = series.flatMap { $0 }
        guard allValues.count > 1, let context = UIGraphicsGetCurrentContext() else { drawEmptyState(in: rect); return }
        let minValue = allValues.min() ?? 0, range = max((allValues.max() ?? 1) - minValue, 1), inset = rect.insetBy(dx: 12, dy: 14)
        for (index, values) in series.enumerated() where values.count > 1 {
            let path = UIBezierPath()
            for (pointIndex, value) in values.enumerated() {
                let x = inset.minX + inset.width * CGFloat(pointIndex) / CGFloat(values.count - 1)
                let y = inset.maxY - (value - minValue) / range * inset.height
                pointIndex == 0 ? path.move(to: CGPoint(x: x, y: y)) : path.addLine(to: CGPoint(x: x, y: y))
            }
            context.setStrokeColor((colors[safe: index] ?? AppColor.primary).cgColor); context.setLineWidth(2.5); context.setLineCap(.round); context.addPath(path.cgPath); context.strokePath()
        }
    }
    private func drawEmptyState(in rect: CGRect) {
        let text = "完成记录后显示趋势", attributes: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 13), .foregroundColor: UIColor.tertiaryLabel]
        let size = text.size(withAttributes: attributes)
        text.draw(at: CGPoint(x: rect.midX - size.width / 2, y: rect.midY - size.height / 2), withAttributes: attributes)
    }
}

private extension Array { subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil } }
