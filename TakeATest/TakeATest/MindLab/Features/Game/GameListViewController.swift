//
//  GameListViewController.swift
//  MindLab
//

import UIKit
import Combine

final class GameListViewController: BaseViewController {
    var onSelectGame: ((String) -> Void)?

    private let viewModel: GameListViewModel
    private var cancellables = Set<AnyCancellable>()
    private let filterView = CategoryFilterView()
    private lazy var collectionView = makeCollection()
    private var items: [GameItem] = []

    init(viewModel: GameListViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func setupUI() {
        title = "思维游戏"
        filterView.delegate = self
        filterView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(filterView)
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            filterView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            filterView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            filterView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.topAnchor.constraint(equalTo: filterView.bottomAnchor, constant: 8),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    override func bindViewModel() {
        viewModel.$categories
            .receive(on: DispatchQueue.main)
            .sink { [weak self] cats in self?.filterView.configure(categories: cats) }
            .store(in: &cancellables)

        viewModel.$items
            .receive(on: DispatchQueue.main)
            .sink { [weak self] list in
                self?.items = list
                self?.collectionView.reloadData()
            }
            .store(in: &cancellables)

        viewModel.$viewState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self else { return }
                switch state {
                case .loading: self.showLoading()
                case .empty: self.showEmpty(title: "暂无游戏")
                case .failed(let msg):
                    self.showError(title: "加载失败", message: msg, retry: {
                        Task { await self.viewModel.load() }
                    })
                case .loaded, .idle: self.hideStateOverlay()
                }
            }
            .store(in: &cancellables)

        Task { await viewModel.load() }
    }

    private func makeCollection() -> UICollectionView {
        let layout = UICollectionViewFlowLayout()
        layout.sectionInset = UIEdgeInsets(top: 8, left: 16, bottom: 16, right: 16)
        layout.minimumLineSpacing = 12
        layout.itemSize = CGSize(width: UIScreen.main.bounds.width - 32, height: 120)
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.showsVerticalScrollIndicator = false
        cv.showsHorizontalScrollIndicator = false
        cv.dataSource = self
        cv.delegate = self
        cv.register(ContentCardCell.self, forCellWithReuseIdentifier: ContentCardCell.reuseId)
        return cv
    }
}

extension GameListViewController: CategoryFilterViewDelegate {
    func categoryFilter(_ view: CategoryFilterView, didSelect categoryId: String?) {
        Task { await viewModel.selectCategory(categoryId) }
    }
}

extension GameListViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { items.count }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: ContentCardCell.reuseId, for: indexPath) as! ContentCardCell
        cell.configure(items[indexPath.item])
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if let entry = MindGameType.resolve(gameId: items[indexPath.item].id, title: items[indexPath.item].title)?.activityEntry {
            PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
                "activity_name": "思维游戏",
                "activity_state": "点击",
                "activity_entry": entry
            ])
        }
        onSelectGame?(items[indexPath.item].id)
    }
}
