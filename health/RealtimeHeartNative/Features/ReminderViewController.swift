import SnapKit
import UIKit

final class ReminderViewController: UITableViewController {
    private var items: [CalendarReminder] { HealthStore.shared.reminders }

    override func viewDidLoad() {
        super.viewDidLoad()
        makeTitle("健康提醒")
        tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.backgroundColor = AppColor.background
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "reminder")
        tableView.rowHeight = 72
        tableView.separatorStyle = .singleLine
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addReminder))
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }

    override func numberOfSections(in tableView: UITableView) -> Int { 1 }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String {
        "每日健康备忘录"
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        max(items.count, 1)
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard !items.isEmpty else {
            let cell = UITableViewCell(style: .default, reuseIdentifier: "empty")
            var content = UIListContentConfiguration.cell()
            content.text = "还没有健康备忘录"
            content.secondaryText = "点击右上角“+”添加测量或服药提醒"
            content.textProperties.color = .secondaryLabel
            content.secondaryTextProperties.color = .tertiaryLabel
            cell.contentConfiguration = content
            cell.selectionStyle = .none
            cell.backgroundColor = .clear
            return cell
        }

        let reminder = items[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "reminder", for: indexPath)
        let category = reminder.category
        var content = UIListContentConfiguration.subtitleCell()
        content.text = displayTitle(for: reminder)
        content.secondaryText = String(format: "每天 %02d:%02d · 本地通知", reminder.hour, reminder.minute)
        content.image = UIImage(systemName: category?.symbolName ?? "bell.fill")
        content.imageProperties.tintColor = color(for: category)
        content.imageProperties.reservedLayoutSize = CGSize(width: 28, height: 28)
        content.textProperties.font = .systemFont(ofSize: 16, weight: .semibold)
        content.secondaryTextProperties.color = .secondaryLabel
        cell.contentConfiguration = content
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        let toggle = UISwitch()
        toggle.isOn = reminder.isEnabled
        toggle.tag = indexPath.row
        toggle.addTarget(self, action: #selector(toggleReminder(_:)), for: .valueChanged)
        cell.accessoryView = toggle
        return cell
    }

    override func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat { 52 }

    @objc private func addReminder() {
        let sheet = ReminderEntryViewController()
        sheet.onSave = { [weak self] reminder in self?.saveAndSync(reminder) }
        sheet.modalPresentationStyle = .pageSheet
        if let presentation = sheet.sheetPresentationController {
            presentation.detents = [.medium(), .large()]
            presentation.prefersGrabberVisible = true
            presentation.preferredCornerRadius = 28
        }
        present(sheet, animated: true)
    }

    @objc private func toggleReminder(_ sender: UISwitch) {
        var records = HealthStore.shared.reminders
        guard records.indices.contains(sender.tag) else { return }
        records[sender.tag].isEnabled = sender.isOn
        saveAndSync(records[sender.tag])
    }

    override func tableView(_ tableView: UITableView,
                            commit editingStyle: UITableViewCell.EditingStyle,
                            forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete, !items.isEmpty else { return }
        let reminder = items[indexPath.row]
        CalendarReminderService.shared.deleteEvent(for: reminder)
        var records = HealthStore.shared.reminders
        records.removeAll { $0.id == reminder.id }
        HealthStore.shared.save(reminders: records)
        tableView.reloadData()
    }

    private func color(for category: HealthReminderCategory?) -> UIColor {
        switch category {
        case .heartRate: AppColor.primary
        case .bloodPressure: .systemRed
        case .bloodSugar: .systemOrange
        case .medication: .systemIndigo
        case nil: .systemBlue
        }
    }

    private func displayTitle(for reminder: CalendarReminder) -> String {
        guard reminder.category == .heartRate else { return reminder.title }
        return reminder.title.replacingOccurrences(of: HealthReminderCategory.heartRate.rawValue, with: HealthReminderCategory.heartRate.displayTitle)
    }

    private func saveAndSync(_ reminder: CalendarReminder) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            var toSave = reminder
            if reminder.isEnabled {
                let host = presentedViewController ?? self
                let granted = await HealthNotificationPermission.ensureAccess(from: host)
                if !granted {
                    toSave.isEnabled = false
                }
            }
            let scheduledReminder = await CalendarReminderService.shared.sync(toSave)
            var records = HealthStore.shared.reminders
            if let index = records.firstIndex(where: { $0.id == scheduledReminder.id }) {
                records[index] = scheduledReminder
            } else {
                records.append(scheduledReminder)
            }
            HealthStore.shared.save(reminders: records)
            tableView.reloadData()
        }
    }
}

private final class ReminderEntryViewController: UIViewController, UIGestureRecognizerDelegate, UITextFieldDelegate {
    var onSave: ((CalendarReminder) -> Void)?

