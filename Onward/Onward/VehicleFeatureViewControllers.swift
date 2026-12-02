import UIKit
import SnapKit
import PhotosUI

extension Notification.Name {
    static let vehicleStoreDidChange = Notification.Name("vehicleStoreDidChange")
    static let vehicleRecordStoreDidChange = Notification.Name("vehicleRecordStoreDidChange")
}

enum VehicleStore {
    private static let vehiclesKey = "vehicles.profiles"
    private static let currentKey = "vehicles.current"

    static var vehicles: [VehicleProfile] {
        guard let data = UserDefaults.standard.data(forKey: vehiclesKey) else { return [] }
        return (try? JSONDecoder().decode([VehicleProfile].self, from: data)) ?? []
    }

    static var names: [String] {
        vehicles.map(\.name)
    }

    static var currentName: String {
        UserDefaults.standard.string(forKey: currentKey) ?? names.first ?? ""
    }

    static var current: VehicleProfile? {
        vehicles.first { $0.name == currentName } ?? vehicles.first
    }

    static var currentHasSeedData: Bool {
        false
    }

    static func add(_ vehicle: VehicleProfile) {
        var updated = vehicles.filter { $0.name != vehicle.name }
        updated.append(vehicle)
        save(updated)
        select(vehicle.name)
    }

    static func select(_ name: String) {
        UserDefaults.standard.set(name, forKey: currentKey)
        NotificationCenter.default.post(name: .vehicleStoreDidChange, object: nil)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: vehiclesKey)
        UserDefaults.standard.removeObject(forKey: currentKey)
        // Remove keys used by versions that shipped with placeholder vehicles.
        UserDefaults.standard.removeObject(forKey: "vehicles.names")
        NotificationCenter.default.post(name: .vehicleStoreDidChange, object: nil)
    }

    private static func save(_ vehicles: [VehicleProfile]) {
        guard let data = try? JSONEncoder().encode(vehicles) else { return }
        UserDefaults.standard.set(data, forKey: vehiclesKey)
    }
}

struct VehicleProfile: Codable, Equatable {
    let name: String
    let plate: String
    let year: String
    let energy: String
    let mileage: String

    var detailLine: String {
        [year, energy, plate].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    var formattedMileage: String {
        guard !mileage.isEmpty else { return "--" }
        return mileage.contains("km") ? mileage : "\(mileage) km"
    }
}

class VehicleSheetViewController: UIViewController {
    let scrollView = UIScrollView()
    let stack = UIStackView()

    init(title: String? = nil, subtitle: String? = nil, showsHeader: Bool = true) {
        super.init(nibName: nil, bundle: nil)
        self.title = title
        accessibilityLabel = title
        configureBase(subtitle: subtitle ?? "", showsHeader: showsHeader)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func configureBase(subtitle: String, showsHeader: Bool) {
        view.backgroundColor = .white
        view.installKeyboardDismissGesture()
        view.addSubview(scrollView)
        scrollView.addSubview(stack)
        scrollView.showsVerticalScrollIndicator = false
        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }
        stack.axis = .vertical
        stack.spacing = 14
        stack.snp.makeConstraints { make in
            make.edges.equalTo(scrollView.contentLayoutGuide).inset(UIEdgeInsets(top: 24, left: 20, bottom: 32, right: 20))
            make.width.equalTo(scrollView.frameLayoutGuide).offset(-40)
        }

        guard showsHeader else { return }

        let header = UIView()
        let eyebrow = makeLabel(subtitle, size: 11, weight: .semibold, color: AppColor.muted)
        let titleLabel = makeLabel(title ?? "", size: 26, weight: .bold)
        let close = makeCircleButton(symbol: "xmark", accessibilityLabel: "关闭")
        close.addAction(UIAction { [weak self] _ in self?.dismiss(animated: true) }, for: .touchUpInside)
        header.addSubview(eyebrow)
        header.addSubview(titleLabel)
        header.addSubview(close)
        eyebrow.snp.makeConstraints { make in make.leading.top.equalToSuperview() }
        titleLabel.snp.makeConstraints { make in make.leading.equalToSuperview(); make.top.equalTo(eyebrow.snp.bottom).offset(4) }
        close.snp.makeConstraints { make in make.trailing.centerY.equalToSuperview() }
        header.snp.makeConstraints { $0.height.equalTo(62) }
        stack.addArrangedSubview(header)
    }

    func sectionTitle(_ text: String) -> UILabel {
        makeLabel(text, size: 16, weight: .bold)
    }

    func primaryButton(_ title: String, symbol: String? = nil) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.image = symbol.flatMap(UIImage.init(systemName:))
        configuration.imagePadding = 7
        configuration.baseBackgroundColor = AppColor.navy
        configuration.baseForegroundColor = .white
        configuration.cornerStyle = .large
        let button = UIButton(configuration: configuration)
        button.titleLabel?.font = .onward(13, weight: .bold)
        button.snp.makeConstraints { $0.height.equalTo(50) }
        return button
    }

    func infoCard() -> UIStackView {
        let card = UIStackView()
        card.axis = .vertical
        card.backgroundColor = .white
        card.layer.cornerRadius = 20
        card.layer.borderWidth = 1
        card.layer.borderColor = AppColor.line.cgColor
        card.clipsToBounds = true
        card.applyCardShadow(opacity: 0.04, radius: 12, y: 5)
        return card
    }

