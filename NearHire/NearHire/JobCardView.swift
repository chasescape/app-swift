import UIKit
import SnapKit

final class PillLabel: UILabel {
    private let contentInsets = UIEdgeInsets(top: 1, left: 10, bottom: -1, right: 10)

    init(text: String, background: UIColor = UIColor.white.withAlphaComponent(0.82), textColor: UIColor = .nhBlack) {
        super.init(frame: .zero)
        self.text = text
        font = .systemFont(ofSize: 10, weight: .semibold)
        self.textColor = textColor
        backgroundColor = background
        textAlignment = .center
        round(8)
        snp.makeConstraints { $0.height.equalTo(24) }
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(
            width: size.width + contentInsets.left + contentInsets.right,
            height: size.height
        )
    }

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: contentInsets))
    }

    required init?(coder: NSCoder) { fatalError() }
}

final class CompanyMarkView: UIView {
    init(job: Job, inverted: Bool = false, size: CGFloat = 36) {
        super.init(frame: .zero)
        backgroundColor = inverted ? .white : .nhBlack
        round(size / 2)
        let label = UILabel.make(String(job.company.prefix(1)), size: 15, weight: .bold, color: inverted ? .nhBlack : .white)
        label.textAlignment = .center
        addSubview(label); label.snp.makeConstraints { $0.edges.equalToSuperview() }
        snp.makeConstraints { $0.size.equalTo(size) }
    }
    required init?(coder: NSCoder) { fatalError() }
}

final class JobCardView: UIControl {
    let job: Job
    var onFavorite: (() -> Void)?
    private let favoriteButton = UIButton.symbol("bookmark", pointSize: 15)

    init(job: Job, tall: Bool = false) {
        self.job = job
        super.init(frame: .zero)
        let darkTheme = AppTheme.current == .dark
        let darkFeatured = tall && AppTheme.current == .dark
        let isApplied = AppStore.shared.records[job.id] == .applied
        let foreground: UIColor = isApplied ? UIColor.nhBlack.withAlphaComponent(0.62) : (tall ? (darkFeatured ? .nhBlack : .white) : (darkTheme ? .nhBlack : AppTheme.current.foreground))
        backgroundColor = isApplied ? UIColor(white: darkTheme ? 0.76 : 0.9, alpha: 1) : (tall ? (darkFeatured ? .nhBlue : .nhBlack) : (darkTheme ? .white : AppTheme.current.surface))
        layer.borderWidth = tall ? 0 : (darkTheme ? 0 : 1)
        layer.borderColor = UIColor.separator.withAlphaComponent(0.22).cgColor
        round(18)

        let mark = CompanyMarkView(job: job, inverted: tall && !darkFeatured)
        let company = UILabel.make(job.company, size: 11, weight: .semibold, color: foreground)
        let location = UILabel.make(job.district, size: 9, color: isApplied ? UIColor.nhBlack.withAlphaComponent(0.45) : (tall ? (darkFeatured ? UIColor.nhBlack.withAlphaComponent(0.55) : UIColor.white.withAlphaComponent(0.55)) : (darkTheme ? UIColor.nhBlack.withAlphaComponent(0.52) : AppTheme.current.secondaryText)))
        let companyText = UIStackView(arrangedSubviews: [company, location]); companyText.axis = .vertical; companyText.spacing = 2
        let companyRow = UIStackView(arrangedSubviews: [mark, companyText, UIView(), favoriteButton]); companyRow.spacing = 10; companyRow.alignment = .center
        favoriteButton.tintColor = foreground
        favoriteButton.backgroundColor = tall ? (darkFeatured ? UIColor.black.withAlphaComponent(0.07) : UIColor.white.withAlphaComponent(0.12)) : UIColor.black.withAlphaComponent(0.07)
        favoriteButton.round(16); favoriteButton.snp.makeConstraints { $0.size.equalTo(32) }
        favoriteButton.addTarget(self, action: #selector(favoriteTapped), for: .touchUpInside)

        let title = UILabel.make(job.title, size: tall ? 23 : 19, weight: .bold, color: foreground); title.numberOfLines = 2
        let pillBackground: UIColor = isApplied ? UIColor.black.withAlphaComponent(0.06) : (darkFeatured ? UIColor.black.withAlphaComponent(0.07) : (tall ? .white : UIColor.black.withAlphaComponent(0.07)))
        let pillText: UIColor = isApplied ? UIColor.nhBlack.withAlphaComponent(0.62) : (tall ? .nhBlack : (darkTheme ? .nhBlack : AppTheme.current.foreground))
        let tags = UIStackView(arrangedSubviews: [
            PillLabel(text: job.salary, background: pillBackground, textColor: pillText),
            PillLabel(text: job.workType, background: pillBackground, textColor: pillText),
            PillLabel(text: job.experience, background: pillBackground, textColor: pillText),
            PillLabel(text: job.workSchedule, background: pillBackground, textColor: pillText)
        ]); tags.spacing = 6
        let date = UILabel.make(isApplied ? (job.isPartTime ? "✓ 已报名" : "✓ 已投递") : job.published, size: 9, weight: isApplied ? .semibold : .regular, color: isApplied ? UIColor.nhBlack.withAlphaComponent(0.55) : (tall ? (darkFeatured ? UIColor.nhBlack.withAlphaComponent(0.55) : UIColor.white.withAlphaComponent(0.55)) : (darkTheme ? UIColor.nhBlack.withAlphaComponent(0.48) : AppTheme.current.secondaryText)))
        let footer = UIStackView(arrangedSubviews: [tags, UIView(), date]); footer.alignment = .center
        let stack = UIStackView(arrangedSubviews: [companyRow, title, UIView(), footer]); stack.axis = .vertical; stack.spacing = 10
        addSubview(stack); stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(16) }
        snp.makeConstraints { $0.height.equalTo(164) }
        refresh()
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard isUserInteractionEnabled, !isHidden, alpha > 0.01, self.point(inside: point, with: event) else { return nil }
        let favoritePoint = favoriteButton.convert(point, from: self)
        if favoriteButton.point(inside: favoritePoint, with: event) {
            return favoriteButton
        }
        return self
    }

    func refresh() {
        let name = AppStore.shared.favorites.contains(job.id) ? "bookmark.fill" : "bookmark"
        favoriteButton.setImage(UIImage(systemName: name), for: .normal)
    }

    @objc private func favoriteTapped() { AppStore.shared.toggleFavorite(job.id); refresh(); onFavorite?() }
    required init?(coder: NSCoder) { fatalError() }
}

final class PageHeaderView: UIView {
    init(kicker: String, title: String, trailing: String) {
        super.init(frame: .zero)
        let secondaryColor: UIColor = AppTheme.current == .dark ? UIColor.white.withAlphaComponent(0.64) : UIColor.black.withAlphaComponent(0.54)
        let kickerLabel = UILabel.make(kicker, size: 10, weight: .bold, color: secondaryColor)
        let titleLabel = UILabel.make(title, size: 34, weight: .bold, color: AppTheme.current.foreground)
        let countLabel = UILabel.make(trailing, size: 11, weight: .medium, color: secondaryColor)
        let row = UIStackView(arrangedSubviews: [titleLabel, UIView(), countLabel]); row.alignment = .bottom
        let stack = UIStackView(arrangedSubviews: [kickerLabel, row]); stack.axis = .vertical; stack.spacing = 4
        addSubview(stack); stack.snp.makeConstraints { $0.edges.equalToSuperview() }
    }
    required init?(coder: NSCoder) { fatalError() }
}
