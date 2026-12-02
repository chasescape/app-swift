import UIKit
import SnapKit
import PhotosUI

final class DiscoverViewController: ThemedViewController {
    private let stack = UIStackView()
    private let opportunitiesStack = UIStackView()
    private let planProgressLabel = UILabel.make(size: 12, weight: .semibold, color: .nhBlack)
    private let planTitleLabel = UILabel.make("今日求职计划", size: 27, weight: .bold, color: .nhBlack)

    override func viewDidLoad() {
        super.viewDidLoad()
        let scroll = UIScrollView(); scroll.contentInsetAdjustmentBehavior = .never; view.addSubview(scroll); scroll.addSubview(stack)
        stack.axis = .vertical; stack.spacing = 16
        scroll.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide); $0.leading.trailing.bottom.equalToSuperview() }
        stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 28, left: 18, bottom: 120, right: 18)); $0.width.equalToSuperview().offset(-36) }
        buildContent()
    }

    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); refreshPlanSummary(); reloadOpportunities() }

    private func buildContent() {
        stack.addArrangedSubview(PageHeaderView(kicker: "EXPLORE", title: "发现", trailing: AppStore.shared.profile.city))

        let hero = UIControl(); hero.backgroundColor = .nhPurple; hero.round(22); hero.snp.makeConstraints { $0.height.equalTo(172) }; hero.addTarget(self, action: #selector(openDailyPlan), for: .touchUpInside)
        let eyebrow = UILabel.make("DAILY PLAN", size: 11, weight: .bold, color: .nhBlack)
        planTitleLabel.numberOfLines = 2
        let action = UILabel.make("管理今日任务  →", size: 12, weight: .semibold, color: .nhBlack)
        let icon = UIImageView(image: UIImage(systemName: "checklist.checked")); icon.tintColor = UIColor.white.withAlphaComponent(0.72); icon.contentMode = .scaleAspectFit
        [eyebrow,planTitleLabel,planProgressLabel,action,icon].forEach(hero.addSubview); eyebrow.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(20) }; planTitleLabel.snp.makeConstraints { $0.leading.equalTo(eyebrow); $0.top.equalTo(eyebrow.snp.bottom).offset(8) }; planProgressLabel.snp.makeConstraints { $0.leading.equalTo(eyebrow); $0.top.equalTo(planTitleLabel.snp.bottom).offset(8) }; action.snp.makeConstraints { $0.leading.bottom.equalToSuperview().inset(20) }; icon.snp.makeConstraints { $0.trailing.bottom.equalToSuperview().inset(18); $0.size.equalTo(66) }
        stack.addArrangedSubview(hero)
        refreshPlanSummary()

        let features = UIStackView(arrangedSubviews: [featureCard("职业测评", "找到更适合你的方向", "brain.head.profile", .nhOrange, #selector(openAssessment)), featureCard("求职社区", "看看同城经验与讨论", "person.3", .nhBlue, #selector(openCommunity))]); features.spacing = 10; features.distribution = .fillEqually; stack.addArrangedSubview(features)

        stack.addArrangedSubview(sectionTitle("求职工具", subtitle: "准备得更充分一点"))
        let firstToolRow = UIStackView(arrangedSubviews: [tool("薪资参考", "chart.bar", 0), tool("面试清单", "checklist", 1)])
        let secondToolRow = UIStackView(arrangedSubviews: [tool("简历检查", "doc.text.magnifyingglass", 2), tool("兼职收入", "yensign.circle", 3)])
        [firstToolRow, secondToolRow].forEach { $0.spacing = 10; $0.distribution = .fillEqually }
        let tools = UIStackView(arrangedSubviews: [firstToolRow, secondToolRow]); tools.axis = .vertical; tools.spacing = 10
        stack.addArrangedSubview(tools)

        stack.addArrangedSubview(sectionTitle("\(AppStore.shared.profile.city)热门机会", subtitle: "根据当前城市推荐"))
        opportunitiesStack.axis = .vertical
        opportunitiesStack.spacing = 12
        stack.addArrangedSubview(opportunitiesStack)
        reloadOpportunities()
        let more = UIButton(type: .system); more.setTitle("查看全部同城岗位", for: .normal); more.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold); more.setTitleColor(AppTheme.current == .dark ? .nhBlack : .white, for: .normal); more.backgroundColor = AppTheme.current == .dark ? .white : .nhBlack; more.round(16); more.addTarget(self, action: #selector(goHome), for: .touchUpInside); more.snp.makeConstraints { $0.height.equalTo(52) }; stack.addArrangedSubview(more)
    }

    private func reloadOpportunities() {
        guard opportunitiesStack.superview != nil else { return }
        opportunitiesStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let cityJobs = AppStore.shared.jobs
        [cityJobs.first, cityJobs.first(where: \.isPartTime)].compactMap { $0 }.forEach { job in
            let card = JobCardView(job: job)
            card.addAction(UIAction { [weak self] _ in
                self?.navigationController?.pushViewController(JobDetailViewController(job: job), animated: true)
            }, for: .touchUpInside)
            opportunitiesStack.addArrangedSubview(card)
        }
    }

    private func sectionTitle(_ title: String, subtitle: String) -> UIView { let row = UIStackView(); row.alignment = .bottom; let left = UIStackView(arrangedSubviews: [UILabel.make(title, size: 18, weight: .bold, color: AppTheme.current.foreground), UILabel.make(subtitle, size: 10, color: AppTheme.current.secondaryText)]); left.axis = .vertical; left.spacing = 3; row.addArrangedSubview(left); row.addArrangedSubview(UIView()); return row }

    private func tool(_ title: String, _ icon: String, _ tag: Int) -> UIControl {
        let light = AppTheme.current == .light
        let card = UIControl(); card.backgroundColor = light ? .nhBlack : AppTheme.current.surface; card.round(17); card.tag = tag; card.addTarget(self, action: #selector(openTool(_:)), for: .touchUpInside); card.snp.makeConstraints { $0.height.equalTo(108) }
        let image = UIImageView(image: UIImage(systemName: icon)); image.tintColor = light ? .white : .nhPurple; image.contentMode = .scaleAspectFit
        let label = UILabel.make(title, size: 12, weight: .semibold, color: light ? .white : AppTheme.current.foreground); label.textAlignment = .center
        card.addSubview(image); card.addSubview(label); image.snp.makeConstraints { $0.top.equalToSuperview().offset(22); $0.centerX.equalToSuperview(); $0.size.equalTo(27) }; label.snp.makeConstraints { $0.top.equalTo(image.snp.bottom).offset(13); $0.centerX.equalToSuperview() }; return card
    }

    private func featureCard(_ title: String, _ subtitle: String, _ icon: String, _ color: UIColor, _ action: Selector) -> UIControl {
        let card = UIControl(); card.backgroundColor = color; card.round(19); card.addTarget(self, action: action, for: .touchUpInside); card.snp.makeConstraints { $0.height.equalTo(132) }
        let image = UIImageView(image: UIImage(systemName: icon)); image.tintColor = .nhBlack; image.contentMode = .scaleAspectFit
        let titleLabel = UILabel.make(title, size: 17, weight: .bold, color: .nhBlack)
        let subtitleLabel = UILabel.make(subtitle, size: 10, color: UIColor.nhBlack.withAlphaComponent(0.6)); subtitleLabel.numberOfLines = 2
        [image,titleLabel,subtitleLabel].forEach(card.addSubview); image.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(16); $0.size.equalTo(27) }; titleLabel.snp.makeConstraints { $0.leading.bottom.equalToSuperview().inset(16) }; subtitleLabel.snp.makeConstraints { $0.leading.equalTo(titleLabel); $0.bottom.equalTo(titleLabel.snp.top).offset(-5); $0.trailing.equalToSuperview().inset(10) }; return card
    }

    @objc private func openTool(_ sender: UIControl) {
        let controller: UIViewController
        switch sender.tag {
        case 0: controller = SalaryReferenceViewController()
        case 1: controller = InterviewChecklistViewController()
        case 2: controller = ResumeReaderViewController()
        default: controller = PartTimeIncomeViewController()
        }
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }
    private func refreshPlanSummary() { let tasks = DailyPlanStore.tasks; let completed = tasks.filter(\.completed).count; planProgressLabel.text = tasks.isEmpty ? "还没有任务，点击开始安排" : "已完成 \(completed) / \(tasks.count)" }
    @objc private func openDailyPlan() { navigationController?.pushViewController(DailyPlanViewController(), animated: true) }
    @objc private func openAssessment() { navigationController?.pushViewController(CareerTestHubViewController(), animated: true) }
    @objc private func openCommunity() { navigationController?.pushViewController(CommunityViewController(), animated: true) }
    @objc private func goHome() { tabBarController?.selectedIndex = 0 }
}

final class DiscoverListViewController: ThemedViewController {
    private let category: String
    init(title: String) { category = title; super.init(nibName: nil, bundle: nil); hidesBottomBarWhenPushed = true }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() { super.viewDidLoad(); let scroll = UIScrollView(); let stack = UIStackView(); stack.axis = .vertical; stack.spacing = 12; view.addSubview(scroll); scroll.addSubview(stack); scroll.snp.makeConstraints { $0.edges.equalToSuperview() }; stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(18); $0.width.equalToSuperview().offset(-36) }; let back = UIButton.symbol("chevron.left", tint: AppTheme.current.foreground); back.addTarget(self, action: #selector(close), for: .touchUpInside); let title = UILabel.make("\(category)岗位", size: 26, weight: .bold, color: AppTheme.current.foreground); let header = UIStackView(arrangedSubviews: [back,title,UIView()]); header.spacing = 12; back.snp.makeConstraints { $0.width.equalTo(38) }; stack.addArrangedSubview(header); AppStore.shared.jobs.forEach { job in let card = JobCardView(job: job); card.addAction(UIAction { [weak self] _ in self?.navigationController?.pushViewController(JobDetailViewController(job: job), animated: true) }, for: .touchUpInside); stack.addArrangedSubview(card) } }
    @objc private func close() { navigationController?.popViewController(animated: true) }
}

private struct DailyPlanTask: Codable {
    let id: UUID
    var title: String
    var completed: Bool
}

private enum DailyPlanStore {
    private static let key = "nearhire.dailyPlan.tasks"
    static var tasks: [DailyPlanTask] {
        get {
            guard let data = UserDefaults.standard.data(forKey: key), let value = try? JSONDecoder().decode([DailyPlanTask].self, from: data) else {
                let defaults = [DailyPlanTask(id: UUID(), title: "浏览 3 个同城岗位", completed: false), DailyPlanTask(id: UUID(), title: "完善一处简历内容", completed: false), DailyPlanTask(id: UUID(), title: "完成 1 次岗位投递", completed: false)]
                if let encoded = try? JSONEncoder().encode(defaults) { UserDefaults.standard.set(encoded, forKey: key) }
                return defaults
            }
            return value
        }
        set { if let data = try? JSONEncoder().encode(newValue) { UserDefaults.standard.set(data, forKey: key) } }
    }
}

final class DailyPlanViewController: ThemedViewController {
    private let stack = UIStackView()

    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) { super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil); hidesBottomBarWhenPushed = true }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        let scroll = UIScrollView(); view.addSubview(scroll); scroll.addSubview(stack); stack.axis = .vertical; stack.spacing = 12
        scroll.snp.makeConstraints { $0.edges.equalToSuperview() }; stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 18, left: 20, bottom: 36, right: 20)); $0.width.equalToSuperview().offset(-40) }
        reload()
    }

    private func reload() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let back = UIButton.symbol("chevron.left", tint: AppTheme.current.foreground); back.backgroundColor = AppTheme.current.surface; back.round(20); back.addTarget(self, action: #selector(close), for: .touchUpInside); back.snp.makeConstraints { $0.size.equalTo(40) }
        let title = UILabel.make("今日求职计划", size: 22, weight: .bold, color: AppTheme.current.foreground)
        let add = UIButton.symbol("plus", tint: .nhBlack); add.backgroundColor = .nhPurple; add.round(20); add.addTarget(self, action: #selector(addTask), for: .touchUpInside); add.snp.makeConstraints { $0.size.equalTo(40) }
        let header = UIStackView(arrangedSubviews: [back,title,UIView(),add]); header.alignment = .center; header.spacing = 10; stack.addArrangedSubview(header)

        let tasks = DailyPlanStore.tasks; let completed = tasks.filter(\.completed).count
        let summary = UIView(); summary.backgroundColor = .nhBlue; summary.round(20); summary.snp.makeConstraints { $0.height.equalTo(128) }
        let caption = UILabel.make("今日进度", size: 11, weight: .semibold, color: UIColor.nhBlack.withAlphaComponent(0.6)); let number = UILabel.make("\(completed)/\(tasks.count)", size: 39, weight: .bold, color: .nhBlack); let bar = UIProgressView(progressViewStyle: .default); bar.progressTintColor = .nhBlack; bar.trackTintColor = UIColor.white.withAlphaComponent(0.5); bar.progress = tasks.isEmpty ? 0 : Float(completed) / Float(tasks.count)
        [caption,number,bar].forEach(summary.addSubview); caption.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(18) }; number.snp.makeConstraints { $0.leading.equalTo(caption); $0.top.equalTo(caption.snp.bottom).offset(7) }; bar.snp.makeConstraints { $0.leading.trailing.bottom.equalToSuperview().inset(18); $0.height.equalTo(5) }; stack.addArrangedSubview(summary)
        stack.addArrangedSubview(UILabel.make("任务清单", size: 17, weight: .bold, color: AppTheme.current.foreground))
        if tasks.isEmpty { let empty = UILabel.make("今天还没有任务，点击右上角添加", size: 14, color: AppTheme.current.secondaryText); empty.textAlignment = .center; empty.snp.makeConstraints { $0.height.equalTo(120) }; stack.addArrangedSubview(empty) }
        for task in tasks { stack.addArrangedSubview(taskRow(task)) }
        let tip = UILabel.make("建议每天安排 3–5 项可以完成的小任务。所有记录仅保存在本机。", size: 11, color: AppTheme.current.secondaryText); tip.numberOfLines = 0; stack.addArrangedSubview(tip)
    }

    private func taskRow(_ task: DailyPlanTask) -> UIView {
        let row = UIView(); row.backgroundColor = AppTheme.current.surface; row.round(17); row.snp.makeConstraints { $0.height.equalTo(68) }
        let check = UIButton.symbol(task.completed ? "checkmark.circle.fill" : "circle", pointSize: 23, tint: task.completed ? .nhPurple : AppTheme.current.secondaryText); check.addAction(UIAction { [weak self] _ in var tasks = DailyPlanStore.tasks; guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }; tasks[index].completed.toggle(); DailyPlanStore.tasks = tasks; self?.reload() }, for: .touchUpInside)
        let label = UILabel.make(task.title, size: 14, weight: .semibold, color: task.completed ? AppTheme.current.secondaryText : AppTheme.current.foreground)
        if task.completed { label.attributedText = NSAttributedString(string: task.title, attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue, .foregroundColor: AppTheme.current.secondaryText]) }
        let more = UIButton.symbol("ellipsis", pointSize: 15, tint: AppTheme.current.secondaryText); more.showsMenuAsPrimaryAction = true; more.menu = UIMenu(children: [UIAction(title: "删除任务", image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] _ in var tasks = DailyPlanStore.tasks; tasks.removeAll { $0.id == task.id }; DailyPlanStore.tasks = tasks; self?.reload() }])
        row.addSubview(check); row.addSubview(label); row.addSubview(more); check.snp.makeConstraints { $0.leading.equalToSuperview().inset(15); $0.centerY.equalToSuperview(); $0.size.equalTo(34) }; label.snp.makeConstraints { $0.leading.equalTo(check.snp.trailing).offset(10); $0.centerY.equalToSuperview(); $0.trailing.lessThanOrEqualTo(more.snp.leading).offset(-8) }; more.snp.makeConstraints { $0.trailing.equalToSuperview().inset(12); $0.centerY.equalToSuperview(); $0.size.equalTo(34) }; return row
    }

    @objc private func addTask() { let alert = UIAlertController(title: "添加今日任务", message: nil, preferredStyle: .alert); alert.addTextField { $0.placeholder = "例如：更新一段项目经历" }; alert.addAction(UIAlertAction(title: "取消", style: .cancel)); alert.addAction(UIAlertAction(title: "添加", style: .default) { [weak self, weak alert] _ in guard let title = alert?.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines), !title.isEmpty else { return }; var tasks = DailyPlanStore.tasks; tasks.append(DailyPlanTask(id: UUID(), title: title, completed: false)); DailyPlanStore.tasks = tasks; self?.reload() }); present(alert, animated: true) }
    @objc private func close() { navigationController?.popViewController(animated: true) }
}