    func infoRow(symbol: String, title: String, detail: String, tint: UIColor = AppColor.blue) -> UIView {
        let row = UIView()
        let badge = IconBadgeView(symbol: symbol, tint: tint, background: tint.withAlphaComponent(0.11), size: 38)
        let titleLabel = makeLabel(title, size: 13, weight: .bold)
        let detailLabel = makeLabel(detail, size: 10, color: AppColor.muted)
        row.addSubview(badge)
        row.addSubview(titleLabel)
        row.addSubview(detailLabel)
        badge.snp.makeConstraints { make in make.leading.equalToSuperview().offset(14); make.centerY.equalToSuperview() }
        titleLabel.snp.makeConstraints { make in make.leading.equalTo(badge.snp.trailing).offset(11); make.top.equalToSuperview().offset(14) }
        detailLabel.snp.makeConstraints { make in make.leading.equalTo(titleLabel); make.top.equalTo(titleLabel.snp.bottom).offset(4) }
        row.snp.makeConstraints { $0.height.equalTo(66) }
        return row
    }
}

final class AddVehicleViewController: VehicleSheetViewController {
    var onSave: ((VehicleProfile) -> Void)?
    private let nameField = UITextField()
    private let plateField = UITextField()
    private let yearField = UITextField()
    private let energy = UISegmentedControl(items: ["纯电", "燃油", "混动"])

    init() {
        super.init(title: "添加车辆", subtitle: "建立新的车辆档案")
        buildContent()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func buildContent() {
        stack.addArrangedSubview(sectionTitle("基本信息"))
        stack.addArrangedSubview(fieldCard())
        let save = primaryButton("保存车辆", symbol: "checkmark")
        save.addAction(UIAction { [weak self] _ in self?.save() }, for: .touchUpInside)
        stack.addArrangedSubview(save)
    }

    private func fieldCard() -> UIView {
        let card = UIStackView()
        card.axis = .vertical
        card.spacing = 12
        card.backgroundColor = AppColor.surface
        card.layer.cornerRadius = 20
        card.isLayoutMarginsRelativeArrangement = true
        card.layoutMargins = UIEdgeInsets(top: 18, left: 16, bottom: 18, right: 16)
        configure(nameField, placeholder: "车辆名称，例如：星云")
        configure(plateField, placeholder: "车牌号")
        configure(yearField, placeholder: "年份，例如：2026", keyboard: .numberPad)
        energy.selectedSegmentIndex = 0
        card.addArrangedSubview(nameField)
        card.addArrangedSubview(plateField)
        card.addArrangedSubview(yearField)
        card.addArrangedSubview(energy)
        energy.snp.makeConstraints { $0.height.equalTo(38) }
        return card
    }

    private func configure(_ field: UITextField, placeholder: String, keyboard: UIKeyboardType = .default) {
        field.placeholder = placeholder
        field.font = .onward(13, weight: .semibold)
        field.backgroundColor = .white
        field.layer.cornerRadius = 13
        field.keyboardType = keyboard
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 1))
        field.leftViewMode = .always
        field.snp.makeConstraints { $0.height.equalTo(48) }
    }

    private func save() {
        let name = nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let plate = plateField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !name.isEmpty, !plate.isEmpty else {
            let alert = UIAlertController(title: "信息未完成", message: "请填写车辆名称和车牌号。", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "知道了", style: .default))
            present(alert, animated: true)
            return
        }
        let vehicle = VehicleProfile(
            name: name,
            plate: plate,
            year: yearField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            energy: energy.titleForSegment(at: energy.selectedSegmentIndex) ?? "",
            mileage: ""
        )
        onSave?(vehicle)
        dismiss(animated: true)
    }
}

final class VehicleHealthViewController: VehicleSheetViewController {
    private let mileageLabel = makeLabel(VehicleStore.current?.formattedMileage ?? "--", size: 17, weight: .bold)

    init() {
        super.init(title: "车辆健康", subtitle: "\(VehicleStore.currentName) · \(VehicleStore.currentHasSeedData ? "更新于今天" : "暂无数据")")
        buildContent()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func buildContent() {
        let summary = UIView()
        summary.backgroundColor = AppColor.ice
        summary.layer.cornerRadius = 22
        let hasData = VehicleStore.currentHasSeedData
        let score = makeLabel(hasData ? "86" : "--", size: 36, weight: .bold, color: UIColor(hex: 0x174D7D))
        let scoreText = makeLabel(hasData ? "健康评分 · 良好" : "健康评分 · 暂无数据", size: 11, weight: .semibold, color: UIColor(hex: 0x315F88))
        let mileageTitle = makeLabel("当前里程", size: 10, color: AppColor.muted)
        summary.addSubview(score)
        summary.addSubview(scoreText)
        summary.addSubview(mileageTitle)
        summary.addSubview(mileageLabel)
        score.snp.makeConstraints { make in make.leading.top.equalToSuperview().offset(18) }
        scoreText.snp.makeConstraints { make in make.leading.equalTo(score); make.top.equalTo(score.snp.bottom).offset(2) }
        mileageTitle.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(18); make.top.equalToSuperview().offset(22) }
        mileageLabel.snp.makeConstraints { make in make.trailing.equalTo(mileageTitle); make.top.equalTo(mileageTitle.snp.bottom).offset(5) }
        summary.snp.makeConstraints { $0.height.equalTo(108) }
        stack.addArrangedSubview(summary)

        stack.addArrangedSubview(sectionTitle("状态明细"))
        let card = infoCard()
        card.addArrangedSubview(infoRow(symbol: "gearshape", title: "常规保养", detail: hasData ? "12 天后或 20,000 km" : "暂无数据", tint: AppColor.blue))
        card.addArrangedSubview(infoRow(symbol: "circle.dotted", title: "轮胎", detail: hasData ? "胎压正常 · 已行驶 8,420 km" : "暂无数据", tint: AppColor.green))
        card.addArrangedSubview(infoRow(symbol: "shield", title: "车辆保险", detail: hasData ? "有效至 2027年9月18日" : "暂无数据", tint: AppColor.violet))
        card.addArrangedSubview(infoRow(symbol: "calendar.badge.checkmark", title: "车辆年检", detail: hasData ? "有效至 2028年10月" : "暂无数据", tint: AppColor.orange))
        stack.addArrangedSubview(card)

        let update = primaryButton("更新当前里程", symbol: "speedometer")
        update.addAction(UIAction { [weak self] _ in self?.promptMileage() }, for: .touchUpInside)
        stack.addArrangedSubview(update)
    }

