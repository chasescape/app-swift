import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

/// Embedded result UI. It replaces the old pushed search-results controller so
/// the user remains on the AI Reply screen after submitting a query.
final class AIReplySearchResultCardView: UIView {
    private enum Constants { static let optionSpacing = adaptView(adapt: 12) }

    var onRefresh: (() -> Void)?
    var onCopy: ((String) -> Void)?
    private var options: [AIReplyExpressOptionModel] = []
    private var isLoading = false
    private let scrollView = UIScrollView()
    private let scrollContentView = UIView()
    private var optionsHeightConstraint: Constraint?

    private let queryBubbleView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hex: "F0F1F5")
        view.layer.cornerRadius = adaptView(adapt: 12)
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner, .layerMaxXMaxYCorner]
        return view
    }()
    private let queryLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        label.textColor = UIColor(hex: "333333")
        label.numberOfLines = 0
        label.lineBreakMode = .byWordWrapping
        return label
    }()
    private let resultPanelView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hex: "5A7BFF").withAlphaComponent(0.10)
        view.layer.cornerRadius = adaptView(adapt: 16)
        return view
    }()
    private let titleIconView: UIImageView = {
        let view = UIImageView(image: UIImage(named: "card_star_icon"))
        view.contentMode = .scaleAspectFit
        return view
    }()
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .semibold)
        label.textColor = UIColor(hex: "333333")
        label.numberOfLines = 0
        label.lineBreakMode = .byWordWrapping
        return label
    }()
    private lazy var refreshButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle("换一批", for: .normal)
        button.setTitleColor(UIColor(hex: "666666"), for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 12), weight: .regular)
        button.setImage(UIImage(named: "reset_icon"), for: .normal)
        button.tintColor = UIColor(hex: "666666")
        button.semanticContentAttribute = .forceLeftToRight
        button.imageEdgeInsets.right = adaptView(adapt: 3)
        button.addTarget(self, action: #selector(refreshTapped), for: .touchUpInside)
        return button
    }()
    private let optionsCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = Constants.optionSpacing
        layout.minimumInteritemSpacing = 0
        let view = UICollectionView(frame: .zero, collectionViewLayout: layout)
        view.backgroundColor = .clear
        view.showsVerticalScrollIndicator = false
        view.isScrollEnabled = false
        view.register(AIReplySearchOptionCollectionViewCell.self, forCellWithReuseIdentifier: AIReplySearchOptionCollectionViewCell.reuseIdentifier)
        return view
    }()
    private let loadingContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.77)
        view.layer.cornerRadius = adaptView(adapt: 16)
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.white.cgColor
        view.isHidden = true
        return view
    }()
    private let loadingImageView: UIImageView = {
        let view = UIImageView(image: UIImage(named: "loading_img"))
        view.contentMode = .scaleAspectFit
        return view
    }()
    private let loadingTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .medium)
        label.textColor = UIColor(hex: "333333")
        label.textAlignment = .center
        label.text = "生成中..."
        return label
    }()
    private let loadingSubtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        label.textColor = UIColor(hex: "666666")
        label.textAlignment = .center
        label.text = "预计3s后完成"
        return label
    }()
    private var ellipsisTimer: Timer?
    private var ellipsisIndex = 3

    override init(frame: CGRect) {
        super.init(frame: frame)
        // The card replaces the example content underneath it, so it must be
        // opaque even though the surrounding home surfaces use translucency.
        backgroundColor = UIColor(hex: "FEFEFE")
        layer.cornerRadius = adaptView(adapt: 16)
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.cgColor
        clipsToBounds = true
        addSubview(scrollView)
        scrollView.addSubview(scrollContentView)
        scrollView.showsVerticalScrollIndicator = false
        scrollContentView.addSubview(queryBubbleView)
        queryBubbleView.addSubview(queryLabel)
        scrollContentView.addSubview(resultPanelView)
        resultPanelView.addSubview(titleIconView)
        resultPanelView.addSubview(titleLabel)
        resultPanelView.addSubview(refreshButton)
        resultPanelView.addSubview(optionsCollectionView)
        addSubview(loadingContainerView)
        loadingContainerView.addSubview(loadingImageView)
        loadingContainerView.addSubview(loadingTitleLabel)
        loadingContainerView.addSubview(loadingSubtitleLabel)
        optionsCollectionView.dataSource = self
        optionsCollectionView.delegate = self

        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        scrollContentView.snp.makeConstraints { make in
            make.edges.equalTo(scrollView.contentLayoutGuide)
            make.width.equalTo(scrollView.frameLayoutGuide)
        }
        queryBubbleView.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().offset(adaptView(adapt: 24))
            make.width.lessThanOrEqualTo(adaptView(adapt: 190))
            make.trailing.lessThanOrEqualToSuperview().inset(adaptView(adapt: 24))
        }
        queryLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: adaptView(adapt: 12), left: adaptView(adapt: 12), bottom: adaptView(adapt: 12), right: adaptView(adapt: 12)))
        }
        resultPanelView.snp.makeConstraints { make in
            make.top.equalTo(queryBubbleView.snp.bottom).offset(adaptView(adapt: 12))
            make.leading.equalToSuperview().offset(adaptView(adapt: 24))
            make.trailing.bottom.equalToSuperview().inset(adaptView(adapt: 16))
        }
        titleIconView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.top.equalToSuperview().offset(adaptView(adapt: 18))
            make.size.equalTo(CGSize(width: adaptView(adapt: 20), height: adaptView(adapt: 18)))
        }
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(titleIconView.snp.trailing).offset(adaptView(adapt: 2))
            make.top.equalTo(titleIconView)
            make.trailing.equalTo(refreshButton.snp.leading).offset(adaptView(adapt: -8))
        }
        refreshButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.width.equalTo(adaptView(adapt: 52))
            make.centerY.equalTo(titleIconView)
            make.height.equalTo(adaptView(adapt: 24))
        }
        optionsCollectionView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(adaptView(adapt: 18))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.bottom.equalToSuperview().inset(adaptView(adapt: 20))
            optionsHeightConstraint = make.height.equalTo(0).constraint
        }
        loadingContainerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        loadingImageView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 59))
            make.centerX.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 73), height: adaptView(adapt: 73)))
        }
        loadingTitleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 144))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
        }
        loadingSubtitleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 172))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func update(query: String, title: String, options: [AIReplyExpressOptionModel], isLoading: Bool) {
        self.options = options
        self.isLoading = isLoading
        queryLabel.text = query
        titleLabel.text = title
        setLoading(isLoading)
        refreshButton.isEnabled = !isLoading && !query.isEmpty
        optionsCollectionView.reloadData()
    }

    /// Keep short results compact; longer query/result content scrolls inside the card.
    func preferredHeight(for width: CGFloat) -> CGFloat {
        let optionsWidth = max(width - adaptView(adapt: 72), 1)
        let optionsHeight = options.reduce(CGFloat.zero) {
            $0 + AIReplySearchOptionCollectionViewCell.height(for: $1, width: optionsWidth)
        } + CGFloat(max(options.count - 1, 0)) * Constants.optionSpacing
        optionsHeightConstraint?.update(offset: optionsHeight)

        if isLoading { return adaptView(adapt: 220) }
        let queryWidth = max(min(adaptView(adapt: 190), width - adaptView(adapt: 48)) - adaptView(adapt: 24), 1)
        let queryHeight = queryLabel.sizeThatFits(CGSize(width: queryWidth, height: .greatestFiniteMagnitude)).height
        let titleWidth = max(width - adaptView(adapt: 154), 1)
        let titleHeight = max(adaptView(adapt: 18), titleLabel.sizeThatFits(CGSize(width: titleWidth, height: .greatestFiniteMagnitude)).height)
        let height = adaptView(adapt: 24 + 24 + 12 + 18 + 18 + 20 + 16) + queryHeight + titleHeight + optionsHeight
        return min(ceil(height), adaptView(adapt: 423))
    }

    @objc private func refreshTapped() { onRefresh?() }

    private func setLoading(_ isLoading: Bool) {
        loadingContainerView.isHidden = !isLoading
        queryBubbleView.isHidden = isLoading
        resultPanelView.isHidden = isLoading
        isLoading ? startEllipsisAnimation() : stopEllipsisAnimation()
    }

    private func startEllipsisAnimation() {
        guard ellipsisTimer == nil else { return }
        ellipsisIndex = 3
        loadingTitleLabel.text = "生成中..."
        ellipsisTimer = Timer.scheduledTimer(withTimeInterval: 0.4, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.ellipsisIndex = (self.ellipsisIndex + 1) % 4
            self.loadingTitleLabel.text = "生成中" + String(repeating: ".", count: self.ellipsisIndex)
        }
    }

    private func stopEllipsisAnimation() {
        ellipsisTimer?.invalidate()
        ellipsisTimer = nil
    }

    deinit {
        stopEllipsisAnimation()
    }
}

extension AIReplySearchResultCardView: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { options.count }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: AIReplySearchOptionCollectionViewCell.reuseIdentifier, for: indexPath)
        (cell as? AIReplySearchOptionCollectionViewCell)?.configure(with: options[indexPath.item]) { [weak self] in self?.onCopy?($0) }
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = collectionView.bounds.width
        return CGSize(width: width, height: AIReplySearchOptionCollectionViewCell.height(for: options[indexPath.item], width: width))
    }
}