private struct CareerTest {
    let title: String
    let subtitle: String
    let duration: String
    let icon: String
    let color: UIColor
    let questions: [(String, [String])]
    let results: [(String, String)]

    static let all: [CareerTest] = [
        CareerTest(title: "MBTI 职场偏好", subtitle: "了解你的沟通、决策与工作方式", duration: "6 题 · 约 2 分钟", icon: "person.crop.circle.badge.questionmark", color: .nhPurple, questions: [
            ("进入一个新团队时，你通常会？", ["先观察和独立熟悉", "主动认识大家", "找到规则并快速进入状态"]),
            ("面对重要决定，你更看重？", ["逻辑和长期影响", "团队感受与价值认同", "已有经验与现实条件"]),
            ("理想的工作节奏是？", ["有整块时间深入思考", "与人交流、随时碰撞想法", "目标清楚、按计划推进"]),
            ("收到模糊需求时，你会？", ["先推演多种可能", "拉大家一起讨论", "确认边界和交付标准"]),
            ("哪种反馈更能帮助你？", ["指出逻辑与改进空间", "肯定影响和团队价值", "给出明确步骤与示例"]),
            ("工作结束后你更喜欢？", ["独处恢复精力", "和同事分享交流", "整理进度并规划明天"])
        ], results: [
            ("INTJ · 策略思考型", "你偏好独立思考、梳理复杂问题，适合研发、数据、策略与深度研究类工作。"),
            ("ENFP · 灵感连接型", "你容易从交流中获得能量，擅长连接人与想法，适合产品、创意、市场与用户工作。"),
            ("ISTJ · 稳定执行型", "你重视秩序、责任和可落地的计划，适合运营、项目管理、质量与专业支持岗位。")
        ]),
        CareerTest(title: "霍兰德职业兴趣", subtitle: "看看你更喜欢解决哪类问题", duration: "6 题 · 约 2 分钟", icon: "scope", color: .nhBlue, questions: [
            ("周末参加活动，你更想选择？", ["动手做一个作品", "策划展览或写作", "组织一场多人活动"]),
            ("遇到问题时你更享受？", ["分析原因并验证方案", "想出新颖表达方式", "协调资源推动解决"]),
            ("哪类成果最吸引你？", ["可运行的系统或工具", "有审美和感染力的作品", "增长的数据和团队成果"]),
            ("你更愿意学习？", ["技术原理和工具", "设计、内容与文化", "商业、沟通与管理"]),
            ("团队里你常扮演？", ["问题解决者", "创意提出者", "组织推动者"]),
            ("你理想的岗位更接近？", ["工程、分析或研究", "设计、写作或创意", "产品、运营或销售"])
        ], results: [
            ("研究实用型 R/I", "你喜欢理解原理并解决实际问题，可关注开发、测试、数据分析、工程与研究岗位。"),
            ("艺术创造型 A", "你重视表达、审美与原创性，可关注设计、内容、品牌、影视与创意岗位。"),
            ("企业社会型 E/S", "你擅长沟通、组织和影响他人，可关注产品、运营、销售、咨询与项目管理岗位。")
        ]),
        CareerTest(title: "职业价值观", subtitle: "找到你选择工作时真正看重的事", duration: "6 题 · 约 2 分钟", icon: "heart.text.square", color: .nhOrange, questions: [
            ("两份工作薪资相近时，你优先选择？", ["成长空间更大的", "氛围和价值观更合适的", "稳定且边界清晰的"]),
            ("什么最能带来成就感？", ["能力持续提升", "帮助用户或团队", "按时完成可靠成果"]),
            ("你最不能接受？", ["长期没有学习机会", "缺少尊重与信任", "频繁变化且没有规则"]),
            ("理想的管理方式是？", ["给挑战和自主空间", "愿意倾听并提供支持", "目标明确、反馈及时"]),
            ("选择岗位时你最关注？", ["发展路径与挑战", "使命、文化和关系", "薪酬、稳定与生活平衡"]),
            ("五年后你希望？", ["成为领域专家", "做有意义且喜欢的事", "拥有稳定可控的生活"])
        ], results: [
            ("成长驱动型", "你重视学习、自主和长期发展，选择岗位时可以重点了解成长路径、挑战性和导师资源。"),
            ("意义连接型", "你重视工作价值、关系和归属感，适合关注团队文化、用户影响和协作方式。"),
            ("稳定平衡型", "你重视确定性、合理回报与生活边界，比较机会时可重点评估制度、节奏和福利。")
        ])
    ]
}

