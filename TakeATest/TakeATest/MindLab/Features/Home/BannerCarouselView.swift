//
//  BannerCarouselView.swift
//  MindLab
//
//  Auto-play + swipe Banner — reused on Home (and future campaign pages).
//

import UIKit
import Kingfisher

protocol BannerCarouselViewDelegate: AnyObject {
    func bannerCarousel(_ view: BannerCarouselView, didSelect item: BannerItem, source: FileOpenSource?)
}

final class BannerCarouselView: UIView {

    weak var delegate: BannerCarouselViewDelegate?
    var usesLeadingDarkPageControl = false {
        didSet {
            pageControlCenterConstraint?.isActive = !usesLeadingDarkPageControl
            pageControlLeadingConstraint?.isActive = usesLeadingDarkPageControl
            pageControl.currentPageIndicatorTintColor = usesLeadingDarkPageControl ? .black : .white
            pageControl.pageIndicatorTintColor = usesLeadingDarkPageControl
                ? UIColor.black.withAlphaComponent(0.14)
                : UIColor.white.withAlphaComponent(0.48)
        }
    }

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 0
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.isPagingEnabled = true
        cv.showsHorizontalScrollIndicator = false
        cv.backgroundColor = .clear
        cv.isOpaque = false
        cv.backgroundView = nil
        cv.layer.backgroundColor = UIColor.clear.cgColor
        cv.dataSource = self
        cv.delegate = self
        cv.register(BannerCell.self, forCellWithReuseIdentifier: BannerCell.reuseId)
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()

    private let pageControl = UIPageControl()
    private var pageControlCenterConstraint: NSLayoutConstraint?
    private var pageControlLeadingConstraint: NSLayoutConstraint?
    private var items: [BannerItem] = []
    private var timer: Timer?
    private var lastLayoutSize = CGSize.zero

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        timer?.invalidate()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.size != lastLayoutSize, bounds.width > 0 else { return }
        lastLayoutSize = bounds.size
        collectionView.collectionViewLayout.invalidateLayout()
        collectionView.contentOffset = CGPoint(x: CGFloat(pageControl.currentPage) * bounds.width, y: 0)
    }

    func configure(items: [BannerItem], autoPlay: Bool = true) {
        self.items = items
        pageControl.numberOfPages = items.count
        pageControl.currentPage = 0
        pageControl.isHidden = items.count <= 1
        collectionView.reloadData()
        collectionView.setContentOffset(.zero, animated: false)
        stopAutoPlay()
        if autoPlay { startAutoPlay() }
    }

    func startAutoPlay() {
        guard timer == nil, items.count > 1 else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 3.5, repeats: true) { [weak self] _ in
            self?.advance()
        }
    }

    func stopAutoPlay() {
        timer?.invalidate()
        timer = nil
    }

    private func setup() {
        backgroundColor = .clear
        isOpaque = false
        layer.backgroundColor = UIColor.clear.cgColor
        pageControl.translatesAutoresizingMaskIntoConstraints = false
        pageControl.isHidden = true
        addSubview(collectionView)
        addSubview(pageControl)
        pageControlCenterConstraint = pageControl.centerXAnchor.constraint(equalTo: centerXAnchor)
        pageControlLeadingConstraint = pageControl.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24)
        pageControlCenterConstraint?.isActive = true
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: bottomAnchor),
            pageControl.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8)
        ])
    }

    private func advance() {
        guard items.count > 1 else { return }
        let next = (pageControl.currentPage + 1) % items.count
        collectionView.scrollToItem(at: IndexPath(item: next, section: 0), at: .centeredHorizontally, animated: true)
        pageControl.currentPage = next
    }
}

extension BannerCarouselView: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        items.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: BannerCell.reuseId, for: indexPath) as! BannerCell
        cell.configure(items[indexPath.item])
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        bounds.size
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let sourceView = collectionView.cellForItem(at: indexPath)?.contentView ?? self
        let source = FileOpenSource.capture(sourceView, cornerRadius: 28, transitionStyle: .slideDown)
        delegate?.bannerCarousel(self, didSelect: items[indexPath.item], source: source)
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        let page = min(max(Int(scrollView.contentOffset.x / max(scrollView.bounds.width, 1)), 0), max(items.count - 1, 0))
        pageControl.currentPage = page
    }
}

private final class BannerCell: UICollectionViewCell {
    static let reuseId = "BannerCell"
    private let gradientLayer = CAGradientLayer()
    private let pillLabel = UILabel()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let countLabel = UILabel()
    private let planeView = UIImageView(image: UIImage(systemName: "paperplane.fill"))
    private let personView = UIImageView(image: UIImage(systemName: "figure.wave"))
    private let pencilView = UIImageView(image: UIImage(systemName: "pencil.tip.crop.circle.fill"))
    private let artworkView = UIImageView()
    private var representedImageURL: URL?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
        backgroundConfiguration = UIBackgroundConfiguration.clear()
        contentView.backgroundColor = .clear
        contentView.isOpaque = false
        contentView.layer.backgroundColor = UIColor.clear.cgColor
        contentView.layer.insertSublayer(gradientLayer, at: 0)
        contentView.layer.cornerRadius = 28
        contentView.layer.cornerCurve = .continuous
        contentView.clipsToBounds = true

