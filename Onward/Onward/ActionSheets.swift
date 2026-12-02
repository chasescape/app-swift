import UIKit
import SnapKit
import PhotosUI

enum RecordType: String, CaseIterable, Codable {
    case maintenance, charging, parking, tire, repair

    var title: String {
        switch self {
        case .maintenance: return "保养"
        case .charging: return "充电"
        case .parking: return "停车"
        case .tire: return "轮胎"
        case .repair: return "维修"
        }
    }

    var symbol: String {
        switch self {
        case .maintenance, .repair: return "gearshape"
        case .charging: return "bolt"
        case .parking: return "mappin"
        case .tire: return "circle.circle"
        }
    }
}

struct UserVehicleRecord: Codable {
    let id: UUID
    let vehicleName: String?
    let type: RecordType
    let title: String?
    let amount: Double
    let mileage: String
    let merchant: String
    let createdAt: Date
    let photoData: Data?
    let photoDataItems: [Data]?

    var allPhotoData: [Data] {
        if let photoDataItems, !photoDataItems.isEmpty { return photoDataItems }
        return photoData.map { [$0] } ?? []
    }
}

enum VehicleRecordStore {
    private static let key = "vehicle.records.custom"

    static var records: [UserVehicleRecord] {
        guard let data = UserDefaults.standard.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([UserVehicleRecord].self, from: data)) ?? []
    }

    static func records(for vehicleName: String) -> [UserVehicleRecord] {
        records.filter { $0.vehicleName == vehicleName }
    }

    static func add(_ record: UserVehicleRecord) {
        var updated = records
        updated.insert(record, at: 0)
        if let data = try? JSONEncoder().encode(updated) {
            UserDefaults.standard.set(data, forKey: key)
        }
        NotificationCenter.default.post(name: .vehicleRecordStoreDidChange, object: nil)
    }

    static func delete(id: UUID) {
        let updated = records.filter { $0.id != id }
        if let data = try? JSONEncoder().encode(updated) {
            UserDefaults.standard.set(data, forKey: key)
        }
        NotificationCenter.default.post(name: .vehicleRecordStoreDidChange, object: nil)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: key)
        NotificationCenter.default.post(name: .vehicleRecordStoreDidChange, object: nil)
    }
}

final class AddRecordViewController: UIViewController, PHPickerViewControllerDelegate {
    var onSave: ((UserVehicleRecord) -> Void)?
    private var selectedType: RecordType
    private let typeScrollView = UIScrollView()
    private let typeStack = UIStackView()
    private var typeButtons: [RecordType: UIButton] = [:]
    private let amountField = UITextField()
    private let mileageField = UITextField()
    private let merchantField = UITextField()
    private let recordNameField = UITextField()
    private let photoButton = UIButton(type: .system)
    private let photoScrollView = UIScrollView()
    private let photoStack = UIStackView()
    private var selectedPhotoDataItems: [Data] = []

    init(initialType: RecordType) {
        selectedType = initialType
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColor.surface
        view.installKeyboardDismissGesture()
        buildUI()
        updateTypeSelection()
    }

