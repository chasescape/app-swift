//
//  MemberAgreementCheckboxView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/9/26.
//

import UIKit
import SnapKit

/// 会员协议勾选框组件
/// 根据 Figma 设计实现，包含勾选框和可点击的协议链接
class MemberAgreementCheckboxView: UIView {

    private static let fullAgreementText = "阅读并同意《会员服务协议》与《自动续期协议》"
    private static let serviceOnlyAgreementText = "阅读并同意《会员服务协议》"
    private static let checkboxSize: CGFloat = 16
    private static let checkboxSpacing: CGFloat = 4

    private lazy var checkboxButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "mem_protocol_get_unsel"), for: .normal)
        button.setImage(UIImage(named: "mem_protocol_get_sel"), for: .selected)
        button.addTarget(self, action: #selector(checkboxTapped), for: .touchUpInside)
        return button
    }()

    private lazy var agreementTextView: UITextView = {
        let textView = UITextView()
        textView.backgroundColor = .clear
        textView.isEditable = false
        textView.isScrollEnabled = false
        textView.isSelectable = true
        textView.textContainerInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.delegate = self
        return textView
    }()

    private var agreementTextHeightConstraint: Constraint?
    private var agreementTextColor = UIColor(hexString: "#090D17", alpha: 0.4)
    private var agreementLinkColor: UIColor?
    private var agreementFont: UIFont?

    var isSelected: Bool = false {
        didSet { checkboxButton.isSelected = isSelected }
    }

    /// 是否展示《自动续期协议》文案与链接
    var showsAutoRenewalAgreement: Bool = true {
        didSet {
            guard showsAutoRenewalAgreement != oldValue else { return }
            refreshAgreementText()
        }
    }

    var onServiceAgreementTapped: (() -> Void)?
    var onAutoRenewalAgreementTapped: (() -> Void)?
    var onCheckboxChanged: ((Bool) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setAgreementAppearance(
            textColor: agreementTextColor,
            linkColor: agreementTextColor
        )
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        addSubview(checkboxButton)
        addSubview(agreementTextView)

        checkboxButton.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.top.equalToSuperview()
            make.size.equalTo(Self.checkboxSize)
        }

        agreementTextView.snp.makeConstraints { make in
            make.leading.equalTo(checkboxButton.snp.trailing).offset(Self.checkboxSpacing)
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            agreementTextHeightConstraint = make.height.equalTo(16).constraint
        }
    }

    func setAgreementAppearance(
        textColor: UIColor,
        linkColor: UIColor? = nil,
        font: UIFont? = nil
    ) {
        agreementTextColor = textColor
        agreementLinkColor = linkColor
        agreementFont = font
        refreshAgreementText()
        setNeedsLayout()
    }

    func setCheckboxImages(normal: UIImage?, selected: UIImage?) {
        if let normal { checkboxButton.setImage(normal, for: .normal) }
        if let selected { checkboxButton.setImage(selected, for: .selected) }
    }

    func setSelected(_ selected: Bool, animated: Bool = false) {
        if animated {
            UIView.animate(withDuration: 0.2) { self.isSelected = selected }
        } else {
            isSelected = selected
        }
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: resolvedAgreementHeight())
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        updateAgreementTextLayout()
    }

    private var currentAgreementText: String {
        showsAutoRenewalAgreement ? Self.fullAgreementText : Self.serviceOnlyAgreementText
    }

    private func refreshAgreementText() {
        applyAgreementAppearance(
            textColor: agreementTextColor,
            linkColor: agreementLinkColor,
            font: agreementFont
        )
    }

    private func agreementTextWidth() -> CGFloat {
        let occupiedWidth = Self.checkboxSize + Self.checkboxSpacing
        if bounds.width > occupiedWidth { return bounds.width - occupiedWidth }
        return 220
    }

    private func resolvedAgreementHeight() -> CGFloat {
        let width = agreementTextWidth()
        agreementTextView.textContainer.size = CGSize(width: width, height: .greatestFiniteMagnitude)
        let height = agreementTextView.sizeThatFits(
            CGSize(width: width, height: .greatestFiniteMagnitude)
        ).height
        return max(Self.checkboxSize, ceil(height))
    }

    private func updateAgreementTextLayout() {
        guard bounds.width > 0 else { return }
        let width = agreementTextWidth()
        agreementTextView.textContainer.size = CGSize(width: width, height: .greatestFiniteMagnitude)
        agreementTextHeightConstraint?.update(offset: resolvedAgreementHeight())
        invalidateIntrinsicContentSize()
    }

    private func applyAgreementAppearance(
        textColor: UIColor,
        linkColor: UIColor?,
        font: UIFont? = nil
    ) {
        let text = currentAgreementText
        let resolvedFont = font ?? (UIFont(name: "PingFang SC", size: 11) ?? .systemFont(ofSize: 11, weight: .regular))
        let resolvedLinkColor = linkColor ?? textColor
        let attributedString = NSMutableAttributedString(string: text)

        attributedString.addAttributes([
            .foregroundColor: textColor,
            .font: resolvedFont
        ], range: NSRange(location: 0, length: text.count))

        let serviceAgreementRange = (text as NSString).range(of: "《会员服务协议》")
        if serviceAgreementRange.location != NSNotFound {
            attributedString.addAttributes([
                .link: "member://service",
                .foregroundColor: resolvedLinkColor,
                .underlineStyle: 0
            ], range: serviceAgreementRange)
        }

        if showsAutoRenewalAgreement {
            let autoRenewalRange = (text as NSString).range(of: "《自动续期协议》")
            if autoRenewalRange.location != NSNotFound {
                attributedString.addAttributes([
                    .link: "member://autorenewal",
                    .foregroundColor: resolvedLinkColor,
                    .underlineStyle: 0
                ], range: autoRenewalRange)
            }
        }

        agreementTextView.linkTextAttributes = [
            .foregroundColor: resolvedLinkColor,
            .underlineStyle: 0
        ]
        agreementTextView.tintColor = resolvedLinkColor
        agreementTextView.attributedText = attributedString
        updateAgreementTextLayout()
    }

    @objc private func checkboxTapped() {
        isSelected.toggle()
        onCheckboxChanged?(isSelected)
    }
}

extension MemberAgreementCheckboxView: UITextViewDelegate {

    func textView(
        _ textView: UITextView,
        shouldInteractWith URL: URL,
        in characterRange: NSRange,
        interaction: UITextItemInteraction
    ) -> Bool {
        if URL.scheme == /*member*/"gmZI6T50CRn8eYATzv+78A==".dm_decrypt() {
            if URL.host == /*service*/"5/9CQUnQ/eNsIjHyq1533Q==".dm_decrypt() {
                onServiceAgreementTapped?()
            } else if URL.host == "autorenewal" {
                onAutoRenewalAgreementTapped?()
            }
            return false
        }
        return true
    }
}
