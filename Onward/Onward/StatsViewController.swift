import UIKit
import SnapKit

private struct MonthExpense {
    let year: Int
    let month: Int
    let total: Double
    let maintenance: Double
    let energy: Double
    let other: Double

    var dateTitle: String { "\(year)年\(month)月" }
    var shortTitle: String { "\(month)月" }
}

private struct MonthKey: Hashable {
    let year: Int
    let month: Int
}

final class StatsViewController: BaseScrollViewController {
    private let periodControl = UISegmentedControl(items: ["本月", "近 6 个月", "全年"])
    private let dateButton = UIButton(type: .system)
    private let vehicleEyebrowLabel = makeLabel("", size: 11, weight: .semibold, color: AppColor.muted)
    private let totalEyebrowLabel = makeLabel("", size: 10, weight: .semibold, color: UIColor(hex: 0xAFC2D5))
    private let totalLabel = makeLabel("", size: 29, weight: .bold, color: .white)
    private let trendLabel = InsetLabel()
    private let compareLabel = makeLabel("", size: 10, color: UIColor(hex: 0xAFC2D5))
    private let chartSelectionLabel = makeLabel("", size: 11, weight: .bold, color: AppColor.navy)
    private let chartBars = UIStackView()
    private var displayedChartExpenses: [MonthExpense] = []
    private var categoryAmountLabels: [UILabel] = []
    private var categoryRatioLabels: [UILabel] = []
    private let insightTitleLabel = makeLabel("", size: 12, weight: .bold, color: UIColor(hex: 0x214C76))
    private let insightBodyLabel = makeLabel("", size: 9, color: UIColor(hex: 0x647B91))

    private var expenses: [MonthExpense] = []
    private var selectedExpense: MonthExpense?

    override func viewDidLoad() {
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(vehicleDidChange), name: .vehicleStoreDidChange, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(recordsDidChange), name: .vehicleRecordStoreDidChange, object: nil)
        contentStack.addArrangedSubview(header())
        contentStack.addArrangedSubview(periodSelector())
        contentStack.addArrangedSubview(dateSelector())
        contentStack.addArrangedSubview(totalCard())
        contentStack.addArrangedSubview(SectionHeaderView(title: "月度趋势"))
        contentStack.addArrangedSubview(chartCard())
        contentStack.addArrangedSubview(SectionHeaderView(title: "费用构成"))
        contentStack.addArrangedSubview(categoryCard())
        contentStack.addArrangedSubview(insightCard())

        periodControl.addTarget(self, action: #selector(periodChanged), for: .valueChanged)
        reloadExpenses()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadExpenses()
    }

    @objc private func vehicleDidChange() {
        reloadExpenses()
    }

    @objc private func recordsDidChange() {
        reloadExpenses()
    }

    private func header() -> UIView {
        let container = UIView()
        vehicleEyebrowLabel.text = "\(VehicleStore.currentName) · 用车成本"
        let title = makeLabel("费用统计", size: 29, weight: .bold)
        let export = makeCircleButton(symbol: "square.and.arrow.up", accessibilityLabel: "导出统计")
        export.addAction(UIAction { [weak self] _ in
            (self?.tabBarController as? OnwardTabBarController)?.presentExport()
        }, for: .touchUpInside)
        container.addSubview(vehicleEyebrowLabel)
        container.addSubview(title)
        container.addSubview(export)
        vehicleEyebrowLabel.snp.makeConstraints { make in make.top.leading.equalToSuperview() }
        title.snp.makeConstraints { make in make.leading.equalToSuperview(); make.top.equalTo(vehicleEyebrowLabel.snp.bottom).offset(4) }
        export.snp.makeConstraints { make in make.trailing.centerY.equalToSuperview() }
        container.snp.makeConstraints { $0.height.equalTo(62) }
        return container
    }

    private func periodSelector() -> UIView {
        let wrapper = UIView()
        wrapper.backgroundColor = UIColor(hex: 0xF0F3F7)
        wrapper.layer.cornerRadius = 17
        periodControl.selectedSegmentIndex = 0
        periodControl.selectedSegmentTintColor = .white
        periodControl.setTitleTextAttributes([.font: UIFont.onward(11, weight: .semibold), .foregroundColor: AppColor.muted], for: .normal)
        periodControl.setTitleTextAttributes([.font: UIFont.onward(11, weight: .bold), .foregroundColor: AppColor.ink], for: .selected)
        wrapper.addSubview(periodControl)
        periodControl.snp.makeConstraints { $0.edges.equalToSuperview().inset(3) }
        wrapper.snp.makeConstraints { $0.height.equalTo(42) }
        return wrapper
    }

