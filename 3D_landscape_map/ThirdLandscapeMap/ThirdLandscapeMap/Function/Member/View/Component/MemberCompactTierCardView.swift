//
//  MemberCompactTierCardView.swift
//  ThirdLandscapeMap
//

import UIKit
import SnapKit

/// 端内付费页新版竖排卡片（三卡横排布局）
/// badge 与底部 footer 样式参考 MemberLifetimeVIPCardView
class MemberCompactTierCardView: UIView {

    // MARK: - Data Model

    struct CardData {
        let title: String
        let price: String           // e.g. "¥129"
        let originalPrice: String?  // e.g. "原价¥399"（删除线）
        let originalPriceAlpha: CGFloat
        let bottomDesc: String?     // e.g. "平均¥0.01/天"
        let topBadge: String?       // badge 有值时显示 .memBadge 图片
        var isSelected: Bool

        init(title: String,
             price: String,
             originalPrice: String? = nil,
             originalPriceAlpha: CGFloat = 1.0,
             bottomDesc: String? = nil,
             topBadge: String? = nil,
             isSelected: Bool = false) {
            self.title = title
            self.price = price
            self.originalPrice = originalPrice
            self.originalPriceAlpha = originalPriceAlpha
            self.bottomDesc = bottomDesc
            self.topBadge = topBadge
            self.isSelected = isSelected
        }
    }

    // MARK: - State

    var isSelected: Bool = false {
        didSet { updateSelectionState() }
    }

    var onTapped: (() -> Void)?

    // MARK: - UI

    /// 主卡片容器（圆角 + 边框 + clipsToBounds 让 footer 跟随圆角）
    private lazy var cardBgView: UIView = {
        let v = UIView()
        v.layer.cornerRadius = 12
        v.layer.borderWidth = 1
        v.clipsToBounds = true
        return v
    }()

    /// mem_badge 纯图 + 后台文案
    private lazy var badgeView = MemberMemBadgeView()

