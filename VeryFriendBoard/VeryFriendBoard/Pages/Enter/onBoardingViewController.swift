//
//  onBoardingViewController.swift
//  Demo
//
//  Created by xmiles on 9/7/2026.
//

import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

public func isFirst() -> Bool {
    !UserDefaults.standard.bool(forKey: /* isfirst */ "rMnnmkBGJ5HrjXI0mBMgWw==".qr_decrypt())
}

private enum OnBoardingLayout {
    static let topIllustrationHeight = adaptView(adapt: 650)
    static let bottomPanelHeight = adaptView(adapt: 297)
    static let titleTop = adaptView(adapt: 89)
    static let titleImageWidth = adaptView(adapt: 242)
    static let titleImageHeight = adaptView(adapt: 53)
    static let subtitleTop = adaptView(adapt: 133)
    static let buttonTop = adaptView(adapt: 170)
    static let buttonHorizontalInset = adaptView(adapt: 16)
    static let buttonHeight = adaptView(adapt: 52)
    static let indicatorTop = adaptView(adapt: 249)
}

final class OnBoardingViewController: UIViewController {

    private struct Page {
        let imageName: String
        let title: String?
        let titleImageName: String?
        let subtitle: String
    }

    private let pages: [Page]

    var onCompletion: (() -> Void)?

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0

        let view = UICollectionView(frame: .zero, collectionViewLayout: layout)
        view.backgroundColor = UIColor(hex: /* E5EFFF */ "knfLYM/fK7yA34ajYHbOFw==".qr_decrypt())
        view.contentInsetAdjustmentBehavior = .never
        view.showsHorizontalScrollIndicator = false
        view.showsVerticalScrollIndicator = false
        view.isPagingEnabled = true
        view.bounces = false
        view.isScrollEnabled = false
        view.dataSource = self
        view.delegate = self
        view.register(OnBoardingCell.self, forCellWithReuseIdentifier: OnBoardingCell.reuseIdentifier)
        return view
    }()

    private let bottomBackgroundView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: /* mengceng */ "2U/giDYf8B7Pg82mzqlP+A==".qr_decrypt()))
        imageView.contentMode = .scaleToFill
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: /* Alibaba_PuHuiTi_2.0_55_Regular_85_Bold */ "6zFAuJLw5bpNiT0MMgae4RSEYyQscd2igxZZlzxccYcJWLvaMCifsGw2WEzEpTIx".qr_decrypt(), size: adapt(32)) ?? .systemFont(ofSize: adaptView(adapt: 32), weight: .bold)
        label.textColor = UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
        label.textAlignment = .center
        return label
    }()

    private let titleImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.isHidden = true
        return imageView
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .regular)
        label.textColor = UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt())
        label.textAlignment = .center
        label.numberOfLines = 1
        return label
    }()

    private let nextButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setBackgroundImage(UIImage(named: /* next_btn */ "E0BJGEpbl/LYi4DcRMTQHA==".qr_decrypt()), for: .normal)
        button.adjustsImageWhenHighlighted = false
        button.hitFWWWEdgeInsets = UIEdgeInsets(top: -10, left: -10, bottom: -10, right: -10)
        return button
    }()

    private lazy var pageIndicator = OnBoardingPageIndicatorView(pageCount: pages.count)
    private var currentIndex = 0
    private var hasAppliedButtonEffects = false
    private var trackedShownPages = Set<Int>()

    init(variant: FBOnboardingABExperiment.Variant? = nil) {
        let isBVariant = (variant ?? FBOnboardingABExperiment.variant) == .B
        pages = Self.makePages(isBVariant: isBVariant)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(hex: /* E5EFFF */ "knfLYM/fK7yA34ajYHbOFw==".qr_decrypt())
        setupViews()
        setupConstraints()
        collectionView.reloadData()
        updatePage(animated: false)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        guard !hasAppliedButtonEffects else { return }
        hasAppliedButtonEffects = true
        nextButton.addFBShimmer()
        nextButton.startFWWWPulseScale()
    }

    private func setupViews() {
        view.addSubview(collectionView)
        view.addSubview(bottomBackgroundView)
        view.addSubview(titleLabel)
        view.addSubview(titleImageView)
        view.addSubview(subtitleLabel)
        view.addSubview(nextButton)
        view.addSubview(pageIndicator)

        nextButton.addTarget(self, action: #selector(nextButtonTapped), for: .touchUpInside)
    }

    private func setupConstraints() {
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        bottomBackgroundView.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
            make.height.equalTo(OnBoardingLayout.bottomPanelHeight)
        }

        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(bottomBackgroundView.snp.top).offset(OnBoardingLayout.titleTop)
            make.left.right.equalToSuperview().inset(adaptView(adapt: 24))
        }

        titleImageView.snp.makeConstraints { make in
            make.top.equalTo(bottomBackgroundView.snp.top).offset(adaptView(adapt:74))
            make.centerX.equalToSuperview()
            make.width.equalTo(OnBoardingLayout.titleImageWidth)
            make.height.equalTo(OnBoardingLayout.titleImageHeight)
        }

        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(bottomBackgroundView.snp.top).offset(OnBoardingLayout.subtitleTop)
            make.left.right.equalToSuperview().inset(adaptView(adapt: 24))
        }

        nextButton.snp.makeConstraints { make in
            make.top.equalTo(bottomBackgroundView.snp.top).offset(OnBoardingLayout.buttonTop)
            make.left.right.equalToSuperview().inset(OnBoardingLayout.buttonHorizontalInset)
            make.height.equalTo(OnBoardingLayout.buttonHeight)
        }

        pageIndicator.snp.makeConstraints { make in
            make.top.equalTo(bottomBackgroundView.snp.top).offset(OnBoardingLayout.indicatorTop)
            make.centerX.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 4))
        }
    }

    private func updatePage(animated: Bool) {
        let page = pages[currentIndex]
        titleLabel.text = page.title
        titleLabel.isHidden = page.titleImageName != nil
        titleImageView.image = page.titleImageName.flatMap(UIImage.init(named:))
        titleImageView.isHidden = page.titleImageName == nil
        subtitleLabel.text = page.subtitle
        pageIndicator.setCurrentPage(currentIndex, animated: animated)

        let indexPath = IndexPath(item: currentIndex, section: 0)
        collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: animated)
        trackPageShownIfNeeded()
    }

    private static func makePages(isBVariant: Bool) -> [Page] {
        if isBVariant {
            return [
                Page(imageName: "onboarding_b_chat_demo", title: nil, titleImageName: "onboarding_b_chat_title", subtitle: "AI帮回复、高情商聊天恋爱神器"),
                Page(imageName: "onboarding_b_reading_demo", title: nil, titleImageName: "onboarding_b_reading_title", subtitle: "点一下就读出来，轻松理解对方意思")
            ]
        }

        return [
            Page(imageName: "Intropage1B", title: nil, titleImageName: "intro_1B", subtitle: "恋爱职场生活尽在掌握"),
            Page(imageName: "Intropage2B", title: nil, titleImageName: "intro_2B", subtitle: "轻松应对各种场合"),
            Page(imageName: "Intropage3B", title: nil, titleImageName: "intro_3B", subtitle: "超多皮肤，屏幕点读和播报")
        ]
    }

    @objc
    private func nextButtonTapped() {
        BuryUploadUtil.newUserPageClick(currentIndex + 1)

        if currentIndex < pages.count - 1 {
            currentIndex += 1
            updatePage(animated: true)
            return
        }

        if let onCompletion {
            onCompletion()
            return
        }

        UserDefaults.standard.set(true, forKey: /* isfirst */ "rMnnmkBGJ5HrjXI0mBMgWw==".qr_decrypt())

        if presentingViewController != nil {
            dismiss(animated: true)
        } else {
            navigationController?.popViewController(animated: true)
        }
    }

    private func trackPageShownIfNeeded() {
        let page = currentIndex + 1
        guard trackedShownPages.contains(page) == false else { return }
        trackedShownPages.insert(page)
        BuryUploadUtil.newUserPageShow(page)
    }
}

