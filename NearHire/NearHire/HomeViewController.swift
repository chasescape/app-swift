import UIKit
import SnapKit
import CoreLocation

final class HomeViewController: ThemedViewController, UISearchBarDelegate, CLLocationManagerDelegate {
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let grid = UIStackView()
    private let countLabel = UILabel.make("3 个岗位", size: 11, color: .secondaryLabel)
    private var query = ""
    private let cityButton = UIButton(type: .system)
    private let helloLabel = UILabel.make(size: 12)
    private let avatarButton = UIButton(type: .system)
    private let avatarInitials = UILabel.make(size: 14, weight: .bold, color: .nhBlack)
    private let heroCity = PillLabel(text: "")
    private let heroSubtitle = UILabel.make(size: 12, color: .nhBlack)
    private let locationManager = CLLocationManager()

    override func viewDidLoad() {
        super.viewDidLoad()
        buildUI()
        NotificationCenter.default.addObserver(self, selector: #selector(storeChanged), name: .storeDidChange, object: nil)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard isViewLoaded else { return }
        refreshProfile()
    }

    private func buildUI() {
        scrollView.alwaysBounceVertical = true
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.keyboardDismissMode = .interactive
        let dismissTap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        dismissTap.cancelsTouchesInView = false
        view.addGestureRecognizer(dismissTap)
        view.addSubview(scrollView); scrollView.addSubview(contentStack)
        scrollView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide)
            $0.leading.trailing.bottom.equalToSuperview()
        }
        contentStack.axis = .vertical; contentStack.spacing = 16
        contentStack.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 18, left: 18, bottom: 120, right: 18)); $0.width.equalToSuperview().offset(-36) }

        helloLabel.textColor = AppTheme.current.secondaryText
        cityButton.titleLabel?.font = .systemFont(ofSize: 25, weight: .bold)
        cityButton.setTitleColor(AppTheme.current.foreground, for: .normal)
        cityButton.contentHorizontalAlignment = .leading
        cityButton.addTarget(self, action: #selector(chooseCity), for: .touchUpInside)
        avatarButton.imageView?.contentMode = .scaleAspectFill
        avatarButton.contentHorizontalAlignment = .fill
        avatarButton.contentVerticalAlignment = .fill
        avatarButton.backgroundColor = .nhPurple; avatarButton.round(23)
        avatarButton.addTarget(self, action: #selector(openProfileEditor), for: .touchUpInside)
        avatarButton.accessibilityLabel = "编辑个人资料"
        avatarButton.snp.makeConstraints { $0.size.equalTo(46) }
        avatarInitials.textAlignment = .center
        avatarInitials.isUserInteractionEnabled = false
        avatarButton.addSubview(avatarInitials)
        avatarInitials.snp.makeConstraints { $0.edges.equalToSuperview() }
        let nameStack = UIStackView(arrangedSubviews: [helloLabel, cityButton]); nameStack.axis = .vertical; nameStack.alignment = .leading
        let top = UIStackView(arrangedSubviews: [nameStack, UIView(), avatarButton]); top.alignment = .center
        contentStack.addArrangedSubview(top)
        refreshProfile()

        let hero = makeHero(); contentStack.addArrangedSubview(hero)
        let search = UISearchBar(); search.placeholder = "搜索岗位、公司或技能"; search.searchBarStyle = .minimal; search.delegate = self
        search.backgroundColor = .clear
        search.searchTextField.backgroundColor = .white
        search.searchTextField.textColor = .nhBlack
        search.searchTextField.tintColor = .nhBlack
        search.searchTextField.leftView?.tintColor = UIColor.nhBlack.withAlphaComponent(0.55)
        search.searchTextField.attributedPlaceholder = NSAttributedString(
            string: "搜索岗位、公司或技能",
            attributes: [.foregroundColor: UIColor.nhBlack.withAlphaComponent(0.48)]
        )
        search.searchTextField.layer.cornerRadius = 24
        search.searchTextField.layer.cornerCurve = .continuous
        search.searchTextField.clipsToBounds = true
        search.snp.makeConstraints { $0.height.equalTo(50) }
        search.setContentHuggingPriority(.defaultLow, for: .horizontal)
        search.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        let filter = UIButton.symbol("slider.horizontal.3", tint: AppTheme.current.background); filter.backgroundColor = AppTheme.current.foreground; filter.round(25); filter.addTarget(self, action: #selector(showFilters), for: .touchUpInside); filter.snp.makeConstraints { $0.size.equalTo(50) }
        filter.setContentHuggingPriority(.required, for: .horizontal)
        filter.setContentCompressionResistancePriority(.required, for: .horizontal)
        let map = UIButton.symbol("map.fill", tint: .nhBlack); map.backgroundColor = .nhPurple; map.round(25); map.accessibilityLabel = "岗位地图"; map.addTarget(self, action: #selector(openJobMap), for: .touchUpInside); map.snp.makeConstraints { $0.size.equalTo(50) }; map.setContentHuggingPriority(.required, for: .horizontal); map.setContentCompressionResistancePriority(.required, for: .horizontal)
        let searchRow = UIStackView(arrangedSubviews: [search, map, filter]); searchRow.spacing = 9
        searchRow.distribution = .fill
        contentStack.addArrangedSubview(searchRow)

        let kicker = UILabel.make("FOR YOU\n为你推荐", size: 11, weight: .bold, color: AppTheme.current.foreground); kicker.numberOfLines = 2
        let heading = UIStackView(arrangedSubviews: [kicker, UIView(), countLabel]); heading.alignment = .bottom
        contentStack.addArrangedSubview(heading)
        grid.axis = .vertical; grid.spacing = 10; grid.alignment = .fill
        contentStack.addArrangedSubview(grid)
        reloadJobs()
    }

    private func makeHero() -> UIView {
        let hero = UIView(); hero.backgroundColor = .nhPurple; hero.round(22); hero.snp.makeConstraints { $0.height.equalTo(205) }
        let kicker = UILabel.make("TODAY'S MATCH", size: 10, weight: .bold, color: .nhBlack)
        let title = UILabel.make("找到更近的\n好工作", size: 34, weight: .bold, color: .nhBlack); title.numberOfLines = 2
        let pills = UIStackView(arrangedSubviews: [PillLabel(text: "Swift"), PillLabel(text: "15–25K"), heroCity]); pills.spacing = 6
        let brand = UILabel.make("NH", size: 90, weight: .bold, color: UIColor.white.withAlphaComponent(0.35))
        [kicker,title,heroSubtitle,pills,brand].forEach(hero.addSubview)
        kicker.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(20) }
        title.snp.makeConstraints { $0.top.equalTo(kicker.snp.bottom).offset(5); $0.leading.equalTo(kicker) }
        heroSubtitle.snp.makeConstraints { $0.top.equalTo(title.snp.bottom).offset(6); $0.leading.equalTo(kicker) }
        pills.snp.makeConstraints { $0.leading.bottom.equalToSuperview().inset(18) }
        brand.snp.makeConstraints { $0.trailing.equalToSuperview().offset(4); $0.bottom.equalToSuperview().offset(17) }
        return hero
    }

    @objc private func reloadJobs() {
        grid.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let filtered = AppStore.shared.jobs.filter {
            query.isEmpty || "\($0.title)\($0.company)\($0.tags.joined())\($0.workType)\($0.workSchedule)".localizedCaseInsensitiveContains(query)
        }
        countLabel.text = "\(filtered.count) 个岗位"
        guard !filtered.isEmpty else { grid.addArrangedSubview(UILabel.make("没有找到匹配岗位", size: 15, color: .secondaryLabel)); return }
        for (index, job) in filtered.enumerated() {
            let card = JobCardView(job: job, tall: index == 0)
            card.addAction(UIAction { [weak self] _ in self?.open(job) }, for: .touchUpInside)
            grid.addArrangedSubview(card)
        }
    }

    @objc private func storeChanged() { reloadJobs(); refreshProfile() }

    private func refreshProfile() {
        let profile = AppStore.shared.profile
        helloLabel.text = "你好，\(profile.name)"
        cityButton.setTitle("\(profile.city)⌄", for: .normal)
        if let avatar = AppStore.shared.avatarImage {
            avatarInitials.isHidden = true
            avatarButton.setImage(avatar.withRenderingMode(.alwaysOriginal), for: .normal)
        } else {
            avatarButton.setImage(nil, for: .normal)
            avatarInitials.isHidden = false
            avatarInitials.text = profile.initials
            avatarButton.bringSubviewToFront(avatarInitials)
        }
        heroCity.text = profile.city
        heroCity.invalidateIntrinsicContentSize()
        heroSubtitle.text = "已为你推荐 \(AppStore.shared.jobs.count) 个同城岗位"
    }

    @objc private func chooseCity() {
        let alert = UIAlertController(title: "选择求职城市", message: "可手动选择，或使用当前定位", preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "使用当前位置", style: .default) { [weak self] _ in self?.locateCurrentCity() })
        ["深圳", "广州", "东莞", "佛山", "惠州", "上海", "北京", "杭州", "成都"].forEach { city in
            alert.addAction(UIAlertAction(title: city, style: .default) { _ in
                var profile = AppStore.shared.profile; profile.city = city; AppStore.shared.profile = profile
            })
        }
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        if let popover = alert.popoverPresentationController { popover.sourceView = cityButton; popover.sourceRect = cityButton.bounds }
        present(alert, animated: true)
    }

    private func locateCurrentCity() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
        switch locationManager.authorizationStatus {
        case .notDetermined: locationManager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse: locationManager.requestLocation()
        case .denied, .restricted: showLocationMessage("定位权限未开启，请在系统设置中允许访问位置，或手动选择城市。")
        @unknown default: break
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways { manager.requestLocation() }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        CLGeocoder().reverseGeocodeLocation(location) { [weak self] marks, error in
            guard error == nil, let mark = marks?.first else { self?.showLocationMessage("暂时无法识别当前位置，请手动选择城市。"); return }
            let city = (mark.locality ?? mark.administrativeArea ?? "当前位置").replacingOccurrences(of: "市", with: "")
            var profile = AppStore.shared.profile; profile.city = city; AppStore.shared.profile = profile
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) { showLocationMessage("定位失败，请稍后重试或手动选择城市。") }
    private func showLocationMessage(_ message: String) { let alert = UIAlertController(title: "无法获取位置", message: message, preferredStyle: .alert); alert.addAction(UIAlertAction(title: "知道了", style: .default)); present(alert, animated: true) }

    @objc private func openProfileEditor() { navigationController?.pushViewController(ProfileEditViewController(), animated: true) }
    @objc private func openJobMap() { navigationController?.pushViewController(JobMapViewController(), animated: true) }

    private func open(_ job: Job) { navigationController?.pushViewController(JobDetailViewController(job: job), animated: true) }
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) { query = searchText; reloadJobs() }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) { searchBar.resignFirstResponder() }
    @objc private func dismissKeyboard() { view.endEditing(true) }

    @objc private func showFilters() {
        let alert = UIAlertController(title: "筛选岗位", message: "选择一个岗位标签", preferredStyle: .actionSheet)
        ["全部", "全职", "兼职", "UIKit", "移动端", "应届可投"].forEach { value in
            alert.addAction(UIAlertAction(title: value, style: .default) { [weak self] _ in self?.query = value == "全部" ? "" : value; self?.reloadJobs() })
        }
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        present(alert, animated: true)
    }
}

