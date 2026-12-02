//
//  MemberInternalStyleViewV2.swift
//  ThirdLandscapeMap
//
//  新版端内付费页：三档横排卡片 + 深色信息面板 + 青色按钮
//

import UIKit
import SnapKit

class MemberInternalStyleViewV2: MemberBaseStyleView {

    // MARK: - Selection

    private var selectedCardIndex: Int = 0

    // MARK: - Info Panel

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
        v.iconImage = .memBenifitGetSel
        v.labelColor = .white
        v.labelFont = .systemFont(ofSize: 13, weight: .regular)
        return v
    }()

    // MARK: - Cards

    private lazy var cardStack: UIStackView = {
        let sv = UIStackView()
        sv.axis = .horizontal
        sv.spacing = 8
        sv.distribution = .fill
        sv.alignment = .fill
        return sv
    }()

    private lazy var card1 = MemberCompactTierCardView()
    private lazy var card2 = MemberCompactTierCardView()
    private lazy var card3 = MemberCompactTierCardView()

    // MARK: - Overrides

    override func addViews() {
        super.addViews()

        // Info panel
        self.addSubview(infoPanelView)
        infoPanelView.addSubview(panelTitleLabel)
        infoPanelView.addSubview(benefitCarousel)

        // Cards
        [card1, card2, card3].forEach { cardStack.addArrangedSubview($0) }
        self.addSubview(cardStack)

        // Card tap callbacks
        card1.onTapped = { [weak self] in self?.selectCard(at: 0) }
        card2.onTapped = { [weak self] in self?.selectCard(at: 1) }
        card3.onTapped = { [weak self] in self?.selectCard(at: 2) }
    }

    override func addConstraints() {
        super.addConstraints()

        // Cards: 127pt tall, above the button with 12pt gap
        cardStack.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(135)    // 127 card + 8 badge overlap
            make.bottom.equalTo(self.membenButton.snp.top).offset(-12)
        }

        // Info panel: left-aligned, above the cards
        infoPanelView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.width.equalTo(254)
            make.bottom.equalTo(cardStack.snp.top).offset(-8)
        }

        panelTitleLabel.snp.makeConstraints { make in
            make.leading.top.equalToSuperview().inset(UIEdgeInsets(top: 12, left: 14, bottom: 0, right: 14))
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

        let products = self.viewModel?.pageConfigModel?.productList ?? []

        // Default: select first card unless backend says otherwise
        let secDefault = products.count > 1 ? (products[1].defaultSelected ?? false) : false
        let thirDefault = products.count > 2 ? (products[2].defaultSelected ?? false) : false
        if thirDefault { selectedCardIndex = 2 }
        else if secDefault { selectedCardIndex = 1 }
        else { selectedCardIndex = 0 }

        configureCard(card1, productAt: 0, from: products)
        configureCard(card2, productAt: 1, from: products)
        configureCard(card3, productAt: 2, from: products)

        applyCardWidthLayout(productCount: products.count, primaryIndex: primaryCardIndex(in: products))

        let benefitStr = viewModel?.pageConfigModel?.benifitString ?? ""
        let benefitItems = benefitStr
            .split(separator: "\n")
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        if benefitItems.isEmpty {
            benefitCarousel.isHidden = true
        } else {
            benefitCarousel.isHidden = false
            benefitCarousel.configure(items: benefitItems)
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
        updateProtocolAutoRenewalVisibility(for: product(at: index))
    }

    private func product(at index: Int) -> ProductModel? {
        let products = viewModel?.pageConfigModel?.productList ?? []
        guard index >= 0, index < products.count else { return nil }
        return products[index]
    }

    private func configureCard(_ card: MemberCompactTierCardView,
                                productAt index: Int,
                                from products: [ProductModel]) {
        guard index < products.count else {
            card.isHidden = true
            return
        }
        let product = products[index]
        let primaryId = IntegerPriceAnimationHelper.primaryProduct(from: products)?.serverProductId
        let isPrimary = product.serverProductId == primaryId
        card.configure(with: .init(
            title: product.remarkName ?? "",
            price: IntegerPriceAnimationHelper.internalCardPriceText(for: product, isPrimary: isPrimary),
            originalPrice: IntegerPriceAnimationHelper.internalCardOriginalPriceText(for: product, isPrimary: isPrimary),
            originalPriceAlpha: IntegerPriceAnimationHelper.internalCardOriginalPriceAlpha(for: product),
            bottomDesc: IntegerPriceAnimationHelper.bottomMarkText(for: product),
            topBadge: product.topTag,
            isSelected: index == selectedCardIndex
        ))
    }

    private func primaryCardIndex(in products: [ProductModel]) -> Int {
        guard let primaryId = IntegerPriceAnimationHelper.primaryProduct(from: products)?.serverProductId else {
            return 0
        }
        return products.firstIndex(where: { $0.serverProductId == primaryId }) ?? 0
    }

    /// 主推卡加宽（与端内 B 142:120 比例接近）
    private func applyCardWidthLayout(productCount: Int, primaryIndex: Int) {
        let cards: [(Int, MemberCompactTierCardView)] = [(0, card1), (1, card2), (2, card3)]

        for (index, card) in cards {
            card.snp.remakeConstraints { make in
                guard index < productCount, !card.isHidden else { return }

                switch productCount {
                case 1:
                    make.width.equalToSuperview()
                case 2:
                    make.width.equalToSuperview().multipliedBy(index == primaryIndex ? 0.55 : 0.45)
                default:
                    make.width.equalToSuperview().multipliedBy(index == primaryIndex ? 0.37 : 0.295)
                }
            }
        }
    }

    // MARK: - Title attributed string

    private func makeTitleAttr() -> NSAttributedString {
        let cyan = UIColor(hexString: "#2AE9FF")
        let white = UIColor.white
        let font = UIFont.systemFont(ofSize: 20, weight: .bold)

        let attr = NSMutableAttributedString()
        let parts: [(String, UIColor)] = [
            ("3D", cyan),
            ("山水", white),
            ("高清", cyan),
            ("地图", white)
        ]
        parts.forEach { text, color in
            attr.append(NSAttributedString(string: text, attributes: [
                .font: font,
                .foregroundColor: color
            ]))
        }
        return attr
    }
}
