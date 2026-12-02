//
//  MemberSubscriptionStyleViewB.swift
//  ThirdLandscapeMap
//
//  B 方案启动订阅页：金色调单品卡片 + 金渐变按钮
//  Figma: node 2152:8024
//

import UIKit
import SnapKit

class MemberSubscriptionStyleViewB: MemberBaseStyleView {

    // MARK: - Title（使用 mem_open_title 素材）

    private lazy var titleImageView: UIImageView = {
        let iv = UIImageView(image: .memOpenTitle)
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    // MARK: - Benefit carousel（最多 3 行，超过自动轮播）

    private lazy var benefitCarousel: MemberBenefitCarouselView = {
        let v = MemberBenefitCarouselView(rowSpacing: 12)
        v.iconImage  = .memAgreeGetSelB
        v.labelColor = UIColor(hexString: "#B15E10")
        v.labelFont  = .systemFont(ofSize: 14, weight: .medium)
        return v
    }()

    // MARK: - Product Card

    private lazy var productCard: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(hexString: "#FFF9E9")
        v.layer.cornerRadius = 16
        v.layer.borderWidth = 1
        v.layer.borderColor = UIColor(red: 255/255, green: 231/255, blue: 189/255, alpha: 0.58).cgColor
        v.clipsToBounds = false
        return v
    }()

