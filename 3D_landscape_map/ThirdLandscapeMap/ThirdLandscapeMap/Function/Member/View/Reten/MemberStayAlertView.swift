//
//  MemberStayAlertView.swift
//  ThirdLandscapeMap
//

import UIKit
import SnapKit

/// 启动订阅关闭后的全屏挽留页（配置读 newUserGroup）
final class MemberStayAlertView: UIView {

    var onCloseTapped: (() -> Void)?
    var onClaimTapped: (() -> Void)?
    var onOpenWebPage: ((String) -> Void)?

    private weak var viewModel: MemberViewModel?
    private var isProtocolRowRevealed = false
    private var protocolHeightConstraint: Constraint?

    private enum Layout {
        static let benefitContentWidth: CGFloat = 248
        static let benefitTopScreenRatio: CGFloat = 0.505
        static let benefitTopOffset: CGFloat = -10
        static let benefitToProtocolSpacing: CGFloat = 16
        static let claimButtonSize = CGSize(width: 247, height: 60)
        static let protocolToButtonSpacing: CGFloat = 8
        static let bottomInset: CGFloat = 4
        static let benefitRowSpacing: CGFloat = 16
        static let horizontalInset: CGFloat = 20
        static let scrollBottomThreshold: CGFloat = 24
    }

