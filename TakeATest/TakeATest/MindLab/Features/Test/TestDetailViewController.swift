import UIKit
import Combine
import SnapKit

final class TestDetailViewController: BaseViewController, FileOpenDestination {
    var onStart: ((TestItem) -> Void)?
    var fileOpenSource: FileOpenSource?

    private let viewModel: TestDetailViewModel
    private var cancellables = Set<AnyCancellable>()
    private let gradientLayer = CAGradientLayer()
    private var hasStartedMarquee = false

    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let designCanvas = UIView()
    private let titleArtworkView = UIView()
    private let titleLabel = UILabel()
    private let cardView = UIView()
    private let cardBackgroundView = UIImageView(image: UIImage(resource: .testIntroBackground))
    private let questionLabel = UILabel()
    private let descLabel = UILabel()
    private let marqueeView = TestCommentMarqueeView()
    private let participantView = UIView()
    private let participantLabel = UILabel()
    private let startButton = UIButton(type: .system)
    private let noticeLabel = UILabel()
    private var isStartingTest = false
    private var hasReportedDetailAppearance = false

    init(viewModel: TestDetailViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        reportDetailAppearanceIfReady()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        hasReportedDetailAppearance = false
        configureNavigationBar()
        navigationController?.setNavigationBarHidden(false, animated: animated)
        isStartingTest = false
        startButton.isEnabled = true
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.navigationBar.transform = .identity
        marqueeView.stop()
        hasStartedMarquee = false
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
        if !hasStartedMarquee, marqueeView.bounds.width > 0 {
            hasStartedMarquee = true
            marqueeView.start()
        }
    }

    override func setupUI() {
        configureBackground()
        configureScrollView()
        configureTitleArtwork()
        configureCard()
        configureMarquee()
        configureParticipantView()
        configureStartButton()
        configureNotice()
    }

    override func bindViewModel() {
        viewModel.$test
            .receive(on: DispatchQueue.main)
            .compactMap { $0 }
            .sink { [weak self] test in
                self?.render(test)
                self?.reportDetailAppearanceIfReady()
            }
            .store(in: &cancellables)

        viewModel.$viewState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self else { return }
                switch state {
                case .loading:
                    self.showLoading()
                case .failed(let message):
                    self.showError(title: "加载失败", message: message, retry: {
                        Task { await self.viewModel.load() }
                    })
                default:
                    self.hideStateOverlay()
                }
            }
            .store(in: &cancellables)

