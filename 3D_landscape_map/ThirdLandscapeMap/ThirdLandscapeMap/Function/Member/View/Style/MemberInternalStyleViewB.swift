//
//  MemberInternalStyleViewB.swift
//  ThirdLandscapeMap
//
//  端内付费 B 方案：暖金色调 + 横向滚动卡片 + 金渐变按钮
//  Figma: node 2152:8155
//

import UIKit
import SnapKit

class MemberInternalStyleViewB: MemberBaseStyleView {

    // MARK: - Selection

    private var selectedCardIndex: Int = 0

    // MARK: - Info Panel（与 V2 结构相同，标题改金色）

    private lazy var infoPanelView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(red: 9/255, green: 13/255, blue: 23/255, alpha: 0.7)
        v.layer.cornerRadius = 12
        return v
    }()

    private lazy var panelTitleLabel: UILabel = {
        let l = UILabel()
        l.attributedText = makeTitleAttr()
        return l
    }()

    private lazy var benefitCarousel: MemberBenefitCarouselView = {
        let v = MemberBenefitCarouselView(rowSpacing: 8, visibleRows: 4)
        v.iconImage  = .memAgreeGetSelB
        v.labelColor = .white
        v.labelFont  = .systemFont(ofSize: 13, weight: .regular)
        return v
    }()

    // MARK: - Cards

    /// 3 张：横向滚动（card1 加宽）；2 张：与付费 A 相同的等分横排
    private lazy var cardsScrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.showsHorizontalScrollIndicator = false
        sv.showsVerticalScrollIndicator = false
        sv.clipsToBounds = true
        return sv
    }()

    private lazy var cardsContentView = UIView()

    private lazy var cardsStackView: UIStackView = {
        let sv = UIStackView()
        sv.axis = .horizontal
        sv.spacing = 8
        sv.distribution = .fillEqually
        sv.isHidden = true
        return sv
    }()

    private lazy var card1 = MemberWarmTierCardView()
    private lazy var card2 = MemberWarmTierCardView()
    private lazy var card3 = MemberWarmTierCardView()

    private var usesStackCardLayout = false

    // MARK: - Badge views above cards（mem_badge 纯图 + 后台文案）

    private lazy var badge1View = MemberMemBadgeView()
    private lazy var badge2View = MemberMemBadgeView()

    // MARK: - "全网最低" starburst decoration

    private lazy var starburstView: UIImageView = {
        let iv = UIImageView(image: .memLowestpriceBadge)
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    // MARK: - Overrides

    override func addViews() {
        super.addViews()

        // B 样式：未选中 mem_protocol_get_unsel，选中 mem_agree_get_sel_b
        protocolCheckboxView.setCheckboxImages(
            normal:   .memProtocolGetUnsel,
            selected: .memAgreeGetSelB
        )

        // Info panel
        self.addSubview(infoPanelView)
        infoPanelView.addSubview(panelTitleLabel)
        infoPanelView.addSubview(benefitCarousel)

        // Cards
        self.addSubview(cardsScrollView)
        cardsScrollView.addSubview(cardsContentView)
        [card1, card2, card3].forEach { cardsContentView.addSubview($0) }
        self.addSubview(cardsStackView)

        // Badges（骑在 card 顶边，宽度随文案）
        self.addSubview(badge1View)
        self.addSubview(badge2View)
        self.addSubview(starburstView)

        // Tap callbacks
        card1.onTapped = { [weak self] in self?.selectCard(at: 0) }
        card2.onTapped = { [weak self] in self?.selectCard(at: 1) }
        card3.onTapped = { [weak self] in self?.selectCard(at: 2) }
    }

    override func addConstraints() {
        super.addConstraints()

        // Cards scroll view: above button
        cardsScrollView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(148)
            make.bottom.equalTo(self.membenButton.snp.top).offset(-20)
        }

        cardsStackView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(148)
            make.bottom.equalTo(self.membenButton.snp.top).offset(-12)
        }

        cardsContentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalToSuperview()
        }

        remakeScrollCardConstraints()
        remakeBadgeConstraints()
        remakeInfoPanelConstraints()

        panelTitleLabel.snp.makeConstraints { make in
            make.leading.top.equalToSuperview().inset(UIEdgeInsets(top: 12, left: 14, bottom: 0, right: 0))
        }

        benefitCarousel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(14)
            make.top.equalTo(panelTitleLabel.snp.bottom).offset(10)
            make.height.equalTo(benefitCarousel.visibleHeight)
            make.bottom.equalToSuperview().offset(-12)
        }
    }

    override func initData() {
        super.initData()

        // Gold gradient button
        membenButton.applyGradientBackground(
            colors: [
                UIColor(hexString: "#FFEAAB"),
                UIColor(hexString: "#FDF0CC"),
                UIColor(hexString: "#FCD991")
            ],
            borderColor: UIColor(hexString: "#E9D79D")
        )
        membenButton.setTitleTextColor(UIColor(hexString: "#804602"))

        let products = self.viewModel?.pageConfigModel?.productList ?? []

        let secDefault  = products.count > 1 ? (products[1].defaultSelected ?? false) : false
        let thirDefault = products.count > 2 ? (products[2].defaultSelected ?? false) : false
        if thirDefault { selectedCardIndex = 2 }
        else if secDefault { selectedCardIndex = 1 }
        else { selectedCardIndex = 0 }

        configureCard(card1, productAt: 0, from: products)
        configureCard(card2, productAt: 1, from: products)
        configureCard(card3, productAt: 2, from: products)

        applyCardContainerLayout(productCount: products.count)

        let tag1 = products.first?.topTag?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        badge1View.text = tag1

        if products.count > 1 {
            badge2View.text = products[1].topTag
        } else {
            badge2View.text = nil
        }

        let benefitStr = viewModel?.pageConfigModel?.benifitString ?? ""
        if !benefitStr.isEmpty {
            benefitCarousel.configure(items: benefitStr.split(separator: "\n").map(String.init))
        }

        DispatchQueue.main.async { [weak self] in
            self?.scrollToSelectedCard(animated: false)
        }

        updateProtocolAutoRenewalVisibility(for: product(at: selectedCardIndex))
    }

    override func getComdtyId() -> String {
        let products = self.viewModel?.pageConfigModel?.productList ?? []
        guard selectedCardIndex < products.count else { return "" }
        return products[selectedCardIndex].serverProductId ?? ""
    }

    override func getProductId() -> String {
        let products = self.viewModel?.pageConfigModel?.productList ?? []
        guard selectedCardIndex < products.count else { return "" }
        return products[selectedCardIndex].detailInfo?.productId ?? ""
    }

    // MARK: - Private

    private func selectCard(at index: Int) {
        selectedCardIndex = index
        card1.isSelected = (index == 0)
        card2.isSelected = (index == 1)
        card3.isSelected = (index == 2)
        scrollToSelectedCard(animated: true)
        updateProtocolAutoRenewalVisibility(for: product(at: index))
    }

    private func product(at index: Int) -> ProductModel? {
        let products = viewModel?.pageConfigModel?.productList ?? []
        guard index >= 0, index < products.count else { return nil }
        return products[index]
    }

    private func cardView(at index: Int) -> MemberWarmTierCardView {
        switch index {
        case 1: return card2
        case 2: return card3
        default: return card1
        }
    }

    /// 三卡横滑时，选中项滚到可视区域（尽量居中）
    private func scrollToSelectedCard(animated: Bool) {
        guard !usesStackCardLayout else { return }

        let card = cardView(at: selectedCardIndex)
        guard !card.isHidden else { return }

        layoutIfNeeded()
        cardsScrollView.layoutIfNeeded()

        let cardFrame = card.frame
        let visibleWidth = cardsScrollView.bounds.width
        guard visibleWidth > 0 else { return }

        let targetX = cardFrame.midX - visibleWidth / 2
        let maxOffsetX = max(0, cardsScrollView.contentSize.width - visibleWidth)
        let clampedX = max(0, min(targetX, maxOffsetX))
        cardsScrollView.setContentOffset(CGPoint(x: clampedX, y: 0), animated: animated)
    }

    private func applyCardContainerLayout(productCount: Int) {
        let shouldUseStack = productCount == 2
        guard shouldUseStack != usesStackCardLayout else { return }
        usesStackCardLayout = shouldUseStack

        if shouldUseStack {
            cardsScrollView.isHidden = true
            cardsStackView.isHidden = false

            [card1, card2, card3].forEach { $0.snp.removeConstraints() }
            cardsStackView.arrangedSubviews.forEach {
                cardsStackView.removeArrangedSubview($0)
                $0.removeFromSuperview()
            }
            [card1, card2].forEach { cardsStackView.addArrangedSubview($0) }
        } else {
            cardsScrollView.isHidden = false
            cardsStackView.isHidden = true

            cardsStackView.arrangedSubviews.forEach {
                cardsStackView.removeArrangedSubview($0)
                $0.removeFromSuperview()
            }
            [card1, card2, card3].forEach {
                cardsContentView.addSubview($0)
            }
            remakeScrollCardConstraints()
        }

        remakeBadgeConstraints()
        remakeInfoPanelConstraints()

        DispatchQueue.main.async { [weak self] in
            self?.scrollToSelectedCard(animated: false)
        }
    }

    private func remakeScrollCardConstraints() {
        card1.snp.remakeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.top.bottom.equalToSuperview()
            make.width.equalTo(142)
        }
        card2.snp.remakeConstraints { make in
            make.leading.equalTo(card1.snp.trailing).offset(14)
            make.top.bottom.equalToSuperview()
            make.width.equalTo(120)
        }
        card3.snp.remakeConstraints { make in
            make.leading.equalTo(card2.snp.trailing).offset(16)
            make.top.bottom.equalToSuperview()
            make.width.equalTo(120)
            make.trailing.equalToSuperview().offset(-20)
        }
    }

    private func remakeBadgeConstraints() {
        badge1View.snp.remakeConstraints { make in
            make.leading.equalTo(card1)
            make.centerY.equalTo(card1.snp.top)
        }
        badge2View.snp.remakeConstraints { make in
            make.leading.equalTo(card2)
            make.centerY.equalTo(card2.snp.top)
        }
        starburstView.snp.remakeConstraints { make in
            make.size.equalTo(73)
            make.centerX.equalTo(card1.snp.trailing).offset(-24)
            make.centerY.equalTo(card1.snp.top).offset(26)
        }
    }

    /// 文案区始终相对 card1 角标定位，卡片布局切换时跟随上移/下移
    private func remakeInfoPanelConstraints() {
        let panelBottomOffset: CGFloat = usesStackCardLayout ? -8 : -20
        infoPanelView.snp.remakeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.width.equalTo(254)
            make.bottom.equalTo(badge1View.snp.top).offset(panelBottomOffset)
        }
    }

    private func configureCard(_ card: MemberWarmTierCardView,
                                productAt index: Int,
                                from products: [ProductModel]) {
        guard index < products.count else {
            card.isHidden = true
            return
        }
        card.isHidden = false
        let p = products[index]
        let primaryId = IntegerPriceAnimationHelper.primaryProduct(from: products)?.serverProductId
        let isPrimary = p.serverProductId == primaryId
        card.configure(with: .init(
            title: p.remarkName ?? "",
            price: IntegerPriceAnimationHelper.internalCardPriceText(for: p, isPrimary: isPrimary),
            originalPrice: IntegerPriceAnimationHelper.internalCardOriginalPriceText(for: p, isPrimary: isPrimary),
            originalPriceAlpha: IntegerPriceAnimationHelper.internalCardOriginalPriceAlpha(for: p),
            footerText: IntegerPriceAnimationHelper.bottomMarkText(for: p),
            topBadge: p.topTag,
            isSelected: index == selectedCardIndex
        ))
    }

    // MARK: - Title (gold color scheme)

    private func makeTitleAttr() -> NSAttributedString {
        let gold  = UIColor(hexString: "#FDE3AB")
        let white = UIColor.white
        let font  = UIFont.systemFont(ofSize: 20, weight: .bold)

        let attr = NSMutableAttributedString()
        [("3D", gold), ("山水", white), ("高清", gold), ("地图", white)].forEach { text, color in
            attr.append(NSAttributedString(string: text, attributes: [
                .font: font, .foregroundColor: color
            ]))
        }
        return attr
    }

}