final class CareerTestHubViewController: ThemedViewController {
    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        hidesBottomBarWhenPushed = true
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        let scroll = UIScrollView(); let content = UIStackView(); content.axis = .vertical; content.spacing = 14
        view.addSubview(scroll); scroll.addSubview(content)
        scroll.snp.makeConstraints { $0.edges.equalToSuperview() }
        content.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 18, left: 20, bottom: 36, right: 20)); $0.width.equalToSuperview().offset(-40) }
        let back = UIButton.symbol("chevron.left", tint: AppTheme.current.foreground); back.backgroundColor = AppTheme.current.surface; back.round(20); back.addTarget(self, action: #selector(close), for: .touchUpInside); back.snp.makeConstraints { $0.size.equalTo(40) }
        let heading = UILabel.make("选择职业测评", size: 22, weight: .bold, color: AppTheme.current.foreground)
        let header = UIStackView(arrangedSubviews: [back, heading, UIView()]); header.alignment = .center; header.spacing = 10; content.addArrangedSubview(header)
        let note = UILabel.make("从感兴趣的测试开始，结果仅用于自我探索", size: 12, color: AppTheme.current.secondaryText); content.addArrangedSubview(note)
        CareerTest.all.enumerated().forEach { index, test in content.addArrangedSubview(testCard(test, tag: index)) }
    }

    private func testCard(_ test: CareerTest, tag: Int) -> UIControl {
        let card = UIControl(); card.tag = tag; card.backgroundColor = test.color; card.round(20); card.addTarget(self, action: #selector(openTest(_:)), for: .touchUpInside); card.snp.makeConstraints { $0.height.equalTo(138) }
        let icon = UIImageView(image: UIImage(systemName: test.icon)); icon.tintColor = .nhBlack; icon.contentMode = .scaleAspectFit
        let title = UILabel.make(test.title, size: 20, weight: .bold, color: .nhBlack)
        let subtitle = UILabel.make(test.subtitle, size: 11, color: UIColor.nhBlack.withAlphaComponent(0.58)); subtitle.numberOfLines = 2
        let duration = UILabel.make(test.duration, size: 10, weight: .semibold, color: UIColor.nhBlack.withAlphaComponent(0.5))
        let arrow = UIImageView(image: UIImage(systemName: "arrow.up.right")); arrow.tintColor = UIColor.nhBlack.withAlphaComponent(0.5)
        [icon, title, subtitle, duration, arrow].forEach(card.addSubview)
        icon.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(17); $0.size.equalTo(28) }
        arrow.snp.makeConstraints { $0.top.trailing.equalToSuperview().inset(18); $0.size.equalTo(20) }
        title.snp.makeConstraints { $0.leading.equalTo(icon); $0.top.equalTo(icon.snp.bottom).offset(17) }
        subtitle.snp.makeConstraints { $0.leading.equalTo(title); $0.top.equalTo(title.snp.bottom).offset(5); $0.trailing.lessThanOrEqualToSuperview().inset(18) }
        duration.snp.makeConstraints { $0.trailing.bottom.equalToSuperview().inset(16) }
        return card
    }

    @objc private func openTest(_ sender: UIControl) { navigationController?.pushViewController(CareerAssessmentViewController(test: CareerTest.all[sender.tag]), animated: true) }
    @objc private func close() { navigationController?.popViewController(animated: true) }
}

final class CareerAssessmentViewController: ThemedViewController {
    private let test: CareerTest
    private var index = 0
    private var scores = [0, 0, 0]
    private let progress = UIProgressView(progressViewStyle: .default)
    private let count = UILabel.make(size: 11)
    private let question = UILabel.make(size: 27, weight: .bold)
    private let answers = UIStackView()

    fileprivate init(test: CareerTest) { self.test = test; super.init(nibName: nil, bundle: nil); hidesBottomBarWhenPushed = true }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        let content = UIStackView(); content.axis = .vertical; content.spacing = 18; view.addSubview(content); content.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide).offset(18); $0.leading.trailing.equalToSuperview().inset(20) }
        let back = UIButton.symbol("chevron.left", tint: AppTheme.current.foreground); back.addTarget(self, action: #selector(close), for: .touchUpInside); back.snp.makeConstraints { $0.width.equalTo(40) }
        let heading = UILabel.make(test.title, size: 20, weight: .bold, color: AppTheme.current.foreground); let header = UIStackView(arrangedSubviews: [back,heading,UIView()]); header.spacing = 8; content.addArrangedSubview(header)
        count.textColor = AppTheme.current.secondaryText; content.addArrangedSubview(count); progress.progressTintColor = .nhPurple; progress.trackTintColor = AppTheme.current.surface; content.addArrangedSubview(progress)
        question.textColor = AppTheme.current.foreground; question.numberOfLines = 0; content.addArrangedSubview(question)
        answers.axis = .vertical; answers.spacing = 12; content.addArrangedSubview(answers); showQuestion()
    }
    private func showQuestion() {
        count.text = "QUESTION \(index + 1) / \(test.questions.count)"; progress.setProgress(Float(index + 1) / Float(test.questions.count), animated: true); question.text = test.questions[index].0
        answers.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for (answerIndex, text) in test.questions[index].1.enumerated() { let button = UIButton(type: .system); button.tag = answerIndex; button.setTitle(text, for: .normal); button.setTitleColor(AppTheme.current.foreground, for: .normal); button.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold); button.titleLabel?.numberOfLines = 0; button.contentHorizontalAlignment = .left; button.contentEdgeInsets = UIEdgeInsets(top: 0, left: 18, bottom: 0, right: 18); button.backgroundColor = AppTheme.current.surface; button.round(17); button.addTarget(self, action: #selector(answer(_:)), for: .touchUpInside); button.snp.makeConstraints { $0.height.equalTo(68) }; answers.addArrangedSubview(button) }
    }
    @objc private func answer(_ sender: UIButton) { scores[sender.tag] += 1; if index < test.questions.count - 1 { index += 1; showQuestion() } else { showResult() } }
    private func showResult() { let resultIndex = scores.enumerated().max(by: { $0.element < $1.element })?.offset ?? 0; let outcome = test.results[resultIndex]; let result = AssessmentResultViewController(title: outcome.0, suggestion: outcome.1); navigationController?.pushViewController(result, animated: true) }
    @objc private func close() { navigationController?.popViewController(animated: true) }
}