    private func buildUI() {
        let title = makeLabel("记录\(selectedType.title)", size: 26, weight: .bold)
        title.tag = 900
        let subtitle = makeLabel("记录车辆每一次重要变化", size: 12, color: AppColor.muted)
        view.addSubview(title)
        view.addSubview(subtitle)
        title.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(18)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        subtitle.snp.makeConstraints { make in
            make.top.equalTo(title.snp.bottom).offset(7)
            make.leading.trailing.equalTo(title)
        }

        typeScrollView.showsHorizontalScrollIndicator = false
        typeScrollView.alwaysBounceHorizontal = true
        typeScrollView.clipsToBounds = true
        typeStack.axis = .horizontal
        typeStack.alignment = .center
        typeStack.distribution = .fill
        typeStack.spacing = 8
        typeScrollView.addSubview(typeStack)
        view.addSubview(typeScrollView)
        typeScrollView.snp.makeConstraints { make in
            make.top.equalTo(subtitle.snp.bottom).offset(20)
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(50)
        }
        typeStack.snp.makeConstraints { make in
            make.edges.equalTo(typeScrollView.contentLayoutGuide)
            make.height.equalTo(typeScrollView.frameLayoutGuide)
        }

        RecordType.allCases.forEach { type in
            var config = UIButton.Configuration.plain()
            config.title = type.title
            config.image = UIImage(systemName: type.symbol)
            config.imagePlacement = .leading
            config.imagePadding = 6
            config.baseForegroundColor = AppColor.muted
            config.background.cornerRadius = 18
            config.background.backgroundColor = UIColor(hex: 0xEEF2F7)
            config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16)
            let button = UIButton(configuration: config)
            button.titleLabel?.font = .onward(11, weight: .semibold)
            button.layer.cornerRadius = 18
            button.layer.cornerCurve = .continuous
            button.clipsToBounds = true
            button.snp.makeConstraints { $0.height.equalTo(44) }
            button.addAction(UIAction { [weak self] _ in
                self?.selectedType = type
                self?.updateTypeSelection()
            }, for: .touchUpInside)
            typeButtons[type] = button
            typeStack.addArrangedSubview(button)
        }

        let formStack = UIStackView()
        formStack.axis = .vertical
        formStack.spacing = 19
        formStack.backgroundColor = .white
        formStack.layer.cornerRadius = 22
        formStack.isLayoutMarginsRelativeArrangement = true
        formStack.layoutMargins = UIEdgeInsets(top: 22, left: 18, bottom: 20, right: 18)
        formStack.applyCardShadow(opacity: 0.05, radius: 14, y: 6)
        view.addSubview(formStack)
        formStack.snp.makeConstraints { make in
            make.top.equalTo(typeScrollView.snp.bottom).offset(20)
            make.leading.trailing.equalToSuperview().inset(20)
        }

        let recordName = field(title: "记录名称", placeholder: "例如：小保养", keyboard: .default, textField: recordNameField)
        formStack.addArrangedSubview(recordName)
        recordName.snp.makeConstraints { $0.height.equalTo(86) }

        let pair = UIStackView()
        pair.axis = .horizontal
        pair.distribution = .fillEqually
        pair.spacing = 10
        pair.addArrangedSubview(field(title: "金额", placeholder: "¥ 0.00", keyboard: .decimalPad, textField: amountField))
        pair.addArrangedSubview(field(title: "当前里程", placeholder: "18,760 km", keyboard: .numberPad, textField: mileageField))
        formStack.addArrangedSubview(pair)
        pair.snp.makeConstraints { $0.height.equalTo(86) }
        let merchant = field(title: "服务商 / 地点", placeholder: "输入名称（选填）", keyboard: .default, textField: merchantField)
        formStack.addArrangedSubview(merchant)
        merchant.snp.makeConstraints { $0.height.equalTo(86) }

        photoScrollView.showsHorizontalScrollIndicator = false
        photoScrollView.alwaysBounceHorizontal = true
        photoStack.axis = .horizontal
        photoStack.alignment = .top
        photoStack.spacing = 10
        photoScrollView.addSubview(photoStack)
        photoStack.snp.makeConstraints { make in
            make.edges.equalTo(photoScrollView.contentLayoutGuide)
            make.height.equalTo(photoScrollView.frameLayoutGuide)
        }
        formStack.addArrangedSubview(photoScrollView)
        photoScrollView.snp.makeConstraints { $0.height.equalTo(94) }

