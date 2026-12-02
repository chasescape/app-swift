//
//  MemberWarmTierCardView.swift
//  ThirdLandscapeMap
//
//  端内付费 B 方案单品卡片：暖金色调，横向滚动排列
//  Figma: node 2152:8155
//

import UIKit
import SnapKit

class MemberWarmTierCardView: UIView {

    // MARK: - Data

    struct CardData {
        var title: String
        var price: String              // e.g. "¥129"
        var originalPrice: String?     // e.g. "原价¥399" (strikethrough)
        var originalPriceAlpha: CGFloat = 1.0
        var footerText: String?        // e.g. "平均¥0.01/天"
        var topBadge: String?          // e.g. "开通终身使用"
        var isSelected: Bool = false
    }

    // MARK: - Properties

    var isSelected: Bool = false {
        didSet { updateSelectionState() }
    }

    var onTapped: (() -> Void)?

    // MARK: - UI

    private lazy var titleLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 16, weight: .medium)
        l.textColor = UIColor(hexString: "#8B4300")
        l.numberOfLines = 1
        return l
    }()

    private lazy var originalPriceLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 12, weight: .regular)
        return l
    }()

    private lazy var priceLabel: UILabel = {
        let l = UILabel()
        l.textAlignment = .left
        return l
    }()

    private let priceContentGuide = UILayoutGuide()

    private lazy var footerView: UIView = {
        let v = UIView()
        v.clipsToBounds = true
        return v
    }()

    private lazy var footerLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 12, weight: .medium)
        l.textColor = UIColor(hexString: "#B05705")
        l.textAlignment = .center
        return l
    }()

    private var footerGradientLayer: CAGradientLayer?
    private var priceTopToOriginalConstraint: Constraint?
    private var priceCenterYInContentConstraint: Constraint?

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        layer.cornerRadius = 16
        layer.borderWidth = 1
        layer.borderColor = UIColor(hexString: "#FFDD98").cgColor
        clipsToBounds = true

        addSubview(titleLabel)
        addSubview(originalPriceLabel)
        addSubview(priceLabel)
        addSubview(footerView)
        footerView.addSubview(footerLabel)
        addLayoutGuide(priceContentGuide)

        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        addGestureRecognizer(tap)

        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(13)
            make.top.equalToSuperview().offset(24)
            make.trailing.lessThanOrEqualToSuperview().offset(-8)
        }

        originalPriceLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(13)
            make.top.equalTo(titleLabel.snp.bottom).offset(4)
        }

        priceContentGuide.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom)
            make.bottom.equalTo(footerView.snp.top)
            make.leading.trailing.equalToSuperview()
        }

        priceLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(10)
            priceTopToOriginalConstraint = make.top.equalTo(originalPriceLabel.snp.bottom).offset(8).constraint
            priceCenterYInContentConstraint = make.centerY.equalTo(priceContentGuide).constraint
        }
        priceCenterYInContentConstraint?.deactivate()

        footerView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(29)
        }

        footerLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }

        updateSelectionState()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        footerGradientLayer?.frame = footerView.bounds
    }

    // MARK: - Public

    func configure(with data: CardData) {
        titleLabel.text = data.title

        if let orig = data.originalPrice, !orig.isEmpty {
            originalPriceLabel.attributedText = makeStrikeThroughText(orig)
            originalPriceLabel.alpha = data.originalPriceAlpha
            originalPriceLabel.isHidden = false
            priceCenterYInContentConstraint?.deactivate()
            priceTopToOriginalConstraint?.activate()
        } else {
            originalPriceLabel.isHidden = true
            originalPriceLabel.alpha = 1.0
            originalPriceLabel.attributedText = nil
            priceTopToOriginalConstraint?.deactivate()
            priceCenterYInContentConstraint?.activate()
        }

        setPriceText(data.price)
        let footer = data.footerText?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        footerLabel.text = footer
        footerView.isHidden = footer.isEmpty
        isSelected = data.isSelected
    }

    // MARK: - Private

    private func updateSelectionState() {
        if isSelected {
            backgroundColor = UIColor(hexString: "#FCF5DE")
            applyFooterGradient(warm: true)
        } else {
            backgroundColor = .white
            applyFooterGradient(warm: false)
        }
    }

    private func applyFooterGradient(warm: Bool) {
        footerGradientLayer?.removeFromSuperlayer()
        let gl = CAGradientLayer()
        if warm {
            gl.colors = [
                UIColor(hexString: "#FFD08A").cgColor,
                UIColor(hexString: "#FFBA6A").cgColor
            ]
            gl.startPoint = CGPoint(x: 0, y: 0)
            gl.endPoint   = CGPoint(x: 1, y: 1)
        } else {
            gl.colors = [
                UIColor(hexString: "#FCEBC8").cgColor,
                UIColor(hexString: "#FCEBC8").cgColor
            ]
        }
        gl.frame = footerView.bounds
        footerView.layer.insertSublayer(gl, at: 0)
        footerGradientLayer = gl
    }

    private func setPriceText(_ price: String) {
        let trimmed = price.trimmingCharacters(in: .whitespacesAndNewlines)
        let symbolStr: String
        let numStr: String

        if trimmed.hasPrefix("¥") {
            symbolStr = "¥"
            numStr = String(trimmed.dropFirst()).trimmingCharacters(in: .whitespacesAndNewlines)
        } else if trimmed.allSatisfy({ $0.isNumber || $0 == "." }) {
            symbolStr = "¥"
            numStr = trimmed
        } else {
            priceLabel.attributedText = NSAttributedString(string: trimmed, attributes: [
                .font: UIFont.systemFont(ofSize: 33, weight: .semibold),
                .foregroundColor: UIColor(hexString: "#8B4300")
            ])
            return
        }

        let attr = NSMutableAttributedString()
        attr.append(NSAttributedString(string: symbolStr, attributes: [
            .font: UIFont.systemFont(ofSize: 18, weight: .semibold),
            .foregroundColor: UIColor(hexString: "#8B4300")
        ]))
        attr.append(NSAttributedString(string: numStr, attributes: [
            .font: UIFont.systemFont(ofSize: 33, weight: .semibold),
            .foregroundColor: UIColor(hexString: "#8B4300")
        ]))
        priceLabel.attributedText = attr
    }

    private func makeStrikeThroughText(_ text: String) -> NSAttributedString {
        let color = UIColor(red: 177/255, green: 94/255, blue: 16/255, alpha: 0.41)
        return NSAttributedString(string: text, attributes: [
            .font: UIFont.systemFont(ofSize: 12, weight: .regular),
            .foregroundColor: color,
            .strikethroughStyle: NSUnderlineStyle.single.rawValue,
            .strikethroughColor: color
        ])
    }

    @objc private func handleTap() {
        onTapped?()
    }
}