    private func promptMileage() {
        let alert = UIAlertController(title: "更新里程", message: "请输入车辆当前总里程", preferredStyle: .alert)
        alert.addTextField { field in field.keyboardType = .numberPad; field.placeholder = "18760" }
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "保存", style: .default) { [weak self, weak alert] _ in
            guard let value = alert?.textFields?.first?.text, !value.isEmpty else { return }
            self?.mileageLabel.text = "\(value) km"
        })
        present(alert, animated: true)
    }
}

private struct VehicleDocumentItem {
    let name: String
    let detail: String
    let image: UIImage?
}

final class VehicleDocumentsViewController: VehicleSheetViewController {
    private var documents = [
        VehicleDocumentItem(name: "行驶证", detail: "有效 · 已加密", image: nil),
        VehicleDocumentItem(name: "驾驶证", detail: "2028年6月到期 · 已加密", image: nil),
        VehicleDocumentItem(name: "电子保单", detail: "2027年9月到期 · 已加密", image: nil)
    ]
    private let documentsStack = UIStackView()

    init() {
        super.init(title: "车辆证件", subtitle: "本机加密存放")
        buildContent()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func buildContent() {
        let notice = infoRow(symbol: "lock.shield", title: "隐私保护已开启", detail: "证件仅在解锁设备后可查看", tint: AppColor.green)
        notice.backgroundColor = UIColor(hex: 0xF1FAF7)
        notice.layer.cornerRadius = 18
        stack.addArrangedSubview(notice)
        stack.addArrangedSubview(sectionTitle("已保存证件"))
        documentsStack.axis = .vertical
        documentsStack.backgroundColor = .white
        documentsStack.layer.cornerRadius = 20
        documentsStack.clipsToBounds = true
        stack.addArrangedSubview(documentsStack)
        renderDocuments()
        let add = primaryButton("添加证件", symbol: "plus")
        add.addAction(UIAction { [weak self] _ in self?.addDocument() }, for: .touchUpInside)
        stack.addArrangedSubview(add)
    }

    private func renderDocuments() {
        documentsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        if documents.isEmpty {
            let empty = makeLabel("暂无已保存证件", size: 12, color: AppColor.muted)
            empty.textAlignment = .center
            empty.snp.makeConstraints { $0.height.equalTo(76) }
            documentsStack.addArrangedSubview(empty)
            return
        }
        documents.enumerated().forEach { index, document in
            documentsStack.addArrangedSubview(documentRow(document, index: index))
        }
    }

    private func documentRow(_ document: VehicleDocumentItem, index: Int) -> UIView {
        let row = UIView()
        let open = UIButton(type: .custom)
        open.accessibilityLabel = "查看\(document.name)"
        open.addAction(UIAction { [weak self] _ in self?.showDocument(at: index) }, for: .touchUpInside)
        let preview = UIImageView()
        preview.image = document.image ?? UIImage(systemName: "doc.text.fill")
        preview.tintColor = AppColor.blue
        preview.backgroundColor = AppColor.ice
        preview.contentMode = document.image == nil ? .center : .scaleAspectFill
        preview.layer.cornerRadius = 12
        preview.clipsToBounds = true
        let name = makeLabel(document.name, size: 13, weight: .bold)
        let detail = makeLabel(document.detail, size: 10, color: AppColor.muted)
        let remove = UIButton(type: .system)
        remove.setImage(UIImage(systemName: "trash"), for: .normal)
        remove.tintColor = UIColor(hex: 0xD65A5A)
        remove.accessibilityLabel = "删除\(document.name)"
        remove.addAction(UIAction { [weak self] _ in self?.confirmDelete(at: index) }, for: .touchUpInside)
        row.addSubview(open)
        [preview, name, detail, remove].forEach(row.addSubview)
        open.snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
            make.trailing.equalTo(remove.snp.leading)
        }
        preview.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(13)
            make.centerY.equalToSuperview()
            make.size.equalTo(44)
        }
        name.snp.makeConstraints { make in
            make.leading.equalTo(preview.snp.trailing).offset(11)
            make.top.equalToSuperview().offset(15)
            make.trailing.lessThanOrEqualTo(remove.snp.leading).offset(-8)
        }
        detail.snp.makeConstraints { make in
            make.leading.equalTo(name)
            make.top.equalTo(name.snp.bottom).offset(4)
        }
        remove.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(12)
            make.centerY.equalToSuperview()
            make.size.equalTo(40)
        }
        row.snp.makeConstraints { $0.height.equalTo(70) }
        return row
    }

    private func showDocument(at index: Int) {
        guard documents.indices.contains(index) else { return }
        let controller = VehicleDocumentDetailViewController(document: documents[index])
        controller.modalPresentationStyle = .pageSheet
        if let sheet = controller.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
        }
        present(controller, animated: true)
    }

    private func confirmDelete(at index: Int) {
        guard documents.indices.contains(index) else { return }
        let document = documents[index]
        let alert = UIAlertController(title: "删除\(document.name)？", message: "删除后无法恢复。", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            self?.documents.remove(at: index)
            self?.renderDocuments()
        })
        present(alert, animated: true)
    }

    private func addDocument() {
        let controller = AddVehicleDocumentViewController()
        controller.onSave = { [weak self] name, image in
            self?.documents.append(VehicleDocumentItem(name: name, detail: "含图片 · 已加密", image: image))
            self?.renderDocuments()
        }
        controller.modalPresentationStyle = .pageSheet
        if let sheet = controller.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
        }
        present(controller, animated: true)
    }
}

