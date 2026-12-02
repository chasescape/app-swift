//
//  MemberSellingPointView.swift
//  ThirdLandscapeMap
//
//  Created by Auto on 1/9/26.
//

import UIKit
import SnapKit

/// 卖点项数据模型
struct MemberSellingPointItem {
    let title: String
    let icon: UIImage?
    
    init(title: String, icon: UIImage? = nil) {
        self.title = title
        self.icon = icon
    }
}

/// 会员卖点组件
/// 根据 Figma 设计实现
class MemberSellingPointView: UIView {
    
    // MARK: - Properties
    
    /// 数据源
    private var dataSource: [MemberSellingPointItem] = []
    
    /// 主容器
    private lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 标题标签
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "体验全部功能"
        label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        label.textColor = UIColor(hexString: "#090D17")
        label.textAlignment = .center
        label.numberOfLines = 1
        return label
    }()
    
    /// 卖点项容器（使用 UICollectionView 实现换行布局）
    private lazy var flowLayout: UICollectionViewFlowLayout = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 12
        layout.minimumInteritemSpacing = 0
        return layout
    }()
    
    /// CollectionView
    private lazy var collectionView: UICollectionView = {
        let cv = UICollectionView(frame: .zero, collectionViewLayout: flowLayout)
        cv.backgroundColor = .clear
        cv.showsVerticalScrollIndicator = false
        cv.showsHorizontalScrollIndicator = false
        cv.isScrollEnabled = false // 禁用滚动，内容自适应高度
        cv.delegate = self
        cv.dataSource = self
        cv.register(MemberSellingPointCell.self, forCellWithReuseIdentifier: "MemberSellingPointCell")
        return cv
    }()
    
    /// CollectionView 高度约束
    private var collectionViewHeightConstraint: Constraint?
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // 更新 CollectionView 高度约束
        updateCollectionViewHeight()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        backgroundColor = .clear
        
        addSubview(containerView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(collectionView)
        
        // 容器约束（宽度343，垂直排列，间距16px）
        containerView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.bottom.equalToSuperview()
            make.width.equalTo(343)
        }
        
        // 标题标签约束（顶部，居中）
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.centerX.equalToSuperview()
            make.height.equalTo(28) // 20号字体 + 行高
        }
        
        // CollectionView 约束（距离标题16px，底部对齐）
        collectionView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().offset(20)
            make.bottom.equalToSuperview()
            collectionViewHeightConstraint = make.height.equalTo(0).constraint
        }
    }
    
    /// 更新 CollectionView 高度
    private func updateCollectionViewHeight() {
        guard !dataSource.isEmpty else {
            collectionViewHeightConstraint?.update(offset: 0)
            return
        }
        
        // 计算所需高度
        let itemHeight: CGFloat = 20.0 // 根据设计，每个item的高度
        let rows = ceil(CGFloat(dataSource.count) / 2.0) // 每行2个item
        let totalHeight = rows * itemHeight + (rows - 1) * 12
        
        collectionViewHeightConstraint?.update(offset: totalHeight)
        
        // 强制更新布局
        collectionView.collectionViewLayout.invalidateLayout()
    }
    
    // MARK: - Public Methods
    
    /// 设置数据源
    /// - Parameter items: 卖点项数组
    func setDataSource(_ items: [MemberSellingPointItem]) {
        dataSource = items
        collectionView.reloadData()
        
        // 延迟更新高度，确保布局已完成
        DispatchQueue.main.async { [weak self] in
            self?.updateCollectionViewHeight()
        }
    }
    
    /// 添加卖点项
    /// - Parameter item: 卖点项
    func appendItem(_ item: MemberSellingPointItem) {
        dataSource.append(item)
        collectionView.reloadData()
        updateCollectionViewHeight()
    }
    
    /// 设置标题
    /// - Parameter title: 标题文字
    func setTitle(_ title: String) {
        titleLabel.text = title
    }
}

// MARK: - UICollectionViewDataSource

extension MemberSellingPointView: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MemberSellingPointCell", for: indexPath) as! MemberSellingPointCell
        
        let item = dataSource[indexPath.item]
        cell.configure(with: item)
        
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension MemberSellingPointView: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension MemberSellingPointView: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // 每个item宽度171.5，高度20
        return CGSize(width: 171.5, height: 20.0)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return .zero
    }
}

// MARK: - MemberSellingPointCell

/// 卖点项Cell
private class MemberSellingPointCell: UICollectionViewCell {
    
    // MARK: - Properties
    
    /// 勾选图标
    private lazy var checkIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        // 使用项目中的勾选图标
        if let image = UIImage(named: "mem_benifit_get_sel") {
            imageView.image = image
        } else if let image = UIImage(named: "mem_item_get_sel") {
            imageView.image = image
        } else {
            // 创建一个简单的勾选图标
            imageView.image = createCheckIcon()
        }
        imageView.tintColor = UIColor(hexString: "#2AE9FF")
        return imageView
    }()
    
    /// 标题标签
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "PingFang SC", size: 14) ?? UIFont.systemFont(ofSize: 14, weight: .regular)
        label.textColor = UIColor(hexString: "#090D17")
        label.numberOfLines = 1
        return label
    }()
    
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
        contentView.backgroundColor = .clear
        
        contentView.addSubview(checkIconImageView)
        contentView.addSubview(titleLabel)
        
        // 勾选图标约束（14x14，左侧，与文字间距4px）
        checkIconImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.centerY.equalToSuperview()
            make.width.height.equalTo(14)
        }
        
        // 标题标签约束（居中）
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(checkIconImageView.snp.trailing).offset(4)
            make.trailing.lessThanOrEqualToSuperview()
            make.centerY.equalToSuperview()
        }
    }
    
    // MARK: - Public Methods
    
    /// 配置Cell内容
    func configure(with item: MemberSellingPointItem) {
        titleLabel.text = item.title
        
        if let icon = item.icon {
            checkIconImageView.image = icon
        }
    }
    
    // MARK: - Helper Methods
    
    /// 创建勾选图标（如果 Assets 中没有图标时使用）
    private func createCheckIcon() -> UIImage? {
        let size = CGSize(width: 14, height: 14)
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        defer { UIGraphicsEndImageContext() }
        
        guard let context = UIGraphicsGetCurrentContext() else { return nil }
        
        context.setStrokeColor(UIColor(hexString: "#2AE9FF").cgColor)
        context.setLineWidth(2.0)
        context.setLineCap(.round)
        context.setLineJoin(.round)
        
        // 绘制勾选标记
        context.move(to: CGPoint(x: 3, y: 7))
        context.addLine(to: CGPoint(x: 6, y: 10))
        context.addLine(to: CGPoint(x: 11, y: 4))
        
        context.strokePath()
        
        return UIGraphicsGetImageFromCurrentImageContext()
    }
}