        var photoConfig = UIButton.Configuration.plain()
        photoConfig.image = UIImage(systemName: "plus")
        photoConfig.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 23, weight: .medium)
        photoConfig.baseForegroundColor = UIColor(hex: 0x73869A)
        photoButton.configuration = photoConfig
        photoButton.backgroundColor = UIColor(hex: 0xF3F6FA)
        photoButton.layer.cornerRadius = 11
        photoButton.layer.borderWidth = 1
        photoButton.layer.borderColor = UIColor(hex: 0xD4DEE8).cgColor
        photoButton.accessibilityLabel = "添加记录照片"
        photoButton.addAction(UIAction { [weak self] _ in self?.choosePhoto() }, for: .touchUpInside)
        renderPhotoPreviews()

        var saveConfig = UIButton.Configuration.filled()
        saveConfig.title = "保存记录"
        saveConfig.image = UIImage(systemName: "arrow.right")
        saveConfig.imagePlacement = .trailing
        saveConfig.imagePadding = 8
        saveConfig.baseBackgroundColor = AppColor.navy
        saveConfig.baseForegroundColor = .white
        saveConfig.cornerStyle = .large
        let saveButton = UIButton(configuration: saveConfig)
        saveButton.titleLabel?.font = .onward(13, weight: .bold)
        saveButton.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            let amountText = self.amountField.text?.replacingOccurrences(of: "¥", with: "").replacingOccurrences(of: ",", with: "") ?? ""
            let normalizedAmount = amountText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !normalizedAmount.isEmpty, let amount = Double(normalizedAmount) else {
                let alert = UIAlertController(title: "请填写金额", message: "输入本次记录的费用金额后才能保存。", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "好", style: .default) { [weak self] _ in
                    self?.amountField.becomeFirstResponder()
                })
                self.present(alert, animated: true)
                return
            }
            let record = UserVehicleRecord(
                id: UUID(),
                vehicleName: VehicleStore.currentName,
                type: self.selectedType,
                title: self.recordNameField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                amount: amount,
                mileage: self.mileageField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
                merchant: self.merchantField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
                createdAt: Date(),
                photoData: nil,
                photoDataItems: self.selectedPhotoDataItems.isEmpty ? nil : self.selectedPhotoDataItems
            )
            dismiss(animated: true) { self.onSave?(record) }
        }, for: .touchUpInside)
        view.addSubview(saveButton)
        saveButton.snp.makeConstraints { make in
            make.top.equalTo(formStack.snp.bottom).offset(18)
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(54)
        }
    }

    private func field(title: String, placeholder: String, keyboard: UIKeyboardType, textField: UITextField) -> UIView {
        let container = UIView()
        let label = makeLabel(title, size: 11, weight: .semibold, color: UIColor(hex: 0x687586))
        textField.placeholder = placeholder
        textField.font = .onward(14)
        textField.textColor = AppColor.ink
        textField.keyboardType = keyboard
        textField.backgroundColor = UIColor(hex: 0xF3F6FA)
        textField.layer.cornerRadius = 16
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 15, height: 1))
        textField.leftViewMode = .always
        container.addSubview(label)
        container.addSubview(textField)
        label.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        textField.snp.makeConstraints { make in
            make.top.equalTo(label.snp.bottom).offset(9)
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(52)
        }
        return container
    }

    private func choosePhoto() {
        let remainingCount = 9 - selectedPhotoDataItems.count
        guard remainingCount > 0 else {
            let alert = UIAlertController(title: "最多添加 9 张照片", message: "删除一张后可以继续添加。", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "知道了", style: .default))
            present(alert, animated: true)
            return
        }
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.filter = .images
        configuration.selectionLimit = remainingCount
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard !results.isEmpty else { return }

        let group = DispatchGroup()
        let lock = NSLock()
        var loadedPhotoData = Array<Data?>(repeating: nil, count: results.count)
        for (index, result) in results.enumerated() {
            let provider = result.itemProvider
            guard provider.canLoadObject(ofClass: UIImage.self) else { continue }
            group.enter()
            provider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
                defer { group.leave() }
                guard let image = object as? UIImage, let data = self?.compressedPhotoData(from: image) else { return }
                lock.lock()
                loadedPhotoData[index] = data
                lock.unlock()
            }
        }
        group.notify(queue: .main) { [weak self] in
            guard let self else { return }
            self.selectedPhotoDataItems.append(contentsOf: loadedPhotoData.compactMap { $0 })
            self.renderPhotoPreviews()
        }
    }

    private func compressedPhotoData(from image: UIImage) -> Data? {
        let maximumDimension: CGFloat = 1_600
        let sourceSize = image.size
        let scale = min(1, maximumDimension / max(sourceSize.width, sourceSize.height))
        guard scale < 1 else { return image.jpegData(compressionQuality: 0.78) }

        let targetSize = CGSize(width: sourceSize.width * scale, height: sourceSize.height * scale)
        let resizedImage = UIGraphicsImageRenderer(size: targetSize).image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        return resizedImage.jpegData(compressionQuality: 0.78)
    }

    private func renderPhotoPreviews() {
        photoStack.arrangedSubviews.forEach {
            photoStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        for (index, data) in selectedPhotoDataItems.enumerated() {
            guard let image = UIImage(data: data) else { continue }
            let preview = UIButton(type: .custom)
            preview.clipsToBounds = false
            preview.accessibilityLabel = "记录照片 \(index + 1)"
            preview.accessibilityHint = "轻点删除"

            let imageView = UIImageView(image: image)
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true
            imageView.layer.cornerRadius = 11
            imageView.layer.borderWidth = 1
            imageView.layer.borderColor = AppColor.line.cgColor
            imageView.isUserInteractionEnabled = false
            preview.addSubview(imageView)
            imageView.snp.makeConstraints { make in
                make.leading.bottom.equalToSuperview()
                make.width.equalTo(64)
                make.height.equalTo(88)
            }

            let remove = UIImageView(image: UIImage(systemName: "xmark.circle.fill"))
            remove.tintColor = UIColor(hex: 0x56687A)
            remove.backgroundColor = .white
            remove.layer.cornerRadius = 9
            remove.isUserInteractionEnabled = false
            preview.addSubview(remove)
            remove.snp.makeConstraints { make in
                make.top.trailing.equalToSuperview()
                make.size.equalTo(19)
            }
            preview.addAction(UIAction { [weak self] _ in
                guard let self, self.selectedPhotoDataItems.indices.contains(index) else { return }
                self.selectedPhotoDataItems.remove(at: index)
                self.renderPhotoPreviews()
            }, for: .touchUpInside)
            preview.snp.makeConstraints { make in
                make.width.equalTo(69)
                make.height.equalTo(92)
            }
            photoStack.addArrangedSubview(preview)
        }

        if selectedPhotoDataItems.count < 9 {
            photoButton.accessibilityValue = "已选择 \(selectedPhotoDataItems.count) 张，最多 9 张"
            photoButton.snp.remakeConstraints { make in
                make.width.equalTo(64)
                make.height.equalTo(88)
            }
            photoStack.addArrangedSubview(photoButton)
        }
    }

    private func updateTypeSelection() {
        view.viewWithTag(900).flatMap { $0 as? UILabel }?.text = "记录\(selectedType.title)"
        typeButtons.forEach { type, button in
            var config = button.configuration
            let selected = type == selectedType
            config?.baseForegroundColor = selected ? .white : AppColor.muted
            config?.background.backgroundColor = selected ? AppColor.navy : UIColor(hex: 0xEEF2F7)
            button.configuration = config
        }
        recordNameField.placeholder = "例如：\(selectedType.title)记录"
        DispatchQueue.main.async { [weak self] in
            guard let self, let selectedButton = self.typeButtons[self.selectedType] else { return }
            let targetRect = selectedButton.convert(selectedButton.bounds, to: self.typeScrollView).insetBy(dx: -10, dy: 0)
            self.typeScrollView.scrollRectToVisible(targetRect, animated: false)
        }
    }
}

