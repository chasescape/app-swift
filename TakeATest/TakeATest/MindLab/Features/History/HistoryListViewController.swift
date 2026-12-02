import UIKit
import Combine

final class HistoryListViewController: BaseViewController {
    var onSelectRecord: ((HistoryRecord) -> Void)?
    var onRetake: ((HistoryRecord) -> Void)?

    private let viewModel: HistoryViewModel
    private var cancellables = Set<AnyCancellable>()
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let emptyStateCard = UIView()
    private let emptyStateLabel = UILabel()
    private var records: [HistoryRecord] = []
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日"
        return formatter
    }()

    init(viewModel: HistoryViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func setupUI() {
        view.backgroundColor = .white

        let backButton = BackButton(type: .system)
        backButton.addTarget(self, action: #selector(didTapBack), for: .touchUpInside)

        let titleLabel = UILabel()
        titleLabel.text = "测试报告"
        titleLabel.font = UIFont(name: "PingFangSC-Semibold", size: 17) ?? .systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textColor = UIColor(hex: 0x151515)
        titleLabel.textAlignment = .center

        [backButton, titleLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }

        tableView.backgroundColor = .white
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(TestReportCell.self, forCellReuseIdentifier: TestReportCell.reuseId)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.contentInset = UIEdgeInsets(top: 8, left: 0, bottom: 24, right: 0)
        view.addSubview(tableView)

        emptyStateCard.backgroundColor = UIColor(hex: 0xDFF5FF)
        emptyStateCard.layer.cornerRadius = 20
        emptyStateCard.layer.cornerCurve = .continuous
        emptyStateCard.isHidden = true
        emptyStateCard.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyStateCard)

        emptyStateLabel.text = "暂无测试报告"
        emptyStateLabel.font = UIFont(name: "PingFangSC-Medium", size: 15) ?? .systemFont(ofSize: 15, weight: .medium)
        emptyStateLabel.textColor = UIColor(hex: 0x6F7C85)
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false
        emptyStateCard.addSubview(emptyStateLabel)

        NSLayoutConstraint.activate([
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),

            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),

            tableView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            emptyStateCard.topAnchor.constraint(equalTo: tableView.topAnchor, constant: 14),
            emptyStateCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            emptyStateCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            emptyStateCard.heightAnchor.constraint(equalToConstant: 88),
            emptyStateLabel.centerXAnchor.constraint(equalTo: emptyStateCard.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: emptyStateCard.centerYAnchor)
        ])
    }

    override func bindViewModel() {
        viewModel.$records
            .receive(on: DispatchQueue.main)
            .sink { [weak self] list in
                guard let self else { return }
                self.records = list
                self.tableView.isHidden = list.isEmpty
                self.emptyStateCard.isHidden = !list.isEmpty
                self.tableView.reloadData()
            }
            .store(in: &cancellables)

        viewModel.$viewState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self else { return }
                switch state {
                case .failed(let msg):
                    self.showError(title: "加载失败", message: msg, retry: {
                        self.viewModel.load()
                    })
                case .loading:
                    self.showLoading()
                default:
                    self.hideStateOverlay()
                }
            }
            .store(in: &cancellables)

        viewModel.load()
    }

    @objc private func didTapBack() {
        navigationController?.popViewController(animated: true)
    }
}

extension HistoryListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { records.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: TestReportCell.reuseId, for: indexPath) as! TestReportCell
        let record = records[indexPath.row]
        cell.render(title: record.title, dateText: dateFormatter.string(from: record.finishedAt))
        cell.onOpen = { [weak self] in self?.onSelectRecord?(record) }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        onSelectRecord?(records[indexPath.row])
    }
}

private final class TestReportCell: UITableViewCell {
    static let reuseId = "TestReportCell"
    var onOpen: (() -> Void)?

    private let card = UIView()
    private let iconWrap = UIView()
    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let dateLabel = UILabel()
    private let openButton = UIButton(type: .system)

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        card.backgroundColor = UIColor(hex: 0xDFF5FF)
        card.layer.cornerRadius = 20
        card.layer.cornerCurve = .continuous
        card.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(card)

        iconWrap.backgroundColor = .clear
        iconWrap.translatesAutoresizingMaskIntoConstraints = false
        iconView.image = UIImage(named: "ReportIcon")
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconWrap.addSubview(iconView)

        titleLabel.font = UIFont(name: "PingFangSC-Semibold", size: 15) ?? .systemFont(ofSize: 15, weight: .semibold)
        titleLabel.textColor = UIColor(hex: 0x151515)
        dateLabel.font = UIFont(name: "PingFangSC-Regular", size: 12) ?? .systemFont(ofSize: 12)
        dateLabel.textColor = UIColor(hex: 0x6F7C85)
        [titleLabel, dateLabel].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }

        var config = UIButton.Configuration.filled()
        config.title = "看报告"
        config.baseBackgroundColor = .white
        config.baseForegroundColor = UIColor(hex: 0x151515)
        config.cornerStyle = .capsule
        config.contentInsets = NSDirectionalEdgeInsets(top: 7, leading: 12, bottom: 7, trailing: 12)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var out = incoming
            out.font = UIFont(name: "PingFangSC-Medium", size: 13) ?? .systemFont(ofSize: 13, weight: .medium)
            return out
        }
        openButton.configuration = config
        openButton.addTarget(self, action: #selector(didTapOpen), for: .touchUpInside)
        openButton.translatesAutoresizingMaskIntoConstraints = false

        [iconWrap, titleLabel, dateLabel, openButton].forEach { card.addSubview($0) }
        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            card.heightAnchor.constraint(equalToConstant: 88),

            iconWrap.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            iconWrap.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            iconWrap.widthAnchor.constraint(equalToConstant: 38),
            iconWrap.heightAnchor.constraint(equalToConstant: 38),
            iconView.centerXAnchor.constraint(equalTo: iconWrap.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconWrap.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 38),
            iconView.heightAnchor.constraint(equalToConstant: 38),

            titleLabel.leadingAnchor.constraint(equalTo: iconWrap.trailingAnchor, constant: 12),
            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 22),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: openButton.leadingAnchor, constant: -8),
            dateLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            dateLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),

            openButton.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
            openButton.centerYAnchor.constraint(equalTo: card.centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func render(title: String, dateText: String) {
        titleLabel.text = title
        dateLabel.text = dateText
    }

    @objc private func didTapOpen() { onOpen?() }
}
