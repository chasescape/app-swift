import UIKit
import SnapKit

final class PageHeaderView: UIView {
    private let eyebrowLabel = UILabel()
    private let titleLabel = UILabel()
    let actionButton = UIButton(type: .system)

    init(eyebrow: String, title: String, actionSymbol: String? = nil) {
        super.init(frame: .zero)
        eyebrowLabel.text = eyebrow
        eyebrowLabel.textColor = AppTheme.gold
        eyebrowLabel.useAppFont(AppTheme.Typography.eyebrow)
        eyebrowLabel.adjustsFontSizeToFitWidth = true
        titleLabel.text = title
        titleLabel.textColor = AppTheme.cream
        titleLabel.useAppFont(AppTheme.Typography.pageTitle)

        let labels = UIStackView(arrangedSubviews: [eyebrowLabel, titleLabel])
        labels.axis = .vertical
        labels.spacing = AppTheme.Spacing.xs
        addSubview(labels)
        labels.snp.makeConstraints { $0.leading.top.bottom.equalToSuperview() }

        if let actionSymbol {
            actionButton.setImage(.symbol(actionSymbol, size: 17), for: .normal)
            actionButton.tintColor = AppTheme.goldPale
            actionButton.backgroundColor = AppTheme.surface
            actionButton.layer.cornerRadius = 21
            actionButton.layer.borderWidth = 1
            actionButton.layer.borderColor = AppTheme.line.cgColor
            addSubview(actionButton)
            actionButton.snp.makeConstraints {
                $0.trailing.centerY.equalToSuperview()
                $0.size.equalTo(42)
                $0.leading.greaterThanOrEqualTo(labels.snp.trailing).offset(12)
            }
        } else {
            labels.snp.makeConstraints { $0.trailing.lessThanOrEqualToSuperview() }
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

final class CapsuleLabel: UILabel {
    init(text: String, highlighted: Bool = false) {
        super.init(frame: .zero)
        self.text = text
        textAlignment = .center
        useAppFont(AppTheme.Typography.captionStrong)
        textColor = highlighted ? AppTheme.ink : AppTheme.goldLight
        backgroundColor = highlighted ? AppTheme.gold : AppTheme.ink.withAlphaComponent(0.76)
        layer.cornerRadius = 12
        layer.borderWidth = 1
        layer.borderColor = AppTheme.line.cgColor
        clipsToBounds = true
        snp.makeConstraints { $0.height.equalTo(28) }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

final class DealCardCell: UICollectionViewCell {
    static let reuseIdentifier = "DealCardCell"
    private let imageView = UIImageView()
    private let tagLabel = CapsuleLabel(text: "")
    private let favoriteButton = UIButton(type: .system)
    private let brandLabel = UILabel()
    private let titleLabel = UILabel()
    private let priceLabel = UILabel()
    private let originalLabel = UILabel()
    private let deadlineLabel = UILabel()
    private var deal: Deal?
    var favoriteAction: ((Deal) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(refreshCountdown),
            name: DealCountdownTicker.didTick,
            object: nil
        )
        contentView.applyCardStyle(radius: 24)

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        contentView.addSubview(imageView)
        imageView.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview(); $0.height.equalTo(contentView.snp.width).multipliedBy(0.84) }

        imageView.addSubview(tagLabel)
        tagLabel.snp.makeConstraints { $0.leading.top.equalToSuperview().inset(12); $0.width.greaterThanOrEqualTo(70) }

        favoriteButton.tintColor = AppTheme.ink
        favoriteButton.backgroundColor = UIColor.white.withAlphaComponent(0.94)
        favoriteButton.layer.cornerRadius = 17
        favoriteButton.addTarget(self, action: #selector(toggleFavorite), for: .touchUpInside)
        imageView.isUserInteractionEnabled = true
        imageView.addSubview(favoriteButton)
        favoriteButton.snp.makeConstraints { $0.top.trailing.equalToSuperview().inset(10); $0.size.equalTo(34) }

        brandLabel.textColor = AppTheme.muted
        brandLabel.useAppFont(AppTheme.Typography.eyebrow)
        titleLabel.textColor = AppTheme.cream
        titleLabel.useAppFont(AppTheme.Typography.cardTitle, lines: 2)
        priceLabel.textColor = AppTheme.goldPale
        priceLabel.useAppFont(AppTheme.Typography.price)
        originalLabel.textColor = AppTheme.muted
        originalLabel.useAppFont(AppTheme.Typography.caption)
        deadlineLabel.textColor = AppTheme.danger
        deadlineLabel.useAppFont(AppTheme.Typography.caption)

        let priceRow = UIStackView(arrangedSubviews: [priceLabel, originalLabel, UIView()])
        priceRow.spacing = AppTheme.Spacing.xs
        priceRow.alignment = .lastBaseline
        let stack = UIStackView(arrangedSubviews: [brandLabel, titleLabel, priceRow, deadlineLabel])
        stack.axis = .vertical
        stack.spacing = AppTheme.Spacing.xs
        contentView.addSubview(stack)
        stack.snp.makeConstraints { $0.top.equalTo(imageView.snp.bottom).offset(14); $0.leading.trailing.equalToSuperview().inset(16); $0.bottom.lessThanOrEqualToSuperview().inset(16) }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with deal: Deal) {
        self.deal = deal
        imageView.image = UIImage(named: deal.imageName)
        tagLabel.text = deal.isExpired ? "  已结束  " : "  \(deal.tag)  "
        brandLabel.text = deal.brand
        titleLabel.text = deal.title
        priceLabel.text = "¥\(deal.price)"
        originalLabel.attributedText = NSAttributedString(string: "¥\(deal.originalPrice)", attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue])
        refreshCountdown()
        updateFavorite()
    }

    @objc private func refreshCountdown() {
        guard let deal else { return }
        tagLabel.text = deal.isExpired ? "  已结束  " : "  \(deal.tag)  "
        if deal.isExpired {
            deadlineLabel.text = "已结束"
            deadlineLabel.textColor = AppTheme.muted
        } else if DealStore.shared.isViewed(deal) {
            deadlineLabel.text = "已看 · \(deal.deadline)"
            deadlineLabel.textColor = AppTheme.danger
        } else {
            deadlineLabel.text = deal.deadline
            deadlineLabel.textColor = AppTheme.danger
        }
        contentView.alpha = deal.isExpired ? 0.72 : 1
    }

    private func updateFavorite() {
        guard let deal else { return }
        let selected = DealStore.shared.isFavorite(deal)
        favoriteButton.setImage(.symbol(selected ? "bookmark.fill" : "bookmark", size: 15, weight: .semibold), for: .normal)
        favoriteButton.backgroundColor = selected ? AppTheme.gold : UIColor.white.withAlphaComponent(0.94)
        favoriteButton.tintColor = AppTheme.ink
        favoriteButton.accessibilityLabel = selected ? "取消收藏" : "收藏"
    }

    @objc private func toggleFavorite() {
        guard let deal else { return }
        favoriteAction?(deal)
        updateFavorite()
    }
}

final class DealListCell: UITableViewCell {
    static let reuseIdentifier = "DealListCell"
    private let card = UIView()
    private let productImage = UIImageView()
    private let brandLabel = UILabel()
    private let titleLabel = UILabel()
    private let priceLabel = UILabel()
    private let deadlineLabel = UILabel()
    private let statusLabel = UILabel()
    private var deal: Deal?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(refreshCountdown),
            name: DealCountdownTicker.didTick,
            object: nil
        )
        backgroundColor = .clear
        selectionStyle = .none
        card.applyCardStyle(radius: 20)
        contentView.addSubview(card)
        card.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 6, left: 0, bottom: 6, right: 0)); $0.height.equalTo(136) }

        productImage.contentMode = .scaleAspectFill
        productImage.clipsToBounds = true
        productImage.layer.cornerRadius = 14
        card.addSubview(productImage)
        productImage.snp.makeConstraints { $0.leading.top.bottom.equalToSuperview().inset(10); $0.width.equalTo(96) }

        brandLabel.useAppFont(AppTheme.Typography.eyebrow)
        brandLabel.textColor = AppTheme.muted
        titleLabel.useAppFont(AppTheme.Typography.cardTitle, lines: 2)
        titleLabel.textColor = AppTheme.cream
        priceLabel.useAppFont(AppTheme.Typography.price)
        priceLabel.textColor = AppTheme.goldPale
        deadlineLabel.useAppFont(AppTheme.Typography.caption)
        deadlineLabel.textColor = AppTheme.danger
        statusLabel.useAppFont(AppTheme.Typography.caption)
        statusLabel.textColor = AppTheme.muted
        let stack = UIStackView(arrangedSubviews: [brandLabel, titleLabel, priceLabel, deadlineLabel, statusLabel])
        stack.axis = .vertical
        stack.spacing = AppTheme.Spacing.xs
        card.addSubview(stack)
        stack.snp.makeConstraints { $0.leading.equalTo(productImage.snp.trailing).offset(14); $0.trailing.equalToSuperview().inset(14); $0.centerY.equalToSuperview() }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with deal: Deal) {
        self.deal = deal
        productImage.image = UIImage(named: deal.imageName)
        brandLabel.text = deal.brand
        titleLabel.text = deal.title
        priceLabel.text = "¥\(deal.price)"
        refreshCountdown()
    }

    @objc private func refreshCountdown() {
        guard let deal else { return }
        if deal.isExpired {
            deadlineLabel.text = "已结束"
            deadlineLabel.textColor = AppTheme.muted
            statusLabel.text = nil
            statusLabel.isHidden = true
            card.alpha = 0.78
        } else if DealStore.shared.isViewed(deal) {
            deadlineLabel.text = deal.deadline
            deadlineLabel.textColor = AppTheme.danger
            statusLabel.text = "已看"
            statusLabel.isHidden = false
            card.alpha = 1
        } else {
            deadlineLabel.text = deal.deadline
            deadlineLabel.textColor = AppTheme.danger
            statusLabel.text = nil
            statusLabel.isHidden = true
            card.alpha = 1
        }
    }
}

