import UIKit
import SnapKit

final class FavoritesViewController: ThemedViewController {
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
        stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 28, left: 18, bottom: 30, right: 18)); $0.width.equalToSuperview().offset(-36) }
        NotificationCenter.default.addObserver(self, selector: #selector(reload), name: .storeDidChange, object: nil)
        reload()
    }

    @objc private func reload() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let jobs = AppStore.shared.allJobs.filter { AppStore.shared.favorites.contains($0.id) }

        let header = PageHeaderView(kicker: "SAVED JOBS", title: "我的收藏", trailing: "\(jobs.count) 个岗位")
        if navigationController?.viewControllers.first !== self {
            let back = UIButton.symbol("chevron.left", tint: AppTheme.current.foreground)
            back.backgroundColor = AppTheme.current.surface
            back.round(20)
            back.accessibilityLabel = "返回"
            back.addTarget(self, action: #selector(goBack), for: .touchUpInside)
            back.snp.makeConstraints { $0.size.equalTo(40) }
            let headerRow = UIStackView(arrangedSubviews: [back, header])
            headerRow.alignment = .center
            headerRow.spacing = 12
            stack.addArrangedSubview(headerRow)
        } else {
            stack.addArrangedSubview(header)
        }
        stack.setCustomSpacing(26, after: stack.arrangedSubviews.last!)
        if jobs.isEmpty {
            let emptyCard = UIView(); emptyCard.backgroundColor = AppTheme.current.surface; emptyCard.round(20); emptyCard.snp.makeConstraints { $0.height.equalTo(230) }
            let icon = UIImageView(image: UIImage(systemName: "bookmark")); icon.tintColor = AppTheme.current.secondaryText; icon.contentMode = .scaleAspectFit
            let empty = UILabel.make("还没有收藏岗位\n去首页看看喜欢的工作吧", size: 15, color: AppTheme.current.secondaryText); empty.numberOfLines = 0; empty.textAlignment = .center
            let browse = UIButton(type: .system); browse.setTitle("浏览同城岗位", for: .normal); browse.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold); browse.setTitleColor(.nhBlack, for: .normal); browse.backgroundColor = .nhPurple; browse.round(14); browse.addTarget(self, action: #selector(goHome), for: .touchUpInside)
            [icon,empty,browse].forEach(emptyCard.addSubview); icon.snp.makeConstraints { $0.top.equalToSuperview().offset(30); $0.centerX.equalToSuperview(); $0.size.equalTo(32) }; empty.snp.makeConstraints { $0.top.equalTo(icon.snp.bottom).offset(14); $0.centerX.equalToSuperview() }; browse.snp.makeConstraints { $0.top.equalTo(empty.snp.bottom).offset(18); $0.centerX.equalToSuperview(); $0.width.equalTo(150); $0.height.equalTo(44) }
            stack.addArrangedSubview(emptyCard)
        } else {
            jobs.forEach { job in
                let card = JobCardView(job: job); card.onFavorite = { [weak self] in self?.reload() }; card.addAction(UIAction { [weak self] _ in self?.navigationController?.pushViewController(JobDetailViewController(job: job), animated: true) }, for: .touchUpInside); stack.addArrangedSubview(card)
            }
        }
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }
    @objc private func goHome() { tabBarController?.selectedIndex = 0 }
}
