import UIKit
import SnapKit

extension Notification.Name {
    static let vehicleTodoStoreDidChange = Notification.Name("vehicleTodoStoreDidChange")
}

enum VehicleTodoCategory: String, CaseIterable, Codable {
    case maintenance, inspection, insurance, charging, other

    var title: String {
        switch self {
        case .maintenance: return "保养"
        case .inspection: return "年检"
        case .insurance: return "保险"
        case .charging: return "充电"
        case .other: return "其他"
        }
    }

    var symbol: String {
        switch self {
        case .maintenance: return "gearshape"
        case .inspection: return "checkmark.seal"
        case .insurance: return "shield"
        case .charging: return "bolt"
        case .other: return "ellipsis"
        }
    }
}

struct VehicleTodo: Codable, Equatable {
    let id: UUID
    let vehicleName: String
    let title: String
    let category: VehicleTodoCategory
    let dueDate: Date
    let targetMileage: String
    let note: String
    let createdAt: Date
    var isCompleted: Bool
}

enum VehicleTodoStore {
    private static let key = "vehicle.todos"

    static var todos: [VehicleTodo] {
        guard let data = UserDefaults.standard.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([VehicleTodo].self, from: data)) ?? []
    }

    static func todos(for vehicleName: String) -> [VehicleTodo] {
        todos.filter { $0.vehicleName == vehicleName }.sorted {
            if $0.isCompleted != $1.isCompleted { return !$0.isCompleted }
            return $0.dueDate < $1.dueDate
        }
    }

    static func nextTodo(for vehicleName: String) -> VehicleTodo? {
        todos(for: vehicleName).first { !$0.isCompleted }
    }

    static func add(_ todo: VehicleTodo) {
        var updated = todos
        updated.append(todo)
        save(updated)
    }

    static func update(_ todo: VehicleTodo) {
        var updated = todos
        guard let index = updated.firstIndex(where: { $0.id == todo.id }) else { return }
        updated[index] = todo
        save(updated)
    }

    static func toggle(id: UUID) {
        var updated = todos
        guard let index = updated.firstIndex(where: { $0.id == id }) else { return }
        updated[index].isCompleted.toggle()
        save(updated)
    }

    static func delete(id: UUID) {
        save(todos.filter { $0.id != id })
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: key)
        NotificationCenter.default.post(name: .vehicleTodoStoreDidChange, object: nil)
    }

    private static func save(_ todos: [VehicleTodo]) {
        guard let data = try? JSONEncoder().encode(todos) else { return }
        UserDefaults.standard.set(data, forKey: key)
        NotificationCenter.default.post(name: .vehicleTodoStoreDidChange, object: nil)
    }
}

final class VehicleTodoListViewController: VehicleSheetViewController {
    var onAdd: (() -> Void)?
    var onEdit: ((VehicleTodo) -> Void)?
    var onChanged: (() -> Void)?

