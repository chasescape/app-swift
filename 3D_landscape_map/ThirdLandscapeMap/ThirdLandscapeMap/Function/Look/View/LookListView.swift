//
//  LookListView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/7/26.
//

import UIKit
import SnapKit
import MJRefresh

class LookListView: UIView {
    
    // MARK: - Properties
    
    private lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 36
        view.layer.maskedCorners = [.layerMaxXMinYCorner]
        return view
    }()
    
    private lazy var whiteDesignImageview: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .lookDesignWhite.resizableImage(withCapInsets: .init(top: 0, left: 30, bottom: 0, right: 30), resizingMode: .stretch)
        return imageView
    }()
    
    private lazy var designImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .lookDesign.resizableImage(withCapInsets: .init(top: 0, left: 30, bottom: 0, right: 30), resizingMode: .stretch)
        return imageView
    }()
    
    private lazy var titleImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .lookTitle
        return imageView
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = UIColor(hexString: "#090D17")
        label.text = "大好河山，尽在眼底"
        return label
    }()
    
    /// 数据源
    private var dataSource: [LookTouritModel] = []
    
    /// CollectionView 布局
    private lazy var flowLayout: UICollectionViewFlowLayout = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 10
        layout.minimumInteritemSpacing = 10
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 16, right: 16)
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
        cv.register(LookListItemCell.self, forCellWithReuseIdentifier: "LookListItemCell")
        return cv
    }()
    
    /// Cell 点击回调
    var onCellTapped: ((LookTouritModel, Int) -> Void)?
    
    var loadMoreCallback: (() -> Void)?
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initUI()
        initLoadMore()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func initUI(){
        addSubview(containerView)
        addSubview(whiteDesignImageview)
        addSubview(designImageView)
        addSubview(titleImageView)
        addSubview(titleLabel)
        addSubview(collectionView)
        
        whiteDesignImageview.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
            make.height.equalTo(129)
        }
        
        designImageView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(2)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(129)
        }
        
        containerView.snp.makeConstraints { make in
            make.top.equalTo(34)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        titleImageView.snp.makeConstraints { make in
            make.top.equalTo(43)
            make.leading.equalTo(13)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalTo(titleImageView)
            make.leading.equalTo(titleImageView.snp.trailing).offset(12)
        }
        
        collectionView.snp.makeConstraints { make in
            make.top.equalTo(titleImageView.snp.bottom).offset(13)
            make.leading.trailing.bottom.equalToSuperview()
        }
    }
    
    private func initLoadMore(){
        // 设置下拉加载更多
        let footer = MJRefreshAutoNormalFooter { [weak self] in
            self?.loadMoreCallback?()
        }
        footer.setTitle("正在加载更多的数据...", for: .refreshing)
        footer.setTitle("已经全部加载完毕", for: .noMoreData)
        footer.setTitle("点击或上拉加载更多", for: .idle)
        footer.setTitle("松开立即加载更多", for: .pulling)
        footer.stateLabel?.font = UIFont.systemFont(ofSize: 14)
        footer.stateLabel?.textColor = UIColor.black.withAlphaComponent(0.6)
        collectionView.mj_footer = footer
    }
    
    func handleLoadMore(isHasMore: Bool){
        if isHasMore{
            self.collectionView.mj_footer?.endRefreshing()
        }else{
            self.collectionView.mj_footer?.endRefreshingWithNoMoreData()
        }
    }
    
    // MARK: - Public Methods
    
    /// 设置数据源
    /// - Parameter data: 数据数组
    func setDataSource(_ data: [LookTouritModel]) {
        self.dataSource = data
        collectionView.reloadData()
    }
    
    /// 添加数据
    /// - Parameter data: 数据项
    func appendData(_ data: LookTouritModel) {
        dataSource.append(data)
        collectionView.reloadData()
    }
    
    /// 插入数据
    /// - Parameters:
    ///   - data: 数据项
    ///   - index: 插入位置
    func insertData(_ data: LookTouritModel, at index: Int) {
        guard index >= 0 && index <= dataSource.count else { return }
        dataSource.insert(data, at: index)
        collectionView.reloadData()
    }
    
    /// 删除数据
    /// - Parameter index: 删除位置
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
    /// - Returns: 数据数组
    func getDataSource() -> [LookTouritModel] {
        return dataSource
    }
    
    /// 获取数据数量
    /// - Returns: 数据数量
    func getDataCount() -> Int {
        return dataSource.count
    }
}

// MARK: - UICollectionViewDataSource

extension LookListView: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "LookListItemCell", for: indexPath) as! LookListItemCell
        
        let item = dataSource[indexPath.item]
        cell.configure(with: item)
        
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension LookListView: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        
        let item = dataSource[indexPath.item]
        onCellTapped?(item, indexPath.item)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension LookListView: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // 计算每个 item 的宽度
        // 屏幕宽度 - 左右边距(16*2) - 中间间距(10) = 可用宽度
        // 然后除以2得到每个 item 的宽度
        let screenWidth = UIScreen.main.bounds.width
        let horizontalPadding: CGFloat = 16 * 2  // 左右边距
        let spacing: CGFloat = 10  // item 之间的间距
        let itemWidth = (screenWidth - horizontalPadding - spacing) / 2
        
        // 高度：图片(128) + 间距(12) + 标题高度(约20)
        let itemHeight: CGFloat = 128 + 12 + 20
        
        return CGSize(width: itemWidth, height: itemHeight)
    }
}
