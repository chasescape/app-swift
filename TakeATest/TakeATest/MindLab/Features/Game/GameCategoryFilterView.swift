//
//  CategoryFilterView.swift
//  MindLab
//
//  Horizontal category chips — shared by Test list & Game list.
//

import UIKit

protocol CategoryFilterViewDelegate: AnyObject {
    func categoryFilter(_ view: CategoryFilterView, didSelect categoryId: String?)
}

final class CategoryFilterView: UIView {

    weak var delegate: CategoryFilterViewDelegate?

    private var categories: [any CategoryItem] = []
    private var selectedId: String?

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
        layout.minimumInteritemSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.showsHorizontalScrollIndicator = false
        cv.backgroundColor = .clear
        cv.dataSource = self
        cv.delegate = self
        cv.register(CategoryChipCell.self, forCellWithReuseIdentifier: CategoryChipCell.reuseId)
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(collectionView)
        collectionView.pinToEdges(of: self)
        heightAnchor.constraint(equalToConstant: 44).isActive = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(categories: [any CategoryItem], selectedId: String? = nil) {
        self.categories = categories
        self.selectedId = selectedId
        collectionView.reloadData()
    }
}

extension CategoryFilterView: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        categories.count + 1
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CategoryChipCell.reuseId, for: indexPath) as! CategoryChipCell
        if indexPath.item == 0 {
            cell.configure(title: "全部", selected: selectedId == nil)
        } else {
            let item = categories[indexPath.item - 1]
            cell.configure(title: item.name, selected: selectedId == item.id)
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedId = indexPath.item == 0 ? nil : categories[indexPath.item - 1].id
        collectionView.reloadData()
        delegate?.categoryFilter(self, didSelect: selectedId)
    }
}

private final class CategoryChipCell: UICollectionViewCell {
    static let reuseId = "CategoryChipCell"
    private let label = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(label)
        contentView.layer.cornerRadius = 16
        contentView.layer.borderWidth = 1
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            label.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            label.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            label.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(title: String, selected: Bool) {
        label.text = title
        contentView.backgroundColor = selected ? .label : .clear
        label.textColor = selected ? .systemBackground : .label
        contentView.layer.borderColor = UIColor.separator.cgColor
    }
}
