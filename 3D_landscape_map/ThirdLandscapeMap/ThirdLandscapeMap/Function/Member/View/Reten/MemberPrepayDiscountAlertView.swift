//
//  MemberPrepayDiscountAlertView.swift
//  ThirdLandscapeMap
//
//  Created by Cursor on 2026/6/11.
//

import UIKit
import SnapKit

/// 付费前优惠弹窗（付费页出现时展示）
class MemberPrepayDiscountAlertView: UIView {
    
    private static let cardWidth: CGFloat = 375
    private static let cardAspectRatio: CGFloat = 1368.0 / 1125.0
    private static let copyHorizontalOffset: CGFloat = -16
    private static let priceCenterYOffset: CGFloat = 6
    private static let claimButtonHorizontalOffset: CGFloat = -6
    private static let claimButtonTopSpacing: CGFloat = 16
    private static let claimButtonHeight: CGFloat = 48
    private static let priceAnimationDelay: TimeInterval = 1.0
    
    private lazy var bgView: UIView = {
        let view = UIView()
        view.backgroundColor = .black.withAlphaComponent(0.7)
        return view
    }()
    
    private lazy var containerView = UIView()
    
    private lazy var cardImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .menDiscountBg
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = true
        return imageView
    }()
    
    private lazy var priceGroupView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [currencyLabel, priceSlotView])
        stack.axis = .horizontal
        stack.alignment = .lastBaseline
        stack.spacing = 4
        stack.setContentHuggingPriority(.required, for: .horizontal)
        return stack
    }()
    
    private lazy var currencyLabel: UILabel = {
        let label = UILabel()
        label.text = "¥"
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textColor = .white
        return label
    }()
    
    private lazy var priceSlotView = IntegerSlotMachinePriceView(
        configuration: IntegerSlotMachinePriceConfiguration(
            font: UIFont.monospacedDigitSystemFont(ofSize: 54, weight: .bold),
            textColor: .white
        )
    )
    
    private lazy var badgeImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .menDiscountBadge
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = false
        return imageView
    }()
    
    private lazy var badgeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 10, weight: .bold)
        label.textColor = UIColor(hexString: "#FC4625")
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.7
        return label
    }()
    
    private lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "领取折扣查看高清3D山水地图"
        label.font = UIFont.systemFont(ofSize: 13, weight: .regular)
        label.textColor = UIColor.white.withAlphaComponent(0.9)
        label.textAlignment = .center
        label.numberOfLines = 2
        return label
    }()
    
    private lazy var claimButton: MemberImageActionButton = {
        let button = MemberImageActionButton(image: .menGetBtnYellow, cornerRadius: Self.claimButtonHeight / 2)
        button.onTapped = { [weak self] in
            self?.claimTapped()
        }
        return button
    }()
    
    private lazy var closeButton: UIButton = {
        var configuration = UIButton.Configuration.plain()
        configuration.imagePadding = 20
        let button = UIButton(configuration: configuration)
        button.setImage(.memRentenClose, for: .normal)
        button.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        return button
    }()
    
    private weak var viewModel: MemberViewModel?
    private var priceAnimationWorkItem: DispatchWorkItem?
    private var targetPrice: Int = 0
    
    init(viewModel: MemberViewModel) {
        super.init(frame: .zero)
        self.viewModel = viewModel
        setupUI()
        configurePriceData()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
        priceAnimationWorkItem?.cancel()
        priceSlotView.stopCountdown()
    }
    
    private func setupUI() {
        addSubview(bgView)
        addSubview(containerView)
        containerView.addSubview(cardImageView)
        containerView.addSubview(closeButton)
        
        cardImageView.addSubview(priceGroupView)
        cardImageView.addSubview(badgeImageView)
        badgeImageView.addSubview(badgeLabel)
        cardImageView.addSubview(subtitleLabel)
        cardImageView.addSubview(claimButton)
        
        bgView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        containerView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(Self.cardWidth)
        }
        
        cardImageView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.width.equalTo(Self.cardWidth)
            make.height.equalTo(cardImageView.snp.width).multipliedBy(Self.cardAspectRatio)
        }
        
        closeButton.snp.makeConstraints { make in
            make.top.equalTo(cardImageView.snp.bottom).offset(24)
            make.centerX.bottom.equalToSuperview()
            make.size.equalTo(44)
        }
        
        priceGroupView.snp.makeConstraints { make in
            make.centerX.equalToSuperview().offset(Self.copyHorizontalOffset)
            make.centerY.equalToSuperview().offset(Self.priceCenterYOffset)
        }
        
        badgeImageView.snp.makeConstraints { make in
            make.leading.equalTo(priceSlotView.snp.trailing).offset(-6)
            make.bottom.equalTo(priceSlotView.snp.top).offset(12)
            make.size.equalTo(CGSize(width: 56, height: 18))
        }
        
        badgeLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(priceGroupView.snp.bottom).offset(12)
            make.leading.trailing.equalToSuperview().inset(32)
        }
        
        claimButton.snp.makeConstraints { make in
            make.top.equalTo(subtitleLabel.snp.bottom).offset(Self.claimButtonTopSpacing)
            make.centerX.equalToSuperview().offset(Self.claimButtonHorizontalOffset)
            make.size.equalTo(CGSize(width: 191, height: Self.claimButtonHeight))
        }
    }
    
    private func configurePriceData() {
        let product = IntegerPriceAnimationHelper.primaryProduct(from: viewModel?.pageConfigModel?.productList)

        if IntegerPriceAnimationHelper.useTestValues {
            targetPrice = IntegerPriceAnimationHelper.testEndPrice
            applyBadge(diff: IntegerPriceAnimationHelper.testStartPrice - IntegerPriceAnimationHelper.testEndPrice)
            return
        }

        if let range = IntegerPriceAnimationHelper.customPriceRange(from: product?.customConfig) {
            targetPrice = range.end
            applyBadge(diff: IntegerPriceAnimationHelper.customPriceDifference(from: product?.customConfig))
        } else {
            targetPrice = IntegerPriceAnimationHelper.parsePrice(from: product?.discountDescription)
            if targetPrice <= 0 {
                targetPrice = Int(product?.detailInfo?.unitPrice ?? 0)
            }
            applyBadge(diff: nil)
        }
    }

    private func applyBadge(diff: Int?) {
        guard let diff, diff > 0 else {
            badgeImageView.isHidden = true
            badgeLabel.text = nil
            return
        }
        badgeImageView.isHidden = false
        badgeLabel.text = "直降\(diff)元"
    }
    
    func show(superView: UIView) {
        configurePriceData()
        superView.addSubview(self)
        snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        MemberAnalytics.trackPrepayDiscountShow()
        MemberManager.shared.trackPrepayDiscountPayment = true
        
        let startPrice = startPriceValue()
        priceSlotView.prepare(startPrice: startPrice, endPrice: targetPrice)
        priceSlotView.setPrice(startPrice, animated: false)
        
        containerView.transform = CGAffineTransform(scaleX: 0.3, y: 0.3)
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0) {
            self.containerView.transform = .identity
        } completion: { _ in
            let workItem = DispatchWorkItem { [weak self] in
                guard let self else { return }
                self.priceSlotView.startCountdown(from: self.startPriceValue(), to: self.targetPrice)
            }
            self.priceAnimationWorkItem = workItem
            DispatchQueue.main.asyncAfter(deadline: .now() + Self.priceAnimationDelay, execute: workItem)
        }
    }
    
    func hide() {
        priceAnimationWorkItem?.cancel()
        priceAnimationWorkItem = nil
        priceSlotView.stopCountdown()
        removeFromSuperview()
    }
    
    private func startPriceValue() -> Int {
        let product = IntegerPriceAnimationHelper.primaryProduct(from: viewModel?.pageConfigModel?.productList)
        if let range = IntegerPriceAnimationHelper.priceRange(for: product) {
            return range.start
        }
        return targetPrice + 61
    }
    
    @objc private func claimTapped() {
        guard let viewModel else { return }
        let payment = viewModel.resolvePaymentProduct(commodityId: "", productId: "")
        MemberAnalytics.trackPrepayDiscountClaim()
        NotificationCenter.default.post(name: .retenContinuteClick, object: nil)
        hide()
        viewModel.memberStart(
            comdtyId: payment.commodityId,
            productId: payment.productId
        )
    }
    
    @objc private func closeTapped() {
        MemberAnalytics.trackPrepayDiscountClose()
        hide()
    }
}