    private func dateSelector() -> UIView {
        let wrapper = UIView()
        wrapper.backgroundColor = .white
        wrapper.layer.cornerRadius = 16
        wrapper.layer.borderWidth = 1
        wrapper.layer.borderColor = AppColor.line.cgColor

        var configuration = UIButton.Configuration.plain()
        configuration.image = UIImage(systemName: "calendar")
        configuration.imagePlacement = .leading
        configuration.imagePadding = 8
        configuration.baseForegroundColor = AppColor.navy
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 14, bottom: 0, trailing: 12)
        dateButton.configuration = configuration
        dateButton.contentHorizontalAlignment = .leading
        dateButton.accessibilityHint = "打开年月滚轮选择器"
        dateButton.addAction(UIAction { [weak self] _ in self?.showMonthPicker() }, for: .touchUpInside)

        let hint = makeLabel("点击选择年月", size: 9, weight: .semibold, color: AppColor.muted)
        let chevron = UIImageView(image: UIImage(systemName: "chevron.down"))
        chevron.tintColor = AppColor.muted
        chevron.contentMode = .scaleAspectFit

        wrapper.addSubview(dateButton)
        wrapper.addSubview(hint)
        wrapper.addSubview(chevron)
        dateButton.snp.makeConstraints { make in make.top.bottom.leading.equalToSuperview(); make.trailing.equalTo(hint.snp.leading).offset(-8) }
        hint.snp.makeConstraints { make in make.centerY.equalToSuperview(); make.trailing.equalTo(chevron.snp.leading).offset(-7) }
        chevron.snp.makeConstraints { make in make.centerY.equalToSuperview(); make.trailing.equalToSuperview().inset(14); make.width.height.equalTo(11) }
        wrapper.snp.makeConstraints { $0.height.equalTo(46) }
        return wrapper
    }

    private func totalCard() -> UIView {
        let card = GradientView(colors: [AppColor.navy, AppColor.navyLight])
        card.layer.cornerRadius = 24
        card.applyCardShadow(opacity: 0.16, radius: 16, y: 8)
        trendLabel.font = .onward(10, weight: .bold)
        trendLabel.backgroundColor = UIColor.white.withAlphaComponent(0.10)
        trendLabel.layer.cornerRadius = 12
        trendLabel.clipsToBounds = true
        card.addSubview(totalEyebrowLabel)
        card.addSubview(totalLabel)
        card.addSubview(trendLabel)
        card.addSubview(compareLabel)
        totalEyebrowLabel.snp.makeConstraints { make in make.top.leading.equalToSuperview().offset(18) }
        totalLabel.snp.makeConstraints { make in make.leading.equalTo(totalEyebrowLabel); make.top.equalTo(totalEyebrowLabel.snp.bottom).offset(7) }
        trendLabel.snp.makeConstraints { make in make.leading.equalTo(totalLabel.snp.trailing).offset(9); make.centerY.equalTo(totalLabel) }
        compareLabel.snp.makeConstraints { make in make.leading.equalTo(totalEyebrowLabel); make.top.equalTo(totalLabel.snp.bottom).offset(8) }
        card.snp.makeConstraints { $0.height.equalTo(124) }
        return card
    }

    private func chartCard() -> UIView {
        let card = UIView()
        card.backgroundColor = .white
        card.layer.cornerRadius = 22
        card.applyCardShadow(opacity: 0.06, radius: 14, y: 7)

        chartSelectionLabel.textAlignment = .center
        chartSelectionLabel.backgroundColor = UIColor(hex: 0xEEF5FD)
        chartSelectionLabel.layer.cornerRadius = 11
        chartSelectionLabel.clipsToBounds = true
        chartSelectionLabel.accessibilityTraits = .updatesFrequently

        chartBars.axis = .horizontal
        chartBars.alignment = .fill
        chartBars.distribution = .fillEqually
        chartBars.spacing = 7

        card.addSubview(chartSelectionLabel)
        card.addSubview(chartBars)
        chartSelectionLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(14)
            make.centerX.equalToSuperview()
            make.height.equalTo(23)
            make.width.greaterThanOrEqualTo(116)
        }
        chartBars.snp.makeConstraints { make in
            make.top.equalTo(chartSelectionLabel.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview().inset(17)
            make.bottom.equalToSuperview().inset(14)
        }
        card.snp.makeConstraints { $0.height.equalTo(210) }
        return card
    }

    private func categoryCard() -> UIView {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 0
        stack.backgroundColor = .white
        stack.layer.cornerRadius = 22
        stack.clipsToBounds = true
        stack.addArrangedSubview(categoryRow(symbol: "gearshape", title: "保养维修", color: AppColor.navy, background: UIColor(hex: 0xE7EDF4)))
        stack.addArrangedSubview(categoryRow(symbol: "bolt", title: "能源补给", color: AppColor.blue, background: UIColor(hex: 0xE5F1FF)))
        stack.addArrangedSubview(categoryRow(symbol: "mappin", title: "停车及其他", color: AppColor.violet, background: UIColor(hex: 0xF0EDFF)))
        stack.applyCardShadow(opacity: 0.06, radius: 14, y: 7)
        return stack
    }

    private func categoryRow(symbol: String, title: String, color: UIColor, background: UIColor) -> UIView {
        let row = UIView()
        let badge = IconBadgeView(symbol: symbol, tint: color, background: background, size: 38)
        let titleLabel = makeLabel(title, size: 12, weight: .bold)
        let ratioLabel = makeLabel("", size: 9, weight: .semibold, color: AppColor.muted)
        let amountLabel = makeLabel("", size: 12, weight: .bold)
        categoryRatioLabels.append(ratioLabel)
        categoryAmountLabels.append(amountLabel)
        row.addSubview(badge)
        row.addSubview(titleLabel)
        row.addSubview(ratioLabel)
        row.addSubview(amountLabel)
        badge.snp.makeConstraints { make in make.leading.equalToSuperview().offset(13); make.centerY.equalToSuperview() }
        titleLabel.snp.makeConstraints { make in make.leading.equalTo(badge.snp.trailing).offset(11); make.top.equalToSuperview().offset(14) }
        ratioLabel.snp.makeConstraints { make in make.leading.equalTo(titleLabel); make.top.equalTo(titleLabel.snp.bottom).offset(3) }
        amountLabel.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(15); make.centerY.equalToSuperview() }
        row.snp.makeConstraints { $0.height.equalTo(64) }
        return row
    }

    private func insightCard() -> UIView {
        let card = UIView()
        card.backgroundColor = AppColor.ice
        card.layer.cornerRadius = 18
        let badge = IconBadgeView(symbol: "sparkles", tint: UIColor(hex: 0x2E75B6), background: .white, size: 38)
        card.addSubview(badge)
        card.addSubview(insightTitleLabel)
        card.addSubview(insightBodyLabel)
        badge.snp.makeConstraints { make in make.leading.equalToSuperview().offset(13); make.centerY.equalToSuperview() }
        insightTitleLabel.snp.makeConstraints { make in make.leading.equalTo(badge.snp.trailing).offset(11); make.top.equalToSuperview().offset(15); make.trailing.lessThanOrEqualToSuperview().inset(12) }
        insightBodyLabel.snp.makeConstraints { make in make.leading.equalTo(insightTitleLabel); make.top.equalTo(insightTitleLabel.snp.bottom).offset(4); make.trailing.lessThanOrEqualToSuperview().inset(12) }
        card.snp.makeConstraints { $0.height.equalTo(68) }
        return card
    }

    @objc private func periodChanged() {
        updateContent(animated: true)
    }

    private func showMonthPicker() {
        guard let selectedExpense else { return }
        let picker = MonthPickerViewController(expenses: expensesForMonthPicker(), selected: selectedExpense)
        picker.onSelect = { [weak self] expense in
            guard let self else { return }
            let previousYear = self.selectedExpense?.year
            self.selectedExpense = expense
            if self.periodControl.selectedSegmentIndex == 2, previousYear == expense.year {
                self.updateAnnualSelection()
            } else {
                self.updateContent(animated: true)
            }
        }
        present(picker, animated: true)
    }

    private func select(_ expense: MonthExpense) {
        selectedExpense = expense
        if periodControl.selectedSegmentIndex == 2 {
            updateAnnualSelection()
        } else {
            updateContent(animated: false, preservingChartRange: true)
        }
    }

    private func updateContent(animated: Bool, preservingChartRange: Bool = false) {
        vehicleEyebrowLabel.text = "\(VehicleStore.currentName) · 用车成本"
        dateButton.isEnabled = selectedExpense != nil
        guard let selectedExpense else {
            var buttonTitle = AttributedString("暂无数据")
            buttonTitle.font = .onward(12, weight: .bold)
            dateButton.configuration?.attributedTitle = buttonTitle
            totalEyebrowLabel.text = "当前车辆暂无支出"
            totalLabel.text = "¥ 0"
            trendLabel.text = "暂无数据"
            trendLabel.textColor = UIColor(hex: 0xC7D8EA)
            compareLabel.text = "添加记录后将在这里显示"
            chartSelectionLabel.text = "  暂无月度数据  "
            displayedChartExpenses = []
            updateChart(with: [])
            let empty = MonthExpense(year: 0, month: 0, total: 0, maintenance: 0, energy: 0, other: 0)
            updateCategories(with: empty)
            insightTitleLabel.text = "当前车辆暂无费用数据"
            insightBodyLabel.text = "新增车辆记录后，可在这里查看趋势与构成。"
            return
        }
        let displayExpenses: [MonthExpense]
        if preservingChartRange, !displayedChartExpenses.isEmpty {
            displayExpenses = displayedChartExpenses
        } else {
            displayExpenses = expensesForCurrentPeriod()
            displayedChartExpenses = displayExpenses
        }
        let summary = summaryExpense(for: displayExpenses)
        let previous = previousExpense(before: selectedExpense)
        let comparisonBase = periodControl.selectedSegmentIndex == 0 ? previous?.total : nil

        let displayedDate = periodControl.selectedSegmentIndex == 2 ? "\(selectedExpense.year)年" : selectedExpense.dateTitle
        var buttonTitle = AttributedString(displayedDate)
        buttonTitle.font = .onward(12, weight: .bold)
        dateButton.configuration?.attributedTitle = buttonTitle

        if expenses.isEmpty {
            totalEyebrowLabel.text = "当前车辆暂无支出"
            totalLabel.text = "¥ 0"
            trendLabel.text = "暂无数据"
            trendLabel.textColor = UIColor(hex: 0xC7D8EA)
            compareLabel.text = "添加记录后将在这里显示"
        } else if let comparisonBase, comparisonBase > 0 {
            totalEyebrowLabel.text = "\(selectedExpense.month) 月总支出"
            totalLabel.text = money(summary.total, spaced: true)
            let percent = (summary.total - comparisonBase) / comparisonBase * 100
            trendLabel.text = String(format: "%@ %.0f%%", percent <= 0 ? "↓" : "↑", abs(percent))
            trendLabel.textColor = percent <= 0 ? UIColor(hex: 0xA8E3CE) : UIColor(hex: 0xFFD0C7)
            compareLabel.text = "上月 \(money(comparisonBase))"
        } else {
            totalEyebrowLabel.text = periodControl.selectedSegmentIndex == 0 ? "\(selectedExpense.month) 月总支出" : periodControl.selectedSegmentIndex == 1 ? "近 6 个月总支出" : "\(selectedExpense.year) 年总支出"
            totalLabel.text = money(summary.total, spaced: true)
            trendLabel.text = "已汇总"
            trendLabel.textColor = UIColor(hex: 0xC7D8EA)
            compareLabel.text = "包含 \(displayExpenses.count) 个月份"
        }

        chartSelectionLabel.text = "  \(selectedExpense.shortTitle)  ·  \(money(selectedExpense.total))  "
        updateChart(with: displayExpenses)
        updateCategories(with: summary)
        if expenses.isEmpty {
            insightTitleLabel.text = "当前车辆暂无费用数据"
            insightBodyLabel.text = "新增车辆记录后，可在这里查看趋势与构成。"
        } else {
            updateInsight(current: summary, previousTotal: comparisonBase)
        }

        guard animated else { return }
        UIView.transition(with: contentStack, duration: 0.24, options: [.transitionCrossDissolve, .allowAnimatedContent]) { [weak self] in
            self?.contentStack.layoutIfNeeded()
        }
    }

    private func updateAnnualSelection() {
        guard let selectedExpense else { return }
        chartSelectionLabel.text = "  \(selectedExpense.shortTitle)  ·  \(money(selectedExpense.total))  "
        chartBars.arrangedSubviews.compactMap { $0 as? MonthBarButton }.forEach { bar in
            bar.applySelection(bar.year == selectedExpense.year && bar.month == selectedExpense.month)
        }
    }

    private func expensesForCurrentPeriod() -> [MonthExpense] {
        guard let selectedExpense else { return [] }
        switch periodControl.selectedSegmentIndex {
        case 2:
            return (1...12).map { expense(year: selectedExpense.year, month: $0) }
        default:
            return (-5...0).compactMap { expense(offsetByMonths: $0, from: selectedExpense) }
        }
    }

    private func expense(year: Int, month: Int) -> MonthExpense {
        expenses.first { $0.year == year && $0.month == month }
            ?? MonthExpense(year: year, month: month, total: 0, maintenance: 0, energy: 0, other: 0)
    }

    private func expense(offsetByMonths offset: Int, from expense: MonthExpense) -> MonthExpense? {
        let calendar = Calendar.current
        guard let date = calendar.date(from: DateComponents(year: expense.year, month: expense.month, day: 1)),
              let shiftedDate = calendar.date(byAdding: .month, value: offset, to: date) else { return nil }
        let components = calendar.dateComponents([.year, .month], from: shiftedDate)
        guard let year = components.year, let month = components.month else { return nil }
        return self.expense(year: year, month: month)
    }

    private func expensesForMonthPicker() -> [MonthExpense] {
        let currentYear = Calendar.current.component(.year, from: Date())
        var years = Set(expenses.map(\.year))
        years.insert(currentYear)
        if let selectedExpense { years.insert(selectedExpense.year) }
        return years.sorted().flatMap { year in
            (1...12).map { expense(year: year, month: $0) }
        }
    }

    private func summaryExpense(for values: [MonthExpense]) -> MonthExpense {
        guard let selectedExpense else {
            return MonthExpense(year: 0, month: 0, total: 0, maintenance: 0, energy: 0, other: 0)
        }
        guard periodControl.selectedSegmentIndex != 0 else { return selectedExpense }
        return MonthExpense(
            year: selectedExpense.year,
            month: selectedExpense.month,
            total: values.reduce(0) { $0 + $1.total },
            maintenance: values.reduce(0) { $0 + $1.maintenance },
            energy: values.reduce(0) { $0 + $1.energy },
            other: values.reduce(0) { $0 + $1.other }
        )
    }

    private func previousExpense(before expense: MonthExpense) -> MonthExpense? {
        self.expense(offsetByMonths: -1, from: expense)
    }

    private func updateChart(with values: [MonthExpense]) {
        chartBars.arrangedSubviews.forEach { view in
            chartBars.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
        let maximum = max(values.map(\.total).max() ?? 0, 1)
        for expense in values {
            let isSelected = expense.year == selectedExpense?.year && expense.month == selectedExpense?.month
            let bar = MonthBarButton(expense: expense, ratio: expense.total / maximum, selected: isSelected)
            bar.addAction(UIAction { [weak self] _ in self?.select(expense) }, for: .touchUpInside)
            chartBars.addArrangedSubview(bar)
        }
    }

    private func updateCategories(with expense: MonthExpense) {
        let values = [expense.maintenance, expense.energy, expense.other]
        for index in values.indices where categoryAmountLabels.indices.contains(index) {
            categoryAmountLabels[index].text = money(values[index])
            let percent = expense.total > 0 ? values[index] / expense.total * 100 : 0
            categoryRatioLabels[index].text = String(format: "%.0f%%", percent)
        }
    }

    private func updateInsight(current: MonthExpense, previousTotal: Double?) {
        guard let previousTotal else {
            insightTitleLabel.text = "已汇总 \(expensesForCurrentPeriod().count) 个月的用车支出"
            insightBodyLabel.text = "点选上方任意月份，可查看该月的具体金额。"
            return
        }
        let difference = previousTotal - current.total
        if difference >= 0 {
            insightTitleLabel.text = "本月比上月节省 \(money(difference))"
            insightBodyLabel.text = "支出有所下降，继续保持当前用车节奏。"
        } else {
            insightTitleLabel.text = "本月比上月增加 \(money(abs(difference)))"
            insightBodyLabel.text = "保养维修占比最高，可点选其他月份进行比较。"
        }
    }

    private func money(_ value: Double, spaced: Bool = false) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = value.rounded() == value ? 0 : 2
        formatter.maximumFractionDigits = 2
        let number = formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
        return spaced ? "¥ \(number)" : "¥\(number)"
    }

    private func reloadExpenses() {
        let previousSelection = selectedExpense.map { ($0.year, $0.month) }
        expenses = monthlyExpenses()
        if let previousSelection {
            selectedExpense = expense(year: previousSelection.0, month: previousSelection.1)
        } else {
            let components = Calendar.current.dateComponents([.year, .month], from: Date())
            if let year = components.year, let month = components.month {
                selectedExpense = expense(year: year, month: month)
            } else {
                selectedExpense = expenses.last
            }
        }
        displayedChartExpenses = []
        updateContent(animated: false)
    }

    private func monthlyExpenses() -> [MonthExpense] {
        let calendar = Calendar.current
        let records = VehicleRecordStore.records(for: VehicleStore.currentName)
        let grouped = Dictionary(grouping: records) { record in
            let components = calendar.dateComponents([.year, .month], from: record.createdAt)
            return MonthKey(year: components.year ?? 0, month: components.month ?? 0)
        }

        return grouped.map { key, records in
            let maintenance = records
                .filter { $0.type == .maintenance || $0.type == .repair }
                .reduce(0) { $0 + $1.amount }
            let energy = records
                .filter { $0.type == .charging }
                .reduce(0) { $0 + $1.amount }
            let other = records
                .filter { $0.type == .parking }
                .reduce(0) { $0 + $1.amount }
            return MonthExpense(
                year: key.year,
                month: key.month,
                total: maintenance + energy + other,
                maintenance: maintenance,
                energy: energy,
                other: other
            )
        }
        .sorted {
            $0.year == $1.year ? $0.month < $1.month : $0.year < $1.year
        }
    }
}

