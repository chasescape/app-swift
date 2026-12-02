//
//  ProfileViewController.swift
//  MoodKit
//

import UIKit
import Combine

final class ProfileViewController: BaseViewController {
    var onOpenHistory: (() -> Void)?
    var onEditNickname: (() -> Void)?
    var onOpenAbout: (() -> Void)?
    var onOpenPrivacy: (() -> Void)?
    var onOpenTerms: (() -> Void)?
    var onClearData: (() -> Void)?

    private enum Row: Int, CaseIterable {
        case nickname
        case history
        case about
        case privacy
        case terms
        case version
        case clear
    }

    private let viewModel: ProfileViewModel
    private var cancellables = Set<AnyCancellable>()
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)

    init(viewModel: ProfileViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func setupUI() {
        title = "我的"
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        tableView.pinToEdges(of: view)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.reload()
        tableView.reloadData()
    }

    override func bindViewModel() {
        viewModel.$profile
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.tableView.reloadData() }
            .store(in: &cancellables)
    }
}

extension ProfileViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        Row.allCases.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        var config = cell.defaultContentConfiguration()
        cell.accessoryType = .disclosureIndicator
        switch Row(rawValue: indexPath.row)! {
        case .nickname:
            config.text = "昵称"
            config.secondaryText = viewModel.profile.nickname
        case .history:
            config.text = "历史记录"
        case .about:
            config.text = "关于我们"
        case .privacy:
            config.text = "隐私政策"
        case .terms:
            config.text = "用户协议"
        case .version:
            config.text = "版本信息"
            config.secondaryText = viewModel.versionText
            cell.accessoryType = .none
        case .clear:
            config.text = "清除本地数据"
            config.textProperties.color = .systemRed
        }
        cell.contentConfiguration = config
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        switch Row(rawValue: indexPath.row)! {
        case .nickname: onEditNickname?()
        case .history: onOpenHistory?()
        case .about: onOpenAbout?()
        case .privacy: onOpenPrivacy?()
        case .terms: onOpenTerms?()
        case .version: break
        case .clear:
            ConfirmDialogPresenter.present(
                from: self,
                title: "清除本地数据？",
                message: "将删除昵称与历史记录",
                confirmTitle: "清除",
                destructive: true
            ) { [weak self] in
                self?.onClearData?()
            }
        }
    }
}