    private lazy var dotImageView: UIImageView = {
        let iv = UIImageView(image: .menGetSelDot)
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    private lazy var productTitleLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 20, weight: .semibold)
        l.textColor = UIColor(hexString: "#8B4300")
        return l
    }()

    private lazy var productSubtitleLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 13, weight: .regular)
        l.textColor = UIColor(hexString: "#B15E10")
        l.numberOfLines = 2
        return l
    }()

    private lazy var titleStackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [productTitleLabel, productSubtitleLabel])
        stack.axis = .vertical
        stack.spacing = 4
        stack.alignment = .leading
        return stack
    }()

    private lazy var mainRowView: UIView = {
        let view = UIView()
        return view
    }()

    private lazy var productPriceLabel: UILabel = {
        let l = UILabel()
        l.textAlignment = .right
        return l
    }()

    // MARK: - Card 右下角装饰图

    /// 与 card 同尺寸的裁剪容器（card 本身 clipsToBounds=false 以允许 badge 溢出）
    private lazy var cardBgClipView: UIView = {
        let v = UIView()
        v.layer.cornerRadius = 16
        v.clipsToBounds = true
        v.isUserInteractionEnabled = false
        return v
    }()

    private lazy var cardBgImageView: UIImageView = {
        let iv = UIImageView(image: .memItemVipBg)
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    private lazy var badgeView = MemberMemBadgeView()

    // MARK: - Overrides

    override func addViews() {
        super.addViews()

        // B 样式：未选中 mem_protocol_get_unsel，选中 mem_agree_get_sel_b
        protocolCheckboxView.setCheckboxImages(
            normal:   .memProtocolGetUnsel,
            selected: .memAgreeGetSelB
        )

        addSubview(titleImageView)
        addSubview(benefitCarousel)

        addSubview(productCard)
        productCard.addSubview(cardBgClipView)
        cardBgClipView.addSubview(cardBgImageView)
        productCard.addSubview(mainRowView)
        mainRowView.addSubview(dotImageView)
        mainRowView.addSubview(titleStackView)
        mainRowView.addSubview(productPriceLabel)

        addSubview(badgeView)
    }

    override func addConstraints() {
        super.addConstraints()

        // Product card：按钮上方 16pt，高度由内容 stack 撑开
        productCard.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalTo(self.membenButton.snp.top).offset(-16)
        }

        mainRowView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.greaterThanOrEqualTo(72)
        }

        badgeView.snp.makeConstraints { make in
            make.trailing.equalTo(productCard.snp.trailing).offset(6)
            make.centerY.equalTo(productCard.snp.top)
        }

        // 裁剪容器与 card 完全重合，置于最底层；贴图贴右下角不超出
        productCard.insertSubview(cardBgClipView, at: 0)
        cardBgClipView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        cardBgImageView.snp.makeConstraints { make in
            make.trailing.bottom.equalToSuperview()
            // 缩小为 card 高度的 55%，按素材自身宽高比，避免 scaleAspectFit 居中留白
            make.height.equalToSuperview().multipliedBy(0.55)
            if let img = cardBgImageView.image, img.size.height > 0 {
                make.width.equalTo(cardBgImageView.snp.height).multipliedBy(img.size.width / img.size.height)
            } else {
                make.width.equalTo(cardBgImageView.snp.height)
            }
        }

        // 卡片内部：圆点 + 标题/副标题 + 价格
        dotImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(10)
            make.centerY.equalToSuperview()
            make.size.equalTo(14)
        }
        titleStackView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(32)
            make.centerY.equalToSuperview()
            make.top.greaterThanOrEqualToSuperview().offset(14)
            make.bottom.lessThanOrEqualToSuperview().offset(-14)
            make.trailing.lessThanOrEqualTo(productPriceLabel.snp.leading).offset(-8)
        }
        productPriceLabel.setContentHuggingPriority(.required, for: .horizontal)
        productPriceLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        productPriceLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
        }

        // 福利轮播：卡片上方 14pt，整体水平居中
        benefitCarousel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.leading.greaterThanOrEqualToSuperview().offset(24)
            make.trailing.lessThanOrEqualToSuperview().offset(-24)
            make.height.equalTo(benefitCarousel.visibleHeight)
            make.bottom.equalTo(productCard.snp.top).offset(-30)
        }

        // 标题图：福利上方 14pt
        titleImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.height.equalTo(41)
            make.bottom.equalTo(benefitCarousel.snp.top).offset(-14)
        }

        // 遮罩：与订阅 A 对齐，top 延伸到卡片上方 250pt
        bottomMaskImageView.snp.remakeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalTo(productCard.snp.top).offset(-400)
        }

        // 按钮与协议底部间距
        membenButton.snp.updateConstraints { make in
            make.bottom.equalTo(protocolCheckboxView.snp.top).offset(-12)
        }
        protocolCheckboxView.snp.updateConstraints { make in
            make.bottom.equalTo(safeAreaLayoutGuide.snp.bottom).offset(-8)
        }
    }

    override func initData() {
        super.initData()

        // 蒙层
        bottomMaskImageView.contentMode = .scaleToFill
        bottomMaskImageView.clipsToBounds = true
        bottomMaskImageView.image = .guideMask

        // 金渐变按钮
        membenButton.applyGradientBackground(
            colors: [
                UIColor(hexString: "#FFEAAB"),
                UIColor(hexString: "#FDF0CC"),
                UIColor(hexString: "#FCD991")
            ],
            borderColor: UIColor(hexString: "#E9D79D")
        )
        membenButton.setTitleTextColor(UIColor(hexString: "#804602"))

        let benefitStr = viewModel?.pageConfigModel?.benifitString ?? ""
        if !benefitStr.isEmpty {
            benefitCarousel.configure(items: benefitStr.split(separator: "\n").map(String.init))
        }

        let product = viewModel?.pageConfigModel?.productList?.first
        productTitleLabel.text = product?.remarkName ?? ""

        let extraDesc = product?.extraDescription?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if SDKCore.shared.reviewStatus() || extraDesc.isEmpty {
            productSubtitleLabel.isHidden = true
            productSubtitleLabel.text = nil
        } else {
            productSubtitleLabel.text = extraDesc
            productSubtitleLabel.alpha = CGFloat(product?.extraDescriptionAlpha ?? 1.0)
            productSubtitleLabel.isHidden = false
        }

        setPriceText(for: product)
        badgeView.text = product?.topTag

        protocolCheckboxView.showsAutoRenewalAgreement = false
    }

    override func startCardPriceAnimation() {
        // B 方案卡片为静态价格展示，暂不接入老虎机动画
    }

    override func getComdtyId() -> String {
        viewModel?.pageConfigModel?.productList?.first?.serverProductId ?? ""
    }

    override func getProductId() -> String {
        viewModel?.pageConfigModel?.productList?.first?.detailInfo?.productId ?? ""
    }

    // MARK: - Helpers

    private func setPriceText(for product: ProductModel?) {
        setPriceText(IntegerPriceAnimationHelper.displayPriceText(for: product))
    }

    private func setPriceText(_ priceString: String) {
        let trimmed = priceString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            productPriceLabel.attributedText = nil
            return
        }

        let priceColor = UIColor(hexString: "#8B4300")
        let symbolStr: String
        let numStr: String

        if trimmed.hasPrefix("¥") {
            symbolStr = "¥"
            numStr = String(trimmed.dropFirst())
        } else if trimmed.allSatisfy({ $0.isNumber || $0 == "." }) {
            symbolStr = "¥"
            numStr = trimmed
        } else {
            productPriceLabel.attributedText = NSAttributedString(string: trimmed, attributes: [
                .font: UIFont.systemFont(ofSize: 25, weight: .semibold),
                .foregroundColor: priceColor
            ])
            return
        }

        let attr = NSMutableAttributedString()
        attr.append(NSAttributedString(string: symbolStr, attributes: [
            .font: UIFont.systemFont(ofSize: 16, weight: .semibold),
            .foregroundColor: priceColor,
            .baselineOffset: NSNumber(value: 6)
        ]))
        attr.append(NSAttributedString(string: numStr, attributes: [
            .font: UIFont.systemFont(ofSize: 25, weight: .semibold),
            .foregroundColor: priceColor
        ]))
        productPriceLabel.attributedText = attr
    }
}
