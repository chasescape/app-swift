import UIKit
import Combine

enum TestResultPageMode {
    case completed
    case history
}

final class TestResultViewController: BaseViewController {
    var onRetake: (() -> Void)?
    var onOpenRecommended: ((String) -> Void)?
    var onBackHome: (() -> Void)?

    private let viewModel: TestResultViewModel
    private let mode: TestResultPageMode
    private var cancellables = Set<AnyCancellable>()
    private let gradientLayer = CAGradientLayer()
    private let backButton = BackButton(type: .system)
    private let navTitle = UILabel()
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let resultCard = UIView()
    private let questionPill = UIView()
    private let questionIcon = UILabel()
    private let questionLabel = UILabel()
    private let summaryLabel = UILabel()
    private let analysisCard = UIView()
    private let analysisIcon = UILabel()
    private let analysisTitle = UILabel()
    private let detailLabel = UILabel()
    private let recommendTitle = UILabel()
    private lazy var recommendationsView = makeRecommendationsView()
    private var recommendations: [TestItem] = []
    private var hasReportedCompletedResult = false

    init(viewModel: TestResultViewModel, mode: TestResultPageMode = .completed) {
        self.viewModel = viewModel
        self.mode = mode
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if case .completed = mode, !hasReportedCompletedResult {
            hasReportedCompletedResult = true
            PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
                "activity_name": "心理测试题目",
                "activity_state": "结果页",
                "content_name": viewModel.result.testTitle
            ])
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    override func setupUI() {
        gradientLayer.colors = [UIColor(hex: 0xD9F9FF).cgColor, UIColor.white.cgColor]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(gradientLayer, at: 0)

        backButton.addTarget(self, action: #selector(didTapBack), for: .touchUpInside)
        navTitle.text = mode == .history ? "历史结果" : "测试结果"
        navTitle.font = UIFont(name: "PingFangSC-Semibold", size: 18) ?? .systemFont(ofSize: 18, weight: .semibold)
        navTitle.textAlignment = .center

        resultCard.backgroundColor = .white
        resultCard.layer.cornerRadius = 20
        resultCard.layer.cornerCurve = .continuous
        questionPill.backgroundColor = UIColor(hex: 0xF6F6F6)
        questionPill.layer.cornerRadius = 19
        questionPill.layer.borderWidth = 3
        questionPill.layer.borderColor = UIColor.white.cgColor
        questionIcon.text = "?"
        questionIcon.font = UIFont(name: "PingFangSC-Medium", size: 14) ?? .systemFont(ofSize: 14, weight: .medium)
        questionIcon.textColor = .white
        questionIcon.backgroundColor = UIColor(hex: 0xFF4B78)
        questionIcon.textAlignment = .center
        questionIcon.layer.cornerRadius = 9
        questionIcon.clipsToBounds = true
        questionLabel.text = viewModel.result.testTitle
        questionLabel.font = UIFont(name: "PingFangSC-Medium", size: 14) ?? .systemFont(ofSize: 14, weight: .medium)

        summaryLabel.text = viewModel.result.summary
        summaryLabel.font = UIFont(name: "PingFangSC-Semibold", size: 22) ?? .systemFont(ofSize: 22, weight: .semibold)
        summaryLabel.textColor = UIColor(hex: 0x01AAFF)
        summaryLabel.numberOfLines = 0
        summaryLabel.textAlignment = .center

        analysisCard.backgroundColor = UIColor(hex: 0xF6F6F6)
        analysisCard.layer.cornerRadius = 12
        analysisIcon.text = "◇"
        analysisIcon.font = .systemFont(ofSize: 15, weight: .bold)
        analysisIcon.textColor = .white
        analysisIcon.backgroundColor = UIColor(hex: 0x14B1FF)
        analysisIcon.textAlignment = .center
        analysisIcon.layer.cornerRadius = 10
        analysisIcon.clipsToBounds = true
        analysisTitle.text = "详细解析"
        analysisTitle.font = UIFont(name: "PingFangSC-Semibold", size: 15) ?? .systemFont(ofSize: 15, weight: .semibold)
        analysisTitle.textColor = UIColor.black.withAlphaComponent(0.8)
        detailLabel.text = viewModel.result.detailAnalysis
        detailLabel.font = UIFont(name: "PingFangSC-Regular", size: 14) ?? .systemFont(ofSize: 14)
        detailLabel.textColor = UIColor.black.withAlphaComponent(0.6)
        detailLabel.numberOfLines = 0
        detailLabel.setContentCompressionResistancePriority(.required, for: .vertical)

        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false

        recommendTitle.text = "猜你还想测"
        recommendTitle.font = UIFont(name: "PingFangSC-Semibold", size: 15) ?? .systemFont(ofSize: 15, weight: .semibold)

        [backButton, navTitle, scrollView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        [resultCard, recommendTitle, recommendationsView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
        [questionPill, summaryLabel, analysisCard].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            resultCard.addSubview($0)
        }
        [questionIcon, questionLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            questionPill.addSubview($0)
        }
        [analysisIcon, analysisTitle, detailLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            analysisCard.addSubview($0)
        }

        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),
            navTitle.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            navTitle.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            scrollView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 18),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            resultCard.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 27),
            resultCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            resultCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            questionPill.centerXAnchor.constraint(equalTo: resultCard.centerXAnchor),
            questionPill.centerYAnchor.constraint(equalTo: resultCard.topAnchor),
            questionPill.heightAnchor.constraint(equalToConstant: 38),
            questionIcon.leadingAnchor.constraint(equalTo: questionPill.leadingAnchor, constant: 12),
            questionIcon.centerYAnchor.constraint(equalTo: questionPill.centerYAnchor),
            questionIcon.widthAnchor.constraint(equalToConstant: 18),
            questionIcon.heightAnchor.constraint(equalToConstant: 18),
            questionLabel.leadingAnchor.constraint(equalTo: questionIcon.trailingAnchor, constant: 10),
            questionLabel.trailingAnchor.constraint(equalTo: questionPill.trailingAnchor, constant: -12),
            questionLabel.centerYAnchor.constraint(equalTo: questionPill.centerYAnchor),
            summaryLabel.topAnchor.constraint(equalTo: resultCard.topAnchor, constant: 42),
            summaryLabel.leadingAnchor.constraint(equalTo: resultCard.leadingAnchor, constant: 24),
            summaryLabel.trailingAnchor.constraint(equalTo: resultCard.trailingAnchor, constant: -24),
            analysisCard.topAnchor.constraint(equalTo: summaryLabel.bottomAnchor, constant: 28),
            analysisCard.leadingAnchor.constraint(equalTo: resultCard.leadingAnchor, constant: 16),
            analysisCard.trailingAnchor.constraint(equalTo: resultCard.trailingAnchor, constant: -16),
            analysisIcon.topAnchor.constraint(equalTo: analysisCard.topAnchor, constant: 12),
            analysisIcon.leadingAnchor.constraint(equalTo: analysisCard.leadingAnchor, constant: 12),
            analysisIcon.widthAnchor.constraint(equalToConstant: 20),
            analysisIcon.heightAnchor.constraint(equalToConstant: 20),
            analysisTitle.leadingAnchor.constraint(equalTo: analysisIcon.trailingAnchor, constant: 7),
            analysisTitle.centerYAnchor.constraint(equalTo: analysisIcon.centerYAnchor),
            detailLabel.topAnchor.constraint(equalTo: analysisIcon.bottomAnchor, constant: 8),
            detailLabel.leadingAnchor.constraint(equalTo: analysisCard.leadingAnchor, constant: 12),
            detailLabel.trailingAnchor.constraint(equalTo: analysisCard.trailingAnchor, constant: -12),
            detailLabel.bottomAnchor.constraint(equalTo: analysisCard.bottomAnchor, constant: -16),
            analysisCard.bottomAnchor.constraint(equalTo: resultCard.bottomAnchor, constant: -16),
            recommendTitle.topAnchor.constraint(equalTo: resultCard.bottomAnchor, constant: 72),
            recommendTitle.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            recommendationsView.topAnchor.constraint(equalTo: recommendTitle.bottomAnchor, constant: 12),
            recommendationsView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            recommendationsView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            recommendationsView.heightAnchor.constraint(equalToConstant: 207),
            recommendationsView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24)
        ])
    }

    override func bindViewModel() {
        viewModel.$recommendations
            .receive(on: DispatchQueue.main)
            .sink { [weak self] items in
                self?.recommendations = Array(items.prefix(2))
                self?.recommendationsView.collectionViewLayout.invalidateLayout()
                self?.recommendationsView.reloadData()
            }
            .store(in: &cancellables)
        Task { await viewModel.loadRecommendations() }
    }

    private func makeRecommendationsView() -> UICollectionView {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 8
        layout.minimumInteritemSpacing = 8
        layout.itemSize = CGSize(width: 160, height: 207)
        let view = UICollectionView(frame: .zero, collectionViewLayout: layout)
        view.backgroundColor = .clear
        view.showsHorizontalScrollIndicator = false
        view.dataSource = self
        view.delegate = self
        view.register(ResultRecommendationCell.self, forCellWithReuseIdentifier: ResultRecommendationCell.reuseId)
        return view
    }

    @objc private func didTapBack() { onBackHome?() }
}

