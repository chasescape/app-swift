import UIKit
import SnapKit

final class OnwardTabBarController: UITabBarController, UITabBarControllerDelegate {
    private let customTabBar = UIView()
    private let glassView = UIVisualEffectView()
    private let selectionIndicator = UIView()
    private let addButton = UIButton(type: .system)
    private var navigationButtons: [Int: UIButton] = [:]
    private let settingsTransition = SidePanelTransitioningDelegate()

    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
        configureControllers()
        configureTabBar()
        configureAddButton()
        updateNavigationSelection(animated: false)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // Sheet transitions may reorder the tab controller's own views.
        // Keep the fully custom bar above page content after every layout.
        view.bringSubviewToFront(customTabBar)
        view.bringSubviewToFront(addButton)
    }

    private func configureControllers() {
        let home = HomeViewController()
        home.tabBarItem = UITabBarItem(title: "首页", image: UIImage(systemName: "house"), selectedImage: UIImage(systemName: "house.fill"))

        let records = RecordsViewController()
        records.tabBarItem = UITabBarItem(title: "记录", image: UIImage(systemName: "list.bullet"), selectedImage: UIImage(systemName: "list.bullet.rectangle.fill"))

        let placeholder = UIViewController()
        placeholder.tabBarItem = UITabBarItem(title: nil, image: nil, selectedImage: nil)
        placeholder.tabBarItem.isEnabled = false

        let stats = StatsViewController()
        stats.tabBarItem = UITabBarItem(title: "统计", image: UIImage(systemName: "chart.bar"), selectedImage: UIImage(systemName: "chart.bar.fill"))

        let vehicle = VehicleViewController()
        vehicle.tabBarItem = UITabBarItem(title: "车辆", image: UIImage(systemName: "car.side"), selectedImage: UIImage(systemName: "car.side.fill"))

        viewControllers = [home, records, placeholder, stats, vehicle]
    }

    private func configureTabBar() {
        tabBar.isHidden = true

        customTabBar.backgroundColor = .clear
        customTabBar.layer.cornerRadius = 24
        customTabBar.layer.cornerCurve = .continuous
        customTabBar.applyCardShadow(opacity: 0.15, radius: 20, y: 8)
        view.addSubview(customTabBar)
        customTabBar.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(15)
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(9)
            make.height.equalTo(66)
        }

        if #available(iOS 26.0, *) {
            let glass = UIGlassEffect(style: .regular)
            glass.tintColor = UIColor.white.withAlphaComponent(0.12)
            glass.isInteractive = true
            glassView.effect = glass
        } else {
            glassView.effect = UIBlurEffect(style: .systemUltraThinMaterialLight)
        }
        glassView.layer.cornerRadius = 24
        glassView.layer.cornerCurve = .continuous
        glassView.layer.masksToBounds = true
        glassView.layer.borderWidth = 0.7
        glassView.layer.borderColor = UIColor.white.withAlphaComponent(0.74).cgColor
        customTabBar.addSubview(glassView)
        glassView.snp.makeConstraints { $0.edges.equalToSuperview() }

        let navigationStack = UIStackView()
        navigationStack.axis = .horizontal
        navigationStack.distribution = .fillEqually
        navigationStack.alignment = .fill
        glassView.contentView.addSubview(navigationStack)

        selectionIndicator.backgroundColor = UIColor.white.withAlphaComponent(0.48)
        selectionIndicator.layer.cornerRadius = 18
        selectionIndicator.layer.cornerCurve = .continuous
        selectionIndicator.layer.borderWidth = 0.7
        selectionIndicator.layer.borderColor = UIColor.white.withAlphaComponent(0.72).cgColor
        selectionIndicator.isUserInteractionEnabled = false
        glassView.contentView.insertSubview(selectionIndicator, belowSubview: navigationStack)
        navigationStack.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 4, left: 6, bottom: 4, right: 6))
        }

        navigationStack.addArrangedSubview(makeNavigationButton(index: 0, title: "首页", symbol: "house", selectedSymbol: "house.fill"))
        navigationStack.addArrangedSubview(makeNavigationButton(index: 1, title: "记录", symbol: "list.bullet", selectedSymbol: "list.bullet.rectangle.fill"))

        let centerSpacer = UIView()
        centerSpacer.isUserInteractionEnabled = false
        navigationStack.addArrangedSubview(centerSpacer)

        navigationStack.addArrangedSubview(makeNavigationButton(index: 3, title: "统计", symbol: "chart.bar", selectedSymbol: "chart.bar.fill"))
        navigationStack.addArrangedSubview(makeNavigationButton(index: 4, title: "车辆", symbol: "car.side", selectedSymbol: "car.side.fill"))
    }

    private func makeNavigationButton(index: Int, title: String, symbol: String, selectedSymbol: String) -> UIButton {
        var configuration = UIButton.Configuration.plain()
        configuration.title = title
        configuration.image = UIImage(systemName: symbol)
        configuration.imagePlacement = .top
        configuration.imagePadding = 3
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 2, bottom: 3, trailing: 2)

        let button = UIButton(configuration: configuration)
        button.tag = index
        button.accessibilityLabel = title
        button.layer.cornerRadius = 18
        button.layer.cornerCurve = .continuous
        button.configurationUpdateHandler = { [weak self] button in
            guard let self else { return }
            var updated = button.configuration
            let selected = button.tag == self.selectedIndex
            updated?.image = UIImage(systemName: selected ? selectedSymbol : symbol)
            updated?.baseForegroundColor = selected ? AppColor.navy : UIColor(hex: 0x9DA5B1)
            var attributedTitle = AttributedString(title)
            attributedTitle.font = .onward(9, weight: selected ? .bold : .semibold)
            updated?.attributedTitle = attributedTitle
            button.configuration = updated
            button.backgroundColor = .clear
            button.layer.borderWidth = 0
        }
        button.addAction(UIAction { [weak self] _ in
            self?.selectTab(index)
        }, for: .touchUpInside)
        navigationButtons[index] = button
        return button
    }

    private func updateNavigationSelection(animated: Bool) {
        navigationButtons.values.forEach { $0.setNeedsUpdateConfiguration() }
        guard let selectedButton = navigationButtons[selectedIndex] else { return }
        glassView.contentView.layoutIfNeeded()
        selectionIndicator.snp.remakeConstraints { make in
            make.edges.equalTo(selectedButton)
        }
        let animations = {
            self.glassView.contentView.layoutIfNeeded()
        }
        if animated {
            UIView.animate(
                withDuration: 0.42,
                delay: 0,
                usingSpringWithDamping: 0.82,
                initialSpringVelocity: 0.35,
                options: [.curveEaseInOut, .beginFromCurrentState],
                animations: animations
            )
        } else {
            animations()
        }
    }

    func selectTab(_ index: Int) {
        guard viewControllers?.indices.contains(index) == true, index != 2 else { return }
        selectedIndex = index
        updateNavigationSelection(animated: true)
    }

    func showMessage(_ text: String) {
        showToast(text)
    }

    private func configureAddButton() {
        addButton.backgroundColor = AppColor.navy
        addButton.tintColor = .white
        addButton.setImage(UIImage(systemName: "plus", withConfiguration: UIImage.SymbolConfiguration(pointSize: 21, weight: .medium)), for: .normal)
        addButton.layer.cornerRadius = 27
        addButton.applyCardShadow(opacity: 0.24, radius: 12, y: 7)
        addButton.accessibilityLabel = "新增记录"
        addButton.addAction(UIAction { [weak self] _ in self?.animateAddButtonAndPresent() }, for: .touchUpInside)
        view.addSubview(addButton)
        addButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalTo(customTabBar.snp.top).offset(30)
            make.width.height.equalTo(54)
        }
    }

    private func animateAddButtonAndPresent() {
        guard presentedViewController == nil else { return }
        UIView.animate(
            withDuration: 0.24,
            delay: 0,
            usingSpringWithDamping: 0.72,
            initialSpringVelocity: 0.45,
            options: [.curveEaseOut]
        ) {
            self.addButton.transform = CGAffineTransform(rotationAngle: .pi / 4).scaledBy(x: 1.06, y: 1.06)
        } completion: { _ in
            let selectedType = (self.viewControllers?[1] as? RecordsViewController)?.preferredAddRecordType ?? .maintenance
            self.presentAddRecord(type: self.selectedIndex == 1 ? selectedType : .maintenance)
            UIView.animate(
                withDuration: 0.32,
                delay: 0.08,
                usingSpringWithDamping: 0.72,
                initialSpringVelocity: 0.35,
                options: [.curveEaseOut]
            ) {
                self.addButton.transform = .identity
            }
        }
    }

    func presentAddRecord(type: RecordType = .maintenance) {
        let controller = AddRecordViewController(initialType: type)
        controller.onSave = { [weak self] record in
            VehicleRecordStore.add(record)
            self?.selectTab(1)
            (self?.viewControllers?[1] as? RecordsViewController)?.reloadRecords()
            self?.showToast("\(record.type.title)记录已保存")
        }
        presentSheet(controller, medium: false)
    }

    func presentReminder() {
        let controller = ReminderViewController()
        controller.onRecord = { [weak self] in
            self?.dismiss(animated: true) {
                self?.presentAddRecord(type: .maintenance)
            }
        }
        controller.onSnooze = { [weak self] in self?.showToast("已延后 7 天提醒") }
        presentSheet(controller, medium: true)
    }

    func presentTodoList() {
        let controller = VehicleTodoListViewController()
        controller.onChanged = { [weak self] in
            self?.showToast("待办已更新")
        }
        controller.onAdd = { [weak self, weak controller] in
            controller?.dismiss(animated: true) {
                self?.presentAddTodo()
            }
        }
        controller.onEdit = { [weak self, weak controller] todo in
            controller?.dismiss(animated: true) {
                self?.presentEditTodo(todo)
            }
        }
        presentSheet(controller, medium: false)
    }

    func presentAddTodo() {
        let controller = AddVehicleTodoViewController()
        controller.onSave = { [weak self] todo in
            self?.showToast("已添加待办：\(todo.title)")
        }
        presentSheet(controller, medium: false)
    }

    private func presentEditTodo(_ todo: VehicleTodo) {
        let controller = AddVehicleTodoViewController(todo: todo)
        controller.onSave = { [weak self] updatedTodo in
            self?.showToast("已更新待办：\(updatedTodo.title)")
        }
        presentSheet(controller, medium: false)
    }

    func presentExport() {
        let controller = ExportReportViewController()
        controller.onExport = { [weak self] in self?.showToast("车况档案已生成") }
        presentSheet(controller, medium: false)
    }

    func presentSettings() {
        let controller = SettingsViewController()
        let navigationController = UINavigationController(rootViewController: controller)
        navigationController.navigationBar.prefersLargeTitles = false
        navigationController.modalPresentationStyle = .custom
        navigationController.transitioningDelegate = settingsTransition
        present(navigationController, animated: true)
    }

    func presentAddVehicle() {
        let controller = AddVehicleViewController()
        controller.onSave = { [weak self] vehicle in
            VehicleStore.add(vehicle)
            self?.showToast("已添加车辆：\(vehicle.name)")
        }
        presentSheet(controller, medium: false)
    }

    func presentVehicleHealth() {
        presentSheet(VehicleHealthViewController(), medium: false)
    }

    func presentVehicleDocuments() {
        presentSheet(VehicleDocumentsViewController(), medium: false)
    }

    func presentTripChecklist() {
        presentSheet(TripChecklistViewController(), medium: false)
    }

    func presentAccidentEvidence() {
        presentSheet(AccidentEvidenceViewController(), medium: false)
    }

    func presentAccidentEvidenceRecords() {
        presentSheet(AccidentEvidenceRecordsViewController(), medium: false)
    }

    private func presentSheet(_ controller: UIViewController, medium: Bool) {
        if let sheet = controller.sheetPresentationController {
            sheet.detents = medium ? [.medium()] : [.medium(), .large()]
            sheet.selectedDetentIdentifier = medium ? .medium : .large
            sheet.prefersGrabberVisible = true
            sheet.preferredCornerRadius = 24
        }
        present(controller, animated: true)
    }

    private func showToast(_ text: String) {
        let toast = UIView()
        toast.backgroundColor = UIColor(hex: 0x102A45)
        toast.layer.cornerRadius = 14
        toast.alpha = 0

        let image = UIImageView(image: UIImage(systemName: "checkmark.circle"))
        image.tintColor = .white
        let label = makeLabel(text, size: 12, weight: .semibold, color: .white)
        toast.addSubview(image)
        toast.addSubview(label)
        view.addSubview(toast)
        toast.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(customTabBar.snp.top).offset(-12)
            make.height.equalTo(44)
            make.width.greaterThanOrEqualTo(190)
        }
        image.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(18)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(17)
        }
        label.snp.makeConstraints { make in
            make.leading.equalTo(image.snp.trailing).offset(8)
            make.trailing.equalToSuperview().inset(18)
            make.centerY.equalToSuperview()
        }
        UIView.animate(withDuration: 0.2, animations: { toast.alpha = 1 }) { _ in
            UIView.animate(withDuration: 0.2, delay: 1.8, options: []) {
                toast.alpha = 0
            } completion: { _ in toast.removeFromSuperview() }
        }
    }
}