    init() {
        super.init(showsHeader: false)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(reloadTodos), name: .vehicleTodoStoreDidChange, object: nil)
        reloadTodos()
    }

    @objc private func reloadTodos() {
        stack.arrangedSubviews.forEach { view in
            stack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }

        let addButton = primaryButton("新增待办", symbol: "plus")
        addButton.accessibilityHint = "为当前车辆添加一项待办"
        addButton.addAction(UIAction { [weak self] _ in self?.onAdd?() }, for: .touchUpInside)
        stack.addArrangedSubview(addButton)
        addButton.snp.makeConstraints { $0.height.equalTo(50) }
        stack.setCustomSpacing(18, after: addButton)

        let todos = VehicleTodoStore.todos(for: VehicleStore.currentName)
        let pending = todos.filter { !$0.isCompleted }
        let completed = todos.filter(\.isCompleted)

        if pending.isEmpty && completed.isEmpty {
            stack.addArrangedSubview(emptyState())
            return
        }

        stack.addArrangedSubview(summaryCard(pending: pending, completed: completed))
        stack.setCustomSpacing(22, after: stack.arrangedSubviews.last!)

        if !pending.isEmpty {
            stack.addArrangedSubview(sectionTitle("待完成 · \(pending.count)"))
            stack.addArrangedSubview(todoGroup(pending))
            stack.setCustomSpacing(22, after: stack.arrangedSubviews.last!)
        }
        if !completed.isEmpty {
            stack.addArrangedSubview(sectionTitle("已完成 · \(completed.count)"))
            stack.addArrangedSubview(todoGroup(completed))
        }
    }

    private func emptyState() -> UIView {
        let container = UIView()
        container.backgroundColor = UIColor(hex: 0xF4F7FB)
        container.layer.cornerRadius = 22
        let badge = IconBadgeView(symbol: "checklist", tint: UIColor(hex: 0x315F88), background: .white, size: 54)
        let title = makeLabel("还没有车辆待办", size: 16, weight: .bold)
        let detail = makeLabel("添加保养、年检或保险提醒\n重要事项就不会错过", size: 11, color: AppColor.muted, lines: 0)
        detail.textAlignment = .center
        container.addSubview(badge)
        container.addSubview(title)
        container.addSubview(detail)
        badge.snp.makeConstraints { make in make.top.equalToSuperview().offset(28); make.centerX.equalToSuperview() }
        title.snp.makeConstraints { make in make.top.equalTo(badge.snp.bottom).offset(14); make.centerX.equalToSuperview() }
        detail.snp.makeConstraints { make in make.top.equalTo(title.snp.bottom).offset(7); make.centerX.equalToSuperview(); make.bottom.equalToSuperview().inset(28) }
        return container
    }

    private func summaryCard(pending: [VehicleTodo], completed: [VehicleTodo]) -> UIView {
        let overdue = pending.filter { $0.dueDate.isVehicleTodoOverdue }.count
        let card = UIView()
        card.backgroundColor = UIColor(hex: 0xF4F7FB)
        card.layer.cornerRadius = 18

        let pendingValue = makeLabel("\(pending.count)", size: 22, weight: .bold)
        let pendingTitle = makeLabel("待完成", size: 9, weight: .semibold, color: AppColor.muted)
        let completedValue = makeLabel("\(completed.count)", size: 22, weight: .bold, color: AppColor.green)
        let completedTitle = makeLabel("已完成", size: 9, weight: .semibold, color: AppColor.muted)
        let overdueValue = makeLabel("\(overdue)", size: 22, weight: .bold, color: overdue > 0 ? UIColor(hex: 0xC45D48) : AppColor.muted)
        let overdueTitle = makeLabel("已逾期", size: 9, weight: .semibold, color: AppColor.muted)

        let values = [(pendingValue, pendingTitle), (completedValue, completedTitle), (overdueValue, overdueTitle)]
        let stats = UIStackView()
        stats.axis = .horizontal
        stats.distribution = .fillEqually
        values.forEach { value, title in
            let item = UIStackView(arrangedSubviews: [value, title])
            item.axis = .vertical
            item.alignment = .center
            item.spacing = 3
            stats.addArrangedSubview(item)
        }
        card.addSubview(stats)
        stats.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 14, left: 8, bottom: 14, right: 8)) }
        return card
    }

    private func todoGroup(_ todos: [VehicleTodo]) -> UIView {
        let group = UIStackView()
        group.axis = .vertical
        group.spacing = 10
        todos.forEach { todo in
            group.addArrangedSubview(todoRow(todo))
        }
        return group
    }

    private func todoRow(_ todo: VehicleTodo) -> UIView {
        let row = UIView()
        row.backgroundColor = .white
        row.layer.cornerRadius = 18
        row.layer.borderWidth = 1
        row.layer.borderColor = AppColor.line.cgColor
        row.applyCardShadow(opacity: 0.035, radius: 10, y: 4)

        var checkConfiguration = UIButton.Configuration.plain()
        checkConfiguration.image = UIImage(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
        checkConfiguration.baseForegroundColor = todo.isCompleted ? AppColor.green : UIColor(hex: 0x9AA7B6)
        checkConfiguration.contentInsets = .zero
        let check = UIButton(configuration: checkConfiguration)
        check.accessibilityLabel = todo.isCompleted ? "恢复待办：\(todo.title)" : "完成待办：\(todo.title)"
        check.addAction(UIAction { [weak self] _ in
            VehicleTodoStore.toggle(id: todo.id)
            self?.onChanged?()
        }, for: .touchUpInside)

        let icon = IconBadgeView(symbol: todo.category.symbol, tint: todo.isCompleted ? AppColor.muted : UIColor(hex: 0x315F88), background: todo.isCompleted ? UIColor(hex: 0xEEF1F4) : AppColor.ice, size: 40)
        let title = makeLabel(todo.title, size: 13, weight: .bold, color: todo.isCompleted ? AppColor.muted : AppColor.ink)
        title.lineBreakMode = .byTruncatingTail
        if todo.isCompleted {
            title.attributedText = NSAttributedString(string: todo.title, attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue, .foregroundColor: AppColor.muted])
        }
        let meta = makeLabel(todoMeta(todo), size: 9, weight: .semibold, color: todo.isCompleted ? AppColor.muted : todoStatusColor(todo))
        let note = makeLabel(todo.note, size: 9, color: AppColor.muted)
        meta.lineBreakMode = .byTruncatingTail
        note.lineBreakMode = .byTruncatingTail
        note.isHidden = todo.note.isEmpty

        var moreConfiguration = UIButton.Configuration.plain()
        moreConfiguration.image = UIImage(systemName: "ellipsis")
        moreConfiguration.baseForegroundColor = AppColor.muted
        moreConfiguration.contentInsets = .zero
        let more = UIButton(configuration: moreConfiguration)
        more.accessibilityLabel = "\(todo.title)更多操作"
        more.menu = UIMenu(children: [
            UIAction(title: todo.isCompleted ? "标记为待完成" : "标记为已完成", image: UIImage(systemName: todo.isCompleted ? "arrow.uturn.backward.circle" : "checkmark.circle")) { [weak self] _ in
                VehicleTodoStore.toggle(id: todo.id)
                self?.onChanged?()
            },
            UIAction(title: "编辑", image: UIImage(systemName: "pencil")) { [weak self] _ in
                self?.onEdit?(todo)
            },
            UIAction(title: "删除", image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] _ in self?.confirmDelete(todo) }
        ])
        more.showsMenuAsPrimaryAction = true

        row.addSubview(check)
        row.addSubview(icon)
        row.addSubview(title)
        row.addSubview(meta)
        row.addSubview(note)
        row.addSubview(more)
        check.snp.makeConstraints { make in make.leading.equalToSuperview().offset(10); make.centerY.equalToSuperview(); make.width.height.equalTo(34) }
        icon.snp.makeConstraints { make in make.leading.equalTo(check.snp.trailing).offset(4); make.centerY.equalToSuperview() }
        title.snp.makeConstraints { make in make.leading.equalTo(icon.snp.trailing).offset(11); make.top.equalToSuperview().offset(14); make.trailing.lessThanOrEqualTo(more.snp.leading).offset(-7) }
        meta.snp.makeConstraints { make in make.leading.equalTo(title); make.top.equalTo(title.snp.bottom).offset(5); make.trailing.lessThanOrEqualTo(more.snp.leading).offset(-7) }
        note.snp.makeConstraints { make in make.leading.equalTo(title); make.top.equalTo(meta.snp.bottom).offset(4); make.trailing.lessThanOrEqualTo(more.snp.leading).offset(-7) }
        more.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(10); make.centerY.equalToSuperview(); make.width.height.equalTo(34) }
        row.snp.makeConstraints { $0.height.equalTo(todo.note.isEmpty ? 78 : 94) }
        return row
    }

    private func todoMeta(_ todo: VehicleTodo) -> String {
        var values = [todo.category.title, todo.dueDate.vehicleTodoDateText, todo.dueDate.vehicleTodoRelativeText]
        if !todo.targetMileage.isEmpty { values.append("\(todo.targetMileage) km") }
        return values.joined(separator: " · ")
    }

    private func todoStatusColor(_ todo: VehicleTodo) -> UIColor {
        todo.dueDate.isVehicleTodoOverdue ? UIColor(hex: 0xC45D48) : AppColor.muted
    }

    private func confirmDelete(_ todo: VehicleTodo) {
        let alert = UIAlertController(title: "删除待办？", message: "“\(todo.title)”删除后无法恢复。", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            VehicleTodoStore.delete(id: todo.id)
            self?.onChanged?()
        })
        present(alert, animated: true)
    }

}