extension TestResultViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { recommendations.count }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: ResultRecommendationCell.reuseId, for: indexPath) as! ResultRecommendationCell
        cell.configure(item: recommendations[indexPath.item], index: indexPath.item)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        onOpenRecommended?(recommendations[indexPath.item].id)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let spacing: CGFloat = 8
        let width: CGFloat
        if recommendations.count == 1 {
            width = min(167.5, collectionView.bounds.width)
        } else {
            width = floor((collectionView.bounds.width - spacing) / 2)
        }
        return CGSize(width: width, height: collectionView.bounds.height)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        guard recommendations.count == 1 else { return .zero }
        let cardWidth = min(167.5, collectionView.bounds.width)
        let horizontal = max(0, (collectionView.bounds.width - cardWidth) / 2)
        return UIEdgeInsets(top: 0, left: horizontal, bottom: 0, right: horizontal)
    }
}

private final class ResultRecommendationCell: UICollectionViewCell {
    static let reuseId = "ResultRecommendationCell"
    private let cardView = RecommendationCardView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        cardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(cardView)
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(item: TestItem, index: Int) {
        let colors = index == 0
            ? (UIColor(hex: 0x5196FF), UIColor(hex: 0xABD6FF))
            : (UIColor(hex: 0x7669FF), UIColor(hex: 0xC0BAFF))
        cardView.configure(.init(
            title: item.title,
            testedText: "👥 \(item.testedCount ?? 0) 人测试",
            background: .gradient(colors.0, colors.1),
            artwork: .image(index == 0 ? "raw_05" : "raw_02"),
            cornerRadius: 20,
            titleTopOffset: 55
        ))
    }
}