private final class VehicleDocumentDetailViewController: VehicleSheetViewController {
    private let document: VehicleDocumentItem

    init(document: VehicleDocumentItem) {
        self.document = document
        super.init(title: document.name, subtitle: "证件详情 · 本机加密")
        buildContent()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func buildContent() {
        let previewCard = UIView()
        previewCard.backgroundColor = AppColor.surface
        previewCard.layer.cornerRadius = 22
        previewCard.layer.borderWidth = 1
        previewCard.layer.borderColor = AppColor.line.cgColor

        if let image = document.image {
            let imageView = UIImageView(image: image)
            imageView.contentMode = .scaleAspectFit
            imageView.clipsToBounds = true
            imageView.layer.cornerRadius = 16
            imageView.isUserInteractionEnabled = true
            imageView.isAccessibilityElement = true
            imageView.accessibilityLabel = "查看\(document.name)大图"
            imageView.accessibilityTraits = .button
            imageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(showFullScreenImage)))
            previewCard.addSubview(imageView)
            imageView.snp.makeConstraints { $0.edges.equalToSuperview().inset(12) }
        } else {
            let icon = UIImageView(image: UIImage(systemName: "doc.text.image"))
            icon.tintColor = AppColor.blue
            icon.contentMode = .scaleAspectFit
            let message = makeLabel("该示例证件暂无图片\n重新添加并上传图片后可在此查看", size: 12, color: AppColor.muted, lines: 0)
            message.textAlignment = .center
            previewCard.addSubview(icon)
            previewCard.addSubview(message)
            icon.snp.makeConstraints { make in
                make.centerX.equalToSuperview()
                make.centerY.equalToSuperview().offset(-28)
                make.size.equalTo(54)
            }
            message.snp.makeConstraints { make in
                make.top.equalTo(icon.snp.bottom).offset(16)
                make.leading.trailing.equalToSuperview().inset(24)
            }
        }
        previewCard.snp.makeConstraints { $0.height.equalTo(360) }
        stack.addArrangedSubview(previewCard)

        let status = infoRow(
            symbol: "lock.shield.fill",
            title: document.name,
            detail: document.detail,
            tint: AppColor.green
        )
        status.backgroundColor = UIColor(hex: 0xF1FAF7)
        status.layer.cornerRadius = 18
        stack.addArrangedSubview(status)
    }

    @objc private func showFullScreenImage() {
        guard let image = document.image else { return }
        let controller = DocumentImagePreviewViewController(image: image, title: document.name)
        controller.modalPresentationStyle = .fullScreen
        present(controller, animated: true)
    }
}

private final class DocumentImagePreviewViewController: UIViewController, UIScrollViewDelegate {
    private let previewImage: UIImage
    private let documentTitle: String
    private let scrollView = UIScrollView()
    private let imageView = UIImageView()

    init(image: UIImage, title: String) {
        previewImage = image
        documentTitle = title
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        scrollView.delegate = self
        scrollView.minimumZoomScale = 1
        scrollView.maximumZoomScale = 4
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }

        imageView.image = previewImage
        imageView.contentMode = .scaleAspectFit
        scrollView.addSubview(imageView)
        imageView.snp.makeConstraints { $0.edges.equalTo(scrollView.frameLayoutGuide) }

        let close = UIButton(type: .system)
        var closeConfiguration = UIButton.Configuration.filled()
        closeConfiguration.image = UIImage(systemName: "xmark")
        closeConfiguration.baseForegroundColor = .white
        closeConfiguration.baseBackgroundColor = UIColor.black.withAlphaComponent(0.55)
        closeConfiguration.cornerStyle = .capsule
        close.configuration = closeConfiguration
        close.accessibilityLabel = "关闭\(documentTitle)大图"
        close.addAction(UIAction { [weak self] _ in self?.dismiss(animated: true) }, for: .touchUpInside)
        view.addSubview(close)
        close.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            make.trailing.equalToSuperview().inset(18)
            make.size.equalTo(44)
        }

        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        scrollView.addGestureRecognizer(doubleTap)
    }

    override var prefersStatusBarHidden: Bool { true }

    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        imageView
    }

    @objc private func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
        if scrollView.zoomScale > scrollView.minimumZoomScale {
            scrollView.setZoomScale(scrollView.minimumZoomScale, animated: true)
            return
        }
        let point = gesture.location(in: imageView)
        let targetScale = min(2.5, scrollView.maximumZoomScale)
        let width = scrollView.bounds.width / targetScale
        let height = scrollView.bounds.height / targetScale
        scrollView.zoom(to: CGRect(x: point.x - width / 2, y: point.y - height / 2, width: width, height: height), animated: true)
    }
}

