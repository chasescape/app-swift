import UIKit
import Combine

final class TestListViewController: BaseViewController {
    var onSelectTest: ((String, FileOpenSource?) -> Void)?

    private let viewModel: TestListViewModel
    private var cancellables = Set<AnyCancellable>()
    private let headerView = UIView()
    private let backButton = UIButton(type: .system)
    private let titleLabel = UILabel()
    private let headerSeparator = UIView()
    private let categorySeparator = UIView()
    private let categoryStack = UIStackView()
    private lazy var collectionView = makeCollection()
    private var categories: [TestCategory] = []
    private var items: [TestItem] = []
    private var animatedCardIds = Set<String>()
    private var selectedCategoryId: String?

    init(viewModel: TestListViewModel) {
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
        backButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        backButton.tintColor = .black
        backButton.backgroundColor = UIColor(hex: 0xF7F7F7)
        backButton.layer.cornerRadius = 18
        backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)

        titleLabel.text = "分类"
        titleLabel.font = UIFont(name: "PingFangSC-Semibold", size: 16) ?? .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textAlignment = .center
        categoryStack.axis = .vertical
        categoryStack.spacing = 0
        headerSeparator.backgroundColor = UIColor(hex: 0xECEEF1)
        categorySeparator.backgroundColor = UIColor(hex: 0xECEEF1)
        let hairline = 1 / traitCollection.displayScale

        [headerView, headerSeparator, categorySeparator, categoryStack, collectionView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        [backButton, titleLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            headerView.addSubview($0)
        }
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 44),
            backButton.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            backButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),
            titleLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            headerSeparator.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 16),
            headerSeparator.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerSeparator.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerSeparator.heightAnchor.constraint(equalToConstant: hairline),
            categorySeparator.topAnchor.constraint(equalTo: headerSeparator.bottomAnchor),
            categorySeparator.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 88),
            categorySeparator.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            categorySeparator.widthAnchor.constraint(equalToConstant: hairline),
            categoryStack.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 16),
            categoryStack.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            categoryStack.widthAnchor.constraint(equalToConstant: 88),
            collectionView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 16),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 104),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    override func bindViewModel() {
        viewModel.$categories.combineLatest(viewModel.$selectedCategoryId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] categories, selected in
                self?.categories = categories
                self?.selectedCategoryId = selected
                self?.reloadCategories()
            }
            .store(in: &cancellables)
        viewModel.$items
            .receive(on: DispatchQueue.main)
            .sink { [weak self] items in
                self?.items = items
                self?.collectionView.reloadData()
            }
            .store(in: &cancellables)
        Task { await viewModel.load() }
    }

    private func reloadCategories() {
        categoryStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for (index, category) in categories.enumerated() {
            let button = UIButton(type: .system)
            button.tag = index
            button.setTitle(category.name, for: .normal)
            let selected = category.id == selectedCategoryId
            button.titleLabel?.font = UIFont(name: selected ? "PingFangSC-Semibold" : "PingFangSC-Regular", size: 15) ?? .systemFont(ofSize: 15, weight: selected ? .semibold : .regular)
            button.setTitleColor(selected ? UIColor(hex: 0x01AAFF) : UIColor.black.withAlphaComponent(0.8), for: .normal)
            button.backgroundColor = .white
            if selected {
                let marker = UIView()
                marker.backgroundColor = UIColor(hex: 0x14B1FF)
                marker.layer.cornerRadius = 1
                marker.translatesAutoresizingMaskIntoConstraints = false
                button.addSubview(marker)
                NSLayoutConstraint.activate([
                    marker.leadingAnchor.constraint(equalTo: button.leadingAnchor),
                    marker.centerYAnchor.constraint(equalTo: button.centerYAnchor),
                    marker.widthAnchor.constraint(equalToConstant: 4),
                    marker.heightAnchor.constraint(equalToConstant: 16)
                ])
            }
            button.addTarget(self, action: #selector(selectCategory(_:)), for: .touchUpInside)
            categoryStack.addArrangedSubview(button)
            button.heightAnchor.constraint(equalToConstant: 64).isActive = true
        }
    }

    private func makeCollection() -> UICollectionView {
        let layout = UICollectionViewFlowLayout()
        layout.sectionInset = UIEdgeInsets(top: 20, left: 0, bottom: 24, right: 0)
        layout.minimumLineSpacing = 12
        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collection.backgroundColor = .white
        collection.showsVerticalScrollIndicator = false
        collection.showsHorizontalScrollIndicator = false
        collection.dataSource = self
        collection.delegate = self
        collection.register(CategoryTestCardCell.self, forCellWithReuseIdentifier: CategoryTestCardCell.reuseId)
        return collection
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }

    @objc private func selectCategory(_ sender: UIButton) {
        guard categories.indices.contains(sender.tag) else { return }
        Task { await viewModel.selectCategory(categories[sender.tag].id) }
    }
}

extension TestListViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { items.count }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CategoryTestCardCell.reuseId, for: indexPath) as! CategoryTestCardCell
        cell.configure(item: items[indexPath.item], index: indexPath.item)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: collectionView.bounds.width, height: 127)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        AppInteractionFeedback.selection()
        let source = collectionView.cellForItem(at: indexPath).map {
            FileOpenSource.capture($0.contentView, hiddenView: $0)
        }
        onSelectTest?(items[indexPath.item].id, source)
    }

    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        let id = items[indexPath.item].id
        guard animatedCardIds.insert(id).inserted else { return }
        AppInteractionFeedback.animateCompactCardEntrance(cell, index: indexPath.item)
    }

    func collectionView(_ collectionView: UICollectionView, didHighlightItemAt indexPath: IndexPath) {
        if let cell = collectionView.cellForItem(at: indexPath) {
            AppInteractionFeedback.setPressed(true, view: cell)
        }
    }

    func collectionView(_ collectionView: UICollectionView, didUnhighlightItemAt indexPath: IndexPath) {
        if let cell = collectionView.cellForItem(at: indexPath) {
            AppInteractionFeedback.setPressed(false, view: cell)
        }
    }
}

private final class CategoryTestCardCell: UICollectionViewCell {
    static let reuseId = "CategoryTestCardCell"
    private let cardView = RecommendationCardView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        cardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(cardView)
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(item: TestItem, index: Int) {
        let backgrounds = ["img_class_bg_test_blue", "img_class_bg_test_purple", "img_class_bg_test_green", "img_class_bg_test_orange"]
        cardView.configure(.init(
            title: item.title,
            testedText: "👥 \(item.testedCount ?? 0) 人测试",
            actionText: nil,
            background: item.coverURL.map {
                RecommendationCardConfiguration.Background.remote(
                    $0, fallbackImageName: backgrounds[index % backgrounds.count]
                )
            }
                ?? .image(backgrounds[index % backgrounds.count]),
            // 分类列表只展示完整封面，不再额外叠加客户端默认图标。
            artwork: .none,
            cornerRadius: 20,
            titleTopOffset: 48,
            titleFont: .systemFont(ofSize: 18, weight: .black),
            artworkSize: CGSize(width: 92, height: 92),
            artworkOffset: CGPoint(x: -0.5, y: 0)
        ))
    }
}
