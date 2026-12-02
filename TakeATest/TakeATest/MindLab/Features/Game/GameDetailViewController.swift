import UIKit
import Combine
import Kingfisher

final class GameDetailViewController: BaseViewController, FileOpenDestination {
    var fileOpenSource: FileOpenSource?
    var onStart: ((GameItem) -> Void)?

    private let viewModel: GameDetailViewModel
    private var cancellables = Set<AnyCancellable>()

    private let backgroundImageView = UIImageView()
    private let brandImageView = UIImageView()
    private let gameTitleImageView = UIImageView()
    private let heroImageView = UIImageView()
    private let rulesImageView = UIImageView()
    private let backButton = BackButton(type: .system)
    private let playingCountLabel = UILabel()
    private let startButton = UIButton(type: .system)
    private var hasReportedDetailAppearance = false

    init(viewModel: GameDetailViewModel) {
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
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    override func setupUI() {
        view.backgroundColor = .white

        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundImageView)

        [brandImageView, gameTitleImageView, heroImageView, rulesImageView].forEach {
            $0.contentMode = .scaleAspectFit
            $0.translatesAutoresizingMaskIntoConstraints = false
            $0.isHidden = true
            view.addSubview($0)
        }

        backButton.addTarget(self, action: #selector(didTapBack), for: .touchUpInside)

        startButton.setTitle("开始游戏", for: .normal)
        startButton.setTitleColor(.white, for: .normal)
        startButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .heavy)
        startButton.backgroundColor = UIColor(hex: 0x141B20)
        startButton.layer.cornerRadius = 26
        startButton.addTarget(self, action: #selector(didTapStart), for: .touchUpInside)

        playingCountLabel.font = .systemFont(ofSize: 13, weight: .medium)
        playingCountLabel.textColor = .white
        playingCountLabel.textAlignment = .center
        playingCountLabel.backgroundColor = UIColor.white.withAlphaComponent(0.22)
        playingCountLabel.layer.cornerRadius = 22
        playingCountLabel.layer.cornerCurve = .continuous
        playingCountLabel.clipsToBounds = true
        playingCountLabel.isHidden = true

        [backButton, playingCountLabel, startButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            brandImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            NSLayoutConstraint(item: brandImageView, attribute: .centerY, relatedBy: .equal,
                               toItem: view, attribute: .bottom, multiplier: 0.126, constant: 0),
            brandImageView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.405),
            brandImageView.heightAnchor.constraint(equalTo: brandImageView.widthAnchor, multiplier: 148.0 / 455.0),

            gameTitleImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            NSLayoutConstraint(item: gameTitleImageView, attribute: .centerY, relatedBy: .equal,
                               toItem: view, attribute: .bottom, multiplier: 0.198, constant: 0),
            gameTitleImageView.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, multiplier: 0.70),
            gameTitleImageView.heightAnchor.constraint(equalToConstant: 51),

            heroImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            NSLayoutConstraint(item: heroImageView, attribute: .centerY, relatedBy: .equal,
                               toItem: view, attribute: .bottom, multiplier: 0.351, constant: 0),
            heroImageView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.486),
            heroImageView.heightAnchor.constraint(equalTo: heroImageView.widthAnchor),

            rulesImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            NSLayoutConstraint(item: rulesImageView, attribute: .centerY, relatedBy: .equal,
                               toItem: view, attribute: .bottom, multiplier: 0.632, constant: 0),
            rulesImageView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.88),
            rulesImageView.heightAnchor.constraint(equalTo: rulesImageView.widthAnchor, multiplier: 786.0 / 990.0),

            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),

            startButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            startButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),
            startButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            startButton.heightAnchor.constraint(equalToConstant: 52),

            playingCountLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            playingCountLabel.bottomAnchor.constraint(equalTo: startButton.topAnchor, constant: -12),
            playingCountLabel.widthAnchor.constraint(equalToConstant: 158),
            playingCountLabel.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    override func bindViewModel() {
        viewModel.$game
            .receive(on: DispatchQueue.main)
            .compactMap { $0 }
            .sink { [weak self] game in
                self?.render(game)
                self?.reportDetailAppearanceIfReady()
            }
            .store(in: &cancellables)

        viewModel.$viewState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self else { return }
                switch state {
                case .loading: self.showLoading()
                case .failed(let msg):
                    self.showError(
                        title: "加载失败",
                        message: msg,
                        secondaryTitle: "返回",
                        secondaryAction: { [weak self] in
                            self?.navigationController?.popViewController(animated: true)
                        },
                        retry: { [weak self] in
                            guard let self else { return }
                            Task { await self.viewModel.load() }
                        }
                    )
                default: self.hideStateOverlay()
                }
            }
            .store(in: &cancellables)

        Task { await viewModel.load() }
    }

    private func render(_ game: GameItem) {
        let style = GameStyle.style(for: game)
        view.backgroundColor = style.color
        let type = MindGameType.resolve(gameId: game.id, title: game.title)
        let count = 10_000 + Int(UInt(bitPattern: game.id.hashValue) % 90_000)
        let playingText = NSMutableAttributedString()
        let personAttachment = NSTextAttachment()
        personAttachment.image = UIImage(
            systemName: "person.fill",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 11, weight: .semibold)
        )?.withTintColor(.white, renderingMode: .alwaysOriginal)
        personAttachment.bounds = CGRect(x: 0, y: -1, width: 11, height: 11)
        playingText.append(NSAttributedString(attachment: personAttachment))
        playingText.append(NSAttributedString(string: "  \(count) 人正在玩"))
        playingCountLabel.attributedText = playingText
        playingCountLabel.isHidden = false
        if let type,
           let artwork = layeredArtwork(for: type) {
            renderLayeredArtwork(style: style, artwork: artwork)
            return
        }

        setLayeredArtworkHidden(true)
        backgroundImageView.image = UIImage(named: style.coverName)
        guard let coverURL = game.coverURL else { return }

        backgroundImageView.kf.setImage(
            with: coverURL,
            options: [.transition(.fade(0.2)), .cacheOriginalImage]
        )
    }

    private func renderLayeredArtwork(
        style: GameStyle,
        artwork: (title: String, hero: String, rules: String)
    ) {
        backgroundImageView.kf.cancelDownloadTask()
        backgroundImageView.image = UIImage(named: style.playBackgroundName)
        brandImageView.image = UIImage(named: "ThinkGameBrand")
        gameTitleImageView.image = UIImage(named: artwork.title)
        heroImageView.image = UIImage(named: artwork.hero)
        rulesImageView.image = UIImage(named: artwork.rules)
        setLayeredArtworkHidden(false)
    }

    private func layeredArtwork(
        for type: MindGameType
    ) -> (title: String, hero: String, rules: String)? {
        switch type {
        case .ballTracking:
            return ("ThinkTrackingTitle", "ThinkTrackingHero", "ThinkTrackingRules")
        case .colorBlockMemory:
            return ("ThinkMemoryTitle", "ThinkMemoryHero", "ThinkMemoryRules")
        case .schulteGrid:
            return ("ThinkSchulteTitle", "ThinkSchulteHero", "ThinkSchulteRules")
        case .stroop:
            return ("ThinkStroopTitle", "ThinkStroopHero", "ThinkStroopRules")
        case .spotDifference:
            return ("ThinkDifferenceTitle", "ThinkDifferenceHero", "ThinkDifferenceRules")
        case .pathMemory:
            return ("ThinkPathTitle", "ThinkPathHero", "ThinkPathRules")
        }
    }

    private func setLayeredArtworkHidden(_ hidden: Bool) {
        [brandImageView, gameTitleImageView, heroImageView, rulesImageView].forEach {
            $0.isHidden = hidden
        }
    }

    @objc private func didTapBack() {
        navigationController?.popViewController(animated: true)
    }

    private func reportDetailAppearanceIfReady() {
        guard !hasReportedDetailAppearance, viewIfLoaded?.window != nil,
              let game = viewModel.game else { return }
        hasReportedDetailAppearance = true
        PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
            "activity_name": "思维游戏题目",
            "activity_state": "详情页展示",
            "content_name": game.title
        ])
    }

    @objc private func didTapStart() {
        guard let game = viewModel.game else { return }
        PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
            "activity_name": "思维游戏题目",
            "activity_state": "详情页点击",
            "content_name": game.title
        ])
        onStart?(game)
    }
}