final class AddVehicleDocumentViewController: VehicleSheetViewController, PHPickerViewControllerDelegate {
    var onSave: ((String, UIImage) -> Void)?
    private let nameField = UITextField()
    private let uploadCard = UIView()
    private let photoButton = UIButton(type: .system)
    private let preview = UIImageView()
    private var selectedImage: UIImage?

    init() {
        super.init(title: "添加证件", subtitle: "填写信息并上传证件图片")
        buildContent()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func buildContent() {
        nameField.placeholder = "证件名称，例如：车辆登记证"
        nameField.font = .onward(13)
        nameField.backgroundColor = AppColor.surface
        nameField.layer.cornerRadius = 16
        nameField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 1))
        nameField.leftViewMode = .always
        nameField.clearButtonMode = .whileEditing
        nameField.accessibilityLabel = "证件名称"
        nameField.snp.makeConstraints { $0.height.equalTo(54) }
        stack.addArrangedSubview(nameField)

        uploadCard.backgroundColor = AppColor.ice
        uploadCard.layer.cornerRadius = 20
        uploadCard.layer.cornerCurve = .continuous
        uploadCard.layer.borderWidth = 1
        uploadCard.layer.borderColor = UIColor(hex: 0xD8E8F8).cgColor
        uploadCard.clipsToBounds = true
        preview.contentMode = .scaleAspectFill
        preview.clipsToBounds = true
        preview.layer.cornerRadius = 16
        preview.layer.cornerCurve = .continuous
        preview.isHidden = true
        var configuration = UIButton.Configuration.plain()
        configuration.title = "选择证件图片"
        configuration.image = UIImage(systemName: "photo.badge.plus")
        configuration.imagePlacement = .top
        configuration.imagePadding = 10
        configuration.baseForegroundColor = AppColor.blue
        photoButton.configuration = configuration
        photoButton.layer.cornerRadius = 16
        photoButton.layer.cornerCurve = .continuous
        photoButton.clipsToBounds = true
        photoButton.accessibilityLabel = "上传证件图片"
        photoButton.addAction(UIAction { [weak self] _ in self?.choosePhoto() }, for: .touchUpInside)
        uploadCard.addSubview(preview)
        uploadCard.addSubview(photoButton)
        preview.snp.makeConstraints { $0.edges.equalToSuperview().inset(10) }
        photoButton.snp.makeConstraints { $0.edges.equalToSuperview() }
        uploadCard.snp.makeConstraints { $0.height.equalTo(360) }
        stack.addArrangedSubview(uploadCard)

        let save = primaryButton("加密保存", symbol: "lock.fill")
        save.addAction(UIAction { [weak self] _ in self?.saveDocument() }, for: .touchUpInside)
        stack.addArrangedSubview(save)
    }

    private func choosePhoto() {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.filter = .images
        configuration.selectionLimit = 1
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let provider = results.first?.itemProvider, provider.canLoadObject(ofClass: UIImage.self) else { return }
        provider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
            guard let image = object as? UIImage else { return }
            DispatchQueue.main.async {
                guard let self else { return }
                self.selectedImage = image
                self.preview.image = image
                self.preview.isHidden = false
                self.photoButton.snp.remakeConstraints { $0.edges.equalTo(self.uploadCard).inset(10) }
                self.photoButton.configuration?.title = "更换图片"
                self.photoButton.configuration?.imagePlacement = .leading
                self.photoButton.backgroundColor = UIColor.black.withAlphaComponent(0.25)
                self.photoButton.configuration?.baseForegroundColor = .white
            }
        }
    }

    private func saveDocument() {
        let name = nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !name.isEmpty, let selectedImage else {
            let alert = UIAlertController(title: "信息不完整", message: "请填写证件名称并选择一张证件图片。", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "知道了", style: .default))
            present(alert, animated: true)
            return
        }
        onSave?(name, selectedImage)
        dismiss(animated: true)
    }
}

final class TripChecklistViewController: VehicleSheetViewController {
    private let items = ["轮胎与胎压", "灯光与转向灯", "机油/冷却液", "刹车状态", "雨刷与玻璃水", "随车证件", "应急工具", "充电或燃油"]
    private var completed = Set<Int>()
    private let progressLabel = makeLabel("0 / 8 已完成", size: 13, weight: .bold, color: UIColor(hex: 0x315F88))
    private let progress = UIProgressView(progressViewStyle: .default)
    private let checklist = UIStackView()