final class AssessmentResultViewController: ThemedViewController {
    private let resultTitle: String; private let suggestion: String
    init(title: String, suggestion: String) { resultTitle = title; self.suggestion = suggestion; super.init(nibName: nil, bundle: nil); hidesBottomBarWhenPushed = true }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() { super.viewDidLoad(); let card = UIView(); card.backgroundColor = .nhPurple; card.round(26); view.addSubview(card); card.snp.makeConstraints { $0.center.equalToSuperview(); $0.leading.trailing.equalToSuperview().inset(24); $0.height.equalTo(360) }; let icon = UIImageView(image: UIImage(systemName: "sparkles")); icon.tintColor = .nhBlack; let kicker = UILabel.make("你的职业倾向", size: 12, weight: .bold, color: UIColor.nhBlack.withAlphaComponent(0.6)); let title = UILabel.make(resultTitle, size: 34, weight: .bold, color: .nhBlack); let body = UILabel.make(suggestion, size: 15, color: UIColor.nhBlack.withAlphaComponent(0.7)); body.numberOfLines = 0; let done = UIButton(type: .system); done.setTitle("返回发现", for: .normal); done.setTitleColor(.white, for: .normal); done.backgroundColor = .nhBlack; done.round(15); done.addTarget(self, action: #selector(close), for: .touchUpInside); [icon,kicker,title,body,done].forEach(card.addSubview); icon.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(24); $0.size.equalTo(34) }; kicker.snp.makeConstraints { $0.leading.equalTo(icon); $0.top.equalTo(icon.snp.bottom).offset(28) }; title.snp.makeConstraints { $0.leading.equalTo(kicker); $0.top.equalTo(kicker.snp.bottom).offset(8) }; body.snp.makeConstraints { $0.leading.trailing.equalToSuperview().inset(24); $0.top.equalTo(title.snp.bottom).offset(18) }; done.snp.makeConstraints { $0.leading.trailing.bottom.equalToSuperview().inset(22); $0.height.equalTo(50) } }
    @objc private func close() { navigationController?.popToViewController(navigationController!.viewControllers.first(where: { $0 is DiscoverViewController })!, animated: true) }
}

private final class PhotoLoadBucket {
    private var slots: [UIImage?]
    private let lock = NSLock()
    init(count: Int) { slots = Array(repeating: nil, count: count) }
    func set(_ image: UIImage, at index: Int) {
        lock.lock()
        if slots.indices.contains(index) { slots[index] = image }
        lock.unlock()
    }
    var images: [UIImage] {
        lock.lock()
        let values = slots.compactMap { $0 }
        lock.unlock()
        return values
    }
}

private enum CommunityPostStore {
    struct Record: Codable {
        var id: String? = nil
        var body: String
        var imageNames: [String]
    }

    private static let key = "nearhire.community.posts"
    private static let maxPhotos = 3

    static func load() -> [Record] {
        if let data = UserDefaults.standard.data(forKey: key),
           let records = try? JSONDecoder().decode([Record].self, from: data) {
            return records
        }
        let legacy = UserDefaults.standard.stringArray(forKey: key) ?? []
        return legacy.map { Record(body: $0, imageNames: []) }
    }

    static func save(_ records: [Record]) {
        guard let data = try? JSONEncoder().encode(records) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    static func saveImages(_ images: [UIImage]) -> [String] {
        images.prefix(maxPhotos).compactMap { image in
            guard let data = downsample(image).jpegData(compressionQuality: 0.82) else { return nil }
            let name = UUID().uuidString + ".jpg"
            let url = folder.appendingPathComponent(name)
            do {
                try data.write(to: url, options: .atomic)
                return name
            } catch {
                return nil
            }
        }
    }

    static func loadImage(named name: String) -> UIImage? {
        let url = folder.appendingPathComponent(name)
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        return UIImage(contentsOfFile: url.path)
    }

    static func removeImages(named names: [String]) {
        names.forEach { try? FileManager.default.removeItem(at: folder.appendingPathComponent($0)) }
    }

    private static var folder: URL {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("community-images", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private static func downsample(_ image: UIImage, maxSide: CGFloat = 1280) -> UIImage {
        let size = image.size
        guard size.width > 1, size.height > 1 else { return image }
        let scale = min(1, maxSide / max(size.width, size.height))
        guard scale < 0.99 else { return image }
        let newSize = CGSize(width: floor(size.width * scale), height: floor(size.height * scale))
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}

@MainActor
private final class CommunityZoomImageView: UIImageView {
    init(image: UIImage) {
        super.init(image: image)
        isUserInteractionEnabled = true
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openPreview)))
    }

    required init?(coder: NSCoder) { fatalError() }

    @objc private func openPreview() {
        var responder: UIResponder? = self
        while let current = responder {
            if let controller = current as? UIViewController {
                controller.present(CommunityImagePreviewController(image: image), animated: true)
                return
            }
            responder = current.next
        }
    }
}

private final class CommunityImagePreviewController: UIViewController, UIScrollViewDelegate {
    private let previewImage: UIImage?
    private let scrollView = UIScrollView()
    private let imageView = UIImageView()

    init(image: UIImage?) {
        previewImage = image
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        scrollView.delegate = self
        scrollView.minimumZoomScale = 1
        scrollView.maximumZoomScale = 4
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)
        imageView.image = previewImage
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = true
        scrollView.addSubview(imageView)
        let close = UIButton.symbol("xmark", pointSize: 17, tint: .white)
        close.backgroundColor = UIColor.black.withAlphaComponent(0.55)
        close.round(20)
        close.accessibilityLabel = "关闭图片"
        close.addTarget(self, action: #selector(closePreview), for: .touchUpInside)
        view.addSubview(close)
        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }
        imageView.snp.makeConstraints { $0.edges.equalTo(scrollView.contentLayoutGuide); $0.size.equalTo(scrollView.frameLayoutGuide) }
        close.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide).offset(12); $0.trailing.equalToSuperview().inset(16); $0.size.equalTo(40) }
        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(toggleZoom(_:)))
        doubleTap.numberOfTapsRequired = 2
        imageView.addGestureRecognizer(doubleTap)
    }

    func viewForZooming(in scrollView: UIScrollView) -> UIView? { imageView }

    @objc private func toggleZoom(_ gesture: UITapGestureRecognizer) {
        guard gesture.state == .ended else { return }
        if scrollView.zoomScale > 1 {
            scrollView.setZoomScale(1, animated: true)
        } else {
            let point = gesture.location(in: imageView)
            let size = CGSize(width: scrollView.bounds.width / 2.5, height: scrollView.bounds.height / 2.5)
            scrollView.zoom(to: CGRect(x: point.x - size.width / 2, y: point.y - size.height / 2, width: size.width, height: size.height), animated: true)
        }
    }

    @objc private func closePreview() { dismiss(animated: true) }
}

@MainActor
private func communityImageStrip(names: [String], itemSize: CGSize, radius: CGFloat, singleWidth: CGFloat? = nil) -> UIScrollView? {
    let images = names.compactMap(CommunityPostStore.loadImage(named:))
    guard !images.isEmpty else { return nil }
    let scroll = UIScrollView()
    scroll.showsHorizontalScrollIndicator = false
    scroll.alwaysBounceHorizontal = images.count > 1
    scroll.isDirectionalLockEnabled = true
    scroll.clipsToBounds = true
    let row = UIStackView()
    row.axis = .horizontal
    row.spacing = 10
    scroll.addSubview(row)
    row.snp.makeConstraints { make in
        make.edges.equalTo(scroll.contentLayoutGuide)
        make.height.equalTo(scroll.frameLayoutGuide)
    }
    let size = images.count == 1 && singleWidth != nil ? CGSize(width: singleWidth ?? itemSize.width, height: itemSize.height) : itemSize
    images.forEach { image in
        let view = CommunityZoomImageView(image: image)
        view.contentMode = .scaleAspectFill
        view.clipsToBounds = true
        view.round(radius)
        view.snp.makeConstraints { $0.size.equalTo(size) }
        row.addArrangedSubview(view)
    }
    return scroll
}