final class JobDetailViewController: ThemedViewController {
    private let job: Job
    init(job: Job) { self.job = job; super.init(nibName: nil, bundle: nil); hidesBottomBarWhenPushed = true }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() { super.viewDidLoad(); buildUI() }

    private func buildUI() {
        view.backgroundColor = .nhBlack

        let blackHeader = UIView(); blackHeader.backgroundColor = .nhBlack; view.addSubview(blackHeader)
        blackHeader.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview(); $0.height.equalTo(190) }
        let back = UIButton.symbol("chevron.left", tint: .white); back.backgroundColor = UIColor.white.withAlphaComponent(0.16); back.round(14); back.addTarget(self, action: #selector(pop), for: .touchUpInside)
        let share = UIButton.symbol("square.and.arrow.up", tint: .white); share.backgroundColor = UIColor.white.withAlphaComponent(0.16); share.round(14); share.addTarget(self, action: #selector(shareJob(_:)), for: .touchUpInside); share.accessibilityLabel = "分享岗位"
        let heading = UILabel.make("岗位详情", size: 13, weight: .semibold, color: UIColor.white.withAlphaComponent(0.62)); heading.textAlignment = .center
        let companyHeader = UILabel.make(job.company, size: 22, weight: .bold, color: .white); companyHeader.textAlignment = .center; companyHeader.numberOfLines = 2
        [back, share, heading, companyHeader].forEach(blackHeader.addSubview)
        back.snp.makeConstraints { $0.leading.equalTo(18); $0.top.equalTo(view.safeAreaLayoutGuide).offset(8); $0.size.equalTo(42) }
        share.snp.makeConstraints { $0.trailing.equalToSuperview().inset(18); $0.centerY.equalTo(back); $0.size.equalTo(42) }
        heading.snp.makeConstraints { $0.centerX.equalToSuperview(); $0.centerY.equalTo(back) }
        companyHeader.snp.makeConstraints { $0.top.equalTo(back.snp.bottom).offset(24); $0.leading.trailing.equalToSuperview().inset(30) }

        let sheet = UIView(); sheet.backgroundColor = .white; sheet.layer.cornerRadius = 28; sheet.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]; sheet.layer.cornerCurve = .continuous; sheet.clipsToBounds = true; view.addSubview(sheet)
        sheet.snp.makeConstraints { $0.top.equalTo(blackHeader.snp.bottom).offset(-18); $0.leading.trailing.bottom.equalToSuperview() }
        let scroll = UIScrollView(); scroll.contentInsetAdjustmentBehavior = .never; sheet.addSubview(scroll); scroll.snp.makeConstraints { $0.edges.equalToSuperview() }
        let content = UIStackView(); content.axis = .vertical; content.spacing = 18; scroll.addSubview(content)
        content.snp.makeConstraints { $0.top.equalToSuperview().offset(22); $0.leading.trailing.equalToSuperview().inset(22); $0.bottom.equalToSuperview().inset(150); $0.width.equalToSuperview().offset(-44) }

        let markContainer = UIView(); markContainer.snp.makeConstraints { $0.height.equalTo(68) }
        let mark = CompanyMarkView(job: job, size: 68); markContainer.addSubview(mark); mark.snp.makeConstraints { $0.center.equalToSuperview() }; content.addArrangedSubview(markContainer)
        let title = UILabel.make(job.title, size: 24, weight: .bold, color: .nhBlack); title.textAlignment = .center; title.numberOfLines = 2; content.addArrangedSubview(title)
        let area = UILabel.make(job.district, size: 11, color: UIColor.nhBlack.withAlphaComponent(0.42)); area.textAlignment = .center; content.addArrangedSubview(area)

        let salaryCard = summaryCard(caption: "薪资范围", value: job.salary)
        let typeCard = summaryCard(caption: "工作类型", value: job.workType)
        let summary = UIStackView(arrangedSubviews: [salaryCard, typeCard]); summary.spacing = 10; summary.distribution = .fillEqually; content.addArrangedSubview(summary); summary.snp.makeConstraints { $0.height.equalTo(68) }

        content.addArrangedSubview(section("岗位详情", job.introduction))
        content.addArrangedSubview(section("任职要求", job.requirements.map { "• \($0)" }.joined(separator: "\n")))
        let tags = UIStackView(arrangedSubviews: job.tags.map { PillLabel(text: $0, background: UIColor.black.withAlphaComponent(0.06), textColor: .nhBlack) }); tags.spacing = 6; tags.distribution = .fillProportionally; content.addArrangedSubview(tags)
        content.addArrangedSubview(section("福利待遇", job.benefits.joined(separator: " · ")))
        content.addArrangedSubview(mapCard())
        let favorite = UIButton.symbol(AppStore.shared.favorites.contains(job.id) ? "bookmark.fill" : "bookmark", pointSize: 20, tint: .nhBlack); favorite.backgroundColor = UIColor.black.withAlphaComponent(0.07); favorite.round(16); favorite.accessibilityLabel = "收藏岗位"; favorite.addAction(UIAction { [weak self, weak favorite] _ in guard let self else { return }; AppStore.shared.toggleFavorite(self.job.id); let icon = AppStore.shared.favorites.contains(self.job.id) ? "bookmark.fill" : "bookmark"; favorite?.setImage(UIImage(systemName: icon), for: .normal) }, for: .touchUpInside)
        let progress = UIButton(type: .system)
        let isApplied = AppStore.shared.records[job.id] == .applied
        let completedTitle = job.isPartTime ? "已报名" : "已投递"
        progress.setTitle(isApplied ? completedTitle : (job.isPartTime ? "报名兼职" : "投递简历"), for: .normal)
        progress.setImage(UIImage(systemName: isApplied ? "checkmark.circle.fill" : "paperplane.fill"), for: .normal)
        progress.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        progress.tintColor = .white
        progress.setTitleColor(.white, for: .normal)
        progress.backgroundColor = .nhBlack
        progress.semanticContentAttribute = .forceLeftToRight
        progress.configuration = {
            var configuration = UIButton.Configuration.plain()
            configuration.imagePadding = 9
            configuration.baseForegroundColor = .white
            return configuration
        }()
        progress.round(16)
        progress.addAction(UIAction { [weak self, weak progress] _ in
            guard let self else { return }
            AppStore.shared.update(jobID: self.job.id, status: .applied)
            progress?.setTitle(completedTitle, for: .normal)
            progress?.setImage(UIImage(systemName: "checkmark.circle.fill"), for: .normal)
            progress?.alpha = 0.72
            let alert = UIAlertController(
                title: job.isPartTime ? "报名成功" : "投递成功",
                message: job.isPartTime ? "兼职报名已提交，请留意用工方后续联系。" : "简历已成功投递，请留意后续进度。",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "完成", style: .default))
            self.present(alert, animated: true)
        }, for: .touchUpInside)
        let actionDock = UIView()
        actionDock.backgroundColor = UIColor.white.withAlphaComponent(0.96)
        actionDock.round(24)
        actionDock.layer.masksToBounds = false
        actionDock.layer.shadowColor = UIColor.black.cgColor
        actionDock.layer.shadowOpacity = 0.14
        actionDock.layer.shadowRadius = 18
        actionDock.layer.shadowOffset = CGSize(width: 0, height: 6)
        sheet.addSubview(actionDock)