    init() {
        super.init(title: "长途出发检查", subtitle: "出发前确认车辆状态")
        buildContent()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func buildContent() {
        let progressCard = UIView()
        progressCard.backgroundColor = AppColor.ice
        progressCard.layer.cornerRadius = 18
        progress.tintColor = AppColor.blue
        progress.trackTintColor = .white
        progressCard.addSubview(progressLabel)
        progressCard.addSubview(progress)
        progressLabel.snp.makeConstraints { make in make.leading.top.equalToSuperview().offset(16) }
        progress.snp.makeConstraints { make in make.leading.trailing.equalToSuperview().inset(16); make.top.equalTo(progressLabel.snp.bottom).offset(12); make.height.equalTo(7) }
        progressCard.snp.makeConstraints { $0.height.equalTo(76) }
        stack.addArrangedSubview(progressCard)
        checklist.axis = .vertical
        checklist.spacing = 8
        stack.addArrangedSubview(checklist)
        renderChecklist()
        let reset = primaryButton("重新检查", symbol: "arrow.counterclockwise")
        reset.addAction(UIAction { [weak self] _ in self?.completed.removeAll(); self?.renderChecklist() }, for: .touchUpInside)
        stack.addArrangedSubview(reset)
    }

    private func renderChecklist() {
        checklist.arrangedSubviews.forEach { $0.removeFromSuperview() }
        items.enumerated().forEach { index, text in
            var configuration = UIButton.Configuration.plain()
            configuration.title = text
            configuration.image = UIImage(systemName: completed.contains(index) ? "checkmark.circle.fill" : "circle")
            configuration.imagePadding = 10
            configuration.baseForegroundColor = completed.contains(index) ? AppColor.green : AppColor.ink
            configuration.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 14, bottom: 0, trailing: 14)
            let button = UIButton(configuration: configuration)
            button.contentHorizontalAlignment = .leading
            button.backgroundColor = completed.contains(index) ? UIColor(hex: 0xF1FAF7) : AppColor.surface
            button.layer.cornerRadius = 15
            button.accessibilityLabel = text
            button.accessibilityValue = completed.contains(index) ? "已完成" : "未完成"
            button.addAction(UIAction { [weak self] _ in
                guard let self else { return }
                if completed.contains(index) { completed.remove(index) } else { completed.insert(index) }
                renderChecklist()
            }, for: .touchUpInside)
            button.snp.makeConstraints { $0.height.equalTo(52) }
            checklist.addArrangedSubview(button)
        }
        progressLabel.text = "\(completed.count) / \(items.count) 已完成"
        progress.setProgress(Float(completed.count) / Float(items.count), animated: true)
    }
}

final class AccidentEvidenceViewController: VehicleSheetViewController, PHPickerViewControllerDelegate, UITextViewDelegate {
    private let items = ["确保现场安全并开启警示灯", "拍摄车辆全景与碰撞位置", "拍摄道路、标线和信号灯", "记录对方车辆及证件", "记录时间、地点和联系方式"]
    private var completed = Set<Int>()
    private var selectedPhotos: [UIImage] = []
    private let checklist = UIStackView()
    private let photoButton = UIButton(type: .system)
    private let photoPreviewScroll = UIScrollView()
    private let photoPreviewStack = UIStackView()
    private let notesView = UITextView()
    private let notesPlaceholder = UILabel()

    init() {
        super.init(title: "事故现场取证", subtitle: "按清单保存关键证据")
        buildContent()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func buildContent() {
        let warning = infoRow(symbol: "exclamationmark.triangle.fill", title: "如有人受伤，请优先报警求助", detail: "确保安全后再进行现场取证", tint: AppColor.orange)
        warning.backgroundColor = UIColor(hex: 0xFFF7ED)
        warning.layer.cornerRadius = 18
        stack.addArrangedSubview(warning)
        stack.addArrangedSubview(sectionTitle("现场清单"))
        checklist.axis = .vertical
        checklist.spacing = 8
        stack.addArrangedSubview(checklist)
        renderChecklist()
        updatePhotoButton()
        photoButton.addAction(UIAction { [weak self] _ in self?.selectPhotos() }, for: .touchUpInside)
        photoButton.snp.makeConstraints { $0.height.equalTo(50) }
        stack.addArrangedSubview(photoButton)

        photoPreviewScroll.showsHorizontalScrollIndicator = false
        photoPreviewScroll.isHidden = true
        photoPreviewStack.axis = .horizontal
        photoPreviewStack.spacing = 9
        photoPreviewScroll.addSubview(photoPreviewStack)
        photoPreviewStack.snp.makeConstraints { make in
            make.edges.equalTo(photoPreviewScroll.contentLayoutGuide)
            make.height.equalTo(photoPreviewScroll.frameLayoutGuide)
        }
        photoPreviewScroll.snp.makeConstraints { $0.height.equalTo(78) }
        stack.addArrangedSubview(photoPreviewScroll)

        notesView.font = .onward(13)
        notesView.text = ""
        notesView.textColor = AppColor.ink
        notesView.backgroundColor = AppColor.surface
        notesView.layer.cornerRadius = 16
        notesView.textContainerInset = UIEdgeInsets(top: 13, left: 12, bottom: 13, right: 12)
        notesView.accessibilityLabel = "现场备注"
        notesView.delegate = self
        notesPlaceholder.text = "现场备注（选填）"
        notesPlaceholder.font = .onward(13)
        notesPlaceholder.textColor = AppColor.muted
        notesPlaceholder.isUserInteractionEnabled = false
        notesView.addSubview(notesPlaceholder)
        notesPlaceholder.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(14)
            make.leading.equalToSuperview().offset(17)
        }
        notesView.snp.makeConstraints { $0.height.equalTo(110) }
        stack.addArrangedSubview(notesView)

        let save = primaryButton("保存取证记录", symbol: "square.and.arrow.down.fill")
        save.addAction(UIAction { [weak self] _ in self?.saveEvidence() }, for: .touchUpInside)
        stack.addArrangedSubview(save)
    }

