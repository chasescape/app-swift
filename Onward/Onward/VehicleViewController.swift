import UIKit
import SnapKit

final class VehicleViewController: BaseScrollViewController, UIScrollViewDelegate {
    private let vehicleTitleLabel = makeLabel("", size: 29, weight: .bold)
    private let vehicleSelector = UIButton(type: .system)
    private weak var heroImageView: UIImageView?
    private weak var heroShineView: UIView?
    private weak var mileageValueLabel: UILabel?
    private var entranceViews: [UIView] = []
    private var healthCardViews: [UIView] = []
    private var toolButtonViews: [UIView] = []
    private var didAnimateEntrance = false
    private var mileageDisplayLink: CADisplayLink?
    private var mileageAnimationStart: CFTimeInterval = 0
    private var mileageTarget = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        scrollView.delegate = self
        NotificationCenter.default.addObserver(self, selector: #selector(vehicleStoreDidChange), name: .vehicleStoreDidChange, object: nil)
        renderContent()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        animateEntranceIfNeeded()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        mileageDisplayLink?.invalidate()
        mileageDisplayLink = nil
    }

    private func renderContent() {
        contentStack.arrangedSubviews.forEach {
            contentStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        healthCardViews.removeAll()
        toolButtonViews.removeAll()
        let headerView = header()
        let heroCard = vehicleCard()
        let healthHeader = SectionHeaderView(title: "车辆健康", action: "查看详情") { [weak self] in
            (self?.tabBarController as? OnwardTabBarController)?.presentVehicleHealth()
        }
        let healthCards = healthGrid()
        let toolsHeader = SectionHeaderView(title: "常用工具")
        let tools = toolsGrid()
        let export = exportCard()
        [headerView, heroCard, healthHeader, healthCards, toolsHeader, tools, export].forEach {
            contentStack.addArrangedSubview($0)
        }
        entranceViews = [headerView, heroCard, healthHeader, healthCards, toolsHeader, tools, export]
        if !didAnimateEntrance {
            prepareEntranceViews()
        }
        updateVehicleHeader()
    }

    private func header() -> UIView {
        let container = UIView()
        let eyebrow = makeLabel("我的车辆", size: 11, weight: .semibold, color: AppColor.muted)
        vehicleSelector.setImage(UIImage(systemName: "chevron.down"), for: .normal)
        vehicleSelector.tintColor = AppColor.ink
        vehicleSelector.accessibilityLabel = "车辆菜单"
        vehicleSelector.showsMenuAsPrimaryAction = true
        let settings = makeCircleButton(symbol: "gearshape", accessibilityLabel: "设置")
        settings.addAction(UIAction { [weak self] _ in
            (self?.tabBarController as? OnwardTabBarController)?.presentSettings()
        }, for: .touchUpInside)
        container.addSubview(eyebrow)
        container.addSubview(vehicleTitleLabel)
        container.addSubview(vehicleSelector)
        container.addSubview(settings)
        eyebrow.snp.makeConstraints { make in make.leading.top.equalToSuperview() }
        vehicleTitleLabel.snp.makeConstraints { make in make.leading.equalToSuperview(); make.top.equalTo(eyebrow.snp.bottom).offset(4) }
        vehicleSelector.snp.makeConstraints { make in make.leading.equalTo(vehicleTitleLabel.snp.trailing).offset(3); make.centerY.equalTo(vehicleTitleLabel) }
        settings.snp.makeConstraints { make in make.trailing.centerY.equalToSuperview() }
        container.snp.makeConstraints { $0.height.equalTo(62) }
        return container
    }

    @objc private func vehicleStoreDidChange() {
        guard didAnimateEntrance else {
            renderContent()
            return
        }
        UIView.animate(withDuration: 0.2, animations: {
            self.contentStack.alpha = 0
            self.contentStack.transform = CGAffineTransform(translationX: -22, y: 0)
        }) { _ in
            self.renderContent()
            self.contentStack.transform = CGAffineTransform(translationX: 22, y: 0)
            UIView.animate(
                withDuration: 0.42,
                delay: 0,
                usingSpringWithDamping: 0.86,
                initialSpringVelocity: 0.25,
                options: [.curveEaseOut]
            ) {
                self.contentStack.alpha = 1
                self.contentStack.transform = .identity
            } completion: { _ in
                self.startMileageAnimation()
                self.runHeroShine()
            }
        }
    }

    private func updateVehicleHeader() {
        let current = VehicleStore.currentName
        vehicleTitleLabel.text = current
        vehicleSelector.accessibilityLabel = "车辆菜单，当前\(current)"
        var actions = VehicleStore.names.map { name in
            UIAction(
                title: name == current ? "\(name) · 当前车辆" : name,
                image: UIImage(systemName: name == current ? "car.side.fill" : "car.side"),
                state: name == current ? .on : .off
            ) { _ in VehicleStore.select(name) }
        }
        actions.append(UIAction(title: "添加车辆", image: UIImage(systemName: "plus.circle")) { [weak self] _ in
            (self?.tabBarController as? OnwardTabBarController)?.presentAddVehicle()
        })
        vehicleSelector.menu = UIMenu(title: "我的车辆", children: actions)
    }

    private func vehicleCard() -> UIView {
        let card = GradientView(colors: [UIColor(hex: 0xF8FAFC), UIColor(hex: 0xE8F2FF)])
        card.layer.cornerRadius = 26
        card.layer.borderWidth = 1
        card.layer.borderColor = AppColor.line.cgColor
        card.clipsToBounds = true
        let image = UIImageView(image: UIImage(named: "VehicleHero"))
        image.contentMode = .scaleAspectFill
        image.clipsToBounds = true
        image.transform = CGAffineTransform(scaleX: 1.04, y: 1.04)
        heroImageView = image
        let vehicle = VehicleStore.current
        let model = makeLabel(vehicle?.detailLine.isEmpty == false ? vehicle!.detailLine : "车辆档案", size: 10, weight: .semibold, color: AppColor.muted)
        let plate = InsetLabel()
        plate.text = vehicle?.plate.isEmpty == false ? vehicle?.plate : "--"
        plate.font = .onward(9, weight: .bold)
        plate.textColor = UIColor(hex: 0x43566C)
        plate.backgroundColor = UIColor.white.withAlphaComponent(0.88)
        plate.layer.cornerRadius = 11
        plate.clipsToBounds = true
        card.addSubview(image)
        let shine = GradientView(
            colors: [.clear, UIColor.white.withAlphaComponent(0.45), .clear],
            start: CGPoint(x: 0, y: 0.5),
            end: CGPoint(x: 1, y: 0.5)
        )
        shine.alpha = 0
        shine.isUserInteractionEnabled = false
        card.addSubview(shine)
        heroShineView = shine
        card.addSubview(model)
        card.addSubview(plate)
        image.snp.makeConstraints { make in make.top.leading.trailing.equalToSuperview(); make.height.equalTo(145) }
        shine.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(-80)
            make.centerY.equalTo(image)
            make.width.equalTo(64)
            make.height.equalTo(190)
        }
        model.snp.makeConstraints { make in make.leading.equalToSuperview().offset(17); make.top.equalTo(image.snp.bottom).offset(14) }
        plate.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(16); make.centerY.equalTo(model) }

