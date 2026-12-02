//
//  NavHistoryListView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/31/25.
//

import UIKit
import SnapKit

/// 搜索历史列表组件
/// 使用UICollectionView实现，根据Figma设计
class NavHistoryListView: UIView {
    
    // MARK: - Properties
    
    /// 数据源
    private var dataSource: [LocationInformationModel] = []
    
    /// CollectionView布局
    private lazy var flowLayout: UICollectionViewFlowLayout = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0
        return layout
    }()
    
    /// CollectionView
    private lazy var collectionView: UICollectionView = {
        let cv = UICollectionView(frame: .zero, collectionViewLayout: flowLayout)
        cv.backgroundColor = .clear
        cv.showsVerticalScrollIndicator = false
        cv.showsHorizontalScrollIndicator = false
        cv.delegate = self
        cv.dataSource = self
        cv.register(NavHistoryCell.self, forCellWithReuseIdentifier: "NavHistoryCell")
        return cv
    }()
    
    /// Cell点击回调
    var onCellTapped: ((LocationInformationModel, Int) -> Void)?
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        backgroundColor = .clear
        
        addSubview(collectionView)
        
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    // MARK: - Public Methods
    
    /// 设置数据源
    func setDataSource(_ data: [LocationInformationModel]) {
        self.dataSource = data
        collectionView.reloadData()
    }
    
    /// 添加数据
    func appendData(_ data: LocationInformationModel) {
        dataSource.append(data)
        collectionView.reloadData()
    }
    
    /// 插入数据
    func insertData(_ data: LocationInformationModel, at index: Int) {
        guard index >= 0 && index <= dataSource.count else { return }
        dataSource.insert(data, at: index)
        collectionView.reloadData()
    }
    
    /// 删除数据
    func removeData(at index: Int) {
        guard index >= 0 && index < dataSource.count else { return }
        dataSource.remove(at: index)
        collectionView.reloadData()
    }
    
    /// 清空数据
    func clearData() {
        dataSource.removeAll()
        collectionView.reloadData()
    }
    
    /// 获取数据源
    func getDataSource() -> [LocationInformationModel] {
        return dataSource
    }
    
    /// 获取数据数量
    func getDataCount() -> Int {
        return dataSource.count
    }
}

// MARK: - UICollectionViewDataSource

extension NavHistoryListView: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "NavHistoryCell", for: indexPath) as! NavHistoryCell
        
        let location = dataSource[indexPath.item]
        cell.configure(with: location)
        
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension NavHistoryListView: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        
        let location = dataSource[indexPath.item]
        onCellTapped?(location, indexPath.item)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension NavHistoryListView: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // 根据设计，每个item的宽度填满容器，高度根据内容自适应
        let width = collectionView.bounds.width
        return CGSize(width: width, height: 72)
    }
}

