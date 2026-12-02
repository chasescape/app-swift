import UIKit
import SnapKit

final class RecordsViewController: BaseScrollViewController, UISearchBarDelegate {
    private enum RecordFilter: Int, CaseIterable {
        case all, maintenance, charging, parking, tire

        var title: String {
            switch self {
            case .all: "全部"
            case .maintenance: "保养维修"
            case .charging: "充电"
            case .parking: "停车"
            case .tire: "轮胎"
            }
        }

        var completeness: Int {
            switch self {
            case .all: 86
            case .maintenance: 92
            case .charging: 88
            case .parking: 80
            case .tire: 76
            }
        }
    }

    private struct RecordItem {
        let id: UUID?
        let filter: RecordFilter
        let month: String
        let symbol: String
        let title: String
        let meta: String
        let amount: Double
        let photoDataItems: [Data]

        init(id: UUID? = nil, filter: RecordFilter, month: String, symbol: String, title: String, meta: String, amount: Double, photoDataItems: [Data] = []) {
            self.id = id
            self.filter = filter
            self.month = month
            self.symbol = symbol
            self.title = title
            self.meta = meta
            self.amount = amount
            self.photoDataItems = photoDataItems
        }
    }

    private let vehicleEyebrowLabel = makeLabel("", size: 11, weight: .semibold, color: AppColor.muted)
    private let pageTitleLabel = UILabel()
    private let searchBar = UISearchBar()
    private let resultsStack = UIStackView()
    private var filterButtons: [UIButton] = []

    private var selectedFilter: RecordFilter = .all

    var preferredAddRecordType: RecordType {
        switch selectedFilter {
        case .all, .maintenance: return .maintenance
        case .charging: return .charging
        case .parking: return .parking
        case .tire: return .tire
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard isViewLoaded else { return }
        renderResults(for: selectedFilter)
    }

    func reloadRecords() {
        guard isViewLoaded else { return }
        renderResults(for: selectedFilter)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(vehicleDidChange), name: .vehicleStoreDidChange, object: nil)
        contentStack.addArrangedSubview(header())
        configureSearchBar()
        contentStack.addArrangedSubview(searchBar)
        contentStack.addArrangedSubview(filters())

        resultsStack.axis = .vertical
        resultsStack.spacing = 12
        contentStack.addArrangedSubview(resultsStack)
        contentStack.addArrangedSubview(addInlineButton())

        selectFilter(.all)
    }

    @objc private func vehicleDidChange() {
        searchBar.text = nil
        searchBar.isHidden = true
        selectedFilter = .all
        vehicleEyebrowLabel.text = "\(VehicleStore.currentName) · \(VehicleStore.current?.formattedMileage ?? "暂无里程")"
        selectFilter(.all)
    }

    private func header() -> UIView {
        let view = UIView()
        vehicleEyebrowLabel.text = "\(VehicleStore.currentName) · \(VehicleStore.current?.formattedMileage ?? "暂无里程")"
        pageTitleLabel.text = "全部记录"
        pageTitleLabel.font = .onward(29, weight: .bold)
        pageTitleLabel.textColor = AppColor.ink
        let search = makeCircleButton(symbol: "magnifyingglass", accessibilityLabel: "搜索")
        search.addAction(UIAction { [weak self] _ in self?.showSearch() }, for: .touchUpInside)
        view.addSubview(vehicleEyebrowLabel)
        view.addSubview(pageTitleLabel)
        view.addSubview(search)
        vehicleEyebrowLabel.snp.makeConstraints { make in make.leading.top.equalToSuperview() }
        pageTitleLabel.snp.makeConstraints { make in make.leading.equalToSuperview(); make.top.equalTo(vehicleEyebrowLabel.snp.bottom).offset(4) }
        search.snp.makeConstraints { make in make.trailing.centerY.equalToSuperview() }
        view.snp.makeConstraints { $0.height.equalTo(62) }
        return view
    }