final class CommunityViewController: ThemedViewController {
    private let stack = UIStackView()
    private let preset = [("林小满", "iOS 开发 · 3 年经验", "面试复盘", "今天完成了第一次 iOS 面试，建议大家提前准备一个最熟悉的项目，重点讲清楚自己解决了什么问题。", "深圳 · 2 小时前"), ("陈一川", "产品设计师", "通勤选择", "拿到两个机会后，我把薪资、通勤时间和成长空间一起列出来比较，决定会清楚很多。", "广州 · 今天"), ("周周", "内容运营", "简历建议", "项目经历尽量写结果，不只是写做了什么。能量化的数据会让内容更有说服力。", "杭州 · 昨天")]
    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) { super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil); hidesBottomBarWhenPushed = true }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() { super.viewDidLoad(); let scroll = UIScrollView(); view.addSubview(scroll); scroll.addSubview(stack); stack.axis = .vertical; stack.spacing = 12; scroll.snp.makeConstraints { $0.edges.equalToSuperview() }; stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(18); $0.width.equalToSuperview().offset(-36) }; reload() }
    private func reload() { stack.arrangedSubviews.forEach { $0.removeFromSuperview() }; let back = UIButton.symbol("chevron.left", tint: AppTheme.current.foreground); back.addTarget(self, action: #selector(close), for: .touchUpInside); back.snp.makeConstraints { $0.width.equalTo(40) }; let title = UILabel.make("求职社区", size: 26, weight: .bold, color: AppTheme.current.foreground); let add = UIButton.symbol("square.and.pencil", tint: AppTheme.current.foreground); add.addTarget(self, action: #selector(createPost), for: .touchUpInside); add.snp.makeConstraints { $0.width.equalTo(40) }; stack.addArrangedSubview(UIStackView(arrangedSubviews: [back,title,UIView(),add])); let local = CommunityPostStore.load(); local.reversed().forEach { stack.addArrangedSubview(postCard(author: AppStore.shared.profile.name, role: AppStore.shared.profile.targetRole, topic: "我的分享", body: $0.body, meta: "仅保存在本机", imageNames: $0.imageNames, isMine: true, recordID: $0.id)) }; preset.forEach { stack.addArrangedSubview(postCard(author: $0.0, role: $0.1, topic: $0.2, body: $0.3, meta: $0.4, imageNames: [], isMine: false, recordID: nil)) } }
    private func postCard(author: String, role: String, topic: String, body: String, meta: String, imageNames: [String], isMine: Bool, recordID: String?) -> UIView {
        let card = UIControl(); card.backgroundColor = AppTheme.current.surface; card.round(19)
        card.addAction(UIAction { [weak self] _ in self?.openPost(author: author, role: role, topic: topic, body: body, meta: meta, imageNames: imageNames, isMine: isMine) }, for: .touchUpInside)
        let avatar = UIImageView(); avatar.backgroundColor = isMine ? .nhPurple : [.nhBlue, .nhOrange, .nhPurple][abs(author.count) % 3]; avatar.contentMode = .scaleAspectFill; avatar.round(22)
        if isMine, let image = AppStore.shared.avatarImage { avatar.image = image } else { let initials = UILabel.make(String(author.prefix(1)), size: 15, weight: .bold, color: .nhBlack); initials.textAlignment = .center; avatar.addSubview(initials); initials.snp.makeConstraints { $0.edges.equalToSuperview() } }
        let authorLabel = UILabel.make(author, size: 14, weight: .bold, color: AppTheme.current.foreground)
        let roleLabel = UILabel.make(role, size: 10, color: AppTheme.current.secondaryText)
        let identity = UIStackView(arrangedSubviews: [authorLabel, roleLabel]); identity.axis = .vertical; identity.spacing = 2
        let report = UIButton.symbol("ellipsis", pointSize: 15, tint: AppTheme.current.secondaryText)
        report.showsMenuAsPrimaryAction = true
        if isMine {
            report.menu = UIMenu(children: [UIAction(title: "删除动态", image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] _ in
                self?.confirmDeletePost(recordID: recordID, body: body, imageNames: imageNames)
            }])
        } else {
            report.menu = UIMenu(children: [UIAction(title: "举报并隐藏", image: UIImage(systemName: "exclamationmark.bubble"), attributes: .destructive) { _ in card.isHidden = true }])
        }
        let topicLabel = PillLabel(text: topic, background: UIColor.nhPurple.withAlphaComponent(0.24), textColor: AppTheme.current.foreground)
        let bodyLabel = UILabel.make(body, size: 14, color: AppTheme.current.foreground); bodyLabel.numberOfLines = 0
        let metaLabel = UILabel.make(meta, size: 10, color: AppTheme.current.secondaryText)
        let like = actionButton("heart", "赞"); like.addAction(UIAction { action in let button = action.sender as? UIButton; button?.isSelected.toggle(); button?.setImage(UIImage(systemName: button?.isSelected == true ? "heart.fill" : "heart"), for: .normal); button?.tintColor = button?.isSelected == true ? .nhPurple : AppTheme.current.secondaryText }, for: .touchUpInside)
        let comment = actionButton("bubble.left", "评论"); comment.addAction(UIAction { [weak self] _ in self?.openPost(author: author, role: role, topic: topic, body: body, meta: meta, imageNames: imageNames, isMine: isMine) }, for: .touchUpInside)
        let save = actionButton("bookmark", "收藏"); save.addAction(UIAction { action in let button = action.sender as? UIButton; button?.isSelected.toggle(); button?.setImage(UIImage(systemName: button?.isSelected == true ? "bookmark.fill" : "bookmark"), for: .normal); let color: UIColor = button?.isSelected == true ? .nhPurple : AppTheme.current.secondaryText; button?.tintColor = color; button?.setTitleColor(color, for: .normal) }, for: .touchUpInside)
        let actions = UIStackView(arrangedSubviews: [like,comment,save,UIView()]); actions.spacing = 18
        [avatar,identity,report,topicLabel,bodyLabel,metaLabel,actions].forEach(card.addSubview)
        avatar.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(16); $0.size.equalTo(44) }
        identity.snp.makeConstraints { $0.leading.equalTo(avatar.snp.trailing).offset(11); $0.centerY.equalTo(avatar) }
        report.snp.makeConstraints { $0.top.trailing.equalToSuperview().inset(12); $0.size.equalTo(32) }
        topicLabel.snp.makeConstraints { $0.top.equalTo(avatar.snp.bottom).offset(14); $0.leading.equalTo(avatar) }
        bodyLabel.snp.makeConstraints { $0.top.equalTo(topicLabel.snp.bottom).offset(12); $0.leading.trailing.equalToSuperview().inset(16) }
        if let strip = communityImageStrip(
            names: imageNames,
            itemSize: CGSize(width: 220, height: 180),
            radius: 14,
            singleWidth: UIScreen.main.bounds.width - 68
        ) {
            card.addSubview(strip)
            strip.snp.makeConstraints { $0.top.equalTo(bodyLabel.snp.bottom).offset(12); $0.leading.trailing.equalToSuperview().inset(16); $0.height.equalTo(180) }
            metaLabel.snp.makeConstraints { $0.top.equalTo(strip.snp.bottom).offset(12); $0.leading.equalTo(bodyLabel) }
        } else {
            metaLabel.snp.makeConstraints { $0.top.equalTo(bodyLabel.snp.bottom).offset(12); $0.leading.equalTo(bodyLabel) }
        }
        actions.snp.makeConstraints { $0.top.equalTo(metaLabel.snp.bottom).offset(13); $0.leading.trailing.equalToSuperview().inset(14); $0.bottom.equalToSuperview().inset(12); $0.height.equalTo(32) }
        return card
    }
    private func actionButton(_ icon: String, _ title: String) -> UIButton { let button = UIButton(type: .custom); button.setImage(UIImage(systemName: icon), for: .normal); button.setTitle(" \(title)", for: .normal); button.tintColor = AppTheme.current.secondaryText; button.setTitleColor(AppTheme.current.secondaryText, for: .normal); button.setTitleColor(.nhPurple, for: .selected); button.backgroundColor = .clear; button.adjustsImageWhenHighlighted = true; button.titleLabel?.font = .systemFont(ofSize: 11, weight: .medium); return button }
    private func openPost(author: String, role: String, topic: String, body: String, meta: String, imageNames: [String], isMine: Bool) { navigationController?.pushViewController(CommunityPostDetailViewController(author: author, role: role, topic: topic, body: body, meta: meta, imageNames: imageNames, isMine: isMine), animated: true) }
    @objc private func createPost() {
        let composer = CommunityComposerViewController { [weak self] text, imageNames in
            var posts = CommunityPostStore.load()
            posts.append(.init(id: UUID().uuidString, body: text, imageNames: imageNames))
            CommunityPostStore.save(posts)
            self?.reload()
        }
        navigationController?.pushViewController(composer, animated: true)
    }
    private func confirmDeletePost(recordID: String?, body: String, imageNames: [String]) {
        let alert = UIAlertController(title: "删除这条动态？", message: "删除后无法恢复。", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            var posts = CommunityPostStore.load()
            if let recordID {
                posts.removeAll { $0.id == recordID }
            } else if let index = posts.lastIndex(where: { $0.body == body && $0.imageNames == imageNames }) {
                posts.remove(at: index)
            }
            CommunityPostStore.removeImages(named: imageNames)
            CommunityPostStore.save(posts)
            self?.reload()
        })
        present(alert, animated: true)
    }
    @objc private func close() { navigationController?.popViewController(animated: true) }
}

final class CommunityComposerViewController: ThemedViewController, UITextViewDelegate, PHPickerViewControllerDelegate {
    private let maxPhotos = 3
    private let onPublish: (String, [String]) -> Void
    private let textView = UITextView()
    private let placeholder = UILabel.make("分享你的求职经历、问题或心得…", size: 17)
    private let publishButton = UIButton(type: .system)
    private let previewScroll = UIScrollView()
    private let previewRow = UIStackView()
    private let photoCountLabel = UILabel.make("最多 3 张", size: 13)
    private let topicValue = UILabel.make("选择话题", size: 14)
    private let cityValue = UILabel.make(size: 13)
    private let identityRole = UILabel.make(size: 10)
    private var mediaHeightConstraint: Constraint?
    private var selectedCity = AppStore.shared.profile.city
    private var selectedImages: [UIImage] = []

    init(onPublish: @escaping (String, [String]) -> Void) { self.onPublish = onPublish; super.init(nibName: nil, bundle: nil); hidesBottomBarWhenPushed = true }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        let scroll = UIScrollView(); scroll.keyboardDismissMode = .interactive; view.addSubview(scroll)
        let content = UIView(); scroll.addSubview(content); scroll.snp.makeConstraints { $0.edges.equalToSuperview() }; content.snp.makeConstraints { $0.edges.equalToSuperview(); $0.width.equalToSuperview(); $0.height.greaterThanOrEqualTo(view.snp.height) }