        let actions = UIStackView(arrangedSubviews: [favorite, progress])
        actions.spacing = 10
        actions.alignment = .center
        actionDock.addSubview(actions)
        actions.snp.makeConstraints { $0.edges.equalToSuperview().inset(8) }
        favorite.snp.makeConstraints { $0.width.height.equalTo(54) }
        progress.snp.makeConstraints { $0.height.equalTo(54) }
        actionDock.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(18)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(10)
            $0.height.equalTo(70)
        }
    }

    private func summaryCard(caption: String, value: String) -> UIView { let card = UIView(); card.backgroundColor = .nhBlack; card.round(10); let captionLabel = UILabel.make(caption, size: 9, color: UIColor.white.withAlphaComponent(0.58)); let valueLabel = UILabel.make(value, size: 12, weight: .semibold, color: .white); card.addSubview(captionLabel); card.addSubview(valueLabel); captionLabel.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview().inset(12) }; valueLabel.snp.makeConstraints { $0.leading.bottom.equalToSuperview().inset(12) }; return card }
    private func section(_ title: String, _ body: String) -> UIView { let stack = UIStackView(); stack.axis = .vertical; stack.spacing = 10; let h = UILabel.make(title, size: 16, weight: .bold, color: .nhBlack); let b = UILabel.make(body, size: 12, color: UIColor.nhBlack.withAlphaComponent(0.62)); b.numberOfLines = 0; b.setContentCompressionResistancePriority(.required, for: .vertical); stack.addArrangedSubview(h); stack.addArrangedSubview(b); return stack }
    private func mapCard() -> UIView { let card = UIView(); card.backgroundColor = UIColor.black.withAlphaComponent(0.05); card.round(16); card.snp.makeConstraints { $0.height.equalTo(96) }; let icon = UIImageView(image: UIImage(systemName: "map.fill")); icon.tintColor = .nhBlack; let title = UILabel.make("工作地点", size: 14, weight: .bold, color: .nhBlack); let address = UILabel.make(job.district, size: 11, color: UIColor.nhBlack.withAlphaComponent(0.52)); let text = UIStackView(arrangedSubviews: [title,address]); text.axis = .vertical; text.spacing = 4; let route = UIButton(type: .system); route.setTitle("查看路线", for: .normal); route.titleLabel?.font = .systemFont(ofSize: 12, weight: .bold); route.setTitleColor(.nhBlack, for: .normal); route.backgroundColor = .nhPurple; route.round(12); route.addAction(UIAction { [weak self] _ in guard let self else { return }; self.navigationController?.pushViewController(JobMapViewController(selectedJob: self.job), animated: true) }, for: .touchUpInside); card.addSubview(icon); card.addSubview(text); card.addSubview(route); icon.snp.makeConstraints { $0.leading.equalToSuperview().inset(15); $0.centerY.equalToSuperview(); $0.size.equalTo(25) }; text.snp.makeConstraints { $0.leading.equalTo(icon.snp.trailing).offset(11); $0.centerY.equalToSuperview(); $0.trailing.lessThanOrEqualTo(route.snp.leading).offset(-8) }; route.snp.makeConstraints { $0.trailing.equalToSuperview().inset(12); $0.centerY.equalToSuperview(); $0.width.equalTo(82); $0.height.equalTo(40) }; return card }
    @objc private func pop() { navigationController?.popViewController(animated: true) }
    @objc private func shareJob(_ sender: UIButton) {
        let shareText = """
        \(job.title)｜\(job.company)
        薪资：\(job.salary)
        地点：\(job.district)

        \(job.introduction)
        """
        let controller = UIActivityViewController(activityItems: [shareText], applicationActivities: nil)
        if let popover = controller.popoverPresentationController {
            popover.sourceView = sender
            popover.sourceRect = sender.bounds
        }
        present(controller, animated: true)
    }
}