    private func configureSearchBar() {
        searchBar.delegate = self
        searchBar.placeholder = "搜索记录、地点或金额"
        searchBar.searchBarStyle = .minimal
        searchBar.showsCancelButton = true
        searchBar.isHidden = true
        searchBar.searchTextField.font = .onward(12, weight: .medium)
        searchBar.searchTextField.backgroundColor = UIColor(hex: 0xF0F3F7)
        searchBar.snp.makeConstraints { $0.height.equalTo(44) }
    }

    private func showSearch() {
        searchBar.isHidden = false
        searchBar.becomeFirstResponder()
    }

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        renderResults(for: selectedFilter)
    }

    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = nil
        searchBar.resignFirstResponder()
        searchBar.isHidden = true
        renderResults(for: selectedFilter)
    }

    private func filters() -> UIView {
        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        scroll.clipsToBounds = true
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 6
        scroll.addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalTo(scroll.contentLayoutGuide)
            make.height.equalTo(scroll.frameLayoutGuide)
        }

        RecordFilter.allCases.forEach { filter in
            var configuration = UIButton.Configuration.plain()
            configuration.title = filter.title
            configuration.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12)
            let button = UIButton(configuration: configuration)
            button.tag = filter.rawValue
            button.accessibilityLabel = "筛选\(filter.title)记录"
            button.configurationUpdateHandler = { button in
                guard var updated = button.configuration else { return }
                let selected = button.isSelected
                updated.baseForegroundColor = selected ? .white : UIColor(hex: 0x168AF4)
                updated.background.backgroundColor = selected ? AppColor.navy : UIColor(hex: 0xF0F3F7)
                updated.background.cornerRadius = 17
                var title = AttributedString(filter.title)
                title.font = .onward(11, weight: .bold)
                updated.attributedTitle = title
                button.configuration = updated
            }
            button.addAction(UIAction { [weak self] _ in self?.selectFilter(filter) }, for: .touchUpInside)
            button.snp.makeConstraints { $0.height.equalTo(34) }
            filterButtons.append(button)
            stack.addArrangedSubview(button)
        }
        scroll.snp.makeConstraints { $0.height.equalTo(38) }
        return scroll
    }

    private func selectFilter(_ selected: RecordFilter) {
        selectedFilter = selected
        filterButtons.forEach { button in
            button.isSelected = button.tag == selected.rawValue
            button.accessibilityValue = button.isSelected ? "已选择" : nil
            button.setNeedsUpdateConfiguration()
        }
        pageTitleLabel.text = selected == .all ? "全部记录" : "\(selected.title)记录"
        renderResults(for: selected)
    }

    private func renderResults(for filter: RecordFilter) {
        resultsStack.arrangedSubviews.forEach { view in
            resultsStack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }

        let allRecords = customRecords()
        let filteredRecords = filter == .all ? allRecords : allRecords.filter { $0.filter == filter }
        let query = searchBar.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let visibleRecords = query.isEmpty ? filteredRecords : filteredRecords.filter { record in
            [record.title, record.meta, record.month, record.filter.title, formattedAmount(record.amount)]
                .contains { $0.localizedCaseInsensitiveContains(query) }
        }
        resultsStack.addArrangedSubview(summaryCard(filter: filter, count: visibleRecords.count))

        let months = Array(NSOrderedSet(array: visibleRecords.map(\.month))) as? [String] ?? []
        months.forEach { month in
            let monthRecords = visibleRecords.filter { $0.month == month }
            guard !monthRecords.isEmpty else { return }
            resultsStack.addArrangedSubview(monthHeader(month, total: formattedTotal(monthRecords)))
            resultsStack.addArrangedSubview(recordsCard(monthRecords))
        }
    }

    private func customRecords() -> [RecordItem] {
        let monthFormatter = DateFormatter()
        monthFormatter.locale = Locale(identifier: "zh_CN")
        monthFormatter.dateFormat = "yyyy年M月"
        let dayFormatter = DateFormatter()
        dayFormatter.locale = Locale(identifier: "zh_CN")
        dayFormatter.dateFormat = "M月dd日"

        return VehicleRecordStore.records(for: VehicleStore.currentName).map { record in
            let filter: RecordFilter
            switch record.type {
            case .maintenance, .repair: filter = .maintenance
            case .charging: filter = .charging
            case .parking: filter = .parking
            case .tire: filter = .tire
            }
            let extra: String
            if !record.merchant.isEmpty {
                extra = record.merchant
            } else if !record.mileage.isEmpty {
                extra = record.mileage.contains("km") ? record.mileage : "\(record.mileage) km"
            } else {
                extra = "手动记录"
            }
            return RecordItem(
                id: record.id,
                filter: filter,
                month: monthFormatter.string(from: record.createdAt),
                symbol: record.type.symbol,
                title: record.title?.isEmpty == false ? record.title! : record.type.title,
                meta: "\(dayFormatter.string(from: record.createdAt)) · \(extra)",
                amount: record.amount,
                photoDataItems: record.allPhotoData
            )
        }
    }

    private func summaryCard(filter: RecordFilter, count: Int) -> UIView {
        let card = UIView()
        card.backgroundColor = AppColor.ice
        card.layer.cornerRadius = 21
        let countLabel = makeLabel("共 \(count) 条记录", size: 10, color: UIColor(hex: 0x61768F))
        let completeness = count == 0 ? 0 : filter.completeness
        let summaryTitle = filter == .all ? "档案完整度" : "\(filter.title)记录完整度"
        let title = makeLabel("\(summaryTitle) \(completeness)%", size: 16, weight: .bold, color: UIColor(hex: 0x143A60))
        let ring = UILabel()
        ring.text = "\(completeness)"
        ring.textAlignment = .center
        ring.font = .onward(11, weight: .bold)
        ring.textColor = UIColor(hex: 0x174D7D)
        ring.layer.cornerRadius = 25
        ring.layer.borderWidth = 6
        ring.layer.borderColor = UIColor(hex: 0x66A8E7).cgColor
        card.addSubview(countLabel)
        card.addSubview(title)
        card.addSubview(ring)
        countLabel.snp.makeConstraints { make in make.leading.equalToSuperview().offset(17); make.top.equalToSuperview().offset(18) }
        title.snp.makeConstraints { make in make.leading.equalTo(countLabel); make.top.equalTo(countLabel.snp.bottom).offset(5) }
        ring.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(16); make.centerY.equalToSuperview(); make.width.height.equalTo(50) }
        card.snp.makeConstraints { $0.height.equalTo(84) }
        return card
    }

    private func monthHeader(_ title: String, total: String) -> UIView {
        let view = UIView()
        let left = makeLabel(title, size: 14, weight: .bold)
        let right = makeLabel(total, size: 10, weight: .semibold, color: AppColor.muted)
        view.addSubview(left)
        view.addSubview(right)
        left.snp.makeConstraints { make in make.leading.centerY.equalToSuperview() }
        right.snp.makeConstraints { make in make.trailing.centerY.equalToSuperview() }
        view.snp.makeConstraints { $0.height.equalTo(24) }
        return view
    }

    private func recordsCard(_ records: [RecordItem]) -> UIView {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.backgroundColor = .white
        stack.layer.cornerRadius = 21
        stack.clipsToBounds = true
        stack.applyCardShadow(opacity: 0.06, radius: 12, y: 6)
        records.forEach { item in
            let style = style(for: item.filter)
            stack.addArrangedSubview(recordRow(
                symbol: item.symbol,
                tint: style.tint,
                background: style.background,
                title: item.title,
                meta: item.meta,
                price: formattedAmount(item.amount)
            ) { [weak self] in
                self?.showDetails(for: item)
            })
        }
        return stack
    }

    private func showDetails(for item: RecordItem) {
        let style = style(for: item.filter)
        let controller = RecordDetailViewController(
            symbol: item.symbol,
            tint: style.tint,
            background: style.background,
            title: item.title,
            type: item.filter.title,
            month: item.month,
            meta: item.meta,
            amount: formattedAmount(item.amount),
            photoDataItems: item.photoDataItems
        )
        if let id = item.id {
            controller.onDelete = { [weak self] in
                VehicleRecordStore.delete(id: id)
                self?.renderResults(for: self?.selectedFilter ?? .all)
            }
        }
        controller.modalPresentationStyle = .pageSheet
        if let sheet = controller.sheetPresentationController {
            sheet.detents = [.medium()]
            sheet.prefersGrabberVisible = true
            sheet.preferredCornerRadius = 26
        }
        present(controller, animated: true)
    }

    private func style(for filter: RecordFilter) -> (tint: UIColor, background: UIColor) {
        switch filter {
        case .all, .maintenance: (AppColor.blue, UIColor(hex: 0xE5F1FF))
        case .charging: (AppColor.green, UIColor(hex: 0xE6F8F1))
        case .parking: (AppColor.violet, UIColor(hex: 0xF0EDFF))
        case .tire: (AppColor.orange, UIColor(hex: 0xFFF0E6))
        }
    }

    private func formattedTotal(_ records: [RecordItem]) -> String {
        formattedAmount(records.reduce(0) { $0 + $1.amount }, spaced: true)
    }

    private func formattedAmount(_ amount: Double, spaced: Bool = false) -> String {
        if amount == 0 { return "免费" }
        let separator = spaced ? " " : ""
        if amount.rounded() == amount {
            return "¥\(separator)\(Int(amount).formatted())"
        }
        return "¥\(separator)\(String(format: "%.2f", amount))"
    }

    private func recordRow(symbol: String, tint: UIColor, background: UIColor, title: String, meta: String, price: String, onTap: @escaping () -> Void) -> UIView {
        let row = UIButton(type: .custom)
        row.accessibilityLabel = "\(title)，\(meta)，\(price)"
        row.accessibilityHint = "查看记录详情"
        let badge = IconBadgeView(symbol: symbol, tint: tint, background: background, size: 40)
        let titleLabel = makeLabel(title, size: 13, weight: .bold)
        let metaLabel = makeLabel(meta, size: 10, color: AppColor.muted)
        let priceLabel = makeLabel(price, size: 12, weight: .bold)
        let arrow = UIImageView(image: UIImage(systemName: "chevron.right"))
        arrow.tintColor = UIColor(hex: 0xA5ADBA)
        let line = UIView()
        line.backgroundColor = AppColor.line
        row.addSubview(badge)
        row.addSubview(titleLabel)
        row.addSubview(metaLabel)
        row.addSubview(priceLabel)
        row.addSubview(arrow)
        row.addSubview(line)
        badge.snp.makeConstraints { make in make.leading.equalToSuperview().offset(13); make.centerY.equalToSuperview() }
        titleLabel.snp.makeConstraints { make in make.leading.equalTo(badge.snp.trailing).offset(12); make.top.equalToSuperview().offset(15) }
        metaLabel.snp.makeConstraints { make in make.leading.equalTo(titleLabel); make.top.equalTo(titleLabel.snp.bottom).offset(4) }
        arrow.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(13); make.centerY.equalToSuperview(); make.width.equalTo(7) }
        priceLabel.snp.makeConstraints { make in make.trailing.equalTo(arrow.snp.leading).offset(-6); make.centerY.equalToSuperview() }
        line.snp.makeConstraints { make in make.leading.equalTo(titleLabel); make.trailing.bottom.equalToSuperview(); make.height.equalTo(1) }
        row.snp.makeConstraints { $0.height.equalTo(68) }
        row.addAction(UIAction { _ in onTap() }, for: .touchUpInside)
        return row
    }

    private func addInlineButton() -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle("  新增一条记录", for: .normal)
        button.setImage(UIImage(systemName: "plus"), for: .normal)
        button.setTitleColor(UIColor(hex: 0x55708B), for: .normal)
        button.tintColor = UIColor(hex: 0x55708B)
        button.titleLabel?.font = .onward(12, weight: .bold)
        button.layer.cornerRadius = 15
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor(hex: 0xCDD7E3).cgColor
        button.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            (self.tabBarController as? OnwardTabBarController)?.presentAddRecord(type: self.preferredAddRecordType)
        }, for: .touchUpInside)
        button.snp.makeConstraints { $0.height.equalTo(48) }
        return button
    }
}

