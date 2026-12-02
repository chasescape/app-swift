import UIKit

final class GameResultViewController: BaseViewController {
    var onRestart: (() -> Void)?
    var onBackHome: (() -> Void)?

    private let result: GameResult
    private let backgroundView = UIImageView()
    private let backButton = BackButton(type: .system)

    init(result: GameResult) {
        self.result = result
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    override func setupUI() {
        let style = GameStyle.style(for: result.gameId, title: result.gameTitle)
        view.backgroundColor = style.color
        backgroundView.image = UIImage(named: style.playBackgroundName)
        backgroundView.contentMode = .scaleAspectFill
        backgroundView.clipsToBounds = true
        view.addSubview(backgroundView)
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        backButton.addTarget(self, action: #selector(didTapBack), for: .touchUpInside)
        view.addSubview(backButton)
        backButton.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44)
        ])

        let completionView = GameCompletionSuccessView(gameName: displayName(for: result.gameId, fallback: result.gameTitle))
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = false
        let scrollContent = UIView()
        view.addSubview(scrollView)
        scrollView.addSubview(scrollContent)
        scrollContent.addSubview(completionView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollContent.translatesAutoresizingMaskIntoConstraints = false
        completionView.translatesAutoresizingMaskIntoConstraints = false

        let otherTrainingButton = makeActionButton(title: "尝试别的训练", foreground: .white, background: .black)
        otherTrainingButton.addTarget(self, action: #selector(didTapBackHome), for: .touchUpInside)
        let restartButton = makeActionButton(title: "再来一次", foreground: .black, background: .white)
        restartButton.addTarget(self, action: #selector(didTapRestart), for: .touchUpInside)
        let actions = UIStackView(arrangedSubviews: [otherTrainingButton, restartButton])
        actions.axis = .vertical
        actions.spacing = 10
        view.addSubview(actions)
        actions.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            actions.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            actions.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),
            actions.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            otherTrainingButton.heightAnchor.constraint(equalToConstant: 48),
            restartButton.heightAnchor.constraint(equalToConstant: 48),

            scrollView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 4),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: actions.topAnchor, constant: -12),
            scrollContent.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            scrollContent.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            scrollContent.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            scrollContent.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            scrollContent.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            scrollContent.heightAnchor.constraint(greaterThanOrEqualTo: scrollView.frameLayoutGuide.heightAnchor),

            completionView.leadingAnchor.constraint(equalTo: scrollContent.leadingAnchor, constant: 24),
            completionView.trailingAnchor.constraint(equalTo: scrollContent.trailingAnchor, constant: -24),
            completionView.topAnchor.constraint(greaterThanOrEqualTo: scrollContent.topAnchor, constant: 12),
            completionView.bottomAnchor.constraint(lessThanOrEqualTo: scrollContent.bottomAnchor, constant: -12),
            completionView.centerYAnchor.constraint(equalTo: scrollContent.centerYAnchor)
        ])
    }

    private func displayName(for gameId: String, fallback: String) -> String {
        switch gameId {
        case "g1": return "动态追踪"
        case "g2": return "短时记忆"
        case "g3": return "舒尔特方格"
        case "g4": return "颜色干扰"
        case "g5": return "找不同"
        case "g6": return "轨迹记忆"
        default: return fallback
        }
    }

    private func makeActionButton(title: String, foreground: UIColor, background: UIColor) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(foreground, for: .normal)
        button.titleLabel?.font = UIFont(name: "PingFangSC-Semibold", size: 16) ?? .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = background
        button.layer.cornerRadius = 24
        return button
    }

    @objc private func didTapBack() { navigationController?.popViewController(animated: true) }
    @objc private func didTapRestart() { onRestart?() }
    @objc private func didTapBackHome() { onBackHome?() }
}