        let metrics = UIStackView()
        metrics.axis = .horizontal
        metrics.distribution = .fillEqually
        let metricValues = [(vehicle?.mileage.isEmpty == false ? vehicle!.mileage : "--", "总里程 km"), ("--", "续航 km"), ("0%", "档案完整度")]
        metricValues.enumerated().forEach { index, item in
            let (value, label) = item
            let valueLabel = makeLabel(value, size: 17, weight: .bold)
            if index == 0 {
                mileageValueLabel = valueLabel
                mileageTarget = Int((vehicle?.mileage ?? "").filter(\.isNumber)) ?? 0
            }
            let textLabel = makeLabel(label, size: 8, color: AppColor.muted)
            let item = UIStackView(arrangedSubviews: [valueLabel, textLabel])
            item.axis = .vertical
            item.spacing = 4
            item.alignment = .center
            metrics.addArrangedSubview(item)
        }
        card.addSubview(metrics)
        metrics.snp.makeConstraints { make in make.top.equalTo(model.snp.bottom).offset(14); make.leading.trailing.equalToSuperview().inset(12); make.bottom.equalToSuperview().inset(17) }
        card.snp.makeConstraints { $0.height.equalTo(244) }
        return card
    }

    private func healthGrid() -> UIView {
        let grid = UIStackView()
        grid.axis = .horizontal
        grid.distribution = .fillEqually
        grid.spacing = 10
        let hasData = VehicleStore.currentHasSeedData
        let maintenance = healthCard(symbol: "gearshape", title: "保养", value: hasData ? "12 天" : "--", detail: hasData ? "距下次保养" : "暂无数据", tint: AppColor.blue, background: UIColor(hex: 0xE5F1FF))
        let tire = healthCard(symbol: "circle.dotted", title: "轮胎", value: hasData ? "良好" : "--", detail: hasData ? "已行驶 8,420 km" : "暂无数据", tint: AppColor.green, background: UIColor(hex: 0xE6F8F1))
        healthCardViews = [maintenance, tire]
        grid.addArrangedSubview(maintenance)
        grid.addArrangedSubview(tire)
        return grid
    }

    private func healthCard(symbol: String, title: String, value: String, detail: String, tint: UIColor, background: UIColor) -> UIView {
        let card = UIView()
        card.backgroundColor = .white
        card.layer.cornerRadius = 20
        card.applyCardShadow(opacity: 0.06, radius: 13, y: 6)
        let badge = IconBadgeView(symbol: symbol, tint: tint, background: background, size: 38)
        let titleLabel = makeLabel(title, size: 10, weight: .semibold, color: AppColor.muted)
        let valueLabel = makeLabel(value, size: 20, weight: .bold)
        let detailLabel = makeLabel(detail, size: 8, color: AppColor.muted)
        card.addSubview(badge)
        card.addSubview(titleLabel)
        card.addSubview(valueLabel)
        card.addSubview(detailLabel)
        badge.snp.makeConstraints { make in make.top.leading.equalToSuperview().offset(13) }
        titleLabel.snp.makeConstraints { make in make.leading.equalTo(badge.snp.trailing).offset(9); make.centerY.equalTo(badge) }
        valueLabel.snp.makeConstraints { make in make.leading.equalToSuperview().offset(14); make.top.equalTo(badge.snp.bottom).offset(13) }
        detailLabel.snp.makeConstraints { make in make.leading.equalTo(valueLabel); make.top.equalTo(valueLabel.snp.bottom).offset(4) }
        card.snp.makeConstraints { $0.height.equalTo(128) }
        return card
    }

    private func toolsGrid() -> UIView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 8
        [
            ("doc.text", "证件", "加密存放", 0),
            ("checklist", "长途检查", "出发前 8 项", 1),
            ("exclamationmark.triangle", "事故取证", "现场清单", 2),
            ("clock.arrow.circlepath", "取证记录", "已保存记录", 3)
        ].forEach { symbol, title, detail, index in
            let button = UIButton(type: .custom)
            button.backgroundColor = UIColor(hex: 0xF6F8FB)
            button.layer.cornerRadius = 18
            button.accessibilityLabel = title
            let badge = IconBadgeView(symbol: symbol, tint: UIColor(hex: 0x3D688F), background: .white, size: 36)
            let titleLabel = makeLabel(title, size: 10, weight: .bold)
            let detailLabel = makeLabel(detail, size: 7, color: AppColor.muted)
            [badge, titleLabel, detailLabel].forEach { $0.isUserInteractionEnabled = false }
            button.addSubview(badge)
            button.addSubview(titleLabel)
            button.addSubview(detailLabel)
            badge.snp.makeConstraints { make in make.top.equalToSuperview().offset(12); make.centerX.equalToSuperview() }
            titleLabel.snp.makeConstraints { make in make.top.equalTo(badge.snp.bottom).offset(7); make.centerX.equalToSuperview() }
            detailLabel.snp.makeConstraints { make in make.top.equalTo(titleLabel.snp.bottom).offset(3); make.centerX.equalToSuperview() }
            button.addAction(UIAction { [weak self] _ in
                guard let tabBar = self?.tabBarController as? OnwardTabBarController else { return }
                switch index {
                case 0: tabBar.presentVehicleDocuments()
                case 1: tabBar.presentTripChecklist()
                case 2: tabBar.presentAccidentEvidence()
                default: tabBar.presentAccidentEvidenceRecords()
                }
            }, for: .touchUpInside)
            addPressFeedback(to: button)
            toolButtonViews.append(button)
            stack.addArrangedSubview(button)
        }
        stack.snp.makeConstraints { $0.height.equalTo(98) }
        return stack
    }

    private func exportCard() -> UIButton {
        let button = UIButton(type: .custom)
        button.backgroundColor = AppColor.navy
        button.layer.cornerRadius = 22
        button.applyCardShadow(opacity: 0.16, radius: 15, y: 8)
        let badge = IconBadgeView(symbol: "doc.text", tint: .white, background: UIColor.white.withAlphaComponent(0.12), size: 44)
        let title = makeLabel("二手车出售？", size: 10, weight: .semibold, color: UIColor(hex: 0x9DB3C8))
        let subtitle = makeLabel("导出完整车况档案", size: 15, weight: .bold, color: .white)
        let arrow = IconBadgeView(symbol: "arrow.right", tint: AppColor.navy, background: .white, size: 36)
        [badge, title, subtitle, arrow].forEach { $0.isUserInteractionEnabled = false }
        button.addSubview(badge)
        button.addSubview(title)
        button.addSubview(subtitle)
        button.addSubview(arrow)
        badge.snp.makeConstraints { make in make.leading.equalToSuperview().offset(14); make.centerY.equalToSuperview() }
        title.snp.makeConstraints { make in make.leading.equalTo(badge.snp.trailing).offset(12); make.top.equalToSuperview().offset(18) }
        subtitle.snp.makeConstraints { make in make.leading.equalTo(title); make.top.equalTo(title.snp.bottom).offset(4) }
        arrow.snp.makeConstraints { make in make.trailing.equalToSuperview().inset(14); make.centerY.equalToSuperview() }
        button.addAction(UIAction { [weak self] _ in
            (self?.tabBarController as? OnwardTabBarController)?.presentExport()
        }, for: .touchUpInside)
        addPressFeedback(to: button)
        button.snp.makeConstraints { $0.height.equalTo(84) }
        return button
    }

    private func prepareEntranceViews() {
        entranceViews.enumerated().forEach { index, item in
            if index == 3 || index == 5 {
                item.alpha = 1
                item.transform = .identity
                return
            }
            item.alpha = 0
            if index == 0 {
                item.transform = CGAffineTransform(translationX: 0, y: -12)
            } else if index == 1 {
                item.transform = CGAffineTransform(translationX: 22, y: 0).scaledBy(x: 0.96, y: 0.96)
            } else {
                item.transform = CGAffineTransform(translationX: 0, y: 18).scaledBy(x: 0.97, y: 0.97)
            }
        }
        (healthCardViews + toolButtonViews).forEach { item in
            item.alpha = 0
            item.transform = CGAffineTransform(translationX: 0, y: 14).scaledBy(x: 0.96, y: 0.96)
        }
    }

    private func animateEntranceIfNeeded() {
        guard !didAnimateEntrance else { return }
        didAnimateEntrance = true
        entranceViews.enumerated().forEach { index, item in
            guard index != 3, index != 5 else { return }
            UIView.animate(
                withDuration: index == 1 ? 0.62 : 0.5,
                delay: Double(index) * 0.065,
                usingSpringWithDamping: 0.84,
                initialSpringVelocity: 0.25,
                options: [.curveEaseOut]
            ) {
                item.alpha = 1
                item.transform = .identity
            }
        }
        healthCardViews.enumerated().forEach { index, card in
            UIView.animate(
                withDuration: 0.48,
                delay: 0.28 + Double(index) * 0.08,
                usingSpringWithDamping: 0.76,
                initialSpringVelocity: 0.4,
                options: [.curveEaseOut]
            ) {
                card.alpha = 1
                card.transform = .identity
            }
        }
        toolButtonViews.enumerated().forEach { index, button in
            UIView.animate(
                withDuration: 0.44,
                delay: 0.43 + Double(index) * 0.05,
                usingSpringWithDamping: 0.74,
                initialSpringVelocity: 0.45,
                options: [.curveEaseOut]
            ) {
                button.alpha = 1
                button.transform = .identity
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) { [weak self] in
            self?.startMileageAnimation()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.48) { [weak self] in
            self?.runHeroShine()
        }
    }

    private func runHeroShine() {
        guard let shine = heroShineView, let card = shine.superview else { return }
        shine.alpha = 0
        shine.transform = .identity
        UIView.animate(withDuration: 0.16) { shine.alpha = 0.65 }
        UIView.animate(withDuration: 0.85, delay: 0.04, options: [.curveEaseInOut]) {
            shine.transform = CGAffineTransform(translationX: card.bounds.width + 150, y: 0)
        } completion: { _ in
            UIView.animate(withDuration: 0.16) { shine.alpha = 0 }
        }
    }

    private func startMileageAnimation() {
        mileageDisplayLink?.invalidate()
        guard mileageTarget > 0, let mileageValueLabel else { return }
        mileageValueLabel.text = "0"
        mileageAnimationStart = CACurrentMediaTime()
        let link = CADisplayLink(target: self, selector: #selector(updateMileageAnimation(_:)))
        mileageDisplayLink = link
        link.add(to: .main, forMode: .common)
    }

    @objc private func updateMileageAnimation(_ link: CADisplayLink) {
        let progress = min(1, (link.timestamp - mileageAnimationStart) / 0.78)
        let eased = 1 - pow(1 - progress, 3)
        let value = Int(Double(mileageTarget) * eased)
        mileageValueLabel?.text = value.formatted()
        if progress >= 1 {
            link.invalidate()
            mileageDisplayLink = nil
        }
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let movement = max(-7, min(10, scrollView.contentOffset.y * 0.055))
        heroImageView?.transform = CGAffineTransform(scaleX: 1.04, y: 1.04)
            .translatedBy(x: 0, y: movement)
    }

    private func addPressFeedback(to button: UIButton) {
        button.addAction(UIAction { [weak button] _ in
            UIView.animate(withDuration: 0.12) {
                button?.transform = CGAffineTransform(scaleX: 0.97, y: 0.97)
                button?.alpha = 0.88
            }
        }, for: .touchDown)
        let restore = UIAction { [weak button] _ in
            UIView.animate(
                withDuration: 0.3,
                delay: 0,
                usingSpringWithDamping: 0.68,
                initialSpringVelocity: 0.5,
                options: [.beginFromCurrentState]
            ) {
                button?.transform = .identity
                button?.alpha = 1
            }
        }
        button.addAction(restore, for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }
}
