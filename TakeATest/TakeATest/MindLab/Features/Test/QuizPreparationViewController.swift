import UIKit
import Combine
import Kingfisher

final class QuizPreparationViewController: BaseViewController {
    var onReady: (() -> Void)?

    private let viewModel: QuizViewModel
    private var cancellables = Set<AnyCancellable>()
    private let gradientLayer = CAGradientLayer()
    private let backButton = BackButton(type: .system)
    private let messageLabel = UILabel()
    private let progressTrack = UIView()
    private let progressFill = UIView()
    private let statusLabel = UILabel()
    private var progressWidthConstraint: NSLayoutConstraint?
    private var hasCompleted = false
    private var isLoading = false
    private var isDataReady = false
    private var isInitialProgressFinished = false
    private var progressAnimator: UIViewPropertyAnimator?
    private var loadingTask: Task<Void, Never>?
    private var imagePrefetcher: ImagePrefetcher?
    private var loadGeneration = 0

    init(viewModel: QuizViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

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

        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center
        messageLabel.attributedText = makeMessage(questionCount: nil)

        progressTrack.backgroundColor = UIColor(hex: 0xD8EEF2)
        progressTrack.layer.cornerRadius = 4
        progressTrack.clipsToBounds = true
        progressFill.backgroundColor = UIColor(hex: 0x14B1FF)
        progressFill.layer.cornerRadius = 4

        statusLabel.text = "正在为你量身定制题目..."
        statusLabel.font = UIFont(name: "PingFangSC-Regular", size: 12) ?? .systemFont(ofSize: 12)
        statusLabel.textColor = UIColor.black.withAlphaComponent(0.35)
        statusLabel.textAlignment = .center

        [backButton, messageLabel, progressTrack, statusLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        progressFill.translatesAutoresizingMaskIntoConstraints = false
        progressTrack.addSubview(progressFill)

        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),
            messageLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            messageLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 211),
            messageLabel.widthAnchor.constraint(equalToConstant: 270),
            progressTrack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 76),
            progressTrack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -76),
            progressTrack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -101),
            progressTrack.heightAnchor.constraint(equalToConstant: 8),
            progressFill.leadingAnchor.constraint(equalTo: progressTrack.leadingAnchor),
            progressFill.topAnchor.constraint(equalTo: progressTrack.topAnchor),
            progressFill.bottomAnchor.constraint(equalTo: progressTrack.bottomAnchor),
            statusLabel.topAnchor.constraint(equalTo: progressTrack.bottomAnchor, constant: 16),
            statusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
        progressWidthConstraint = progressFill.widthAnchor.constraint(equalToConstant: 0)
        progressWidthConstraint?.isActive = true
    }

    override func bindViewModel() {
        viewModel.$viewState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self else { return }
                switch state {
                case .loaded:
                    self.messageLabel.attributedText = self.makeMessage(questionCount: self.viewModel.loadedQuestionCount)
                    self.prefetchQuestionImages(generation: self.loadGeneration)
                case .failed(let message):
                    self.isLoading = false
                    self.progressAnimator?.stopAnimation(true)
                    self.showError(title: "加载失败", message: message, retry: {
                        self.beginLoading()
                    })
                default: break
                }
            }
            .store(in: &cancellables)
        beginLoading()
    }

    private func beginLoading() {
        guard !isLoading else { return }
        isLoading = true
        hasCompleted = false
        isDataReady = false
        isInitialProgressFinished = false
        loadGeneration += 1
        loadingTask?.cancel()
        imagePrefetcher?.stop()
        imagePrefetcher = nil
        progressAnimator?.stopAnimation(true)

        progressWidthConstraint?.constant = 0
        view.layoutIfNeeded()
        progressWidthConstraint?.constant = progressTrack.bounds.width * 0.9
        let animator = UIViewPropertyAnimator(duration: 0.9, curve: .easeInOut) {
            self.view.layoutIfNeeded()
        }
        animator.addCompletion { [weak self] _ in
            guard let self else { return }
            self.isInitialProgressFinished = true
            self.completeIfReady()
        }
        progressAnimator = animator
        animator.startAnimation()
        loadingTask = Task { await viewModel.loadAndStart() }
    }

    private func prefetchQuestionImages(generation: Int) {
        let urls = Array(Set(viewModel.questions.flatMap { question in
            [question.imageURL] + question.options.map(\.imageURL)
        }.compactMap { $0 }))

        guard !urls.isEmpty else {
            isDataReady = true
            completeIfReady()
            return
        }

        statusLabel.text = "正在加载题目图片..."
        let prefetcher = ImagePrefetcher(
            urls: urls,
            options: [.cacheOriginalImage]
        ) { [weak self] _, _, _ in
            DispatchQueue.main.async {
                guard let self,
                      self.loadGeneration == generation,
                      self.isLoading else { return }
                self.imagePrefetcher = nil
                self.isDataReady = true
                self.completeIfReady()
            }
        }
        imagePrefetcher = prefetcher
        prefetcher.start()
    }

    private func completeIfReady() {
        guard isDataReady, isInitialProgressFinished, !hasCompleted else { return }
        hasCompleted = true
        isLoading = false
        progressWidthConstraint?.constant = progressTrack.bounds.width
        UIView.animate(withDuration: 0.22, delay: 0, options: [.curveEaseOut, .beginFromCurrentState]) {
            self.view.layoutIfNeeded()
        } completion: { _ in
            self.statusLabel.text = "题目准备完成"
            self.onReady?()
        }
    }

    private func makeMessage(questionCount: Int?) -> NSAttributedString {
        let countText = questionCount.map(String.init) ?? "--"
        let text = "凭你的第一直觉作答\n一共 \(countText) 道题目\n无需深思熟虑\n完成答题后，即可知道答案\n......"
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        style.lineSpacing = 10
        return NSAttributedString(string: text, attributes: [
            .font: UIFont(name: "PingFangSC-Semibold", size: 16) ?? .systemFont(ofSize: 16, weight: .semibold),
            .foregroundColor: UIColor.black,
            .paragraphStyle: style,
            .underlineStyle: NSUnderlineStyle.single.rawValue,
            .underlineColor: UIColor(hex: 0x14B1FF)
        ])
    }

    @objc private func didTapBack() {
        loadingTask?.cancel()
        imagePrefetcher?.stop()
        progressAnimator?.stopAnimation(true)
        navigationController?.popViewController(animated: true)
    }
}