final class ReminderViewController: UIViewController {
    var onRecord: (() -> Void)?
    var onSnooze: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white

        let badge = IconBadgeView(symbol: "gearshape", tint: UIColor(hex: 0x347FCB), background: AppColor.ice, size: 58)
        let eyebrow = makeLabel("常规保养", size: 11, weight: .semibold, color: AppColor.muted)
        let title = makeLabel("还有 12 天到期", size: 22, weight: .bold)
        let body = makeLabel("预计 2026年10月26日，或行驶至 20,000 km。当前距目标还剩 1,240 km。", size: 13, color: AppColor.muted, lines: 0)
        view.addSubview(badge)
        view.addSubview(eyebrow)
        view.addSubview(title)
        view.addSubview(body)
        badge.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(24)
            make.leading.equalToSuperview().offset(20)
        }
        eyebrow.snp.makeConstraints { make in
            make.top.equalTo(badge).offset(2)
            make.leading.equalTo(badge.snp.trailing).offset(14)
        }
        title.snp.makeConstraints { make in
            make.top.equalTo(eyebrow.snp.bottom).offset(5)
            make.leading.equalTo(eyebrow)
        }
        body.snp.makeConstraints { make in
            make.top.equalTo(title.snp.bottom).offset(8)
            make.leading.equalTo(eyebrow)
            make.trailing.equalToSuperview().inset(20)
        }

        let later = secondaryButton(title: "稍后提醒")
        let record = primaryButton(title: "去记录保养")
        later.addAction(UIAction { [weak self] _ in
            self?.dismiss(animated: true) { self?.onSnooze?() }
        }, for: .touchUpInside)
        record.addAction(UIAction { [weak self] _ in self?.onRecord?() }, for: .touchUpInside)
        let actions = UIStackView(arrangedSubviews: [later, record])
        actions.axis = .horizontal
        actions.distribution = .fillEqually
        actions.spacing = 10
        view.addSubview(actions)
        actions.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(20)
            make.height.equalTo(48)
        }
    }

    private func primaryButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .onward(13, weight: .bold)
        button.backgroundColor = AppColor.navy
        button.layer.cornerRadius = 15
        return button
    }

    private func secondaryButton(title: String) -> UIButton {
        let button = primaryButton(title: title)
        button.backgroundColor = .white
        button.setTitleColor(AppColor.muted, for: .normal)
        button.layer.borderWidth = 1
        button.layer.borderColor = AppColor.line.cgColor
        return button
    }
}