private final class MonthBarButton: UIButton {
    let year: Int
    let month: Int
    private let track = UIView()
    private let fill = GradientView(colors: [UIColor(hex: 0xB9D7F5), UIColor(hex: 0x8CB8E3)], start: CGPoint(x: 0.5, y: 0), end: CGPoint(x: 0.5, y: 1))
    private let selectedFill = GradientView(colors: [AppColor.blue, UIColor(hex: 0x347EC8)], start: CGPoint(x: 0.5, y: 0), end: CGPoint(x: 0.5, y: 1))
    private let monthLabel = UILabel()
    private let ratio: CGFloat

    init(expense: MonthExpense, ratio: Double, selected: Bool) {
        year = expense.year
        month = expense.month
        self.ratio = CGFloat(max(0.08, min(1, ratio)))
        super.init(frame: .zero)
        track.backgroundColor = UIColor(hex: 0xEEF2F7)
        track.layer.cornerRadius = 8
        track.isUserInteractionEnabled = false
        fill.layer.cornerRadius = 8
        fill.isUserInteractionEnabled = false
        selectedFill.layer.cornerRadius = 8
        selectedFill.isUserInteractionEnabled = false
        monthLabel.text = expense.shortTitle
        monthLabel.textAlignment = .center
        monthLabel.isUserInteractionEnabled = false
        addSubview(track)
        track.addSubview(fill)
        track.addSubview(selectedFill)
        addSubview(monthLabel)
        accessibilityLabel = "\(expense.dateTitle)，支出 \(String(format: "%.2f", expense.total)) 元"
        applySelection(selected)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func applySelection(_ selected: Bool) {
        isSelected = selected
        selectedFill.isHidden = !selected
        monthLabel.font = .onward(9, weight: selected ? .bold : .regular)
        monthLabel.textColor = selected ? AppColor.blue : AppColor.muted
        accessibilityTraits = selected ? [.button, .selected] : .button
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let labelHeight: CGFloat = 18
        let trackWidth = min(22, max(10, bounds.width * 0.68))
        let trackHeight = max(1, bounds.height - labelHeight - 8)
        track.frame = CGRect(x: (bounds.width - trackWidth) / 2, y: 0, width: trackWidth, height: trackHeight)
        let fillHeight = trackHeight * ratio
        let fillFrame = CGRect(x: 0, y: trackHeight - fillHeight, width: trackWidth, height: fillHeight)
        fill.frame = fillFrame
        selectedFill.frame = fillFrame
        monthLabel.frame = CGRect(x: 0, y: bounds.height - labelHeight, width: bounds.width, height: labelHeight)
    }
}

private final class MonthPickerViewController: UIViewController, UIPickerViewDataSource, UIPickerViewDelegate {
    var onSelect: ((MonthExpense) -> Void)?

