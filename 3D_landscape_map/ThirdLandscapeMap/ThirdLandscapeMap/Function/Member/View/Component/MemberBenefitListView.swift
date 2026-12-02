//
//  MemberBenefitListView.swift
//  ThirdLandscapeMap
//
//  Created by Auto on 1/9/26.
//

import UIKit
import SnapKit

/// 会员权益列表项数据模型
struct MemberBenefitItem {
    let title: String
    let icon: UIImage?
    
    init(title: String, icon: UIImage? = nil) {
        self.title = title
        self.icon = icon
    }
}

/// 会员权益列表组件
/// 根据 Figma 设计实现，支持自动上下无限循环滚动
class MemberBenefitListView: UIView {
    
    // MARK: - Properties
    
    /// 原始数据源
    private var originalDataSource: [MemberBenefitItem] = []
    
    /// 扩展后的数据源（用于无限循环）
    private var extendedDataSource: [MemberBenefitItem] = []
    
    /// 复制倍数（用于实现无限循环）
    private let multiplier: Int = 100
    
    /// CollectionView布局
    private lazy var flowLayout: UICollectionViewFlowLayout = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 10
        layout.minimumInteritemSpacing = 0
        return layout
    }()
    
    /// CollectionView
    private lazy var collectionView: UICollectionView = {
        let cv = UICollectionView(frame: .zero, collectionViewLayout: flowLayout)
        cv.backgroundColor = UIColor(hexString: "#090D17", alpha: 0.7)
        cv.layer.cornerRadius = 16
        cv.clipsToBounds = true
        cv.showsVerticalScrollIndicator = false
        cv.showsHorizontalScrollIndicator = false
        cv.delegate = self
        cv.dataSource = self
        cv.isScrollEnabled = false // 禁用手动滚动，只允许自动滚动
        cv.register(MemberBenefitCell.self, forCellWithReuseIdentifier: "MemberBenefitCell")
        return cv
    }()
    
    private lazy var topMaskView: GradientView = {
        let view = GradientView()
        view.colors = [UIColor(hexString: "#090D17", alpha: 0.7),
                       UIColor(hexString: "#090D17", alpha: 0)]
        view.layer.cornerRadius = 16
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.clipsToBounds = true
        return view
    }()
    
    private lazy var bottomMaskView: GradientView = {
        let view = GradientView()
        view.colors = [UIColor(hexString: "#090D17", alpha: 0.0),
                       UIColor(hexString: "#090D17", alpha: 0.7)]
        view.layer.cornerRadius = 16
        view.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        view.clipsToBounds = true
        return view
    }()
    
    /// 是否启用自动滚动
    var isAutoScrollingEnabled: Bool = false {
        didSet {
            if isAutoScrollingEnabled {
                startAutoScrolling()
            } else {
                stopAutoScrolling()
            }
        }
    }
    
    /// 自动滚动速度（每秒滚动的点数）
    var scrollSpeed: CGFloat = 30.0
    
    /// 自动滚动显示链接（用于更流畅的滚动）
    private var displayLink: CADisplayLink?
    
    /// 上次滚动时间戳
    private var lastScrollTime: CFTimeInterval = 0
    
    /// Cell点击回调
    var onCellTapped: ((MemberBenefitItem, Int) -> Void)?
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
        stopAutoScrolling()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        backgroundColor = .clear
        
        addSubview(collectionView)
        addSubview(topMaskView)
        addSubview(bottomMaskView)
        
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        topMaskView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
            make.height.equalTo(30)
        }
        
        bottomMaskView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(30)
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // 在布局完成后，如果数据源已设置，跳转到中间位置
        if !originalDataSource.isEmpty && collectionView.contentOffset.y == 0 {
            scrollToMiddlePosition(animated: false)
        }
    }
    
    // MARK: - Auto Scrolling
    
    /// 开始自动滚动
    private func startAutoScrolling() {
        stopAutoScrolling() // 先停止现有显示链接
        
        guard !originalDataSource.isEmpty else { return }
        
        // 确保在中间位置
        scrollToMiddlePosition(animated: false)
        
        // 初始化时间戳
        lastScrollTime = CACurrentMediaTime()
        
        // 使用 CADisplayLink 实现更流畅的滚动
        displayLink = CADisplayLink(target: self, selector: #selector(performAutoScroll))
        displayLink?.add(to: .main, forMode: .common)
    }
    
    /// 停止自动滚动
    private func stopAutoScrolling() {
        displayLink?.invalidate()
        displayLink = nil
    }
    
    /// 执行自动滚动
    @objc private func performAutoScroll() {
        guard isAutoScrollingEnabled, !originalDataSource.isEmpty else {
            stopAutoScrolling()
            return
        }
        
        let currentTime = CACurrentMediaTime()
        let timeDelta = currentTime - lastScrollTime
        lastScrollTime = currentTime
        
        // 如果时间间隔异常，使用默认值
        let delta = timeDelta > 0 && timeDelta < 1.0 ? timeDelta : 0.016
        
        let currentOffset = collectionView.contentOffset.y
        
        // 计算新的偏移量（每秒滚动 scrollSpeed 个点）
        var newOffset = currentOffset + scrollSpeed * CGFloat(delta)
        
        // 检查是否到达边界，如果是则跳转到中间位置
        let totalContentHeight = collectionView.contentSize.height
        let visibleHeight = collectionView.bounds.height
        
        // 如果滚动到接近顶部或底部，重置到中间位置
        if newOffset <= 0 || newOffset >= totalContentHeight - visibleHeight {
            scrollToMiddlePosition(animated: false)
            lastScrollTime = CACurrentMediaTime()
            newOffset = collectionView.contentOffset.y + scrollSpeed * CGFloat(delta)
        }
        
        collectionView.contentOffset = CGPoint(x: 0, y: newOffset)
    }
    
    /// 计算单个item的高度
    private func calculateItemHeight() -> CGFloat {
        // 根据设计，每个item包含图标(14)和文字，加上padding，大约需要的高度
        // 这里可以根据实际内容动态计算，暂时使用固定值
        return 20.0 // 图标14 + 文字行高约13，加上一些间距
    }
    
    /// 滚动到中间位置
    private func scrollToMiddlePosition(animated: Bool) {
        guard !originalDataSource.isEmpty else { return }
        
        let itemHeight = calculateItemHeight()
        let spacing: CGFloat = 14
        let totalItemHeight = itemHeight + spacing
        
        // 计算中间位置的索引（在扩展数据源的中间部分）
        let middleIndex = (extendedDataSource.count / 2) - (extendedDataSource.count / 2) % originalDataSource.count
        
        // 计算中间位置的偏移量
        let middleOffset = CGFloat(middleIndex) * totalItemHeight
        
        collectionView.setContentOffset(CGPoint(x: 0, y: middleOffset), animated: animated)
    }
    
    // MARK: - Public Methods
    
    /// 设置数据源
    /// - Parameter items: 权益项数组
    func setDataSource(_ items: [MemberBenefitItem]) {
        originalDataSource = items
        
        // 如果数据源为空，清空扩展数据源
        guard !items.isEmpty else {
            extendedDataSource = []
            collectionView.reloadData()
            return
        }
        
        // 扩展数据源以实现无限循环
        extendedDataSource = Array(repeating: items, count: multiplier).flatMap { $0 }
        
        collectionView.reloadData()
        
        // 延迟跳转到中间位置，确保布局已完成
        DispatchQueue.main.async { [weak self] in
            self?.scrollToMiddlePosition(animated: false)
            
            // 如果自动滚动已启用，重新启动
            if self?.isAutoScrollingEnabled == true {
                self?.startAutoScrolling()
            }
        }
    }
    
    /// 添加权益项
    /// - Parameter item: 权益项
    func appendItem(_ item: MemberBenefitItem) {
        originalDataSource.append(item)
        extendedDataSource = Array(repeating: originalDataSource, count: multiplier).flatMap { $0 }
        collectionView.reloadData()
        scrollToMiddlePosition(animated: false)
    }
    
    /// 启用或禁用自动滚动
    /// - Parameter enabled: 是否启用
    func setAutoScrollingEnabled(_ enabled: Bool) {
        isAutoScrollingEnabled = enabled
    }
    
    /// 设置滚动速度
    /// - Parameter speed: 滚动速度（每秒滚动的点数）
    func setScrollSpeed(_ speed: CGFloat) {
        scrollSpeed = speed
    }
}