final class RecordDetailViewController: UIViewController {
    var onDelete: (() -> Void)?

    private let symbol: String
    private let tint: UIColor
    private let badgeBackground: UIColor
    private let recordTitle: String
    private let type: String
    private let month: String
    private let meta: String
    private let amount: String
    private let photoDataItems: [Data]

    init(symbol: String, tint: UIColor, background: UIColor, title: String, type: String, month: String, meta: String, amount: String, photoDataItems: [Data] = []) {
        self.symbol = symbol
        self.tint = tint
        badgeBackground = background
        recordTitle = title
        self.type = type
        self.month = month
        self.meta = meta
        self.amount = amount
        self.photoDataItems = photoDataItems
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white

        let badge = IconBadgeView(symbol: symbol, tint: tint, background: badgeBackground, size: 48)
        let eyebrow = makeLabel(type, size: 11, weight: .semibold, color: AppColor.muted)
        let titleLabel = makeLabel(recordTitle, size: 24, weight: .bold)
        let details = UIStackView(arrangedSubviews: [
            detailRow(title: "记录月份", value: month),
            detailRow(title: "记录信息", value: meta),
            detailRow(title: "费用金额", value: amount)
        ])
        details.axis = .vertical
        details.spacing = 0
        details.backgroundColor = AppColor.surface
        details.layer.cornerRadius = 18
        details.clipsToBounds = true

        let close = UIButton(type: .system)
        var configuration = UIButton.Configuration.filled()
        configuration.title = "完成"
        configuration.baseBackgroundColor = AppColor.navy
        configuration.cornerStyle = .capsule
        close.configuration = configuration
        close.addAction(UIAction { [weak self] _ in self?.dismiss(animated: true) }, for: .touchUpInside)

        view.addSubview(badge)
        view.addSubview(eyebrow)
        view.addSubview(titleLabel)
        view.addSubview(details)
        view.addSubview(close)
        badge.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.leading.equalToSuperview().offset(22)
        }
        eyebrow.snp.makeConstraints { make in
            make.leading.equalTo(badge.snp.trailing).offset(12)
            make.top.equalTo(badge).offset(3)
        }
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(eyebrow)
            make.top.equalTo(eyebrow.snp.bottom).offset(4)
            make.trailing.lessThanOrEqualToSuperview().inset(22)
        }
        details.snp.makeConstraints { make in
            make.top.equalTo(badge.snp.bottom).offset(22)
            make.leading.trailing.equalToSuperview().inset(20)
        }

        var contentBottom = details.snp.bottom
        let photos = photoDataItems.compactMap(UIImage.init(data:))
        if !photos.isEmpty {
            let photoScroll = UIScrollView()
            photoScroll.showsHorizontalScrollIndicator = false
            let photoStack = UIStackView()
            photoStack.axis = .horizontal
            photoStack.spacing = 10
            photoScroll.addSubview(photoStack)
            photoStack.snp.makeConstraints { make in
                make.edges.equalTo(photoScroll.contentLayoutGuide)
                make.height.equalTo(photoScroll.frameLayoutGuide)
            }
            for (index, photo) in photos.enumerated() {
                let photoCard = UIButton(type: .custom)
                photoCard.backgroundColor = AppColor.surface
                photoCard.layer.cornerRadius = 13
                photoCard.clipsToBounds = true
                photoCard.accessibilityLabel = "记录照片 \(index + 1)"
                photoCard.accessibilityHint = "轻点放大查看"

                let imageView = UIImageView(image: photo)
                imageView.contentMode = .scaleAspectFill
                imageView.clipsToBounds = true
                imageView.isUserInteractionEnabled = false
                photoCard.addSubview(imageView)
                imageView.snp.makeConstraints { $0.edges.equalToSuperview() }
                photoCard.addAction(UIAction { [weak self] _ in self?.showPhoto(photo) }, for: .touchUpInside)
                photoCard.snp.makeConstraints { make in
                    make.width.equalTo(82)
                    make.height.equalTo(116)
                }
                photoStack.addArrangedSubview(photoCard)
            }

            view.addSubview(photoScroll)
            photoScroll.snp.makeConstraints { make in
                make.top.equalTo(details.snp.bottom).offset(14)
                make.leading.trailing.equalTo(details)
                make.height.equalTo(116)
            }
            contentBottom = photoScroll.snp.bottom
        }
        close.snp.makeConstraints { make in
            make.top.equalTo(contentBottom).offset(18)
            make.leading.trailing.equalTo(details)
            make.height.equalTo(48)
        }

        if onDelete != nil {
            let delete = UIButton(type: .system)
            delete.setTitle("删除记录", for: .normal)
            delete.setTitleColor(UIColor(hex: 0xD45454), for: .normal)
            delete.titleLabel?.font = .onward(12, weight: .semibold)
            delete.addAction(UIAction { [weak self] _ in self?.confirmDelete() }, for: .touchUpInside)
            view.addSubview(delete)
            delete.snp.makeConstraints { make in
                make.top.equalTo(close.snp.bottom).offset(10)
                make.centerX.equalToSuperview()
                make.height.equalTo(40)
            }
        }
    }

    private func showPhoto(_ photo: UIImage) {
        let controller = UIViewController()
        controller.view.backgroundColor = .black

        let imageView = UIImageView(image: photo)
        imageView.contentMode = .scaleAspectFit
        controller.view.addSubview(imageView)
        imageView.snp.makeConstraints { $0.edges.equalTo(controller.view.safeAreaLayoutGuide) }

        let close = makeCircleButton(symbol: "xmark", accessibilityLabel: "关闭照片预览")
        close.configuration?.baseForegroundColor = .white
        close.backgroundColor = UIColor.black.withAlphaComponent(0.48)
        close.addAction(UIAction { [weak controller] _ in controller?.dismiss(animated: true) }, for: .touchUpInside)
        controller.view.addSubview(close)
        close.snp.makeConstraints { make in
            make.top.equalTo(controller.view.safeAreaLayoutGuide).offset(14)
            make.trailing.equalToSuperview().inset(18)
        }
        controller.modalPresentationStyle = .fullScreen
        present(controller, animated: true)
    }

    private func confirmDelete() {
        let alert = UIAlertController(title: "删除这条记录？", message: "删除后无法恢复。", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            guard let self else { return }
            self.dismiss(animated: true) { self.onDelete?() }
        })
        present(alert, animated: true)
    }

    private func detailRow(title: String, value: String) -> UIView {
        let row = UIView()
        let titleLabel = makeLabel(title, size: 11, color: AppColor.muted)
        let valueLabel = makeLabel(value, size: 12, weight: .bold)
        valueLabel.textAlignment = .right
        let line = UIView()
        line.backgroundColor = AppColor.line
        row.addSubview(titleLabel)
        row.addSubview(valueLabel)
        row.addSubview(line)
        titleLabel.snp.makeConstraints { make in make.leading.equalToSuperview().offset(16); make.centerY.equalToSuperview() }
        valueLabel.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(16); make.centerY.equalToSuperview(); make.leading.greaterThanOrEqualTo(titleLabel.snp.trailing).offset(12) }
        line.snp.makeConstraints { make in make.leading.equalToSuperview().offset(16); make.trailing.bottom.equalToSuperview(); make.height.equalTo(1) }
        row.snp.makeConstraints { $0.height.equalTo(54) }
        return row
    }
}