    private let categoryControl = UISegmentedControl(items: ["脉率", "血压", "血糖", "服药"])
    private let noteField = UITextField()
    private let timePicker = UIDatePicker()
    private let previewLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        configureLayout()
        updatePreview()
        let dismissKeyboardTap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        dismissKeyboardTap.cancelsTouchesInView = false
        dismissKeyboardTap.delegate = self
        view.addGestureRecognizer(dismissKeyboardTap)
    }

    private func configureLayout() {
        let title = UILabel()
        title.text = "添加健康备忘录"
        title.font = .systemFont(ofSize: 23, weight: .bold)
        title.textColor = AppColor.text
        let subtitle = UILabel()
        subtitle.text = "到点后将以本地通知提醒你"
        subtitle.font = .systemFont(ofSize: 14)
        subtitle.textColor = .secondaryLabel
        let close = UIButton(type: .system)
        close.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        close.tintColor = .tertiaryLabel
        close.addTarget(self, action: #selector(closeSheet), for: .touchUpInside)

        categoryControl.selectedSegmentIndex = 0
        categoryControl.selectedSegmentTintColor = AppColor.primary
        categoryControl.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        categoryControl.addTarget(self, action: #selector(updatePreview), for: .valueChanged)

        let noteCard = UIView()
        noteCard.backgroundColor = AppColor.background.withAlphaComponent(0.68)
        noteCard.layer.cornerRadius = 16
        let noteTitle = UILabel()
        noteTitle.text = "备注（可选）"
        noteTitle.font = .systemFont(ofSize: 13)
        noteTitle.textColor = .secondaryLabel
        noteField.placeholder = "例如：饭后两小时测量"
        noteField.font = .systemFont(ofSize: 17, weight: .medium)
        noteField.returnKeyType = .done
        noteField.delegate = self
        noteField.inputAccessoryView = keyboardToolbar()
        noteCard.addSubview(noteTitle)
        noteCard.addSubview(noteField)
        noteTitle.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview().inset(13) }
        noteField.snp.makeConstraints { $0.top.equalTo(noteTitle.snp.bottom).offset(4); $0.leading.trailing.bottom.equalToSuperview().inset(13) }

        let timeCard = UIView()
        timeCard.backgroundColor = AppColor.background.withAlphaComponent(0.68)
        timeCard.layer.cornerRadius = 16
        let timeTitle = UILabel()
        timeTitle.text = "每日提醒时间"
        timeTitle.font = .systemFont(ofSize: 15, weight: .medium)
        timePicker.datePickerMode = .time
        timePicker.locale = Locale(identifier: "zh_CN")
        timePicker.preferredDatePickerStyle = .compact
        timePicker.addTarget(self, action: #selector(updatePreview), for: .valueChanged)
        timeCard.addSubview(timeTitle)
        timeCard.addSubview(timePicker)
        timeTitle.snp.makeConstraints { $0.leading.equalToSuperview().inset(15); $0.centerY.equalToSuperview() }
        timePicker.snp.makeConstraints { $0.trailing.equalToSuperview().inset(15); $0.centerY.equalToSuperview() }

        previewLabel.font = .systemFont(ofSize: 14, weight: .medium)
        previewLabel.textColor = AppColor.primary
        previewLabel.textAlignment = .center
        previewLabel.numberOfLines = 0
        let save = PrimaryButton(title: "保存并开启通知")
        save.addTarget(self, action: #selector(saveReminder), for: .touchUpInside)

        [title, subtitle, close, categoryControl, noteCard, timeCard, previewLabel, save].forEach(view.addSubview)
        title.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide).offset(18); $0.leading.equalToSuperview().inset(24) }
        subtitle.snp.makeConstraints { $0.top.equalTo(title.snp.bottom).offset(6); $0.leading.trailing.equalToSuperview().inset(24) }
        close.snp.makeConstraints { $0.trailing.equalToSuperview().inset(22); $0.centerY.equalTo(title); $0.width.height.equalTo(28) }
        categoryControl.snp.makeConstraints { $0.top.equalTo(subtitle.snp.bottom).offset(28); $0.leading.trailing.equalToSuperview().inset(24); $0.height.equalTo(38) }
        noteCard.snp.makeConstraints { $0.top.equalTo(categoryControl.snp.bottom).offset(16); $0.leading.trailing.equalToSuperview().inset(24); $0.height.equalTo(82) }
        timeCard.snp.makeConstraints { $0.top.equalTo(noteCard.snp.bottom).offset(12); $0.leading.trailing.equalToSuperview().inset(24); $0.height.equalTo(58) }
        previewLabel.snp.makeConstraints { $0.top.equalTo(timeCard.snp.bottom).offset(15); $0.leading.trailing.equalToSuperview().inset(24) }
        save.snp.makeConstraints { $0.leading.trailing.equalToSuperview().inset(24); $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(18); $0.height.equalTo(54) }
    }

    private func keyboardToolbar() -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let done = UIBarButtonItem(title: "完成", style: .done, target: self, action: #selector(dismissKeyboard))
        toolbar.items = [
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            done,
        ]
        return toolbar
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        dismissKeyboard()
        return true
    }

    @objc private func updatePreview() {
        let category = HealthReminderCategory.allCases[categoryControl.selectedSegmentIndex]
        let time = DateFormatter.localizedString(from: timePicker.date, dateStyle: .none, timeStyle: .short)
        previewLabel.text = "每天 \(time) 将提醒你\(category.displayTitle)"
    }

    @objc private func dismissKeyboard() { view.endEditing(true) }
    @objc private func closeSheet() { view.endEditing(true); dismiss(animated: true) }

    @objc private func saveReminder() {
        view.endEditing(true)
        let category = HealthReminderCategory.allCases[categoryControl.selectedSegmentIndex]
        let note = noteField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let title = note.isEmpty ? category.displayTitle : "\(category.displayTitle) · \(note)"
        let components = Calendar.current.dateComponents([.hour, .minute], from: timePicker.date)
        let reminder = CalendarReminder(
            id: UUID(),
            title: title,
            hour: components.hour ?? 9,
            minute: components.minute ?? 0,
            isEnabled: true,
            eventIdentifier: nil,
            calendarIdentifier: nil,
            category: category
        )
        onSave?(reminder)
        dismiss(animated: true)
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var touchedView: UIView? = touch.view
        while let currentView = touchedView {
            if currentView is UIControl || currentView is UITextField { return false }
            touchedView = currentView.superview
        }
        return true
    }
}