final class AddVehicleTodoViewController: VehicleSheetViewController, UITextFieldDelegate {
    var onSave: ((VehicleTodo) -> Void)?
    private let titleField = UITextField()
    private let mileageField = UITextField()
    private let noteField = UITextField()
    private let dueDatePicker = UIDatePicker()
    private let categoryStack = UIStackView()
    private var categoryButtons: [VehicleTodoCategory: UIButton] = [:]
    private var selectedCategory: VehicleTodoCategory = .maintenance
    private let editingTodo: VehicleTodo?

    init(todo: VehicleTodo? = nil) {
        editingTodo = todo
        selectedCategory = todo?.category ?? .maintenance
        super.init(showsHeader: false)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        buildForm()
        populateEditingTodo()
        updateCategorySelection()
        if editingTodo == nil {
            DispatchQueue.main.async { [weak self] in self?.titleField.becomeFirstResponder() }
        }
    }

    private func buildForm() {
        let form = UIStackView()
        form.axis = .vertical
        form.spacing = 18
        form.backgroundColor = UIColor(hex: 0xF7F9FC)
        form.layer.cornerRadius = 22
        form.isLayoutMarginsRelativeArrangement = true
        form.layoutMargins = UIEdgeInsets(top: 20, left: 16, bottom: 20, right: 16)
        form.addArrangedSubview(fieldGroup(title: "待办事项", field: titleField, placeholder: "例如：更换空调滤芯"))

        let categoryTitle = makeLabel("类型", size: 11, weight: .semibold, color: UIColor(hex: 0x687586))
        categoryStack.axis = .vertical
        categoryStack.spacing = 8
        let categoryContainer = UIStackView(arrangedSubviews: [categoryTitle, categoryStack])
        categoryContainer.axis = .vertical
        categoryContainer.spacing = 9
        let categories = VehicleTodoCategory.allCases
        let rows = [Array(categories.prefix(3)), Array(categories.dropFirst(3))]
        rows.forEach { rowCategories in
            let row = UIStackView()
            row.axis = .horizontal
            row.distribution = .fillEqually
            row.spacing = 8
            rowCategories.forEach { category in
                var configuration = UIButton.Configuration.plain()
                configuration.title = category.title
                configuration.image = UIImage(systemName: category.symbol)
                configuration.imagePadding = 5
                configuration.baseForegroundColor = AppColor.muted
                configuration.background.cornerRadius = 14
                configuration.contentInsets = NSDirectionalEdgeInsets(top: 11, leading: 6, bottom: 11, trailing: 6)
                let button = UIButton(configuration: configuration)
                button.addAction(UIAction { [weak self] _ in
                    self?.selectedCategory = category
                    self?.updateCategorySelection()
                }, for: .touchUpInside)
                categoryButtons[category] = button
                row.addArrangedSubview(button)
            }
            if rowCategories.count < 3 {
                (0..<(3 - rowCategories.count)).forEach { _ in
                    let spacer = UIView()
                    row.addArrangedSubview(spacer)
                }
            }
            categoryStack.addArrangedSubview(row)
        }
        form.addArrangedSubview(categoryContainer)

        let dateTitle = makeLabel("到期日期", size: 11, weight: .semibold, color: UIColor(hex: 0x687586))
        dueDatePicker.datePickerMode = .date
        dueDatePicker.preferredDatePickerStyle = .compact
        dueDatePicker.minimumDate = Calendar.current.startOfDay(for: Date())
        dueDatePicker.date = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
        let dateRow = UIView()
        dateRow.backgroundColor = .white
        dateRow.layer.cornerRadius = 15
        dateRow.addSubview(dateTitle)
        dateRow.addSubview(dueDatePicker)
        dateTitle.snp.makeConstraints { make in make.leading.equalToSuperview().offset(14); make.centerY.equalToSuperview() }
        dueDatePicker.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(10); make.centerY.equalToSuperview() }
        dateRow.snp.makeConstraints { $0.height.equalTo(54) }
        form.addArrangedSubview(dateRow)

