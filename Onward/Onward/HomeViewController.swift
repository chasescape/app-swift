import UIKit
import SnapKit

final class HomeViewController: BaseScrollViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        contentStack.spacing = 14
        NotificationCenter.default.addObserver(self, selector: #selector(vehicleDidChange), name: .vehicleStoreDidChange, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(recordsDidChange), name: .vehicleRecordStoreDidChange, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(vehicleDidChange), name: .vehicleTodoStoreDidChange, object: nil)
        renderContent()
    }

    @objc private func vehicleDidChange() {
        renderContent()
    }

    @objc private func recordsDidChange() {
        renderContent()
    }

    private var currentVehicleRecords: [UserVehicleRecord] {
        VehicleRecordStore.records(for: VehicleStore.currentName)
            .sorted { $0.createdAt > $1.createdAt }
    }

    private var currentMonthRecords: [UserVehicleRecord] {
        let calendar = Calendar.current
        let now = Date()
        return currentVehicleRecords.filter { calendar.isDate($0.createdAt, equalTo: now, toGranularity: .month) }
    }

    private func renderContent() {
        contentStack.arrangedSubviews.forEach {
            contentStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        contentStack.addArrangedSubview(headerView())
        contentStack.addArrangedSubview(vehicleHero())
        contentStack.addArrangedSubview(reminderCard())
        contentStack.setCustomSpacing(20, after: contentStack.arrangedSubviews.last!)
        contentStack.addArrangedSubview(expenseOverview())
        contentStack.addArrangedSubview(SectionHeaderView(title: "最近动态", action: "全部记录") { [weak self] in
            (self?.tabBarController as? OnwardTabBarController)?.selectTab(1)
        })
        contentStack.addArrangedSubview(recentTimeline())
    }

    private func headerView() -> UIView {
        let container = UIView()
        let eyebrow = makeLabel("下午好，Miles", size: 11, weight: .semibold, color: AppColor.muted)
        var titleConfiguration = UIButton.Configuration.plain()
        let currentName = VehicleStore.currentName
        var vehicleTitle = AttributedString(currentName)
        vehicleTitle.font = .onward(27, weight: .bold)
        titleConfiguration.attributedTitle = vehicleTitle
        titleConfiguration.image = UIImage(systemName: "chevron.down")
        titleConfiguration.imagePlacement = .trailing
        titleConfiguration.imagePadding = 6
        titleConfiguration.baseForegroundColor = AppColor.ink
        titleConfiguration.contentInsets = .zero
        let title = UIButton(configuration: titleConfiguration)
        title.accessibilityLabel = "切换车辆，当前\(currentName)"

        title.menu = makeVehicleMenu(selectedName: currentName)
        title.showsMenuAsPrimaryAction = true

        let bell = makeCircleButton(symbol: "bell", accessibilityLabel: "通知")
        bell.addAction(UIAction { [weak self] _ in
            (self?.tabBarController as? OnwardTabBarController)?.presentTodoList()
        }, for: .touchUpInside)
        container.addSubview(eyebrow)
        container.addSubview(title)
        container.addSubview(bell)
        eyebrow.snp.makeConstraints { make in make.top.leading.equalToSuperview() }
        title.snp.makeConstraints { make in make.leading.equalToSuperview().offset(-8); make.top.equalTo(eyebrow.snp.bottom).offset(1) }
        bell.snp.makeConstraints { make in make.trailing.centerY.equalToSuperview() }
        container.snp.makeConstraints { $0.height.equalTo(54) }
        return container
    }

    private func makeVehicleMenu(selectedName: String) -> UIMenu {
        var actions = VehicleStore.names.map { name in
            UIAction(
                title: name == selectedName ? "\(name) · 当前车辆" : name,
                image: UIImage(systemName: name == selectedName ? "car.side.fill" : "car.side"),
                state: name == selectedName ? .on : .off
            ) { _ in VehicleStore.select(name) }
        }
        let manage = UIAction(title: "管理车辆", image: UIImage(systemName: "slider.horizontal.3")) { [weak self] _ in
            (self?.tabBarController as? OnwardTabBarController)?.selectTab(4)
        }
        actions.append(manage)
        return UIMenu(title: "选择车辆", children: actions)
    }

    private func vehicleHero() -> UIView {
        let card = GradientView(colors: [.white, UIColor(hex: 0xEEF5FF)])
        card.layer.cornerRadius = 25
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor(hex: 0xEDF1F5).cgColor
        card.clipsToBounds = true
        card.applyCardShadow()

        let vehicle = VehicleStore.current
        let type = makeLabel(vehicle?.detailLine.isEmpty == false ? vehicle!.detailLine : "车辆档案", size: 10, weight: .semibold, color: AppColor.muted)
        let mileage = makeLabel(vehicle?.mileage.isEmpty == false ? vehicle!.mileage : "--", size: 25, weight: .bold)
        let unit = makeLabel("km", size: 11, weight: .semibold, color: AppColor.muted)
        let state = InsetLabel()
        state.text = "档案已建立"
        state.font = .onward(9, weight: .bold)
        state.textColor = UIColor(hex: 0x3D5A51)
        state.backgroundColor = UIColor.white.withAlphaComponent(0.86)
        state.layer.cornerRadius = 12
        state.clipsToBounds = true
        let image = UIImageView(image: UIImage(named: "VehicleHero"))
        image.contentMode = .scaleAspectFill
        image.clipsToBounds = true

        card.addSubview(type)
        card.addSubview(mileage)
        card.addSubview(unit)
        card.addSubview(state)
        card.addSubview(image)
        card.bringSubviewToFront(type)
        card.bringSubviewToFront(mileage)
        card.bringSubviewToFront(unit)
        card.bringSubviewToFront(state)
        type.snp.makeConstraints { make in make.top.equalToSuperview().offset(22); make.leading.equalToSuperview().offset(18) }
        mileage.snp.makeConstraints { make in make.top.equalTo(type.snp.bottom).offset(5); make.leading.equalTo(type) }
        unit.snp.makeConstraints { make in make.leading.equalTo(mileage.snp.trailing).offset(4); make.lastBaseline.equalTo(mileage).offset(-2) }
        state.snp.makeConstraints { make in make.top.equalTo(mileage.snp.bottom).offset(8); make.leading.equalTo(type) }
        image.snp.makeConstraints { make in
            make.top.bottom.trailing.equalToSuperview()
            make.width.equalToSuperview().multipliedBy(0.69)
        }
        card.snp.makeConstraints { $0.height.equalTo(164) }
        return card
    }

    private func reminderCard() -> UIView {
        let nextTodo = VehicleTodoStore.nextTodo(for: VehicleStore.currentName)
        let button = UIButton(type: .custom)
        button.accessibilityLabel = nextTodo.map { "下一项待办，\($0.title)，\($0.dueDate.vehicleTodoRelativeText)" } ?? "暂无车辆待办，点击新增"
        button.accessibilityHint = nextTodo == nil ? "打开新增待办表单" : "查看全部车辆待办"
        let card = GradientView(colors: [AppColor.navy, AppColor.navyLight])
        card.layer.cornerRadius = 22
        card.isUserInteractionEnabled = false
        button.addSubview(card)
        card.snp.makeConstraints { $0.edges.equalToSuperview() }

        let date = UIView()
        date.backgroundColor = UIColor.white.withAlphaComponent(0.11)
        date.layer.cornerRadius = 15
        let day = makeLabel(nextTodo.map { String(Calendar.current.component(.day, from: $0.dueDate)) } ?? "+", size: nextTodo == nil ? 22 : 20, weight: .bold, color: .white)
        let monthFormatter = DateFormatter()
        monthFormatter.locale = Locale(identifier: "zh_CN")
        monthFormatter.dateFormat = "M月"
        let month = makeLabel(nextTodo.map { monthFormatter.string(from: $0.dueDate) } ?? "新增", size: 8, weight: .heavy, color: UIColor(hex: 0xA9C4DF))
        date.addSubview(day)
        date.addSubview(month)
        day.snp.makeConstraints { make in make.centerX.equalToSuperview(); make.top.equalToSuperview().offset(9) }
        month.snp.makeConstraints { make in make.centerX.equalToSuperview(); make.top.equalTo(day.snp.bottom).offset(3) }

        let eyebrow = makeLabel(nextTodo == nil ? "车辆待办" : "下一项待办", size: 9, weight: .semibold, color: UIColor(hex: 0x93ABC3))
        let title = makeLabel(nextTodo?.title ?? "暂无待办", size: 16, weight: .bold, color: .white)
        let todoDetail: String
        if let nextTodo {
            let mileage = nextTodo.targetMileage.isEmpty ? "" : " · \(nextTodo.targetMileage) km"
            todoDetail = "\(nextTodo.dueDate.vehicleTodoRelativeText)\(mileage)"
        } else {
            todoDetail = "点击这里添加车辆待办"
        }
        let subtitle = makeLabel(todoDetail, size: 10, color: UIColor(hex: 0xC0D0DE))
        let arrow = IconBadgeView(symbol: "arrow.right", tint: AppColor.navy, background: .white, size: 36)
        card.addSubview(date)
        card.addSubview(eyebrow)
        card.addSubview(title)
        card.addSubview(subtitle)
        card.addSubview(arrow)
        date.snp.makeConstraints { make in make.leading.equalToSuperview().offset(13); make.centerY.equalToSuperview(); make.width.equalTo(50); make.height.equalTo(54) }
        eyebrow.snp.makeConstraints { make in make.leading.equalTo(date.snp.trailing).offset(12); make.top.equalToSuperview().offset(16) }
        title.snp.makeConstraints { make in make.leading.equalTo(eyebrow); make.top.equalTo(eyebrow.snp.bottom).offset(3) }
        subtitle.snp.makeConstraints { make in make.leading.equalTo(eyebrow); make.top.equalTo(title.snp.bottom).offset(4) }
        arrow.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(14); make.centerY.equalToSuperview() }
        button.addAction(UIAction { [weak self] _ in
            guard let tabBar = self?.tabBarController as? OnwardTabBarController else { return }
            nextTodo == nil ? tabBar.presentAddTodo() : tabBar.presentTodoList()
        }, for: .touchUpInside)
        button.snp.makeConstraints { $0.height.equalTo(80) }
        button.applyCardShadow(opacity: 0.17, radius: 14, y: 8)
        return button
    }

    private func quickActions() -> UIView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 8
        [
            ("bolt", "充电", "补能", AppColor.blue, UIColor(hex: 0xE5F1FF), RecordType.charging),
            ("gearshape", "保养", "维护", UIColor(hex: 0x12375C), UIColor(hex: 0xE7EDF4), RecordType.maintenance),
            ("mappin", "停车", "计时", AppColor.violet, UIColor(hex: 0xF0EDFF), RecordType.parking),
            ("car.side.front.open", "长途检查", "8 项", AppColor.green, UIColor(hex: 0xE6F8F1), RecordType.repair)
        ].forEach { symbol, title, detail, tint, background, type in
            let button = UIButton(type: .custom)
            button.backgroundColor = .white
            button.layer.cornerRadius = 18
            button.applyCardShadow(opacity: 0.07, radius: 12, y: 6)
            let badge = IconBadgeView(symbol: symbol, tint: tint, background: background, size: 38)
            let titleLabel = makeLabel(title, size: 11, weight: .bold)
            let detailLabel = makeLabel(detail, size: 8, color: UIColor(hex: 0x9AA3B0))
            button.addSubview(badge)
            button.addSubview(titleLabel)
            button.addSubview(detailLabel)
            badge.snp.makeConstraints { make in make.top.equalToSuperview().offset(12); make.centerX.equalToSuperview() }
            titleLabel.snp.makeConstraints { make in make.top.equalTo(badge.snp.bottom).offset(7); make.centerX.equalToSuperview() }
            detailLabel.snp.makeConstraints { make in make.top.equalTo(titleLabel.snp.bottom).offset(2); make.centerX.equalToSuperview() }
            button.addAction(UIAction { [weak self] _ in (self?.tabBarController as? OnwardTabBarController)?.presentAddRecord(type: type) }, for: .touchUpInside)
            stack.addArrangedSubview(button)
        }
        stack.snp.makeConstraints { $0.height.equalTo(96) }
        return stack
    }

    private func expenseOverview() -> UIView {
        let records = currentMonthRecords
        let hasData = !records.isEmpty
        let maintenance = records
            .filter { $0.type == .maintenance || $0.type == .repair || $0.type == .tire }
            .reduce(0) { $0 + $1.amount }
        let energy = records
            .filter { $0.type == .charging }
            .reduce(0) { $0 + $1.amount }
        let other = records
            .filter { $0.type == .parking }
            .reduce(0) { $0 + $1.amount }
        let totalAmount = maintenance + energy + other
        let card = UIView()
        card.backgroundColor = UIColor(hex: 0xF5F8FC)
        card.layer.cornerRadius = 22
        card.layer.borderWidth = 1
        card.layer.borderColor = AppColor.line.cgColor
        let eyebrow = makeLabel("本月用车", size: 10, weight: .semibold, color: AppColor.muted)
        let total = makeLabel(formattedAmount(totalAmount, spaced: true), size: 25, weight: .bold)
        let trend = InsetLabel()
        trend.text = monthlyTrendText(currentTotal: totalAmount)
        trend.font = .onward(9, weight: .bold)
        trend.textColor = UIColor(hex: 0x2A8A6C)
        trend.backgroundColor = UIColor(hex: 0xE6F6EF)
        trend.layer.cornerRadius = 12
        trend.clipsToBounds = true
        let stats = UIStackView()
        stats.axis = .horizontal
        stats.distribution = .fillEqually
        let expenseValues = hasData
            ? [("能源", formattedAmount(energy)), ("保养", formattedAmount(maintenance)), ("其他", formattedAmount(other))]
            : [("能源", "--"), ("保养", "--"), ("其他", "--")]
        expenseValues.forEach { title, value in
            let box = UIStackView(arrangedSubviews: [makeLabel(title, size: 9, color: AppColor.muted), makeLabel(value, size: 14, weight: .bold)])
            box.axis = .vertical
            box.spacing = 4
            stats.addArrangedSubview(box)
        }
        let progress = UIStackView()
        progress.axis = .horizontal
        progress.spacing = 0
        progress.backgroundColor = hasData ? .clear : AppColor.line
        let progressValues: [(Double, UIColor)] = [
            (energy, UIColor(hex: 0x72B6FF)),
            (maintenance, UIColor(hex: 0x0C3155)),
            (other, UIColor(hex: 0x9A90EC))
        ].filter { $0.0 > 0 }
        progressValues.forEach { amount, color in
            let view = UIView()
            view.backgroundColor = color
            progress.addArrangedSubview(view)
            view.snp.makeConstraints { $0.width.equalTo(progress.snp.width).multipliedBy(amount / max(totalAmount, 1)) }
        }
        card.addSubview(eyebrow)
        card.addSubview(total)
        card.addSubview(trend)
        card.addSubview(stats)
        card.addSubview(progress)
        eyebrow.snp.makeConstraints { make in make.top.leading.equalToSuperview().offset(16) }
        total.snp.makeConstraints { make in make.top.equalTo(eyebrow.snp.bottom).offset(5); make.leading.equalTo(eyebrow) }
        trend.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(14); make.centerY.equalTo(total) }
        stats.snp.makeConstraints { make in make.top.equalTo(total.snp.bottom).offset(15); make.leading.trailing.equalToSuperview().inset(16) }
        progress.snp.makeConstraints { make in make.top.equalTo(stats.snp.bottom).offset(13); make.leading.trailing.equalTo(stats); make.height.equalTo(5); make.bottom.equalToSuperview().inset(14) }
        progress.layer.cornerRadius = 2.5
        progress.clipsToBounds = true
        card.snp.makeConstraints { $0.height.equalTo(157) }
        return card
    }

    private func recentTimeline() -> UIView {
        let card = UIStackView()
        card.axis = .vertical
        card.spacing = 0
        card.backgroundColor = .white
        card.layer.cornerRadius = 21
        card.clipsToBounds = true
        card.applyCardShadow(opacity: 0.06, radius: 12, y: 6)
        let records = Array(currentVehicleRecords.prefix(3))
        guard !records.isEmpty else {
            let empty = makeLabel("当前车辆暂无记录", size: 12, weight: .semibold, color: AppColor.muted)
            empty.textAlignment = .center
            card.addArrangedSubview(empty)
            card.snp.makeConstraints { $0.height.equalTo(82) }
            return card
        }
        records.forEach { record in
            let style = timelineStyle(for: record.type)
            let title = record.title?.isEmpty == false ? record.title! : record.type.title
            let meta = recordMeta(record)
            let amount = formattedAmount(record.amount)
            card.addArrangedSubview(timelineRow(
                symbol: record.type.symbol,
                tint: style.tint,
                background: style.background,
                title: title,
                meta: meta,
                price: amount
            ) { [weak self] in
                self?.showRecordDetails(
                    symbol: record.type.symbol,
                    tint: style.tint,
                    background: style.background,
                    title: title,
                    type: record.type == .repair ? "保养维修" : record.type.title,
                    month: self?.monthText(record.createdAt) ?? "",
                    meta: meta,
                    amount: amount,
                    photoDataItems: record.allPhotoData
                )
            })
        }
        return card
    }

    private func timelineStyle(for type: RecordType) -> (tint: UIColor, background: UIColor) {
        switch type {
        case .maintenance, .repair: (AppColor.blue, UIColor(hex: 0xE5F1FF))
        case .charging: (AppColor.green, UIColor(hex: 0xE6F8F1))
        case .parking: (AppColor.violet, UIColor(hex: 0xF0EDFF))
        case .tire: (AppColor.orange, UIColor(hex: 0xFFF0E6))
        }
    }

    private func recordMeta(_ record: UserVehicleRecord) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月dd日"
        let detail: String
        if !record.merchant.isEmpty {
            detail = record.merchant
        } else if !record.mileage.isEmpty {
            detail = record.mileage.contains("km") ? record.mileage : "\(record.mileage) km"
        } else {
            detail = "手动记录"
        }
        return "\(formatter.string(from: record.createdAt)) · \(detail)"
    }

    private func monthText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: date)
    }

    private func formattedAmount(_ amount: Double, spaced: Bool = false) -> String {
        let separator = spaced ? " " : ""
        if amount.rounded() == amount {
            return "¥\(separator)\(Int(amount).formatted())"
        }
        return "¥\(separator)\(String(format: "%.2f", amount))"
    }

    private func monthlyTrendText(currentTotal: Double) -> String {
        guard !currentMonthRecords.isEmpty else { return "暂无数据" }
        let calendar = Calendar.current
        guard let previousMonth = calendar.date(byAdding: .month, value: -1, to: Date()) else { return "本月新增" }
        let previousTotal = currentVehicleRecords
            .filter { calendar.isDate($0.createdAt, equalTo: previousMonth, toGranularity: .month) }
            .reduce(0) { $0 + $1.amount }
        guard previousTotal > 0 else { return "本月新增" }
        let percent = Int(((currentTotal - previousTotal) / previousTotal * 100).rounded())
        return percent == 0 ? "与上月持平" : "较上月 \(percent > 0 ? "+" : "")\(percent)%"
    }

    private func timelineRow(symbol: String, tint: UIColor, background: UIColor, title: String, meta: String, price: String, onTap: @escaping () -> Void) -> UIView {
        let row = UIButton(type: .custom)
        row.accessibilityLabel = "\(title)，\(meta)，\(price)"
        row.accessibilityHint = "查看记录详情"
        let badge = IconBadgeView(symbol: symbol, tint: tint, background: background, size: 38)
        let titleLabel = makeLabel(title, size: 12, weight: .bold)
        let metaLabel = makeLabel(meta, size: 9, color: AppColor.muted)
        let priceLabel = makeLabel(price, size: 11, weight: .bold)
        let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))
        chevron.tintColor = UIColor(hex: 0xA5ADBA)
        row.addSubview(badge)
        row.addSubview(titleLabel)
        row.addSubview(metaLabel)
        row.addSubview(priceLabel)
        row.addSubview(chevron)
        badge.snp.makeConstraints { make in make.leading.equalToSuperview().offset(13); make.centerY.equalToSuperview() }
        titleLabel.snp.makeConstraints { make in make.leading.equalTo(badge.snp.trailing).offset(11); make.top.equalToSuperview().offset(14) }
        metaLabel.snp.makeConstraints { make in make.leading.equalTo(titleLabel); make.top.equalTo(titleLabel.snp.bottom).offset(4) }
        chevron.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(12); make.centerY.equalToSuperview(); make.width.equalTo(7) }
        priceLabel.snp.makeConstraints { make in make.trailing.equalTo(chevron.snp.leading).offset(-5); make.centerY.equalToSuperview() }
        row.snp.makeConstraints { $0.height.equalTo(62) }
        row.addAction(UIAction { _ in onTap() }, for: .touchUpInside)
        return row
    }

    private func showRecordDetails(symbol: String, tint: UIColor, background: UIColor, title: String, type: String, month: String, meta: String, amount: String, photoDataItems: [Data]) {
        let controller = RecordDetailViewController(
            symbol: symbol,
            tint: tint,
            background: background,
            title: title,
            type: type,
            month: month,
            meta: meta,
            amount: amount,
            photoDataItems: photoDataItems
        )
        controller.modalPresentationStyle = .pageSheet
        if let sheet = controller.sheetPresentationController {
            sheet.detents = [.medium()]
            sheet.prefersGrabberVisible = true
            sheet.preferredCornerRadius = 26
        }
        present(controller, animated: true)
    }
}