extension OnBoardingViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        pages.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: OnBoardingCell.reuseIdentifier,
            for: indexPath
        ) as! OnBoardingCell
        cell.configure(with: pages[indexPath.item].imageName)
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        CGSize(width: collectionView.bounds.width, height: collectionView.bounds.height)
    }
}

final class OnBoardingCell: UICollectionViewCell {

    static let reuseIdentifier = /* OnBoardingCell */ "hKAxDONhTMWnSD/9yrz4CA==".qr_decrypt()

    private let illustrationView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        return imageView
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)

        contentView.addSubview(illustrationView)
        illustrationView.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
            make.height.equalTo(OnBoardingLayout.topIllustrationHeight)
        }
    }

    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    func configure(with imageName: String) {
        illustrationView.image = UIImage(named: imageName)
    }
}

private final class OnBoardingPageIndicatorView: UIView {

    private var widthConstraints: [Constraint] = []
    private let dots: [UIImageView]

    init(pageCount: Int) {
        dots = (0..<pageCount).map { _ in
            let imageView = UIImageView(image: UIImage(named: /* Intropagepagenum_n */ "UfPXIhXey/910In/sRNVI0vdEiQQqSpBiyPMxsOIU4c=".qr_decrypt()))
            imageView.contentMode = .scaleToFill
            return imageView
        }
        super.init(frame: .zero)
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    private func setupViews() {
        let stackView = UIStackView(arrangedSubviews: dots)
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = adaptView(adapt: 2)

        addSubview(stackView)
        stackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        dots.forEach { dot in
            dot.snp.makeConstraints { make in
                make.height.equalTo(adaptView(adapt: 4))
                widthConstraints.append(make.width.equalTo(adaptView(adapt: 4)).constraint)
            }
        }
    }

    func setCurrentPage(_ currentPage: Int, animated: Bool) {
        for (index, dot) in dots.enumerated() {
            let isActive = index == currentPage
            dot.image = UIImage(named: isActive ? /* Intropagepagenum_l */ "UfPXIhXey/910In/sRNVI59qA+bE3mjoeLZLlBodCyA=".qr_decrypt() : /* Intropagepagenum_n */ "UfPXIhXey/910In/sRNVI0vdEiQQqSpBiyPMxsOIU4c=".qr_decrypt())
            widthConstraints[index].update(offset: adaptView(adapt: isActive ? 14 : 4))
        }

        guard animated else {
            layoutIfNeeded()
            return
        }

        UIView.animate(withDuration: 0.2) {
            self.layoutIfNeeded()
        }
    }
}