        mileageField.keyboardType = .numberPad
        mileageField.delegate = self
        form.addArrangedSubview(fieldGroup(title: "目标里程（选填）", field: mileageField, placeholder: "例如：20000"))
        form.addArrangedSubview(fieldGroup(title: "备注（选填）", field: noteField, placeholder: "服务商、所需材料等"))
        stack.addArrangedSubview(form)
        stack.setCustomSpacing(18, after: form)

        let saveButton = primaryButton(editingTodo == nil ? "保存待办" : "保存修改", symbol: "checkmark")
        saveButton.accessibilityHint = "保存后显示在首页车辆待办卡片"
        saveButton.addAction(UIAction { [weak self] _ in self?.saveTodo() }, for: .touchUpInside)
        stack.addArrangedSubview(saveButton)
        saveButton.snp.makeConstraints { $0.height.equalTo(54) }
    }

    private func fieldGroup(title: String, field: UITextField, placeholder: String) -> UIView {
        let label = makeLabel(title, size: 11, weight: .semibold, color: UIColor(hex: 0x687586))
        field.placeholder = placeholder
        field.font = .onward(14)
        field.textColor = AppColor.ink
        field.backgroundColor = .white
        field.layer.cornerRadius = 15
        field.clearButtonMode = .whileEditing
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 1))
        field.leftViewMode = .always
        field.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 1))
        field.rightViewMode = .always
        let group = UIStackView(arrangedSubviews: [label, field])
        group.axis = .vertical
        group.spacing = 9
        field.snp.makeConstraints { $0.height.equalTo(50) }
        return group
    }

    private func updateCategorySelection() {
        categoryButtons.forEach { category, button in
            var configuration = button.configuration
            let selected = category == selectedCategory
            configuration?.baseForegroundColor = selected ? .white : AppColor.muted
            configuration?.background.backgroundColor = selected ? AppColor.navy : .white
            var title = AttributedString(category.title)
            title.font = .onward(11, weight: selected ? .bold : .semibold)
            configuration?.attributedTitle = title
            button.configuration = configuration
        }
    }

    private func populateEditingTodo() {
        guard let todo = editingTodo else { return }
        titleField.text = todo.title
        mileageField.text = todo.targetMileage
        noteField.text = todo.note
        dueDatePicker.minimumDate = nil
        dueDatePicker.date = todo.dueDate
    }

    private func saveTodo() {
        let title = titleField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !title.isEmpty else {
            let alert = UIAlertController(title: "请填写待办事项", message: "输入要提醒的车辆事项后才能保存。", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "好", style: .default) { [weak self] _ in self?.titleField.becomeFirstResponder() })
            present(alert, animated: true)
            return
        }
        let todo = VehicleTodo(
            id: editingTodo?.id ?? UUID(),
            vehicleName: editingTodo?.vehicleName ?? VehicleStore.currentName,
            title: title,
            category: selectedCategory,
            dueDate: Calendar.current.startOfDay(for: dueDatePicker.date),
            targetMileage: mileageField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            note: noteField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            createdAt: editingTodo?.createdAt ?? Date(),
            isCompleted: editingTodo?.isCompleted ?? false
        )
        if editingTodo == nil {
            VehicleTodoStore.add(todo)
        } else {
            VehicleTodoStore.update(todo)
        }
        dismiss(animated: true) { [weak self] in self?.onSave?(todo) }
    }

    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        string.allSatisfy(\.isNumber)
    }
}

extension Date {
    var isVehicleTodoOverdue: Bool {
        Calendar.current.startOfDay(for: self) < Calendar.current.startOfDay(for: Date())
    }

    var vehicleTodoDateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日"
        return formatter.string(from: self)
    }

    var vehicleTodoRelativeText: String {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let target = calendar.startOfDay(for: self)
        let days = calendar.dateComponents([.day], from: today, to: target).day ?? 0
        switch days {
        case ..<0: return "已逾期 \(-days) 天"
        case 0: return "今天到期"
        case 1: return "明天到期"
        default: return "\(days) 天后"
        }
    }
}