        Task { await viewModel.load() }
    }

    private func configureBackground() {
        gradientLayer.colors = [UIColor(hex: 0xD9F9FF).cgColor, UIColor.white.cgColor]
        gradientLayer.locations = [0, 1]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(gradientLayer, at: 0)
    }

    private func configureScrollView() {
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }
        contentView.snp.makeConstraints {
            $0.edges.equalTo(scrollView.contentLayoutGuide)
            $0.width.equalTo(scrollView.frameLayoutGuide)
            $0.height.greaterThanOrEqualTo(scrollView.frameLayoutGuide)
        }
        contentView.addSubview(designCanvas)
        designCanvas.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.centerX.equalToSuperview()
            $0.width.equalTo(375)
            $0.height.greaterThanOrEqualTo(812)
            $0.bottom.equalToSuperview()
        }
    }

    private func configureNavigationBar() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.shadowColor = .clear

        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.compactAppearance = appearance
        navigationController?.navigationBar.tintColor = .black
        navigationController?.navigationBar.transform = CGAffineTransform(translationX: 0, y: 27)

        let backItem = UIBarButtonItem(
            image: UIImage(systemName: "chevron.left"),
            style: .plain,
            target: self,
            action: #selector(didTapBack)
        )
        backItem.accessibilityLabel = "返回"
        navigationItem.leftBarButtonItem = backItem
    }

    private func configureTitleArtwork() {
        designCanvas.addSubview(titleArtworkView)
        titleArtworkView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(110)
            $0.centerX.equalToSuperview()
            $0.width.equalTo(151)
            $0.height.equalTo(47)
        }

        let star = UIImageView(image: UIImage(resource: .testIntroStar))
        let underline = UIImageView(image: UIImage(resource: .testIntroUnderline))
        let smallSpark = UIImageView(image: UIImage(resource: .testIntroSparkSmall))
        let largeSpark = UIImageView(image: UIImage(resource: .testIntroSparkLarge))
        titleLabel.text = "心理测试题"
        titleLabel.font = .systemFont(ofSize: 24, weight: .black)
        titleLabel.textAlignment = .center
        titleLabel.transform = CGAffineTransform(rotationAngle: -.pi / 90)
        [star, underline, smallSpark, largeSpark, titleLabel].forEach(titleArtworkView.addSubview)

        star.snp.makeConstraints {
            $0.leading.equalToSuperview()
            $0.top.equalToSuperview().offset(1)
            $0.size.equalTo(20)
        }
        titleLabel.snp.makeConstraints {
            $0.centerX.equalToSuperview().offset(-4)
            $0.top.equalToSuperview().offset(4)
            $0.height.equalTo(33)
        }
        underline.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(16)
            $0.top.equalToSuperview().offset(32)
            $0.width.equalTo(43)
            $0.height.equalTo(15)
        }
        smallSpark.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(132)
            $0.top.equalToSuperview()
            $0.width.equalTo(12)
            $0.height.equalTo(10)
        }
        largeSpark.snp.makeConstraints {
            $0.trailing.equalToSuperview()
            $0.top.equalToSuperview().offset(4)
            $0.width.equalTo(16)
            $0.height.equalTo(15)
        }
    }

    private func configureCard() {
        designCanvas.addSubview(cardView)
        cardView.addSubview(cardBackgroundView)
        cardView.addSubview(questionLabel)
        cardView.addSubview(descLabel)
        cardBackgroundView.contentMode = .scaleToFill
        questionLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        questionLabel.numberOfLines = 1
        descLabel.font = .systemFont(ofSize: 14)
        descLabel.textColor = UIColor.black.withAlphaComponent(0.6)
        descLabel.numberOfLines = 2

        cardView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(163)
            $0.centerX.equalToSuperview().offset(-2)
            $0.width.equalTo(329)
            $0.height.equalTo(236)
        }
        cardBackgroundView.snp.makeConstraints { $0.edges.equalToSuperview() }
        questionLabel.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(68)
            $0.top.equalToSuperview().offset(69)
            $0.trailing.lessThanOrEqualToSuperview().inset(24)
            $0.height.equalTo(27)
        }
        descLabel.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(40)
            $0.top.equalToSuperview().offset(124)
            $0.width.equalTo(264)
        }
    }

    private func configureMarquee() {
        marqueeView.configure(comments: TestCommentLibrary.shared.comments(for: []))
        designCanvas.addSubview(marqueeView)
        marqueeView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(424)
            $0.leading.equalToSuperview().offset(-39)
            $0.width.equalTo(462)
            $0.height.equalTo(100)
        }
    }

    private func configureParticipantView() {
        participantView.backgroundColor = UIColor(hex: 0xABE3FF, alpha: 0.3)
        participantView.layer.cornerRadius = 22.5
        participantView.layer.cornerCurve = .continuous
        designCanvas.addSubview(participantView)

        let personIcon = UIImageView(image: UIImage(resource: .testIntroPerson))
        participantLabel.font = .systemFont(ofSize: 14)
        participantView.addSubview(personIcon)
        participantView.addSubview(participantLabel)
        participantView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(571)
            $0.centerX.equalToSuperview().offset(0.5)
            $0.width.equalTo(158)
            $0.height.equalTo(45)
        }
        personIcon.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(22)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(14)
        }
        participantLabel.snp.makeConstraints {
            $0.leading.equalTo(personIcon.snp.trailing).offset(2)
            $0.centerY.equalToSuperview()
        }
    }

    private func configureStartButton() {
        startButton.backgroundColor = UIColor(hex: 0x01AAFF)
        startButton.layer.cornerRadius = 28
        startButton.layer.cornerCurve = .continuous
        startButton.setTitle("去测试", for: .normal)
        startButton.setTitleColor(.white, for: .normal)
        startButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        startButton.addTarget(self, action: #selector(didTapStart), for: .touchUpInside)
        designCanvas.addSubview(startButton)
        startButton.snp.makeConstraints {
            $0.top.equalToSuperview().offset(640)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(56)
        }
    }

    private func configureNotice() {
        noticeLabel.text = "温馨提示：本测试仅为趣味娱乐向小游戏，不属于专业心理测评，结果仅供休闲参考，不做人格诊断依据。"
        noticeLabel.font = .systemFont(ofSize: 12)
        noticeLabel.textColor = UIColor.black.withAlphaComponent(0.4)
        noticeLabel.textAlignment = .center
        noticeLabel.numberOfLines = 0
        designCanvas.addSubview(noticeLabel)
        noticeLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(720)
            $0.centerX.equalToSuperview()
            $0.width.equalTo(334)
            $0.bottom.lessThanOrEqualToSuperview().inset(20)
            $0.bottom.equalToSuperview().inset(20).priority(750)
        }
    }

    private func render(_ test: TestItem) {
        marqueeView.configure(comments: TestCommentLibrary.shared.comments(for: test.categoryIds))
        if hasStartedMarquee {
            marqueeView.start()
        }
        questionLabel.text = test.title
        if let warmTip = test.preNotice?.warmTip, !warmTip.isEmpty {
            noticeLabel.text = warmTip
        }
        let questionCount = viewModel.loadedQuestionCount ?? test.questionCount
        let description = "这个测试一共\(questionCount)道题，\(test.descriptionText)"
        let attributed = NSMutableAttributedString(string: description, attributes: [
            .font: UIFont.systemFont(ofSize: 14),
            .foregroundColor: UIColor.black.withAlphaComponent(0.6),
            .paragraphStyle: paragraphStyle()
        ])
        let countRange = (description as NSString).range(of: "\(questionCount)")
        attributed.addAttributes([
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: UIColor(hex: 0x14B1FF)
        ], range: countRange)
        descLabel.attributedText = attributed

        let testedCountText = "\(test.testedCount ?? 0) 人测试"
        let participants = NSMutableAttributedString(string: testedCountText, attributes: [
            .font: UIFont.systemFont(ofSize: 14),
            .foregroundColor: UIColor.black.withAlphaComponent(0.6)
        ])
        participants.addAttributes([
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: UIColor.black
        ], range: (testedCountText as NSString).range(of: "\(test.testedCount ?? 0)"))
        participantLabel.attributedText = participants
    }

    private func paragraphStyle() -> NSParagraphStyle {
        let style = NSMutableParagraphStyle()
        style.lineSpacing = 10
        return style
    }

    @objc private func didTapBack() {
        navigationController?.popViewController(animated: true)
    }

    private func reportDetailAppearanceIfReady() {
        guard !hasReportedDetailAppearance, viewIfLoaded?.window != nil,
              let test = viewModel.test else { return }
        hasReportedDetailAppearance = true
        PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
            "activity_name": "心理测试题目",
            "activity_state": "详情页展示",
            "content_name": test.title
        ])
    }

    @objc private func didTapStart() {
        guard !isStartingTest, let test = viewModel.test else { return }
        isStartingTest = true
        PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
            "activity_name": "心理测试题目",
            "activity_state": "详情页点击",
            "content_name": test.title
        ])
        startButton.isEnabled = false
        onStart?(test)
    }
}