    private lazy var titleLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 14, weight: .regular)
        l.textColor = UIColor(hexString: "#090D17")
        l.textAlignment = .center
        return l
    }()

    private lazy var priceStackView: UIStackView = {
        let sv = UIStackView(arrangedSubviews: [currencyLabel, priceNumberLabel])
        sv.axis = .horizontal
        sv.alignment = .bottom
        sv.spacing = 2
        return sv
    }()

    private lazy var currencyLabel: UILabel = {
        let l = UILabel()
        l.text = "¥"
        l.font = .systemFont(ofSize: 18, weight: .semibold)
        l.textColor = UIColor(hexString: "#090D17")
        return l
    }()

    private lazy var priceNumberLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 28, weight: .semibold)
        l.textColor = UIColor(hexString: "#090D17")
        l.textAlignment = .left
        return l
    }()

    private lazy var originalPriceLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 12, weight: .regular)
        l.textColor = UIColor(red: 9/255, green: 13/255, blue: 23/255, alpha: 0.4)
        l.textAlignment = .center
        return l
    }()

    /// 底部 footer（选中时青色，未选中时 #D3D3D3@20%）
    private let priceContentGuide = UILayoutGuide()

    private lazy var footerView: UIView = {
        let v = UIView()
        return v
    }()

    private lazy var footerLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 11, weight: .regular)
        l.textColor = UIColor(hexString: "#090D17", alpha: 0.6)
        l.textAlignment = .center
        l.numberOfLines = 2
        return l
    }()

    private var priceTopToTitleConstraint: Constraint?
    private var priceCenterYInContentConstraint: Constraint?
    private var originalTopToPriceConstraint: Constraint?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap)))
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup

    private func setupUI() {
        addSubview(cardBgView)
        addSubview(badgeView)

        cardBgView.addSubview(titleLabel)
        cardBgView.addSubview(priceStackView)
        cardBgView.addSubview(originalPriceLabel)
        cardBgView.addSubview(footerView)
        footerView.addSubview(footerLabel)
        cardBgView.addLayoutGuide(priceContentGuide)

        cardBgView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalToSuperview().offset(10)
        }

        badgeView.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.centerY.equalTo(cardBgView.snp.top)
        }

        footerView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(28)
        }

        footerLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(4)
        }

        titleLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(4)
            make.top.equalToSuperview().offset(14)
        }

        priceContentGuide.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom)
            make.bottom.equalTo(footerView.snp.top)
            make.leading.trailing.equalToSuperview()
        }

        priceStackView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            priceTopToTitleConstraint = make.top.equalTo(titleLabel.snp.bottom).offset(4).constraint
            priceCenterYInContentConstraint = make.centerY.equalTo(priceContentGuide).constraint
        }
        priceCenterYInContentConstraint?.deactivate()

        originalPriceLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(4)
            originalTopToPriceConstraint = make.top.equalTo(priceStackView.snp.bottom).offset(4).constraint
            make.bottom.lessThanOrEqualTo(footerView.snp.top).offset(-4)
        }

        updateSelectionState()
    }

    // MARK: - Public Configure

    func configure(with data: CardData) {
        titleLabel.text = data.title
        setPriceText(data.price)

        if let orig = data.originalPrice, !orig.isEmpty {
            let attr = NSAttributedString(
                string: orig,
                attributes: [
                    .strikethroughStyle: NSUnderlineStyle.single.rawValue,
                    .font: UIFont.systemFont(ofSize: 12, weight: .regular),
                    .foregroundColor: UIColor(red: 9/255, green: 13/255, blue: 23/255, alpha: 0.4)
                ]
            )
            originalPriceLabel.attributedText = attr
            originalPriceLabel.alpha = data.originalPriceAlpha
            originalPriceLabel.isHidden = false
            priceCenterYInContentConstraint?.deactivate()
            priceTopToTitleConstraint?.activate()
            originalTopToPriceConstraint?.activate()
        } else {
            originalPriceLabel.isHidden = true
            originalPriceLabel.alpha = 1.0
            originalPriceLabel.attributedText = nil
            originalTopToPriceConstraint?.deactivate()
            priceTopToTitleConstraint?.deactivate()
            priceCenterYInContentConstraint?.activate()
        }

        let footerText = data.bottomDesc?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        footerLabel.text = footerText.replacingOccurrences(of: "\\n", with: "\n")

        badgeView.text = data.topBadge

        isSelected = data.isSelected
    }

    // MARK: - Private

    private func setPriceText(_ priceString: String) {
        let trimmed = priceString.trimmingCharacters(in: .whitespacesAndNewlines)
        let symbolStr: String
        let numStr: String

        if trimmed.hasPrefix("¥") {
            symbolStr = "¥"
            numStr = String(trimmed.dropFirst()).trimmingCharacters(in: .whitespacesAndNewlines)
        } else if trimmed.allSatisfy({ $0.isNumber || $0 == "." }) {
            symbolStr = "¥"
            numStr = trimmed
        } else {
            currencyLabel.isHidden = true
            priceNumberLabel.text = trimmed
            return
        }

        currencyLabel.isHidden = false
        priceNumberLabel.text = numStr.isEmpty ? trimmed : numStr
    }

    private func updateSelectionState() {
        if isSelected {
            cardBgView.backgroundColor = UIColor(hexString: "#E5FAFF")
            cardBgView.layer.borderColor = UIColor(hexString: "#2AE9FF").cgColor
            footerView.backgroundColor = UIColor(hexString: "#2AE9FF")
            footerLabel.textColor = UIColor(hexString: "#090D17", alpha: 0.6)
        } else {
            cardBgView.backgroundColor = .white
            cardBgView.layer.borderColor = UIColor(red: 9/255, green: 13/255, blue: 23/255, alpha: 0.15).cgColor
            footerView.backgroundColor = UIColor(hexString: "#D3D3D3", alpha: 0.2)
            footerLabel.textColor = UIColor(hexString: "#090D17", alpha: 0.4)
        }
    }

    @objc private func handleTap() {
        onTapped?()
    }
}