    private lazy var bgImageView: UIImageView = {
        let view = UIImageView(image: .stayBg)
        view.contentMode = .scaleAspectFill
        view.clipsToBounds = true
        return view
    }()

    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(.stayClose, for: .normal)
        button.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        return button
    }()

    private lazy var benefitScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        scrollView.backgroundColor = .clear
        scrollView.delegate = self
        return scrollView
    }()

    private lazy var benefitStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = Layout.benefitRowSpacing
        stack.alignment = .leading
        return stack
    }()

    private lazy var protocolCheckboxView: MemberAgreementCheckboxView = {
        let view = MemberAgreementCheckboxView()
        view.clipsToBounds = true
        view.isUserInteractionEnabled = false
        view.setCheckboxImages(normal: .memProtocolGetUnsel, selected: .stayGetSel)
        view.onServiceAgreementTapped = { [weak self] in
            self?.openWebPage(url: BaseConfig.memberServiceURLStr)
        }
        view.onAutoRenewalAgreementTapped = { [weak self] in
            self?.openWebPage(url: BaseConfig.memberAutoURLStr)
        }
        return view
    }()

    private lazy var claimButton: MemberImageActionButton = {
        let button = MemberImageActionButton(image: .stayGetBtn, cornerRadius: 28)
        button.onTapped = { [weak self] in
            self?.claimTapped()
        }
        return button
    }()

    private let benefitTopGuide = UILayoutGuide()

    init(viewModel: MemberViewModel) {
        self.viewModel = viewModel
        super.init(frame: .zero)
        setupUI()
        bindData()
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        addSubview(bgImageView)
        addSubview(benefitScrollView)
        addSubview(protocolCheckboxView)
        addSubview(claimButton)
        addSubview(closeButton)
        addLayoutGuide(benefitTopGuide)
        benefitScrollView.addSubview(benefitStackView)

        bgImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        closeButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.top.equalTo(safeAreaLayoutGuide).offset(8)
            make.size.equalTo(36)
        }

        claimButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(safeAreaLayoutGuide).offset(-Layout.bottomInset)
            make.size.equalTo(Layout.claimButtonSize)
        }

        protocolCheckboxView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.leading.greaterThanOrEqualToSuperview().offset(Layout.horizontalInset)
            make.trailing.lessThanOrEqualToSuperview().offset(-Layout.horizontalInset)
            make.bottom.equalTo(claimButton.snp.top).offset(-Layout.protocolToButtonSpacing)
            protocolHeightConstraint = make.height.equalTo(0).constraint
        }

        benefitTopGuide.snp.makeConstraints { make in
            make.top.leading.equalToSuperview()
            make.height.equalToSuperview().multipliedBy(Layout.benefitTopScreenRatio)
            make.width.equalTo(1)
        }

        benefitScrollView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(Layout.benefitContentWidth)
            make.top.equalTo(benefitTopGuide.snp.bottom).offset(Layout.benefitTopOffset)
            make.bottom.equalTo(protocolCheckboxView.snp.top).offset(-Layout.benefitToProtocolSpacing)
        }

        benefitStackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }
    }

    private func bindData() {
        let config = viewModel?.pageConfigModel
        closeButton.alpha = CGFloat(config?.pageStyle?.closeButtonAlpha ?? 1.0)
        protocolCheckboxView.setAgreementAppearance(
            textColor: UIColor(hexString: "#333333"),
            linkColor: UIColor(hexString: "#333333")
        )
        protocolCheckboxView.showsAutoRenewalAgreement = false
        // protocolCheck 仅控制默认勾选
        protocolCheckboxView.isSelected = config?.defaultAgreeProtocol ?? false
        reloadBenefits(config?.benifitString ?? "")
    }

    private func reloadBenefits(_ benefitString: String) {
        benefitStackView.arrangedSubviews.forEach { view in
            benefitStackView.removeArrangedSubview(view)
            view.removeFromSuperview()
        }

        benefitString
            .split(separator: "\n")
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .forEach { benefitStackView.addArrangedSubview(makeBenefitRow($0)) }

        benefitScrollView.isHidden = benefitStackView.arrangedSubviews.isEmpty
    }

    // MARK: - Protocol reveal

    private func contentScrollable(_ scrollView: UIScrollView) -> Bool {
        scrollView.layoutIfNeeded()
        return scrollView.contentSize.height > scrollView.bounds.height + 1
    }

    private func shouldRevealProtocolRow(for scrollView: UIScrollView) -> Bool {
        guard contentScrollable(scrollView) else {
            return scrollView.isDragging || scrollView.isDecelerating
        }
        let maxOffsetY = scrollView.contentSize.height
            - scrollView.bounds.height
            + scrollView.adjustedContentInset.bottom
        guard maxOffsetY > 0 else { return true }
        return scrollView.contentOffset.y >= maxOffsetY - Layout.scrollBottomThreshold
    }

    private func evaluateProtocolReveal(for scrollView: UIScrollView) {
        guard !isProtocolRowRevealed else { return }
        guard shouldRevealProtocolRow(for: scrollView) else { return }
        revealProtocolRow()
    }

    private func revealProtocolRow() {
        guard !isProtocolRowRevealed else { return }
        isProtocolRowRevealed = true
        protocolHeightConstraint?.deactivate()
        protocolCheckboxView.isUserInteractionEnabled = true
        protocolCheckboxView.setNeedsLayout()
        protocolCheckboxView.layoutIfNeeded()
        layoutIfNeeded()
    }

    // MARK: - Actions

    @objc private func closeTapped() {
        onCloseTapped?()
    }

    private func claimTapped() {
        if protocolCheckboxView.isSelected {
            onClaimTapped?()
            return
        }
        showAgreeAlert { [weak self] in
            self?.protocolCheckboxView.isSelected = true
            self?.onClaimTapped?()
        }
    }

    private func showAgreeAlert(continueCallback: @escaping () -> Void) {
        let sheetView = MemberAgreementSheetView.show(in: self, animated: true)
        sheetView.showsAutoRenewalAgreement = protocolCheckboxView.showsAutoRenewalAgreement
        sheetView.onAgreeTapped = { [weak self] in
            self?.protocolCheckboxView.isSelected = true
            continueCallback()
        }
        sheetView.onServiceAgreementTapped = { [weak self] in
            self?.openWebPage(url: BaseConfig.memberServiceURLStr)
        }
        sheetView.onAutoRenewalAgreementTapped = { [weak self] in
            self?.openWebPage(url: BaseConfig.memberAutoURLStr)
        }
    }

    private func openWebPage(url: String) {
        if let onOpenWebPage {
            onOpenWebPage(url)
            return
        }
        let webVC = BaseWebViewController()
        webVC.urlString = url
        hostingViewController()?.navigationController?.pushViewController(webVC, animated: true)
    }

    private func hostingViewController() -> UIViewController? {
        var responder: UIResponder? = self
        while let current = responder {
            if let viewController = current as? UIViewController { return viewController }
            responder = current.next
        }
        return nil
    }

    private func makeBenefitRow(_ text: String) -> UIView {
        let container = UIView()

        let dot = UIView()
        dot.backgroundColor = UIColor(hexString: "#C7C2AB")
        dot.layer.cornerRadius = 2

        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = UIColor(hexString: "#333333")
        label.numberOfLines = 0

        container.addSubview(dot)
        container.addSubview(label)

        dot.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.top.equalToSuperview().offset(6)
            make.size.equalTo(4)
        }

        label.snp.makeConstraints { make in
            make.leading.equalTo(dot.snp.trailing).offset(8)
            make.trailing.equalToSuperview()
            make.top.bottom.equalToSuperview()
        }

        return container
    }
}

// MARK: - UIScrollViewDelegate

extension MemberStayAlertView: UIScrollViewDelegate {

    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        evaluateProtocolReveal(for: scrollView)
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard scrollView.isDragging || scrollView.isDecelerating else { return }
        evaluateProtocolReveal(for: scrollView)
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        guard !decelerate else { return }
        evaluateProtocolReveal(for: scrollView)
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        evaluateProtocolReveal(for: scrollView)
    }
}
