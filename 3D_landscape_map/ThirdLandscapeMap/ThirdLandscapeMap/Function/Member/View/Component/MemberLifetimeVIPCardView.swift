//
//  MemberLifetimeVIPCardView.swift
//  ThirdLandscapeMap
//
//  Created by Cursor on 2026/6/10.
//

import UIKit
import SnapKit

/// 订阅页左侧终身 VIP 卡片
class MemberLifetimeVIPCardView: UIView {

    private static let placeholder = "???"
    private static let priceAnimationDelay: TimeInterval = 0.3
    private static let titleTopInset: CGFloat = 20
    private static let priceRowHeight: CGFloat = 38
    private static let priceFont = UIFont.monospacedDigitSystemFont(ofSize: 37, weight: .semibold)

    private lazy var cardView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hexString: "#E5FAFF")
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 2
        view.layer.borderColor = UIColor(hexString: "#2AE9FF").cgColor
        view.clipsToBounds = true
        return view
    }()

    private lazy var badgeView = MemberMemBadgeView()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        label.textColor = UIColor(hexString: "#090D17", alpha: 0.6)
        label.textAlignment = .center
        label.numberOfLines = 2
        return label
    }()

    private lazy var currencyLabel: UILabel = {
        let label = UILabel()
        label.text = "¥"
        label.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        label.textColor = UIColor(hexString: "#090D17")
        return label
    }()

    private lazy var priceSlotView = IntegerSlotMachinePriceView(
        configuration: IntegerSlotMachinePriceConfiguration(
            font: Self.priceFont,
            textColor: UIColor(hexString: "#090D17")
        )
    )

    private lazy var priceRowStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [currencyLabel, priceSlotView])
        stack.axis = .horizontal
        stack.alignment = .lastBaseline
        stack.spacing = 2
        stack.setContentHuggingPriority(.required, for: .horizontal)
        stack.setContentCompressionResistancePriority(.required, for: .horizontal)
        return stack
    }()

    private lazy var originalPriceLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        label.textColor = UIColor.black.withAlphaComponent(0.5)
        label.textAlignment = .center
        label.numberOfLines = 1
        return label
    }()

    private lazy var footerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hexString: "#2AE9FF")
        return view
    }()

    private let priceContentGuide = UILayoutGuide()

    private lazy var footerLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 11, weight: .regular)
        label.textColor = UIColor(hexString: "#090D17", alpha: 0.6)
        label.textAlignment = .center
        label.numberOfLines = 2
        label.lineBreakMode = .byTruncatingTail
        return label
    }()

    private var priceTopToTitleConstraint: Constraint?
    private var priceCenterYInContentConstraint: Constraint?
    private var originalTopToPriceConstraint: Constraint?
    private var priceAnimationWorkItem: DispatchWorkItem?
    private var shouldAnimatePrice = false
    private var animationStartPrice: Int = 0
    private var animationTargetPrice: Int = 0

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        stopPriceAnimation()
    }

    private func setupUI() {
        addSubview(cardView)
        addSubview(badgeView)

        cardView.addSubview(titleLabel)
        cardView.addSubview(priceRowStack)
        cardView.addSubview(originalPriceLabel)
        cardView.addSubview(footerView)
        footerView.addSubview(footerLabel)
        cardView.addLayoutGuide(priceContentGuide)

        cardView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalToSuperview().offset(10)
        }

        badgeView.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.centerY.equalTo(cardView.snp.top)
        }

        footerView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(48)
        }

        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(Self.titleTopInset)
            make.leading.trailing.equalToSuperview().inset(4)
        }

        priceContentGuide.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom)
            make.bottom.equalTo(footerView.snp.top)
            make.leading.trailing.equalToSuperview()
        }

        priceRowStack.snp.makeConstraints { make in
            priceTopToTitleConstraint = make.top.equalTo(titleLabel.snp.bottom).offset(8).constraint
            priceCenterYInContentConstraint = make.centerY.equalTo(priceContentGuide).constraint
            make.centerX.equalToSuperview()
            make.height.equalTo(Self.priceRowHeight)
        }
        priceCenterYInContentConstraint?.deactivate()

        priceSlotView.snp.makeConstraints { make in
            make.height.equalTo(Self.priceRowHeight)
        }

        originalPriceLabel.snp.makeConstraints { make in
            originalTopToPriceConstraint = make.top.equalTo(priceRowStack.snp.bottom).offset(8).constraint
            make.leading.trailing.equalToSuperview().inset(4)
            make.bottom.lessThanOrEqualTo(footerView.snp.top).offset(-10)
        }

        footerLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(6)
        }
    }

    func configure(with product: ProductModel?) {
        stopPriceAnimation()

        titleLabel.text = displayText(product?.remarkName)

        if let original = IntegerPriceAnimationHelper.originalPriceText(for: product) {
            originalPriceLabel.isHidden = false
            originalPriceLabel.attributedText = NSAttributedString(
                string: original,
                attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue]
            )
            priceCenterYInContentConstraint?.deactivate()
            priceTopToTitleConstraint?.activate()
            originalTopToPriceConstraint?.activate()
        } else {
            originalPriceLabel.isHidden = true
            originalPriceLabel.attributedText = nil
            originalTopToPriceConstraint?.deactivate()
            priceTopToTitleConstraint?.deactivate()
            priceCenterYInContentConstraint?.activate()
        }

        let footer = IntegerPriceAnimationHelper.footerText(for: product)
        footerLabel.text = footer.text.replacingOccurrences(of: "\\n", with: "\n")
        footerLabel.alpha = footer.alpha
        footerView.isHidden = footer.text.isEmpty

        badgeView.text = product?.topTag
        applyPrice(from: product)
    }

    /// 页面展示后触发价格老虎机动画
    func startPriceAnimation(delay: TimeInterval = MemberLifetimeVIPCardView.priceAnimationDelay) {
        guard shouldAnimatePrice else { return }
        shouldAnimatePrice = false

        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.priceSlotView.startCountdown(from: self.animationStartPrice, to: self.animationTargetPrice)
        }
        priceAnimationWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: workItem)
    }

    func stopPriceAnimation() {
        priceAnimationWorkItem?.cancel()
        priceAnimationWorkItem = nil
        priceSlotView.stopCountdown()
        shouldAnimatePrice = false
    }

    // MARK: - Private

    private func applyPrice(from product: ProductModel?) {
        if let range = IntegerPriceAnimationHelper.priceRange(for: product) {
            shouldAnimatePrice = true
            animationStartPrice = range.start
            animationTargetPrice = range.end
            showPrice(range.start, animated: false)
            return
        }

        shouldAnimatePrice = false
        let staticPrice = resolveStaticPrice(from: product)
        showPrice(staticPrice, animated: false)
    }

    private func showPrice(_ price: Int, animated: Bool) {
        priceSlotView.prepare(startPrice: price, endPrice: price)
        priceSlotView.setPrice(price, animated: animated)
    }

    private func resolveStaticPrice(from product: ProductModel?) -> Int {
        if let end = IntegerPriceAnimationHelper.customPriceRange(from: product?.customConfig)?.end {
            return end
        }
        let parsed = IntegerPriceAnimationHelper.parsePrice(from: product?.discountDescription)
        return parsed > 0 ? parsed : 0
    }

    private func displayText(_ value: String?) -> String {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else {
            return Self.placeholder
        }
        return value
    }
}