    private func renderChecklist() {
        checklist.arrangedSubviews.forEach { $0.removeFromSuperview() }
        items.enumerated().forEach { index, text in
            var configuration = UIButton.Configuration.plain()
            configuration.title = text
            configuration.image = UIImage(systemName: completed.contains(index) ? "checkmark.square.fill" : "square")
            configuration.imagePadding = 9
            configuration.baseForegroundColor = completed.contains(index) ? AppColor.green : AppColor.ink
            configuration.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 13, bottom: 0, trailing: 13)
            let button = UIButton(configuration: configuration)
            button.contentHorizontalAlignment = .leading
            button.backgroundColor = AppColor.surface
            button.layer.cornerRadius = 14
            button.addAction(UIAction { [weak self] _ in
                guard let self else { return }
                if completed.contains(index) { completed.remove(index) } else { completed.insert(index) }
                renderChecklist()
            }, for: .touchUpInside)
            button.snp.makeConstraints { $0.height.equalTo(52) }
            checklist.addArrangedSubview(button)
        }
    }

    func textViewDidChange(_ textView: UITextView) {
        notesPlaceholder.isHidden = !textView.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func updatePhotoButton() {
        var configuration = UIButton.Configuration.filled()
        configuration.title = selectedPhotos.isEmpty ? "添加现场照片" : "已选择 \(selectedPhotos.count) 张照片"
        configuration.image = UIImage(systemName: "camera")
        configuration.imagePadding = 7
        configuration.baseBackgroundColor = AppColor.navy
        configuration.cornerStyle = .large
        photoButton.configuration = configuration
    }

    private func renderPhotoPreviews() {
        photoPreviewStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        selectedPhotos.enumerated().forEach { index, image in
            let imageView = UIImageView(image: image)
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true
            imageView.layer.cornerRadius = 13
            imageView.layer.borderWidth = 1
            imageView.layer.borderColor = AppColor.line.cgColor
            imageView.isAccessibilityElement = true
            imageView.accessibilityLabel = "现场照片 \(index + 1)"
            imageView.snp.makeConstraints { $0.size.equalTo(76) }
            photoPreviewStack.addArrangedSubview(imageView)
        }
        photoPreviewScroll.isHidden = selectedPhotos.isEmpty
        updatePhotoButton()
    }

    private func selectPhotos() {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.filter = .images
        configuration.selectionLimit = 0
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        results.forEach { result in
            let provider = result.itemProvider
            guard provider.canLoadObject(ofClass: UIImage.self) else { return }
            provider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
                guard let image = object as? UIImage else { return }
                DispatchQueue.main.async {
                    self?.selectedPhotos.append(image)
                    self?.renderPhotoPreviews()
                }
            }
        }
    }

    private func saveEvidence() {
        view.endEditing(true)
        guard !selectedPhotos.isEmpty else {
            let alert = UIAlertController(title: "请添加现场照片", message: "至少选择一张照片后再保存取证记录。", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "知道了", style: .default))
            present(alert, animated: true)
            return
        }

        let fileManager = FileManager.default
        guard let support = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return }
        let directory = support.appendingPathComponent("AccidentEvidence", isDirectory: true)
        do {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
            let photoPaths = try selectedPhotos.map { image -> String in
                guard let data = image.jpegData(compressionQuality: 0.78) else {
                    throw CocoaError(.fileWriteUnknown)
                }
                let url = directory.appendingPathComponent("\(UUID().uuidString).jpg")
                try data.write(to: url, options: .atomic)
                return url.path
            }
            let record: [String: Any] = [
                "createdAt": ISO8601DateFormatter().string(from: Date()),
                "notes": notesView.text.trimmingCharacters(in: .whitespacesAndNewlines),
                "completedItems": completed.sorted().map { items[$0] },
                "photoPaths": photoPaths
            ]
            var records = UserDefaults.standard.array(forKey: "accidentEvidence.records") as? [[String: Any]] ?? []
            records.append(record)
            UserDefaults.standard.set(records, forKey: "accidentEvidence.records")

            let alert = UIAlertController(title: "已保存", message: "照片、现场清单和备注已安全保存在本机。", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "完成", style: .default) { [weak self] _ in
                self?.dismiss(animated: true)
            })
            present(alert, animated: true)
        } catch {
            let alert = UIAlertController(title: "保存失败", message: "照片暂时无法写入本机，请稍后重试。", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "知道了", style: .default))
            present(alert, animated: true)
        }
    }
}

private struct AccidentEvidenceRecord {
    let createdAt: Date
    let notes: String
    let completedItems: [String]
    let photoPaths: [String]

    init?(dictionary: [String: Any]) {
        guard let dateString = dictionary["createdAt"] as? String,
              let date = ISO8601DateFormatter().date(from: dateString) else { return nil }
        createdAt = date
        notes = dictionary["notes"] as? String ?? ""
        completedItems = dictionary["completedItems"] as? [String] ?? []
        photoPaths = dictionary["photoPaths"] as? [String] ?? []
    }
}

final class AccidentEvidenceRecordsViewController: VehicleSheetViewController {
    private let recordsStack = UIStackView()
    private var records: [AccidentEvidenceRecord] = []