// MARK: - UICollectionViewDataSource

extension MemberBenefitListView: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return extendedDataSource.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MemberBenefitCell", for: indexPath) as! MemberBenefitCell
        
        let item = extendedDataSource[indexPath.item]
        cell.configure(with: item)
        
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension MemberBenefitListView: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        
        let item = extendedDataSource[indexPath.item]
        let originalIndex = indexPath.item % originalDataSource.count
        onCellTapped?(item, originalIndex)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension MemberBenefitListView: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = collectionView.bounds.width - 32 // 左右各16px padding
        let height: CGFloat = 20.0 // 根据设计，每个item的高度
        return CGSize(width: width, height: height)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
    }
}

// MARK: - MemberBenefitCell

/// 会员权益列表项Cell
private class MemberBenefitCell: UICollectionViewCell {
    
    // MARK: - Properties
    
    /// 勾选图标
    private lazy var checkIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        // 使用项目中的勾选图标，如果没有则使用系统图标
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
        label.font = UIFont(name: "PingFang SC", size: 13) ?? UIFont.systemFont(ofSize: 13, weight: .regular)
        label.textColor = .white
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
        
        // 勾选图标约束（14x14，左侧，与文字间距6px）
        checkIconImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.centerY.equalToSuperview()
            make.width.height.equalTo(14)
        }
        
        // 标题标签约束
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(checkIconImageView.snp.trailing).offset(6)
            make.trailing.equalToSuperview()
            make.centerY.equalToSuperview()
        }
    }
    
    // MARK: - Public Methods
    
    /// 配置Cell内容
    func configure(with item: MemberBenefitItem) {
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