        let cancel = UIButton(type: .system); cancel.setTitle("取消", for: .normal); cancel.setTitleColor(AppTheme.current.foreground, for: .normal); cancel.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium); cancel.addTarget(self, action: #selector(close), for: .touchUpInside)
        let title = UILabel.make("发布动态", size: 18, weight: .bold, color: AppTheme.current.foreground)
        publishButton.setTitle("发布", for: .normal); publishButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .bold); publishButton.setTitleColor(.nhBlack, for: .normal); publishButton.backgroundColor = .nhPurple; publishButton.round(14); publishButton.alpha = 0.45; publishButton.isEnabled = false; publishButton.addTarget(self, action: #selector(publish), for: .touchUpInside)
        let header = UIView(); content.addSubview(header); header.addSubview(cancel); header.addSubview(title); header.addSubview(publishButton)
        header.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide).offset(10); $0.leading.trailing.equalToSuperview().inset(18); $0.height.equalTo(44) }
        cancel.snp.makeConstraints { $0.leading.centerY.equalToSuperview(); $0.width.equalTo(54) }
        title.snp.makeConstraints { $0.center.equalToSuperview() }
        publishButton.snp.makeConstraints { $0.trailing.centerY.equalToSuperview(); $0.width.equalTo(66); $0.height.equalTo(38) }

        let avatar = UIImageView(); avatar.backgroundColor = .nhPurple; avatar.contentMode = .scaleAspectFill; avatar.round(22)
        if let image = AppStore.shared.avatarImage { avatar.image = image } else { let initial = UILabel.make(AppStore.shared.profile.initials, size: 14, weight: .bold, color: .nhBlack); initial.textAlignment = .center; avatar.addSubview(initial); initial.snp.makeConstraints { $0.edges.equalToSuperview() } }
        let name = UILabel.make(AppStore.shared.profile.name, size: 14, weight: .bold, color: AppTheme.current.foreground)
        identityRole.text = "\(AppStore.shared.profile.targetRole) · \(selectedCity)"; identityRole.textColor = AppTheme.current.secondaryText
        let identity = UIStackView(arrangedSubviews: [name,identityRole]); identity.axis = .vertical; identity.spacing = 3
        content.addSubview(avatar); content.addSubview(identity); avatar.snp.makeConstraints { $0.top.equalTo(header.snp.bottom).offset(22); $0.leading.equalToSuperview().inset(20); $0.size.equalTo(44) }; identity.snp.makeConstraints { $0.leading.equalTo(avatar.snp.trailing).offset(11); $0.centerY.equalTo(avatar) }

        let editor = UIView(); editor.backgroundColor = AppTheme.current.surface; editor.round(20); content.addSubview(editor); editor.snp.makeConstraints { $0.top.equalTo(avatar.snp.bottom).offset(18); $0.leading.trailing.equalToSuperview().inset(18); $0.height.equalTo(245) }
        textView.delegate = self; textView.backgroundColor = .clear; textView.textColor = AppTheme.current.foreground; textView.tintColor = .nhPurple; textView.font = .systemFont(ofSize: 17); textView.textContainerInset = UIEdgeInsets(top: 17, left: 13, bottom: 17, right: 13); textView.keyboardDismissMode = .interactive
        placeholder.textColor = AppTheme.current.secondaryText; editor.addSubview(textView); editor.addSubview(placeholder); textView.snp.makeConstraints { $0.edges.equalToSuperview() }; placeholder.snp.makeConstraints { $0.top.equalToSuperview().offset(20); $0.leading.equalToSuperview().offset(18) }

        let mediaContainer = UIView(); content.addSubview(mediaContainer); mediaContainer.clipsToBounds = true
        mediaContainer.snp.makeConstraints { $0.top.equalTo(editor.snp.bottom); $0.leading.trailing.equalTo(editor); mediaHeightConstraint = $0.height.equalTo(0).constraint }
        previewScroll.showsHorizontalScrollIndicator = false
        previewScroll.alwaysBounceHorizontal = true
        previewRow.axis = .horizontal
        previewRow.spacing = 10
        mediaContainer.addSubview(previewScroll)
        previewScroll.addSubview(previewRow)
        previewScroll.snp.makeConstraints { $0.top.equalToSuperview().offset(14); $0.leading.trailing.equalToSuperview(); $0.height.equalTo(96) }
        previewRow.snp.makeConstraints { make in
            make.edges.equalTo(previewScroll.contentLayoutGuide)
            make.height.equalTo(previewScroll.frameLayoutGuide)
        }
        photoCountLabel.textColor = AppTheme.current.secondaryText
        let addPhoto = composeRow(icon: "photo", title: "添加图片", valueLabel: photoCountLabel); addPhoto.addTarget(self, action: #selector(selectPhoto), for: .touchUpInside)
        topicValue.textColor = AppTheme.current.foreground
        let topic = composeRow(icon: "number", title: "选择话题", valueLabel: topicValue); topic.addTarget(self, action: #selector(selectTopic), for: .touchUpInside)
        cityValue.text = selectedCity; cityValue.textColor = AppTheme.current.foreground
        let location = composeRow(icon: "location", title: "所在城市", valueLabel: cityValue); location.addTarget(self, action: #selector(selectCity), for: .touchUpInside)
        let settings = UIStackView(arrangedSubviews: [addPhoto,topic,location]); settings.axis = .vertical; settings.backgroundColor = AppTheme.current.surface; settings.round(20); content.addSubview(settings); [addPhoto,topic,location].forEach { $0.snp.makeConstraints { $0.height.equalTo(58) } }; settings.snp.makeConstraints { $0.top.equalTo(mediaContainer.snp.bottom).offset(14); $0.leading.trailing.equalTo(editor) }
        let privacy = UILabel.make("动态和图片仅保存在当前设备，不会上传到服务器。", size: 11, color: AppTheme.current.secondaryText); privacy.numberOfLines = 0; content.addSubview(privacy); privacy.snp.makeConstraints { $0.top.equalTo(settings.snp.bottom).offset(16); $0.leading.trailing.equalTo(settings).inset(4); $0.bottom.lessThanOrEqualToSuperview().inset(30) }
    }

    private func composeRow(icon: String, title: String, value: String) -> UIControl { let label = UILabel.make(value, size: 13, color: AppTheme.current.secondaryText); return composeRow(icon: icon, title: title, valueLabel: label) }
    private func composeRow(icon: String, title: String, valueLabel: UILabel) -> UIControl { let row = UIControl(); let image = UIImageView(image: UIImage(systemName: icon)); image.tintColor = AppTheme.current.foreground; let titleLabel = UILabel.make(title, size: 14, weight: .semibold, color: AppTheme.current.foreground); let arrow = UIImageView(image: UIImage(systemName: "chevron.right")); arrow.tintColor = AppTheme.current.secondaryText; row.addSubview(image); row.addSubview(titleLabel); row.addSubview(valueLabel); row.addSubview(arrow); image.snp.makeConstraints { $0.leading.equalToSuperview().inset(16); $0.centerY.equalToSuperview(); $0.size.equalTo(21) }; titleLabel.snp.makeConstraints { $0.leading.equalTo(image.snp.trailing).offset(12); $0.centerY.equalToSuperview() }; arrow.snp.makeConstraints { $0.trailing.equalToSuperview().inset(16); $0.centerY.equalToSuperview() }; valueLabel.snp.makeConstraints { $0.trailing.equalTo(arrow.snp.leading).offset(-8); $0.centerY.equalToSuperview() }; return row }
    func textViewDidChange(_ textView: UITextView) { let hasText = !textView.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty; placeholder.isHidden = !textView.text.isEmpty; publishButton.isEnabled = hasText; publishButton.alpha = hasText ? 1 : 0.45 }
    @objc private func selectPhoto() {
        let remaining = maxPhotos - selectedImages.count
        guard remaining > 0 else {
            let alert = UIAlertController(title: "最多添加 3 张图片", message: nil, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "知道了", style: .cancel))
            present(alert, animated: true)
            return
        }
        var config = PHPickerConfiguration(photoLibrary: .shared())
        config.filter = .images
        config.selectionLimit = remaining
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        present(picker, animated: true)
    }
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        let providers = results.map(\.itemProvider).filter { $0.canLoadObject(ofClass: UIImage.self) }
        guard !providers.isEmpty else { return }
        let bucket = PhotoLoadBucket(count: providers.count)
        let group = DispatchGroup()
        for (index, provider) in providers.enumerated() {
            group.enter()
            provider.loadObject(ofClass: UIImage.self) { object, _ in
                if let image = object as? UIImage { bucket.set(image, at: index) }
                group.leave()
            }
        }
        group.notify(queue: .main) { [weak self] in
            guard let self else { return }
            let room = self.maxPhotos - self.selectedImages.count
            guard room > 0 else { return }
            self.selectedImages.append(contentsOf: bucket.images.prefix(room))
            self.refreshPhotoPreview()
        }
    }
    @objc private func removePhoto(_ sender: UIButton) {
        guard selectedImages.indices.contains(sender.tag) else { return }
        selectedImages.remove(at: sender.tag)
        refreshPhotoPreview()
    }
    private func refreshPhotoPreview() {
        previewRow.arrangedSubviews.forEach { $0.removeFromSuperview() }
        selectedImages.enumerated().forEach { index, image in
            let thumb = UIImageView(image: image)
            thumb.contentMode = .scaleAspectFill
            thumb.isUserInteractionEnabled = true
            thumb.round(12)
            thumb.snp.makeConstraints { $0.size.equalTo(96) }
            let remove = UIButton(type: .system)
            remove.setImage(UIImage(systemName: "xmark", withConfiguration: UIImage.SymbolConfiguration(pointSize: 10, weight: .bold)), for: .normal)
            remove.tintColor = .white
            remove.backgroundColor = UIColor.black.withAlphaComponent(0.55)
            remove.round(11)
            remove.tag = index
            remove.addTarget(self, action: #selector(removePhoto(_:)), for: .touchUpInside)
            thumb.addSubview(remove)
            remove.snp.makeConstraints { $0.top.trailing.equalToSuperview().inset(4); $0.size.equalTo(22) }
            previewRow.addArrangedSubview(thumb)
        }
        let hasPhotos = !selectedImages.isEmpty
        photoCountLabel.text = hasPhotos ? "已选 \(selectedImages.count)/\(maxPhotos)" : "最多 \(maxPhotos) 张"
        mediaHeightConstraint?.update(offset: hasPhotos ? 124 : 0)
        UIView.animate(withDuration: 0.22) { self.view.layoutIfNeeded() }
    }
    @objc private func selectTopic() { let alert = UIAlertController(title: "选择话题", message: nil, preferredStyle: .actionSheet); ["面试复盘","简历建议","职场日常","求职提问","经验分享"].forEach { value in alert.addAction(UIAlertAction(title: value, style: .default) { [weak self] _ in self?.topicValue.text = value }) }; alert.addAction(UIAlertAction(title: "取消", style: .cancel)); present(alert, animated: true) }
    @objc private func selectCity() { let alert = UIAlertController(title: "选择所在城市", message: nil, preferredStyle: .actionSheet); ["深圳","广州","东莞","佛山","惠州","上海","北京","杭州","成都"].forEach { value in alert.addAction(UIAlertAction(title: value, style: .default) { [weak self] _ in self?.selectedCity = value; self?.cityValue.text = value; self?.identityRole.text = "\(AppStore.shared.profile.targetRole) · \(value)" }) }; alert.addAction(UIAlertAction(title: "取消", style: .cancel)); present(alert, animated: true) }
    @objc private func publish() { let text = textView.text.trimmingCharacters(in: .whitespacesAndNewlines); guard !text.isEmpty else { return }; onPublish(text, CommunityPostStore.saveImages(selectedImages)); navigationController?.popViewController(animated: true) }
    @objc private func close() { navigationController?.popViewController(animated: true) }
}