final class ExportReportViewController: UIViewController {
    var onExport: (() -> Void)?
    private let maintenanceSwitch = UISwitch()
    private let expenseSwitch = UISwitch()
    private let statusSwitch = UISwitch()
    private let sensitiveSwitch = UISwitch()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        buildUI()
    }

    private func buildUI() {
        let title = makeLabel("导出车况档案", size: 22, weight: .bold)
        let subtitle = makeLabel("默认隐藏敏感信息，你可以决定报告包含什么。", size: 12, color: AppColor.muted)
        view.addSubview(title)
        view.addSubview(subtitle)
        title.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        subtitle.snp.makeConstraints { make in
            make.top.equalTo(title.snp.bottom).offset(5)
            make.leading.trailing.equalTo(title)
        }

        let preview = UIView()
        preview.backgroundColor = AppColor.ice
        preview.layer.cornerRadius = 17
        let badge = IconBadgeView(symbol: "doc.text", tint: UIColor(hex: 0x2D78BE), background: .white, size: 44)
        let reportTitle = makeLabel("一路向前 · 车辆档案", size: 13, weight: .bold)
        let reportMeta = makeLabel(VehicleStore.currentHasSeedData ? "\(VehicleStore.currentName) · 2023" : "\(VehicleStore.currentName) · 暂无数据", size: 10, color: AppColor.muted)
        let pdf = makeLabel("PDF", size: 10, weight: .bold, color: UIColor(hex: 0x3D76AA))
        preview.addSubview(badge)
        preview.addSubview(reportTitle)
        preview.addSubview(reportMeta)
        preview.addSubview(pdf)
        view.addSubview(preview)
        preview.snp.makeConstraints { make in
            make.top.equalTo(subtitle.snp.bottom).offset(18)
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(72)
        }
        badge.snp.makeConstraints { make in make.leading.equalToSuperview().offset(13); make.centerY.equalToSuperview() }
        reportTitle.snp.makeConstraints { make in make.leading.equalTo(badge.snp.trailing).offset(12); make.top.equalToSuperview().offset(18) }
        reportMeta.snp.makeConstraints { make in make.leading.equalTo(reportTitle); make.top.equalTo(reportTitle.snp.bottom).offset(3) }
        pdf.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(14); make.centerY.equalToSuperview() }

        let rows = UIStackView()
        rows.axis = .vertical
        rows.spacing = 0
        rows.addArrangedSubview(toggleRow("保养与维修时间线", toggle: maintenanceSwitch, isOn: true))
        rows.addArrangedSubview(toggleRow("费用摘要", toggle: expenseSwitch, isOn: true))
        rows.addArrangedSubview(toggleRow("轮胎与年检状态", toggle: statusSwitch, isOn: true))
        rows.addArrangedSubview(toggleRow("包含车牌和 VIN", toggle: sensitiveSwitch, isOn: false))
        view.addSubview(rows)
        rows.snp.makeConstraints { make in
            make.top.equalTo(preview.snp.bottom).offset(12)
            make.leading.trailing.equalToSuperview().inset(20)
        }

        var config = UIButton.Configuration.filled()
        config.title = "生成并分享 PDF"
        config.image = UIImage(systemName: "square.and.arrow.up")
        config.imagePadding = 8
        config.baseBackgroundColor = AppColor.navy
        config.baseForegroundColor = .white
        config.cornerStyle = .large
        let export = UIButton(configuration: config)
        export.titleLabel?.font = .onward(13, weight: .bold)
        export.addAction(UIAction { [weak self] _ in
            self?.generateAndSharePDF(from: export)
        }, for: .touchUpInside)
        view.addSubview(export)
        export.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(18)
            make.height.equalTo(52)
        }
    }

    private func toggleRow(_ title: String, toggle: UISwitch, isOn: Bool) -> UIView {
        let row = UIView()
        let label = makeLabel(title, size: 13, weight: .semibold, color: isOn ? AppColor.ink : AppColor.muted)
        toggle.isOn = isOn
        toggle.onTintColor = AppColor.navyLight
        row.addSubview(label)
        row.addSubview(toggle)
        label.snp.makeConstraints { make in make.leading.centerY.equalToSuperview() }
        toggle.snp.makeConstraints { make in make.trailing.centerY.equalToSuperview() }
        row.snp.makeConstraints { $0.height.equalTo(48) }
        return row
    }

    private func generateAndSharePDF(from sourceView: UIView) {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy-MM-dd_HHmm"
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("一路向前_车辆档案_\(formatter.string(from: Date())).pdf")

        do {
            try makePDF(at: fileURL)
            let activity = UIActivityViewController(activityItems: [fileURL], applicationActivities: nil)
            activity.popoverPresentationController?.sourceView = sourceView
            activity.popoverPresentationController?.sourceRect = sourceView.bounds
            activity.completionWithItemsHandler = { [weak self] _, completed, _, _ in
                try? FileManager.default.removeItem(at: fileURL)
                guard completed, let self else { return }
                self.dismiss(animated: true) { self.onExport?() }
            }
            present(activity, animated: true)
        } catch {
            let alert = UIAlertController(title: "PDF 生成失败", message: "请稍后重试。", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "好", style: .default))
            present(alert, animated: true)
        }
    }

    private func makePDF(at url: URL) throws {
        let pageBounds = CGRect(x: 0, y: 0, width: 595, height: 842)
        let renderer = UIGraphicsPDFRenderer(bounds: pageBounds)
        let records = VehicleRecordStore.records(for: VehicleStore.currentName)
        let hasSeedData = VehicleStore.currentHasSeedData

        try renderer.writePDF(to: url) { context in
            context.beginPage()
            var y: CGFloat = 48

            func draw(_ text: String, size: CGFloat, weight: UIFont.Weight = .regular, color: UIColor = AppColor.ink, indent: CGFloat = 0) {
                let attributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: size, weight: weight),
                    .foregroundColor: color
                ]
                let width = pageBounds.width - 96 - indent
                let bounds = (text as NSString).boundingRect(
                    with: CGSize(width: width, height: .greatestFiniteMagnitude),
                    options: [.usesLineFragmentOrigin, .usesFontLeading],
                    attributes: attributes,
                    context: nil
                )
                if y + bounds.height > pageBounds.height - 48 {
                    context.beginPage()
                    y = 48
                }
                (text as NSString).draw(
                    with: CGRect(x: 48 + indent, y: y, width: width, height: ceil(bounds.height)),
                    options: [.usesLineFragmentOrigin, .usesFontLeading],
                    attributes: attributes,
                    context: nil
                )
                y += ceil(bounds.height) + 8
            }

            func section(_ title: String) {
                y += 14
                draw(title, size: 17, weight: .bold, color: AppColor.navy)
                let line = UIBezierPath()
                line.move(to: CGPoint(x: 48, y: y))
                line.addLine(to: CGPoint(x: pageBounds.width - 48, y: y))
                AppColor.line.setStroke()
                line.lineWidth = 1
                line.stroke()
                y += 10
            }

            draw("一路向前 · 车辆档案", size: 27, weight: .bold, color: AppColor.navy)
            draw("车辆：\(VehicleStore.currentName)\(hasSeedData ? "  ·  2023  ·  纯电" : "")", size: 12, color: AppColor.muted)
            let dateFormatter = DateFormatter()
            dateFormatter.locale = Locale(identifier: "zh_CN")
            dateFormatter.dateFormat = "yyyy年M月d日 HH:mm"
            draw("生成时间：\(dateFormatter.string(from: Date()))", size: 10, color: AppColor.muted)

            if sensitiveSwitch.isOn {
                section("车辆识别信息")
                draw("车牌：\(hasSeedData ? "沪 A·8X760" : "未填写")", size: 12)
                draw("VIN：未填写", size: 12)
            }

            if maintenanceSwitch.isOn {
                section("保养与维修时间线")
                let maintenanceRecords = records.filter { $0.type == .maintenance || $0.type == .repair }
                if maintenanceRecords.isEmpty {
                    if hasSeedData {
                        draw("2026年10月12日  常规保养  ·  18,420 km  ·  ¥680", size: 11)
                        draw("2026年9月22日  更换制动液  ·  17,380 km  ·  ¥260", size: 11)
                    } else {
                        draw("暂无保养与维修记录", size: 11, color: AppColor.muted)
                    }
                } else {
                    maintenanceRecords.forEach { record in
                        let title = record.title?.isEmpty == false ? record.title! : record.type.title
                        draw("\(dateFormatter.string(from: record.createdAt))  \(title)  ·  ¥\(String(format: "%.2f", record.amount))", size: 11)
                    }
                }
            }

            if expenseSwitch.isOn {
                section("费用摘要")
                let total = records.reduce(0) { $0 + $1.amount }
                if records.isEmpty {
                    draw(hasSeedData ? "本月总支出：¥1,284.60" : "总支出：¥0", size: 13, weight: .bold)
                    draw(hasSeedData ? "能源补给 ¥486.60  ·  保养维修 ¥680  ·  其他 ¥118" : "暂无费用记录", size: 11)
                } else {
                    draw("已记录总支出：¥\(String(format: "%.2f", total))", size: 13, weight: .bold)
                    RecordType.allCases.forEach { type in
                        let subtotal = records.filter { $0.type == type }.reduce(0) { $0 + $1.amount }
                        if subtotal > 0 {
                            draw("\(type.title)：¥\(String(format: "%.2f", subtotal))", size: 11)
                        }
                    }
                }
            }

            if statusSwitch.isOn {
                section("轮胎与年检状态")
                draw(hasSeedData ? "轮胎：状态良好  ·  已行驶 8,420 km" : "轮胎：暂无数据", size: 11)
                draw(hasSeedData ? "车辆年检：有效期内" : "车辆年检：暂无数据", size: 11)
                draw("档案完整度：\(hasSeedData ? "86%" : "0%")", size: 11)
            }

            y += 22
            draw("本报告由「一路向前」在本机生成。", size: 9, color: AppColor.muted)
        }
    }
}
