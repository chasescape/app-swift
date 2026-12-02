import UIKit
import SnapKit

final class HomeViewController: DarkViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private var featuredDeals: [Deal] { Array(Deal.active.dropFirst().prefix(6)) }
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 14
        let view = UICollectionView(frame: .zero, collectionViewLayout: layout)
        view.backgroundColor = .clear
        view.showsHorizontalScrollIndicator = false
        view.dataSource = self
        view.delegate = self
        view.register(DealCardCell.self, forCellWithReuseIdentifier: DealCardCell.reuseIdentifier)
        return view
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: false)
        buildLayout()
        NotificationCenter.default.addObserver(self, selector: #selector(reloadFavorites), name: DealStore.favoritesDidChange, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(reloadFavorites), name: DealCountdownTicker.expirationDidChange, object: nil)
    }

    private func buildLayout() {
        view.addSubview(scrollView)
        scrollView.alwaysBounceVertical = true
        scrollView.contentInset.bottom = 98
        scrollView.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }
        contentStack.axis = .vertical
        contentStack.spacing = 0
        scrollView.addSubview(contentStack)
        contentStack.snp.makeConstraints { $0.edges.equalTo(scrollView.contentLayoutGuide); $0.width.equalTo(scrollView.frameLayoutGuide) }

        let topSpacer = UIView()
        contentStack.addArrangedSubview(topSpacer)
        topSpacer.snp.makeConstraints { $0.height.equalTo(14) }

        let intro = makeIntro()
        contentStack.addArrangedSubview(intro)
        contentStack.setCustomSpacing(AppTheme.Spacing.xl, after: intro)

        let hero = makeHero()
        contentStack.addArrangedSubview(hero)
        hero.snp.makeConstraints { $0.height.equalTo(352) }
        contentStack.setCustomSpacing(AppTheme.Spacing.xxl, after: hero)

        let sectionHeader = makeSectionHeader()
        contentStack.addArrangedSubview(sectionHeader)
        sectionHeader.snp.makeConstraints { $0.height.equalTo(46) }
        contentStack.setCustomSpacing(AppTheme.Spacing.md, after: sectionHeader)

        contentStack.addArrangedSubview(collectionView)
        collectionView.snp.makeConstraints { $0.height.equalTo(352) }
        contentStack.setCustomSpacing(AppTheme.Spacing.xxl, after: collectionView)

        let hotHeader = makeSectionTitle(eyebrow: "TRENDING NOW", title: "热门推荐")
        contentStack.addArrangedSubview(hotHeader)
        hotHeader.snp.makeConstraints { $0.height.equalTo(48) }
        contentStack.setCustomSpacing(AppTheme.Spacing.md, after: hotHeader)

        let hotSource = Array(Deal.hotPicks.prefix(4))
        let hotDeals = hotSource.isEmpty ? Array(Deal.active.prefix(4)) : hotSource
        let hotList = makeCompactList(deals: hotDeals)
        contentStack.addArrangedSubview(hotList)
        hotList.snp.makeConstraints { $0.height.equalTo(CGFloat(hotDeals.count) * 108) }
        contentStack.setCustomSpacing(AppTheme.Spacing.xxl, after: hotList)

        let endingHeader = makeSectionTitle(eyebrow: "ENDING SOON", title: "即将结束")
        contentStack.addArrangedSubview(endingHeader)
        endingHeader.snp.makeConstraints { $0.height.equalTo(48) }
        contentStack.setCustomSpacing(AppTheme.Spacing.md, after: endingHeader)

        let endingSource = Array(Deal.endingSoon.prefix(4))
        let endingDeals = endingSource.isEmpty ? Array(Deal.active.prefix(4)) : endingSource
        let endingList = makeCompactList(deals: endingDeals)
        contentStack.addArrangedSubview(endingList)
        endingList.snp.makeConstraints { $0.height.equalTo(CGFloat(endingDeals.count) * 108) }
        contentStack.setCustomSpacing(AppTheme.Spacing.xxl, after: endingList)

        let moreHeader = makeSectionTitle(eyebrow: "MORE TO LOVE", title: "更多好价")
        contentStack.addArrangedSubview(moreHeader)
        moreHeader.snp.makeConstraints { $0.height.equalTo(48) }
        contentStack.setCustomSpacing(AppTheme.Spacing.md, after: moreHeader)

        let moreDeals = Array(Deal.active.suffix(8))
        let compactList = makeCompactList(deals: moreDeals)
        contentStack.addArrangedSubview(compactList)
        compactList.snp.makeConstraints { $0.height.equalTo(CGFloat(moreDeals.count) * 108) }
        contentStack.setCustomSpacing(AppTheme.Spacing.xl, after: compactList)

        let bottomSpacer = UIView()
        contentStack.addArrangedSubview(bottomSpacer)
        bottomSpacer.snp.makeConstraints { $0.height.equalTo(20) }

        [intro, hero, sectionHeader, collectionView, hotHeader, hotList, endingHeader, endingList, moreHeader, compactList].forEach { view in
            if view === collectionView { return }
            view.snp.makeConstraints { $0.leading.trailing.equalToSuperview().inset(20) }
        }
    }

    private func makeIntro() -> UIView {
        let title = UILabel(); title.text = "今日臻选"; title.textColor = AppTheme.cream; title.useAppFont(AppTheme.Typography.pageTitle)
        let subtitle = UILabel(); subtitle.text = "为你精选每日值得关注的优惠"; subtitle.textColor = AppTheme.muted; subtitle.useAppFont(AppTheme.Typography.body)
        let stack = UIStackView(arrangedSubviews: [title, subtitle]); stack.axis = .vertical; stack.spacing = AppTheme.Spacing.xs
        return stack
    }

    private func makeHero() -> UIView {
        let deal = Deal.active.first ?? Deal.samples[0]
        let button = UIButton(type: .custom)
        button.applyCardStyle(radius: 30)
        button.accessibilityLabel = "打开\(deal.title)优惠详情"
        button.addAction(UIAction { [weak self] _ in self?.open(deal) }, for: .touchUpInside)
        let image = UIImageView(image: UIImage(named: deal.imageName)); image.contentMode = .scaleAspectFill; image.clipsToBounds = true
        button.addSubview(image); image.snp.makeConstraints { $0.edges.equalToSuperview() }
        let shade = UIView(); shade.backgroundColor = AppTheme.ink.withAlphaComponent(0.53); shade.isUserInteractionEnabled = false; button.addSubview(shade); shade.snp.makeConstraints { $0.edges.equalToSuperview() }
        let tag = CapsuleLabel(text: "  今日限定 · \(deal.discount)  ")
        button.addSubview(tag); tag.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(18) }
        let brand = UILabel(); brand.text = deal.brand; brand.textColor = AppTheme.goldLight; brand.useAppFont(AppTheme.Typography.eyebrow)
        let title = UILabel(); title.text = deal.title; title.textColor = .white; title.useAppFont(AppTheme.Typography.heroTitle, lines: 2)
        let price = UILabel(); price.text = "优惠价 ¥\(deal.price)"; price.textColor = AppTheme.goldLight; price.useAppFont(AppTheme.Typography.priceHero)
        let original = UILabel()
        original.attributedText = NSAttributedString(
            string: "原价 ¥\(deal.originalPrice)",
            attributes: [
                .foregroundColor: UIColor.white.withAlphaComponent(0.62),
                .font: AppTheme.Typography.caption,
                .strikethroughStyle: NSUnderlineStyle.single.rawValue,
                .strikethroughColor: UIColor.white.withAlphaComponent(0.62)
            ]
        )
        let priceRow = UIStackView(arrangedSubviews: [price, original]); priceRow.alignment = .lastBaseline; priceRow.spacing = 10
        let stack = UIStackView(arrangedSubviews: [brand, title, priceRow]); stack.axis = .vertical; stack.spacing = AppTheme.Spacing.xs; stack.isUserInteractionEnabled = false
        button.addSubview(stack); stack.snp.makeConstraints { $0.leading.bottom.equalToSuperview().inset(22); $0.trailing.lessThanOrEqualToSuperview().inset(70) }
        let arrow = UIImageView(image: .symbol("chevron.right", size: 18, weight: .bold)); arrow.tintColor = AppTheme.ink; arrow.backgroundColor = AppTheme.gold; arrow.contentMode = .center; arrow.layer.cornerRadius = 21; arrow.isUserInteractionEnabled = false
        button.addSubview(arrow); arrow.snp.makeConstraints { $0.trailing.bottom.equalToSuperview().inset(20); $0.size.equalTo(42) }
        return button
    }

    private func makeSectionHeader() -> UIView {
        let wrapper = UIView()
        let label = UILabel(); label.useAppFont(AppTheme.Typography.eyebrow, lines: 2)
        label.attributedText = NSAttributedString(string: "CURATED FOR YOU\n限时礼遇", attributes: [.foregroundColor: AppTheme.gold, .font: AppTheme.Typography.eyebrow, .kern: 0.35])
        wrapper.addSubview(label); label.snp.makeConstraints { $0.leading.centerY.equalToSuperview() }
        let more = UIButton(type: .system); more.setTitle("查看全部  ›", for: .normal); more.setTitleColor(AppTheme.muted, for: .normal); more.titleLabel?.font = AppTheme.Typography.supporting
        more.addAction(UIAction { [weak self] _ in self?.mainTabController?.selectTab(1) }, for: .touchUpInside)
        wrapper.addSubview(more); more.snp.makeConstraints { $0.trailing.bottom.equalToSuperview().inset(4) }
        return wrapper
    }

    private func makeSectionTitle(eyebrow: String, title: String) -> UIView {
        let eyebrowLabel = UILabel(); eyebrowLabel.text = eyebrow; eyebrowLabel.textColor = AppTheme.gold; eyebrowLabel.useAppFont(AppTheme.Typography.eyebrow)
        let titleLabel = UILabel(); titleLabel.text = title; titleLabel.textColor = AppTheme.cream; titleLabel.useAppFont(AppTheme.Typography.sectionTitle)
        let stack = UIStackView(arrangedSubviews: [eyebrowLabel, titleLabel]); stack.axis = .vertical; stack.spacing = AppTheme.Spacing.xxs
        let wrapper = UIView(); wrapper.addSubview(stack); stack.snp.makeConstraints { $0.leading.centerY.equalToSuperview() }
        return wrapper
    }

    private func makeCompactList(deals: [Deal]) -> UIView {
        let stack = UIStackView(); stack.axis = .vertical; stack.distribution = .fillEqually; stack.spacing = AppTheme.Spacing.sm
        deals.forEach { stack.addArrangedSubview(makeCompactRow(deal: $0)) }
        return stack
    }

    private func makeCompactRow(deal: Deal) -> UIView {
        let button = UIButton(type: .custom); button.applyCardStyle(radius: 20); button.accessibilityLabel = "打开\(deal.title)优惠详情"
        button.addAction(UIAction { [weak self] _ in self?.open(deal) }, for: .touchUpInside)
        let image = UIImageView(image: UIImage(named: deal.imageName)); image.contentMode = .scaleAspectFill; image.clipsToBounds = true; image.layer.cornerRadius = 15
        let brand = UILabel(); brand.text = deal.brand; brand.textColor = AppTheme.muted; brand.useAppFont(AppTheme.Typography.eyebrow)
        let title = UILabel(); title.text = deal.title; title.textColor = AppTheme.cream; title.useAppFont(AppTheme.Typography.supportingStrong)
        let price = UILabel(); price.text = "¥\(deal.price)  ·  \(deal.discount)"; price.textColor = AppTheme.goldPale; price.useAppFont(AppTheme.Typography.supportingStrong)
        let copy = UIStackView(arrangedSubviews: [brand, title, price]); copy.axis = .vertical; copy.spacing = AppTheme.Spacing.xxs; copy.isUserInteractionEnabled = false
        let arrow = UIImageView(image: .symbol("chevron.right", size: 12, weight: .semibold)); arrow.tintColor = AppTheme.muted
        button.addSubview(image); button.addSubview(copy); button.addSubview(arrow)
        image.snp.makeConstraints { $0.leading.top.bottom.equalToSuperview().inset(8); $0.width.equalTo(86) }
        copy.snp.makeConstraints { $0.leading.equalTo(image.snp.trailing).offset(12); $0.centerY.equalToSuperview(); $0.trailing.lessThanOrEqualTo(arrow.snp.leading).offset(-8) }
        arrow.snp.makeConstraints { $0.trailing.equalToSuperview().inset(14); $0.centerY.equalToSuperview(); $0.size.equalTo(14) }
        return button
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { featuredDeals.count }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: DealCardCell.reuseIdentifier, for: indexPath) as! DealCardCell
        cell.configure(with: featuredDeals[indexPath.item])
        cell.favoriteAction = { DealStore.shared.toggle($0) }
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) { open(featuredDeals[indexPath.item]) }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize { CGSize(width: 232, height: 342) }

    @objc private func reloadFavorites() { collectionView.reloadData() }
}