final class CommunityPostDetailViewController: ThemedViewController, UITextFieldDelegate {
    private let author: String
    private let role: String
    private let topic: String
    private let body: String
    private let meta: String
    private let imageNames: [String]
    private let isMine: Bool
    private let stack = UIStackView()
    private let scrollView = UIScrollView()
    private let commentField = UITextField()
    private let sendButton = UIButton(type: .system)
    private let inputBar = UIView()
    private var inputBottom: Constraint?
    private var commentKey: String { "nearhire.community.comments.\(author).\(topic)" }

    init(author: String, role: String, topic: String, body: String, meta: String, imageNames: [String], isMine: Bool) {
        self.author = author
        self.role = role
        self.topic = topic
        self.body = body
        self.meta = meta
        self.imageNames = imageNames
        self.isMine = isMine
        super.init(nibName: nil, bundle: nil)
        hidesBottomBarWhenPushed = true
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillChange(_:)), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
        inputBottom?.update(offset: 0)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        scrollView.keyboardDismissMode = .interactive
        scrollView.alwaysBounceVertical = true
        let dismissTap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        dismissTap.cancelsTouchesInView = false
        scrollView.addGestureRecognizer(dismissTap)
        view.addSubview(scrollView)
        scrollView.addSubview(stack)
        stack.axis = .vertical
        stack.spacing = 12
        installInputBar()
        scrollView.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview(); $0.bottom.equalTo(inputBar.snp.top) }
        stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 18, left: 18, bottom: 24, right: 18)); $0.width.equalToSuperview().offset(-36) }
        reload()
    }

    private func installInputBar() {
        inputBar.backgroundColor = AppTheme.current.background
        view.addSubview(inputBar)
        let line = UIView()
        line.backgroundColor = AppTheme.current.foreground.withAlphaComponent(0.08)
        let avatar = UIImageView()
        avatar.backgroundColor = .nhPurple
        avatar.contentMode = .scaleAspectFill
        avatar.round(16)
        if let image = AppStore.shared.avatarImage {
            avatar.image = image
        } else {
            let initial = UILabel.make(AppStore.shared.profile.initials, size: 12, weight: .bold, color: .nhBlack)
            initial.textAlignment = .center
            avatar.addSubview(initial)
            initial.snp.makeConstraints { $0.edges.equalToSuperview() }
        }
        let fieldWrap = UIView()
        fieldWrap.backgroundColor = AppTheme.current.surface
        fieldWrap.round(20)
        commentField.borderStyle = .none
        commentField.placeholder = "说点什么..."
        commentField.font = .systemFont(ofSize: 15)
        commentField.textColor = AppTheme.current.foreground
        commentField.tintColor = .nhPurple
        commentField.returnKeyType = .send
        commentField.delegate = self
        commentField.addTarget(self, action: #selector(commentChanged), for: .editingChanged)
        sendButton.setTitle("发送", for: .normal)
        sendButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .bold)
        sendButton.setTitleColor(.nhBlack, for: .normal)
        sendButton.backgroundColor = .nhPurple
        sendButton.round(16)
        sendButton.isEnabled = false
        sendButton.alpha = 0.35
        sendButton.addTarget(self, action: #selector(sendComment), for: .touchUpInside)
        [line, avatar, fieldWrap, sendButton].forEach(inputBar.addSubview)
        fieldWrap.addSubview(commentField)
        inputBar.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            inputBottom = make.bottom.equalTo(view.safeAreaLayoutGuide).constraint
        }
        line.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview(); $0.height.equalTo(1 / UIScreen.main.scale) }
        avatar.snp.makeConstraints { $0.leading.equalToSuperview().inset(16); $0.top.equalToSuperview().offset(10); $0.bottom.equalToSuperview().inset(10); $0.size.equalTo(32) }
        sendButton.snp.makeConstraints { $0.trailing.equalToSuperview().inset(16); $0.centerY.equalTo(avatar); $0.width.equalTo(58); $0.height.equalTo(32) }
        fieldWrap.snp.makeConstraints { $0.leading.equalTo(avatar.snp.trailing).offset(10); $0.trailing.equalTo(sendButton.snp.leading).offset(-10); $0.centerY.equalTo(avatar); $0.height.equalTo(40) }
        commentField.snp.makeConstraints { $0.leading.trailing.equalToSuperview().inset(14); $0.centerY.equalToSuperview() }
    }

    private func reload() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let back = UIButton.symbol("chevron.left", tint: AppTheme.current.foreground)
        back.backgroundColor = AppTheme.current.surface
        back.round(20)
        back.addTarget(self, action: #selector(close), for: .touchUpInside)
        back.snp.makeConstraints { $0.size.equalTo(40) }
        let title = UILabel.make("帖子详情", size: 22, weight: .bold, color: AppTheme.current.foreground)
        let header = UIStackView(arrangedSubviews: [back, title, UIView()])
        header.alignment = .center
        header.spacing = 10
        stack.addArrangedSubview(header)

        let post = UIView()
        post.backgroundColor = AppTheme.current.surface
        post.round(19)
        let identity = UILabel.make("\(author)  ·  \(role)", size: 13, weight: .bold, color: AppTheme.current.foreground)
        let topicLabel = PillLabel(text: topic, background: UIColor.nhPurple.withAlphaComponent(0.24), textColor: AppTheme.current.foreground)
        let bodyLabel = UILabel.make(body, size: 15, color: AppTheme.current.foreground)
        bodyLabel.numberOfLines = 0
        let metaLabel = UILabel.make(meta, size: 10, color: AppTheme.current.secondaryText)
        [identity, topicLabel, bodyLabel, metaLabel].forEach(post.addSubview)
        identity.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview().inset(16) }
        topicLabel.snp.makeConstraints { $0.top.equalTo(identity.snp.bottom).offset(14); $0.leading.equalTo(identity) }
        bodyLabel.snp.makeConstraints { $0.top.equalTo(topicLabel.snp.bottom).offset(13); $0.leading.trailing.equalToSuperview().inset(16) }
        if let strip = communityImageStrip(names: imageNames, itemSize: CGSize(width: 170, height: 190), radius: 14, singleWidth: 230) {
            post.addSubview(strip)
            strip.snp.makeConstraints { $0.top.equalTo(bodyLabel.snp.bottom).offset(14); $0.leading.trailing.equalToSuperview().inset(16); $0.height.equalTo(190) }
            metaLabel.snp.makeConstraints { $0.top.equalTo(strip.snp.bottom).offset(13); $0.leading.bottom.equalToSuperview().inset(16) }
        } else {
            metaLabel.snp.makeConstraints { $0.top.equalTo(bodyLabel.snp.bottom).offset(13); $0.leading.bottom.equalToSuperview().inset(16) }
        }
        stack.addArrangedSubview(post)

        let local = UserDefaults.standard.stringArray(forKey: commentKey) ?? []
        let preset = isMine ? [] : generatedPresetComments()
        let count = preset.count + local.count
        let heading = UILabel.make("共 \(count) 条评论", size: 15, weight: .bold, color: AppTheme.current.foreground)
        stack.addArrangedSubview(heading)
        stack.setCustomSpacing(18, after: post)
        let comments = UIStackView()
        comments.axis = .vertical
        comments.spacing = 0
        local.reversed().forEach { comments.addArrangedSubview(commentRow(author: "我", text: $0, time: "刚刚", isMine: true)) }
        preset.forEach { comments.addArrangedSubview(commentRow(author: $0.0, text: $0.1, time: $0.2, isMine: false)) }
        if count == 0 {
            let empty = UILabel.make("还没有评论，来聊两句吧", size: 13, color: AppTheme.current.secondaryText)
            empty.textAlignment = .center
            empty.snp.makeConstraints { $0.height.equalTo(72) }
            comments.addArrangedSubview(empty)
        }
        stack.addArrangedSubview(comments)
        stack.setCustomSpacing(4, after: heading)
    }

    private func generatedPresetComments() -> [(String, String, String)] {
        let interview = [
            ("阿泽", "项目案例最好按照背景、行动、结果来讲，会清楚很多。"),
            ("Mia", "也可以提前准备一下遇到线上问题时的排查思路。"),
            ("夏天", "刚好最近在准备面试，这条对我很有帮助。"),
            ("木木", "我一般还会准备一个失败案例和复盘。"),
            ("Nora", "表达思路比堆很多技术名词更重要。"),
            ("小顾", "面试前把项目难点写成提纲，现场会从容很多。"),
            ("十一", "我上次就是项目讲得太散，回来后重新整理了一遍。"),
            ("Kiki", "还可以准备几个反问面试官的问题。"),
            ("方糖", "线上问题排查这类题确实经常被问到。"),
            ("北北", "建议提前录一遍自己的回答，能发现很多表达问题。")
        ]
        let commute = [
            ("丸子", "通勤时间真的很影响每天的状态。"),
            ("Kevin", "同感，选择工作不能只看薪资。"),
            ("林深", "我会把每天通勤成本也换算成时间和钱。"),
            ("小满", "成长空间和直属领导也很重要，最好一起考虑。"),
            ("Echo", "一个小时以上的单程通勤真的要慎重。"),
            ("阿青", "可以先在早高峰实际走一次路线再决定。"),
            ("Yuki", "离地铁近和真正通勤方便还是有区别的。"),
            ("石头", "我最后选了薪资低一点但离家近的，现在很庆幸。"),
            ("七月", "如果能弹性上班，通勤压力会小不少。"),
            ("周末", "列表比较这个方法很好，选择会直观很多。")
        ]
        let resume = [
            ("一只鱼", "量化结果这一点很重要，面试官会更容易理解。"),
            ("陈墨", "如果能再补充一下具体过程就更好了。"),
            ("安安", "项目经历写清楚自己的贡献，比罗列职责有效。"),
            ("Leo", "数据不一定只写营收，效率和稳定性提升也可以。"),
            ("小乔", "简历最好针对不同岗位稍微调整关键词。"),
            ("橙子", "控制在一到两页，重点内容会更突出。"),
            ("Rita", "技术栈要和项目成果对应起来，不然容易显得空。"),
            ("阿白", "我改成结果导向以后，收到的面试邀请明显多了。"),
            ("可乐", "动词开头会更有力量，比如负责、优化、推动。"),
            ("南风", "记得检查时间线和项目名称是否前后一致。")
        ]
        let general = [
            ("小乔", "这个经验很实用，先收藏了。"),
            ("Leo", "我最近也遇到了类似的情况。"),
            ("安安", "讲得很清楚，谢谢分享！"),
            ("陈墨", "期待你继续更新后续。"),
            ("夏天", "这条对我很有帮助。"),
            ("Nora", "这个思路值得参考。"),
            ("阿泽", "细节整理得很到位。"),
            ("Mia", "学到了一个新方法。")
        ]
        let pool: [(String, String)]
        switch topic {
        case "面试复盘": pool = interview
        case "通勤选择": pool = commute
        case "简历建议": pool = resume
        default: pool = general
        }
        let times = ["刚刚", "8 分钟前", "17 分钟前", "35 分钟前", "1 小时前", "2 小时前", "今天", "昨天"]
        var seed = body.unicodeScalars.reduce(UInt64(5381)) { ($0 &* 33) &+ UInt64($1.value) }
        seed = author.unicodeScalars.reduce(seed) { ($0 &* 33) &+ UInt64($1.value) }
        let count = min(pool.count, 5 + Int(seed % 4))
        var available = Array(pool.indices)
        var result: [(String, String, String)] = []
        for index in 0..<count {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            let position = Int(seed % UInt64(available.count))
            let item = pool[available.remove(at: position)]
            result.append((item.0, item.1, times[(position + index) % times.count]))
        }
        return result
    }

    private func commentRow(author: String, text: String, time: String, isMine: Bool) -> UIView {
        let row = UIView()
        let avatar = UIImageView()
        avatar.backgroundColor = isMine ? .nhPurple : [.nhBlue, .nhOrange, .nhPurple][abs(author.count) % 3]
        avatar.contentMode = .scaleAspectFill
        avatar.round(16)
        if isMine, let image = AppStore.shared.avatarImage {
            avatar.image = image
        } else {
            let initial = UILabel.make(String(author.prefix(1)), size: 12, weight: .bold, color: .nhBlack)
            initial.textAlignment = .center
            avatar.addSubview(initial)
            initial.snp.makeConstraints { $0.edges.equalToSuperview() }
        }
        let name = UILabel.make(author, size: 12, weight: .semibold, color: AppTheme.current.secondaryText)
        let content = UILabel.make(text, size: 14, color: AppTheme.current.foreground)
        content.numberOfLines = 0
        let timestamp = UILabel.make(time, size: 11, color: AppTheme.current.secondaryText)
        let like = UIButton(type: .custom)
        like.setImage(UIImage(systemName: "heart"), for: .normal)
        like.setImage(UIImage(systemName: "heart.fill"), for: .selected)
        like.tintColor = AppTheme.current.secondaryText
        like.addAction(UIAction { action in
            let button = action.sender as? UIButton
            button?.isSelected.toggle()
            button?.tintColor = button?.isSelected == true ? .nhPink : AppTheme.current.secondaryText
        }, for: .touchUpInside)
        let report = UIButton.symbol("ellipsis", pointSize: 13, tint: AppTheme.current.secondaryText)
        report.showsMenuAsPrimaryAction = true
        report.accessibilityLabel = "评论操作"
        report.menu = UIMenu(children: [UIAction(title: "举报评论", image: UIImage(systemName: "exclamationmark.bubble"), attributes: .destructive) { [weak self, weak row] _ in self?.confirmReport(row) }])
        let separator = UIView()
        separator.backgroundColor = AppTheme.current.foreground.withAlphaComponent(0.06)
        [avatar, name, content, timestamp, like, report, separator].forEach(row.addSubview)
        avatar.snp.makeConstraints { $0.top.equalToSuperview().offset(14); $0.leading.equalToSuperview(); $0.size.equalTo(32) }
        like.snp.makeConstraints { $0.top.equalTo(avatar); $0.trailing.equalToSuperview(); $0.size.equalTo(28) }
        report.snp.makeConstraints { $0.centerY.equalTo(like); $0.trailing.equalTo(like.snp.leading).offset(-2); $0.size.equalTo(28) }
        name.snp.makeConstraints { $0.top.equalTo(avatar); $0.leading.equalTo(avatar.snp.trailing).offset(10); $0.trailing.lessThanOrEqualTo(report.snp.leading).offset(-8) }
        content.snp.makeConstraints { $0.top.equalTo(name.snp.bottom).offset(4); $0.leading.equalTo(name); $0.trailing.equalTo(report.snp.leading).offset(-8) }
        timestamp.snp.makeConstraints { $0.top.equalTo(content.snp.bottom).offset(6); $0.leading.equalTo(name); $0.bottom.equalToSuperview().inset(14) }
        separator.snp.makeConstraints { $0.leading.equalTo(name); $0.trailing.bottom.equalToSuperview(); $0.height.equalTo(1 / UIScreen.main.scale) }
        return row
    }

    private func confirmReport(_ card: UIView?) {
        let alert = UIAlertController(title: "举报这条评论？", message: "举报后，这条评论将在当前页面隐藏。", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "举报并隐藏", style: .destructive) { _ in card?.isHidden = true })
        present(alert, animated: true)
    }

    @objc private func commentChanged() {
        let hasText = !(commentField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        sendButton.isEnabled = hasText
        sendButton.alpha = hasText ? 1 : 0.35
    }

    @objc private func sendComment() {
        let text = commentField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !text.isEmpty else { return }
        var comments = UserDefaults.standard.stringArray(forKey: commentKey) ?? []
        comments.append(text)
        UserDefaults.standard.set(comments, forKey: commentKey)
        commentField.text = nil
        commentChanged()
        view.endEditing(true)
        reload()
        view.layoutIfNeeded()
        if stack.arrangedSubviews.count > 2 {
            let heading = stack.arrangedSubviews[2]
            let rect = heading.convert(heading.bounds, to: scrollView)
            scrollView.scrollRectToVisible(rect.insetBy(dx: 0, dy: -8), animated: true)
        }
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        sendComment()
        return false
    }

    @objc private func keyboardWillChange(_ note: Notification) {
        guard let frame = (note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue else { return }
        let duration = (note.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double) ?? 0.25
        let end = view.convert(frame, from: nil)
        let covered = max(0, view.bounds.maxY - end.minY - view.safeAreaInsets.bottom)
        inputBottom?.update(offset: -covered)
        UIView.animate(withDuration: duration) { self.view.layoutIfNeeded() }
    }

    @objc private func dismissKeyboard() { view.endEditing(true) }
    @objc private func close() { navigationController?.popViewController(animated: true) }
}