    init() {
        super.init(title: "取证记录", subtitle: "本机保存的事故现场记录")
        buildContent()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func buildContent() {
        let notice = infoRow(symbol: "lock.shield.fill", title: "记录仅保存在本机", detail: "包含照片、现场清单和备注", tint: AppColor.green)
        notice.backgroundColor = UIColor(hex: 0xF1FAF7)
        notice.layer.cornerRadius = 18
        stack.addArrangedSubview(notice)
        stack.addArrangedSubview(sectionTitle("历史记录"))
        recordsStack.axis = .vertical
        recordsStack.spacing = 10
        stack.addArrangedSubview(recordsStack)
        loadRecords()
    }

    private func loadRecords() {
        let stored = UserDefaults.standard.array(forKey: "accidentEvidence.records") as? [[String: Any]] ?? []
        records = Array(stored.compactMap(AccidentEvidenceRecord.init).reversed())
        renderRecords()
    }

    private func renderRecords() {
        recordsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        guard !records.isEmpty else {
            let empty = infoRow(symbol: "tray", title: "暂无取证记录", detail: "完成事故现场取证并保存后会显示在这里", tint: AppColor.muted)
            empty.backgroundColor = AppColor.surface
            empty.layer.cornerRadius = 18
            recordsStack.addArrangedSubview(empty)
            return
        }
        records.enumerated().forEach { index, record in
            let row = UIView()
            row.backgroundColor = AppColor.surface
            row.layer.cornerRadius = 17
            var configuration = UIButton.Configuration.plain()
            configuration.title = formattedDate(record.createdAt)
            configuration.subtitle = "\(record.photoPaths.count) 张照片 · 清单 \(record.completedItems.count)/5"
            configuration.image = UIImage(systemName: "doc.text.magnifyingglass")
            configuration.imagePadding = 12
            configuration.baseForegroundColor = AppColor.ink
            configuration.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14)
            let button = UIButton(configuration: configuration)
            button.contentHorizontalAlignment = .leading
            button.accessibilityLabel = "查看取证记录，\(formattedDate(record.createdAt))"
            button.addAction(UIAction { [weak self] _ in self?.showRecord(at: index) }, for: .touchUpInside)
            let remove = UIButton(type: .system)
            remove.setImage(UIImage(systemName: "trash"), for: .normal)
            remove.tintColor = UIColor(hex: 0xD65A5A)
            remove.accessibilityLabel = "删除取证记录，\(formattedDate(record.createdAt))"
            remove.addAction(UIAction { [weak self] _ in self?.confirmDelete(at: index) }, for: .touchUpInside)
            row.addSubview(button)
            row.addSubview(remove)
            button.snp.makeConstraints { make in
                make.leading.top.bottom.equalToSuperview()
                make.trailing.equalTo(remove.snp.leading).offset(-2)
            }
            remove.snp.makeConstraints { make in
                make.trailing.equalToSuperview().inset(12)
                make.centerY.equalToSuperview()
                make.size.equalTo(40)
            }
            row.snp.makeConstraints { $0.height.equalTo(72) }
            recordsStack.addArrangedSubview(row)
        }
    }

    private func confirmDelete(at index: Int) {
        guard records.indices.contains(index) else { return }
        let record = records[index]
        let alert = UIAlertController(title: "删除这条取证记录？", message: "关联的现场照片也会从本机删除，此操作无法恢复。", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            self?.deleteRecord(record)
        })
        present(alert, animated: true)
    }

    private func deleteRecord(_ record: AccidentEvidenceRecord) {
        record.photoPaths.forEach { try? FileManager.default.removeItem(atPath: $0) }
        let formatter = ISO8601DateFormatter()
        var stored = UserDefaults.standard.array(forKey: "accidentEvidence.records") as? [[String: Any]] ?? []
        stored.removeAll { dictionary in
            guard let value = dictionary["createdAt"] as? String,
                  let date = formatter.date(from: value) else { return false }
            return date == record.createdAt
        }
        UserDefaults.standard.set(stored, forKey: "accidentEvidence.records")
        records.removeAll { $0.createdAt == record.createdAt }
        renderRecords()
    }

    private func showRecord(at index: Int) {
        guard records.indices.contains(index) else { return }
        let controller = AccidentEvidenceRecordDetailViewController(record: records[index])
        controller.modalPresentationStyle = .pageSheet
        if let sheet = controller.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
        }
        present(controller, animated: true)
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日 HH:mm"
        return formatter.string(from: date)
    }
}

private final class AccidentEvidenceRecordDetailViewController: VehicleSheetViewController {
    private let record: AccidentEvidenceRecord

    init(record: AccidentEvidenceRecord) {
        self.record = record
        super.init(title: "取证详情", subtitle: "事故现场记录")
        buildContent()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func buildContent() {
        stack.addArrangedSubview(sectionTitle("现场照片 · \(record.photoPaths.count) 张"))
        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        let previews = UIStackView()
        previews.axis = .horizontal
        previews.spacing = 10
        scroll.addSubview(previews)
        previews.snp.makeConstraints { make in
            make.edges.equalTo(scroll.contentLayoutGuide)
            make.height.equalTo(scroll.frameLayoutGuide)
        }
        record.photoPaths.forEach { path in
            let imageView = UIImageView(image: UIImage(contentsOfFile: path))
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true
            imageView.layer.cornerRadius = 16
            imageView.backgroundColor = AppColor.surface
            imageView.snp.makeConstraints { make in
                make.width.equalTo(190)
                make.height.equalTo(150)
            }
            previews.addArrangedSubview(imageView)
        }
        scroll.snp.makeConstraints { $0.height.equalTo(150) }
        stack.addArrangedSubview(scroll)

        let cleanNotes = record.notes
            .replacingOccurrences(of: "现场备注：", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if !cleanNotes.isEmpty {
            stack.addArrangedSubview(sectionTitle("现场备注"))
            let notes = makeLabel(cleanNotes, size: 12, color: AppColor.ink, lines: 0)
            notes.backgroundColor = AppColor.surface
            notes.layer.cornerRadius = 16
            notes.clipsToBounds = true
            notes.snp.makeConstraints { $0.height.greaterThanOrEqualTo(80) }
            stack.addArrangedSubview(notes)
        }
    }
}