final class EmptyStateView: UIView {
    let actionButton = UIButton(type: .system)

    init(symbol: String, title: String, message: String, actionTitle: String? = nil) {
        super.init(frame: .zero)
        let icon = UIImageView(image: .symbol(symbol, size: 28))
        icon.tintColor = AppTheme.gold
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.textColor = AppTheme.cream
        titleLabel.useAppFont(AppTheme.Typography.cardTitle)
        titleLabel.textAlignment = .center
        let body = UILabel()
        body.text = message
        body.textColor = AppTheme.muted
        body.useAppFont(AppTheme.Typography.supporting, lines: 0)
        body.textAlignment = .center
        let stack = UIStackView(arrangedSubviews: [icon, titleLabel, body])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 10
        addSubview(stack)
        stack.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview() }
        icon.snp.makeConstraints { $0.size.equalTo(34) }

        if let actionTitle {
            actionButton.setTitle(actionTitle, for: .normal)
            actionButton.setTitleColor(AppTheme.ink, for: .normal)
            actionButton.titleLabel?.font = AppTheme.Typography.supportingStrong
            actionButton.backgroundColor = AppTheme.gold
            actionButton.layer.cornerRadius = 18
            actionButton.contentEdgeInsets = UIEdgeInsets(top: 10, left: 18, bottom: 10, right: 18)
            addSubview(actionButton)
            actionButton.snp.makeConstraints { $0.top.equalTo(stack.snp.bottom).offset(16); $0.centerX.bottom.equalToSuperview() }
        } else {
            stack.snp.makeConstraints { $0.bottom.equalToSuperview() }
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

class DarkViewController: UIViewController {
    override var preferredStatusBarStyle: UIStatusBarStyle { .darkContent }
    override func viewDidLoad() {
        super.viewDidLoad()
        DealCountdownTicker.shared.start()
        view.backgroundColor = AppTheme.background
        let backdrop = WarmBackdropView()
        view.insertSubview(backdrop, at: 0)
        backdrop.snp.makeConstraints { $0.edges.equalToSuperview() }
    }

    func open(_ deal: Deal) {
        DealStore.shared.recordBrowse(deal)
        navigationController?.pushViewController(DealDetailViewController(deal: deal), animated: true)
    }
}

class SecondaryDarkViewController: DarkViewController {
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        mainTabController?.setBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isMovingFromParent {
            mainTabController?.setBarHidden(false, animated: animated)
        }
    }
}

extension UIViewController {
    var mainTabController: MainTabBarController? {
        var candidate: UIViewController? = self
        while let current = candidate {
            if let tabs = current as? MainTabBarController { return tabs }
            candidate = current.parent
        }
        return nil
    }
}
