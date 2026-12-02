//
//  MemberAgreementSheetView.swift
//  ThirdLandscapeMap
//
//  Created by Auto on 1/9/26.
//

import UIKit
import SnapKit

/// 会员协议弹窗组件
/// 根据 Figma 设计实现，类似系统 sheet 效果
class MemberAgreementSheetView: UIView {
    
    // MARK: - Properties
    
    /// 背景遮罩
    private lazy var backgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        view.alpha = 0
        return view
    }()
    
    /// 弹窗容器
    private lazy var sheetContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 24
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.clipsToBounds = true
        return view
    }()
    
    /// 装饰视图（渐变装饰）
    private lazy var decorationView: GradientView = {
        let view = GradientView()
        view.setColors(hexStrings: ["#D2FBFF", "#CAE7FF"], alpha: 1.0)
        view.setHorizontalGradient()
        return view
    }()
    
    /// 装饰视图（渐变装饰）
    private lazy var decorationVView: GradientView = {
        let view = GradientView()
        view.colors = [
            UIColor.white.withAlphaComponent(0),
            UIColor.white
        ]
        return view
    }()
    
    /// 内容容器
    private lazy var contentContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 协议文本视图（支持链接点击）
    private lazy var agreementTextView: UITextView = {
        let textView = UITextView()
        textView.backgroundColor = .clear
        textView.isEditable = false
        textView.isScrollEnabled = false
        textView.textContainerInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.delegate = self
        textView.textAlignment = .center
        textView.linkTextAttributes = [
            .foregroundColor: UIColor(hexString: "#00D0FF", alpha: 1.0)
        ]
        return textView
    }()
    
    /// 按钮容器
    private lazy var buttonContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 同意并继续按钮
    private lazy var agreeButton: MemberContinueButton = {
        let button = MemberContinueButton()
        button.setTitle("同意并继续")
        button.isBreathingAnimationEnabled = true
        button.isShineAnimationEnabled = true
        button.onTapped = { [weak self] in
            self?.agreeButtonTapped()
        }
        return button
    }()
    
    /// 不同意按钮
    private lazy var disagreeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = .clear
        button.setTitle("不同意", for: .normal)
        button.setTitleColor(UIColor(hexString: "#090D17", alpha: 0.4), for: .normal)
        button.titleLabel?.font = UIFont(name: "PingFang SC", size: 12) ?? UIFont.systemFont(ofSize: 12, weight: .regular)
        button.addTarget(self, action: #selector(disagreeButtonTapped), for: .touchUpInside)
        return button
    }()
    
    /// 弹窗高度约束
    private var sheetHeightConstraint: Constraint?
    
    /// 弹窗底部约束（用于动画）
    private var sheetBottomConstraint: Constraint?
    
    /// 同意按钮点击回调
    var onAgreeTapped: (() -> Void)?
    
    /// 不同意按钮点击回调
    var onDisagreeTapped: (() -> Void)?
    
    /// 服务协议点击回调
    var onServiceAgreementTapped: (() -> Void)?
    
    /// 自动续期协议点击回调
    var onAutoRenewalAgreementTapped: (() -> Void)?

    /// 是否展示《自动续期协议》
    var showsAutoRenewalAgreement: Bool = true {
        didSet {
            guard showsAutoRenewalAgreement != oldValue else { return }
            setupAttributedText()
        }
    }
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupAttributedText()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        backgroundColor = .clear
        
        addSubview(backgroundView)
        addSubview(sheetContainerView)
        
        sheetContainerView.addSubview(decorationView)
        sheetContainerView.addSubview(decorationVView)
        sheetContainerView.addSubview(contentContainerView)
        
        contentContainerView.addSubview(agreementTextView)
        contentContainerView.addSubview(buttonContainerView)
        
        buttonContainerView.addSubview(agreeButton)
        buttonContainerView.addSubview(disagreeButton)
        
        // 背景遮罩约束
        backgroundView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 弹窗容器约束（从底部弹出）
        sheetContainerView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            sheetBottomConstraint = make.bottom.equalToSuperview().offset(180).constraint // 初始位置在屏幕外
            sheetHeightConstraint = make.height.equalTo(180).constraint
        }
        
        // 装饰视图约束
        decorationView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        decorationVView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        // 内容容器约束
        contentContainerView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(24)
            make.leading.equalToSuperview().offset(12)
            make.trailing.equalToSuperview().offset(-12)
            make.bottom.equalToSuperview()
        }
        
        // 协议文本约束
        agreementTextView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalToSuperview()
        }
        
        // 按钮容器约束（距离协议文本20px）
        buttonContainerView.snp.makeConstraints { make in
            make.top.equalTo(agreementTextView.snp.bottom).offset(20)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        // 同意按钮约束
        agreeButton.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(56)
        }
        
        // 不同意按钮约束（距离同意按钮12px）
        disagreeButton.snp.makeConstraints { make in
            make.top.equalTo(agreeButton.snp.bottom).offset(12)
            make.centerX.equalToSuperview()
            make.height.equalTo(20)
        }
        
        // 添加背景点击手势
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped))
        backgroundView.addGestureRecognizer(tapGesture)
    }
    
    private func setupAttributedText() {
        let text = showsAutoRenewalAgreement
            ? "请您阅读并同意 《服务协议》 和《自动续期协议》"
            : "请您阅读并同意 《服务协议》"
        let attributedString = NSMutableAttributedString(string: text)
        
        // 设置整体文本样式
        let textColor = UIColor(hexString: "#090D17")
        let font = UIFont(name: "PingFang SC", size: 14) ?? UIFont.systemFont(ofSize: 14, weight: .regular)
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center
        paragraphStyle.lineSpacing = 4
        
        attributedString.addAttributes([
            .foregroundColor: textColor,
            .font: font,
            .paragraphStyle: paragraphStyle
        ], range: NSRange(location: 0, length: text.count))
        
        // 设置《服务协议》为链接
        let serviceAgreementRange = (text as NSString).range(of: "《服务协议》")
        if serviceAgreementRange.location != NSNotFound {
            attributedString.addAttribute(.link, value: "member://service", range: serviceAgreementRange)
        }
        
        // 设置《自动续期协议》为链接
        if showsAutoRenewalAgreement {
            let autoRenewalRange = (text as NSString).range(of: "《自动续期协议》")
            if autoRenewalRange.location != NSNotFound {
                attributedString.addAttribute(.link, value: "member://autorenewal", range: autoRenewalRange)
            }
        }
        
        agreementTextView.attributedText = attributedString
    }
    
    // MARK: - Actions
    
    @objc private func backgroundTapped() {
        dismiss(animated: true)
    }
    
    private func agreeButtonTapped() {
        onAgreeTapped?()
        dismiss(animated: true)
    }
    
    @objc private func disagreeButtonTapped() {
        onDisagreeTapped?()
        dismiss(animated: true)
    }
    
    // MARK: - Public Methods
    
    /// 显示弹窗
    /// - Parameter animated: 是否使用动画
    func show(animated: Bool = true) {
        guard let superview = superview else { return }
        
        if animated {
            // 先设置初始位置
            sheetBottomConstraint?.update(offset: 180)
            layoutIfNeeded()
            
            // 动画显示
            UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: .curveEaseOut) {
                self.backgroundView.alpha = 1.0
                self.sheetBottomConstraint?.update(offset: 0)
                self.layoutIfNeeded()
            }
        } else {
            backgroundView.alpha = 1.0
            sheetBottomConstraint?.update(offset: 0)
        }
    }
    
    /// 隐藏弹窗
    /// - Parameter animated: 是否使用动画
    func dismiss(animated: Bool = true) {
        if animated {
            UIView.animate(withDuration: 0.25, delay: 0, options: .curveEaseIn) {
                self.backgroundView.alpha = 0.0
                self.sheetBottomConstraint?.update(offset: 180)
                self.layoutIfNeeded()
            } completion: { _ in
                self.removeFromSuperview()
            }
        } else {
            removeFromSuperview()
        }
    }
    
    /// 设置协议文本
    /// - Parameter text: 协议文本
    func setAgreementText(_ text: String) {
        setupAttributedText()
    }
    
    /// 设置同意按钮文字
    /// - Parameter title: 按钮文字
    func setAgreeButtonTitle(_ title: String) {
        agreeButton.setTitle(title)
    }
    
    /// 设置不同意按钮文字
    /// - Parameter title: 按钮文字
    func setDisagreeButtonTitle(_ title: String) {
        disagreeButton.setTitle(title, for: .normal)
    }
}

// MARK: - UITextViewDelegate

extension MemberAgreementSheetView: UITextViewDelegate {
    
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        // 处理协议链接点击
        if URL.scheme == /*member*/"gmZI6T50CRn8eYATzv+78A==".dm_decrypt() {
            if URL.host == /*service*/"5/9CQUnQ/eNsIjHyq1533Q==".dm_decrypt() {
                // 点击《服务协议》
                onServiceAgreementTapped?()
            } else if URL.host == "autorenewal" {
                // 点击《自动续期协议》
                onAutoRenewalAgreementTapped?()
            }
            return false // 阻止系统默认行为
        }
        return true
    }
}

// MARK: - Convenience Extension

extension MemberAgreementSheetView {
    
    /// 在指定视图控制器中显示弹窗
    /// - Parameters:
    ///   - viewController: 目标视图控制器
    ///   - animated: 是否使用动画
    static func show(in superView: UIView, animated: Bool = true) -> MemberAgreementSheetView {
        let sheetView = MemberAgreementSheetView()
        
        superView.addSubview(sheetView)
        sheetView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        sheetView.show(animated: animated)
        
        return sheetView
    }
}

