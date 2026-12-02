//
//  MemRetenAlertView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/12/26.
//

import UIKit
import SnapKit

class MemberRetenAlertView: UIView {

    private static let defaultPraiseText = "超99.99%用户领取并好评！"
    private static let praiseTextColor = UIColor(hexString: "#E86229", alpha: 0.8)

    private lazy var bgView: UIView = {
        let view = UIView()
        view.backgroundColor = .black.withAlphaComponent(0.7)
        return view
    }()
    
    private lazy var containerView: UIView = {
        let view = UIView()
        return view
    }()
    
    private lazy var contentView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 24
        view.clipsToBounds = true
        return view
    }()
    
    private lazy var disignImageView: UIImageView = {
        let view = UIImageView()
        view.image = .memRentenDesign
        return view
    }()
    
    private lazy var textImageView: UIImageView = {
        let view = UIImageView()
        view.image = .memRentenText
        view.contentMode = .scaleAspectFit
        return view
    }()
    
    private lazy var freeTrialImageView: UIImageView = {
        let view = UIImageView()
        view.image = .memFreeTrial
        return view
    }()

    private lazy var remarkLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 22, weight: .semibold)
        label.textColor = UIColor(hexString: "#E86229")
        label.textAlignment = .center
        label.numberOfLines = 2
        label.isHidden = true
        return label
    }()
    
    private lazy var userContainer: UIView = {
        let view = UIView()
        return view
    }()
    
    private lazy var userImageView: UIImageView = {
        let view = UIImageView()
        view.image = .memRetenGood
        return view
    }()
    
    private lazy var userTextLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        label.textColor = Self.praiseTextColor
        label.numberOfLines = 0
        label.textAlignment = .center
        label.text = Self.defaultPraiseText
        return label
    }()
    
    private lazy var receiveButton: MemberReceiveButton = {
        let view = MemberReceiveButton()
        view.isBreathingAnimationEnabled = true
        view.isShineAnimationEnabled = true
        view.onTapped = { [weak self] in
            guard let self, let viewModel = self.viewModel else { return }
            let payment = viewModel.resolvePaymentProduct(commodityId: "", productId: "")
            MemberAnalytics.trackPostpayDiscountClaim(
                entryPoint: viewModel.showFromType.eventEntranceValue,
                price: payment.unitPriceText
            )
            NotificationCenter.default.post(name: .retenContinuteClick, object: nil)
            viewModel.memberStart(
                comdtyId: payment.commodityId,
                productId: payment.productId,
                isReten: true
            )
        }
        return view
    }()
    
    private lazy var closeButton: UIButton = {
        var configuration = UIButton.Configuration.plain()
        configuration.imagePadding = 20
        let button = UIButton(configuration: configuration)
        button.setImage(.memRentenClose, for: .normal)
        button.addTarget(self, action: #selector(closeClick), for: .touchUpInside)
        return button
    }()
    
    weak private var viewModel: MemberViewModel?
    
    init(viewModel: MemberViewModel){
        super.init(frame: .zero)
        self.viewModel = viewModel
        initUI()
        configureData()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func initUI(){
        addSubview(bgView)
        addSubview(containerView)
        containerView.addSubview(contentView)
        containerView.addSubview(closeButton)
        
        contentView.addSubview(disignImageView)
        contentView.addSubview(textImageView)
        contentView.addSubview(freeTrialImageView)
        contentView.addSubview(remarkLabel)
        contentView.addSubview(userContainer)
        userContainer.addSubview(userImageView)
        userContainer.addSubview(userTextLabel)
        contentView.addSubview(receiveButton)
        
        bgView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        containerView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(308)
        }
        
        contentView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        closeButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(contentView.snp.bottom).offset(24)
            make.size.equalTo(44)
        }
        
        disignImageView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalToSuperview()
        }
        
        textImageView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(17)
            make.centerX.equalToSuperview()
            make.width.equalTo(218)
            make.height.equalTo(59)
        }
        
        freeTrialImageView.snp.makeConstraints { make in
            make.top.equalTo(textImageView.snp.bottom).offset(8)
            make.centerX.equalToSuperview()
        }

        remarkLabel.snp.makeConstraints { make in
            make.top.equalTo(textImageView.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(16)
        }

        userContainer.snp.makeConstraints { make in
            make.top.equalTo(freeTrialImageView.snp.bottom).offset(16)
            make.centerX.equalToSuperview()
            make.leading.greaterThanOrEqualToSuperview().offset(16)
            make.trailing.lessThanOrEqualToSuperview().offset(-16)
        }
        
        userImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.top.bottom.equalToSuperview()
        }
        
        userTextLabel.snp.makeConstraints { make in
            make.leading.equalTo(userImageView.snp.trailing).offset(4)
            make.trailing.equalToSuperview()
            make.centerY.equalToSuperview()
        }
        
        receiveButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(16)
            make.top.equalTo(userContainer.snp.bottom).offset(16)
            make.bottom.equalTo(-16)
        }
    }

    private func configureData() {
        let product = IntegerPriceAnimationHelper.primaryProduct(from: viewModel?.pageConfigModel?.productList)
            ?? viewModel?.pageConfigModel?.productList?.first
        let pageStyle = viewModel?.pageConfigModel?.pageStyle

        let remark = product?.remarkName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if remark.isEmpty {
            remarkLabel.isHidden = true
            freeTrialImageView.isHidden = false
        } else {
            remarkLabel.text = remark
            remarkLabel.isHidden = false
            freeTrialImageView.isHidden = true
        }

        let extraDesc = product?.extraDescription?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        userTextLabel.text = extraDesc.isEmpty ? Self.defaultPraiseText : extraDesc
        if let alpha = product?.extraDescriptionAlpha, alpha > 0 {
            userTextLabel.textColor = UIColor(hexString: "#E86229", alpha: CGFloat(alpha))
        } else {
            userTextLabel.textColor = Self.praiseTextColor
        }
        userContainer.isHidden = false
        userImageView.isHidden = false

        userContainer.snp.remakeConstraints { make in
            if remarkLabel.isHidden {
                make.top.equalTo(freeTrialImageView.snp.bottom).offset(16)
            } else {
                make.top.equalTo(remarkLabel.snp.bottom).offset(16)
            }
            make.centerX.equalToSuperview()
            make.leading.greaterThanOrEqualToSuperview().offset(16)
            make.trailing.lessThanOrEqualToSuperview().offset(-16)
        }

        let buttonTitle = pageStyle?.mainButtonTitle?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        receiveButton.setTitle(buttonTitle.isEmpty ? "立即领取" : buttonTitle)

        closeButton.alpha = pageStyle?.closeButtonAlpha ?? 1.0
    }
    
    func show(superView: UIView){
        superView.addSubview(self)
        
        self.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        MemberAnalytics.trackPostpayDiscountShow(
            entryPoint: viewModel?.showFromType.eventEntranceValue ?? ""
        )
        
        self.containerView.transform = CGAffineTransform(scaleX: 0.3, y: 0.3)
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0) {
            self.containerView.transform = .identity
        }
    }
    
    func hide(){
        self.removeFromSuperview()
    }
    
    @objc func closeClick(){
        MemberAnalytics.trackPostpayDiscountClose(
            entryPoint: viewModel?.showFromType.eventEntranceValue ?? ""
        )
        self.hide()
        self.viewModel?.forceCloseMemberPage()
    }
}
