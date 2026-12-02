import UIKit
import SnapKit

final class ProgressViewController: ThemedViewController {
    private let scroll = UIScrollView()
    private let stack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        scroll.contentInsetAdjustmentBehavior = .never
        view.addSubview(scroll); scroll.addSubview(stack); stack.axis = .vertical; stack.spacing = 12
        scroll.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide)
            $0.leading.trailing.bottom.equalToSuperview()
        }
        stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 28, left: 18, bottom: 120, right: 18)); $0.width.equalToSuperview().offset(-36) }
        NotificationCenter.default.addObserver(self, selector: #selector(reload), name: .storeDidChange, object: nil)
        reload()
    }

    @objc private func reload() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let records = AppStore.shared.records
        stack.addArrangedSubview(PageHeaderView(kicker: "JOB JOURNEY", title: "求职进度", trailing: "\(records.count) 条记录"))
        let summary = UIStackView(); summary.spacing = 10
        summary.addArrangedSubview(summaryCard(title: "求职记录", value: "\(records.count)", footnote: "全职投递与兼职报名", color: .nhPurple))
        summary.addArrangedSubview(summaryCard(title: "已收藏", value: "\(AppStore.shared.favorites.count)", footnote: "", color: .nhBlue))
        summary.arrangedSubviews.first?.snp.makeConstraints { $0.width.equalTo(summary.snp.width).multipliedBy(0.62) }
        stack.addArrangedSubview(summary)

        for (id, _) in records.sorted(by: { $0.key < $1.key }) {
            guard let job = AppStore.shared.allJobs.first(where: { $0.id == id }) else { continue }
            let darkTheme = AppTheme.current == .dark
            let cardForeground: UIColor = darkTheme ? .nhBlack : AppTheme.current.foreground
            let button = UIButton(type: .system); button.backgroundColor = darkTheme ? .white : AppTheme.current.surface; button.round(18); button.contentHorizontalAlignment = .fill
            button.addAction(UIAction { [weak self] _ in self?.navigationController?.pushViewController(JobDetailViewController(job: job), animated: true) }, for: .touchUpInside)
            let dot = UIView(); dot.backgroundColor = .nhPurple; dot.round(4); dot.snp.makeConstraints { $0.size.equalTo(8) }
            let state = UILabel.make(job.isPartTime ? "兼职 · 已报名" : "全职 · 已投递", size: 11, weight: .medium, color: cardForeground)
            let statusRow = UIStackView(arrangedSubviews: [dot, state]); statusRow.spacing = 6; statusRow.alignment = .center
            let title = UILabel.make(job.title, size: 19, weight: .bold, color: cardForeground)
            let company = UILabel.make("\(job.company) · \(job.district)", size: 10, color: darkTheme ? UIColor.nhBlack.withAlphaComponent(0.5) : AppTheme.current.secondaryText)
            let labels = UIStackView(arrangedSubviews: [statusRow, UIView(), title, company]); labels.axis = .vertical; labels.alignment = .leading; labels.spacing = 7
            let salary = UILabel.make(job.salary, size: 13, weight: .bold, color: .systemIndigo)
            let more = UIButton.symbol("ellipsis", pointSize: 16, tint: cardForeground); more.showsMenuAsPrimaryAction = true; more.accessibilityLabel = "更多操作"
            more.menu = UIMenu(children: [UIAction(title: "删除记录", image: UIImage(systemName: "trash"), attributes: .destructive) { _ in AppStore.shared.removeRecord(jobID: id) }])
            button.addSubview(labels); button.addSubview(salary); button.addSubview(more)
            labels.snp.makeConstraints { $0.leading.top.bottom.equalToSuperview().inset(17); $0.trailing.lessThanOrEqualTo(salary.snp.leading).offset(-8) }; salary.snp.makeConstraints { $0.top.equalToSuperview().inset(17); $0.trailing.equalTo(more.snp.leading).offset(-5) }; more.snp.makeConstraints { $0.top.trailing.equalToSuperview().inset(12); $0.size.equalTo(32) }
            button.snp.makeConstraints { $0.height.equalTo(126) }; stack.addArrangedSubview(button)
        }

        if records.isEmpty {
            let empty = UIView(); empty.backgroundColor = AppTheme.current.surface; empty.round(20); empty.snp.makeConstraints { $0.height.equalTo(210) }
            let text = UILabel.make("还没有求职记录\n投递全职岗位或报名兼职后会显示在这里", size: 15, color: AppTheme.current.secondaryText); text.numberOfLines = 0; text.textAlignment = .center
            let browse = UIButton(type: .system); browse.setTitle("去找岗位", for: .normal); browse.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold); browse.setTitleColor(.nhBlack, for: .normal); browse.backgroundColor = .nhPurple; browse.round(14); browse.addTarget(self, action: #selector(goHome), for: .touchUpInside)
            empty.addSubview(text); empty.addSubview(browse); text.snp.makeConstraints { $0.top.equalToSuperview().offset(44); $0.centerX.equalToSuperview() }; browse.snp.makeConstraints { $0.top.equalTo(text.snp.bottom).offset(20); $0.centerX.equalToSuperview(); $0.width.equalTo(130); $0.height.equalTo(44) }; stack.addArrangedSubview(empty)
        }
    }

    @objc private func goHome() { tabBarController?.selectedIndex = 0 }

    private func summaryCard(title: String, value: String, footnote: String, color: UIColor) -> UIView {
        let card = UIView(); card.backgroundColor = color; card.round(19); card.snp.makeConstraints { $0.height.equalTo(150) }
        let titleLabel = UILabel.make(title, size: 11, color: .nhBlack), valueLabel = UILabel.make(value, size: 48, weight: .bold, color: .nhBlack), foot = UILabel.make(footnote, size: 10, color: .nhBlack)
        [titleLabel,valueLabel,foot].forEach(card.addSubview); titleLabel.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(18) }; valueLabel.snp.makeConstraints { $0.leading.equalTo(titleLabel); $0.bottom.equalToSuperview().inset(28) }; foot.snp.makeConstraints { $0.leading.equalTo(titleLabel); $0.top.equalTo(valueLabel.snp.bottom) }
        return card
    }
}
