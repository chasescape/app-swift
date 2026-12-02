//
//  MemberReviewListView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/9/26.
//

import UIKit
import SnapKit

/// 会员评论列表组件
/// 根据 Figma 设计实现，使用 UICollectionView 展示横向滚动的评论卡片
class MemberReviewListView: UIView {
    
    // MARK: - Properties
    
    /// 评论数据模型
    struct ReviewItem {
        let userName: String
        let imageName: String
        let rating: Int // 1-5 星
        let content: String
        
        init(userName: String, imageName: String, rating: Int = 5, content: String) {
            self.userName = userName
            self.imageName = imageName
            self.rating = max(1, min(5, rating)) // 限制在 1-5 之间
            self.content = content
        }
    }
    
    /// 评论数据
    var reviews: [ReviewItem] = [] {
        didSet {
            collectionView.reloadData()
        }
    }
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 集合视图
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 12)
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsHorizontalScrollIndicator = false
        cv.showsVerticalScrollIndicator = false
        cv.delegate = self
        cv.dataSource = self
        cv.register(MemberReviewCell.self, forCellWithReuseIdentifier: "MemberReviewCell")
        return cv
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
        addSubview(containerView)
        containerView.addSubview(collectionView)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(150)
        }
        
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    // MARK: - Public Methods
    
    /// 配置评论数据
    /// - Parameter reviews: 评论数组
    func configure(reviews: [ReviewItem]) {
        self.reviews = reviews
    }
}

// MARK: - UICollectionViewDataSource

extension MemberReviewListView: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return reviews.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MemberReviewCell", for: indexPath) as! MemberReviewCell
        if indexPath.item < reviews.count {
            cell.configure(with: reviews[indexPath.item])
        }
        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension MemberReviewListView: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 160, height: 150)
    }
}

// MARK: - MemberReviewCell

/// 评论卡片 Cell
private class MemberReviewCell: UICollectionViewCell {
    
    // MARK: - Properties
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hexString: "#EBF6F9", alpha: 1.0)
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        return view
    }()
    
    /// 内容容器视图
    private lazy var contentContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 头部容器视图
    private lazy var headerContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        return imageView
    }()
    
    /// 星级评分视图
    private lazy var ratingStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.alignment = .center
        stackView.spacing = 4
        return stackView
    }()
    
    /// 用户名标签
    private lazy var userNameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "PingFang SC", size: 14) ?? UIFont.systemFont(ofSize: 14, weight: .regular)
        label.textColor = UIColor(hexString: "#090D17", alpha: 0.6)
        label.textAlignment = .left
        return label
    }()
    
    /// 评论内容标签
    private lazy var contentLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "PingFang SC", size: 16) ?? UIFont.systemFont(ofSize: 16, weight: .regular)
        label.textColor = UIColor.black
        label.numberOfLines = 0
        label.lineBreakMode = .byWordWrapping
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
        contentView.addSubview(containerView)
        containerView.addSubview(contentContainerView)
        contentContainerView.addSubview(headerContainerView)
        contentContainerView.addSubview(contentLabel)
        
        headerContainerView.addSubview(imageView)
        headerContainerView.addSubview(ratingStackView)
        headerContainerView.addSubview(userNameLabel)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        contentContainerView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(8)
            make.top.bottom.equalToSuperview().inset(12)
        }
        
        headerContainerView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        imageView.snp.makeConstraints { make in
            make.leading.top.equalToSuperview()
            make.size.equalTo(20)
        }
        
        userNameLabel.snp.makeConstraints { make in
            make.centerY.equalTo(imageView)
            make.leading.equalTo(imageView.snp.trailing).offset(4)
            make.trailing.equalToSuperview()
        }
        
        ratingStackView.snp.makeConstraints { make in
            make.top.equalTo(imageView.snp.bottom).offset(8)
            make.leading.equalToSuperview()
            make.height.equalTo(14)
            make.bottom.equalToSuperview()
        }
        
        contentLabel.snp.makeConstraints { make in
            make.top.equalTo(headerContainerView.snp.bottom).offset(8)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        // 初始化星级视图（创建 5 个星图标）
        setupRatingStars()
    }
    
    /// 设置星级视图
    private func setupRatingStars() {
        ratingStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        for _ in 0..<5 {
            let starImageView = UIImageView()
            starImageView.contentMode = .scaleAspectFit
            starImageView.image = createStarImage()
            ratingStackView.addArrangedSubview(starImageView)
            
            starImageView.snp.makeConstraints { make in
                make.size.equalTo(14)
            }
        }
    }
    
    /// 创建星图标
    /// 占位符，后续开发者提供图片资源
    private func createStarImage() -> UIImage? {
        // 占位符：暂时使用代码绘制简单的星形图标
        return .memStar
    }
    
    // MARK: - Configuration
    
    /// 配置评论数据
    /// - Parameter review: 评论项
    func configure(with review: MemberReviewListView.ReviewItem) {
        userNameLabel.text = review.userName
        contentLabel.text = review.content
        imageView.image = UIImage(named: review.imageName)
        // 更新星级显示
        updateRatingStars(rating: review.rating)
    }
    
    /// 更新星级显示
    /// - Parameter rating: 评分（1-5）
    private func updateRatingStars(rating: Int) {
        let starViews = ratingStackView.arrangedSubviews.compactMap { $0 as? UIImageView }
        
        for (index, starView) in starViews.enumerated() {
            if index < rating {
                // 已评分的星星：金色
                starView.image = createStarImage()
                starView.alpha = 1.0
            } else {
                // 未评分的星星：灰色（或者隐藏）
                starView.alpha = 0.3
            }
        }
    }
}

