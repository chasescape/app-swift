//
//  HistoryListViewController.swift
//  MoodKit
//

import UIKit
import Combine

final class HistoryListViewController: BaseViewController {
    var onSelectRecord: ((HistoryRecord) -> Void)?

    private let viewModel: HistoryViewModel
    private var cancellables = Set<AnyCancellable>()
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let emptyLabel = UILabel()
    private var records: [HistoryRecord] = []
    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    init(viewModel: HistoryViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func setupUI() {
        title = "历史记录"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "清空",
            style: .plain,
            target: self,
            action: #selector(didTapClear)
        )

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        tableView.pinToEdges(of: view)

        emptyLabel.text = "暂无记录"
        emptyLabel.textColor = AppTheme.Color.secondaryText
        emptyLabel.textAlignment = .center
        emptyLabel.font = AppTheme.Font.body(16)
        emptyLabel.isHidden = true
        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyLabel)
        NSLayoutConstraint.activate([
            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    override func bindViewModel() {
        viewModel.$records
            .receive(on: DispatchQueue.main)
            .sink { [weak self] list in
                self?.records = list
                self?.tableView.reloadData()
                self?.emptyLabel.isHidden = !list.isEmpty
                self?.tableView.isHidden = list.isEmpty
            }
            .store(in: &cancellables)

        viewModel.load()
    }

    @objc private func didTapClear() {
        ConfirmDialogPresenter.present(
            from: self,
            title: "清空全部记录？",
            message: nil,
            confirmTitle: "清空",
            destructive: true
        ) { [weak self] in
            self?.viewModel.clearAll()
        }
    }
}

extension HistoryListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { records.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        let record = records[indexPath.row]
        var config = cell.defaultContentConfiguration()
        config.text = record.title
        config.secondaryText = "\(record.resultSummary) · \(dateFormatter.string(from: record.finishedAt))"
        cell.contentConfiguration = config
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        onSelectRecord?(records[indexPath.row])
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .destructive, title: "删除") { [weak self] _, _, done in
            self?.viewModel.delete(id: self?.records[indexPath.row].id ?? "")
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}