        // 每页只显示一张 Banner 素材；容器决定统一的轮播尺寸。
        artworkView.contentMode = .scaleAspectFill
        artworkView.clipsToBounds = true
        artworkView.backgroundColor = .clear
        artworkView.isOpaque = false
        artworkView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(artworkView)

        pillLabel.text = "测试都说准👍"
        pillLabel.font = .systemFont(ofSize: 13, weight: .bold)
        pillLabel.textColor = .white
        pillLabel.backgroundColor = .black
        pillLabel.textAlignment = .center
        pillLabel.layer.cornerRadius = 8
        pillLabel.layer.cornerCurve = .continuous
        pillLabel.clipsToBounds = true
        pillLabel.transform = CGAffineTransform(rotationAngle: -0.08)

        titleLabel.font = .systemFont(ofSize: 24, weight: .heavy)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 1

        subtitleLabel.text = "30题测出你的内在人格"
        subtitleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        subtitleLabel.textColor = .white.withAlphaComponent(0.86)

        countLabel.text = "19282人已测过"
        countLabel.font = .systemFont(ofSize: 14, weight: .medium)
        countLabel.textColor = .white.withAlphaComponent(0.72)

        [planeView, personView, pencilView].forEach {
            $0.contentMode = .scaleAspectFit
            $0.tintColor = .white.withAlphaComponent(0.78)
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }

        pencilView.tintColor = UIColor(hex: 0xFF9A3E)
        personView.tintColor = UIColor(hex: 0xFFE5B8)

        [pillLabel, titleLabel, subtitleLabel, countLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
        NSLayoutConstraint.activate([
            artworkView.topAnchor.constraint(equalTo: contentView.topAnchor),
            artworkView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            artworkView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            artworkView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            pillLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            pillLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: -4),
            pillLabel.widthAnchor.constraint(equalToConstant: 120),
            pillLabel.heightAnchor.constraint(equalToConstant: 32),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 22),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 52),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -132),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            countLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            countLabel.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 18),
            planeView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            planeView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            planeView.widthAnchor.constraint(equalToConstant: 72),
            planeView.heightAnchor.constraint(equalToConstant: 72),
            personView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -44),
            personView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor, constant: -10),
            personView.widthAnchor.constraint(equalToConstant: 58),
            personView.heightAnchor.constraint(equalToConstant: 58),
            pencilView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -76),
            pencilView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),
            pencilView.widthAnchor.constraint(equalToConstant: 54),
            pencilView.heightAnchor.constraint(equalToConstant: 54)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func prepareForReuse() {
        super.prepareForReuse()
        artworkView.kf.cancelDownloadTask()
        representedImageURL = nil
        artworkView.image = nil
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = contentView.bounds
    }

    func configure(_ item: BannerItem) {
        artworkView.kf.cancelDownloadTask()

        if let imageURL = item.imageURL {
            representedImageURL = imageURL
            loadRemoteImage(from: imageURL)
        } else {
            representedImageURL = nil
            artworkView.image = UIImage(named: item.id == "b1" ? "HomeBanner1" : "HomeBanner2")
        }
        artworkView.isHidden = artworkView.image == nil
        gradientLayer.isHidden = !artworkView.isHidden
        contentView.layer.cornerRadius = artworkView.isHidden ? 28 : 0
        contentView.clipsToBounds = artworkView.isHidden
        [pillLabel, titleLabel, subtitleLabel, countLabel, planeView, personView, pencilView].forEach {
            $0.isHidden = !artworkView.isHidden
        }
        titleLabel.text = item.id == "b1" ? "MBTI人格测试" : item.title
        gradientLayer.colors = [
            UIColor(hex: 0x13B8F7).cgColor,
            UIColor(hex: 0x45D8F3).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.1)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
    }

    private func loadRemoteImage(from url: URL) {
        artworkView.image = nil
        artworkView.isHidden = true
        artworkView.kf.setImage(
            with: url,
            options: [.transition(.fade(0.2)), .cacheOriginalImage]
        ) { [weak self] result in
            guard self?.representedImageURL == url,
                  case .success(let value) = result else { return }
            self?.showRemoteImage(value.image)
        }
    }

    private func showRemoteImage(_ image: UIImage) {
        artworkView.image = image
        artworkView.isHidden = false
        gradientLayer.isHidden = true
        contentView.layer.cornerRadius = 0
        [pillLabel, titleLabel, subtitleLabel, countLabel, planeView, personView, pencilView].forEach {
            $0.isHidden = true
        }
    }
}