    private let expenses: [MonthExpense]
    private let years: [Int]
    private let picker = UIPickerView()
    private var selectedYear: Int
    private var selectedMonth: Int

    init(expenses: [MonthExpense], selected: MonthExpense) {
        self.expenses = expenses
        years = Array(Set(expenses.map(\.year))).sorted()
        selectedYear = selected.year
        selectedMonth = selected.month
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .pageSheet
        if let sheet = sheetPresentationController {
            sheet.detents = [.medium()]
            sheet.prefersGrabberVisible = true
            sheet.preferredCornerRadius = 26
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        let title = makeLabel("选择支出月份", size: 20, weight: .bold)
        let subtitle = makeLabel("上下滚动年份和月份", size: 10, weight: .semibold, color: AppColor.muted)
        let cancel = UIButton(type: .system)
        cancel.setTitle("取消", for: .normal)
        cancel.titleLabel?.font = .onward(12, weight: .semibold)
        cancel.addAction(UIAction { [weak self] _ in self?.dismiss(animated: true) }, for: .touchUpInside)
        let confirm = UIButton(type: .system)
        var configuration = UIButton.Configuration.filled()
        configuration.title = "查看支出"
        configuration.baseBackgroundColor = AppColor.navy
        configuration.cornerStyle = .capsule
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 11, leading: 18, bottom: 11, trailing: 18)
        confirm.configuration = configuration
        confirm.addAction(UIAction { [weak self] _ in self?.confirmSelection() }, for: .touchUpInside)

        picker.dataSource = self
        picker.delegate = self
        picker.selectRow(years.firstIndex(of: selectedYear) ?? 0, inComponent: 0, animated: false)
        picker.selectRow(max(0, selectedMonth - 1), inComponent: 1, animated: false)

        view.addSubview(title)
        view.addSubview(subtitle)
        view.addSubview(cancel)
        view.addSubview(picker)
        view.addSubview(confirm)
        title.snp.makeConstraints { make in make.top.equalToSuperview().offset(28); make.leading.equalToSuperview().offset(22) }
        subtitle.snp.makeConstraints { make in make.leading.equalTo(title); make.top.equalTo(title.snp.bottom).offset(4) }
        cancel.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(22); make.centerY.equalTo(title) }
        picker.snp.makeConstraints { make in make.top.equalTo(subtitle.snp.bottom).offset(4); make.leading.trailing.equalToSuperview().inset(20); make.height.equalTo(160) }
        confirm.snp.makeConstraints { make in make.top.equalTo(picker.snp.bottom).offset(2); make.centerX.equalToSuperview(); make.bottom.lessThanOrEqualTo(view.safeAreaLayoutGuide).inset(16) }
    }

    func numberOfComponents(in pickerView: UIPickerView) -> Int { 2 }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        component == 0 ? years.count : expenses.filter { $0.year == selectedYear }.count
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if component == 0 { return "\(years[row]) 年" }
        let months = expenses.filter { $0.year == selectedYear }.map(\.month)
        return months.indices.contains(row) ? "\(months[row]) 月" : nil
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if component == 0 {
            selectedYear = years[row]
            let availableMonths = expenses.filter { $0.year == selectedYear }.map(\.month)
            selectedMonth = min(selectedMonth, availableMonths.last ?? 1)
            pickerView.reloadComponent(1)
            if let monthRow = availableMonths.firstIndex(of: selectedMonth) {
                pickerView.selectRow(monthRow, inComponent: 1, animated: true)
            }
        } else {
            let months = expenses.filter { $0.year == selectedYear }.map(\.month)
            if months.indices.contains(row) { selectedMonth = months[row] }
        }
    }

    private func confirmSelection() {
        guard let expense = expenses.first(where: { $0.year == selectedYear && $0.month == selectedMonth }) else { return }
        dismiss(animated: true) { [weak self] in self?.onSelect?(expense) }
    }
}
