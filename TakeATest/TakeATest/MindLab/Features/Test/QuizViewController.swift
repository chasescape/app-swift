import UIKit
import Combine
import Kingfisher

final class QuizViewController: BaseViewController {
    var onFinished: ((TestResult) -> Void)?

    private let viewModel: QuizViewModel
    private var cancellables = Set<AnyCancellable>()
    private let gradientLayer = CAGradientLayer()
    private let backButton = BackButton(type: .system)
    private let cardView = UIView()
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let testTitleLabel = UILabel()
    private let divider = UIView()
    private let previousButton = UIButton(type: .system)
    private let progressLabel = UILabel()
    private let progressTrack = UIView()
    private let progressFill = UIView()
    private let questionLabel = UILabel()
    private let questionImageContainer = UIView()
    private let questionImageView = UIImageView()
    private let questionImagePlaceholder = UILabel()
    private let optionsStack = UIStackView()
    private let submitButton = UIButton(type: .system)
    private var progressWidthConstraint: NSLayoutConstraint?
    private var questionImageHeightConstraint: NSLayoutConstraint?
    private var optionsTopConstraint: NSLayoutConstraint?
    private var representedQuestionImageURL: URL?
    private var questionImageAspectRatio: CGFloat?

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
        updateQuestionImageHeightIfNeeded()
    }

    override func setupUI() {
        gradientLayer.colors = [UIColor(hex: 0xD9F9FF).cgColor, UIColor.white.cgColor]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(gradientLayer, at: 0)

        backButton.addTarget(self, action: #selector(didTapExit), for: .touchUpInside)

        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 20
        cardView.layer.cornerCurve = .continuous
        cardView.clipsToBounds = true

        scrollView.alwaysBounceVertical = false
        scrollView.showsVerticalScrollIndicator = false

        testTitleLabel.text = "“\(viewModel.testTitle)”"
        testTitleLabel.font = UIFont(name: "PingFangSC-Regular", size: 14) ?? .systemFont(ofSize: 14)
        testTitleLabel.textColor = UIColor.black.withAlphaComponent(0.6)
        testTitleLabel.textAlignment = .center
        divider.backgroundColor = UIColor.black.withAlphaComponent(0.06)

        var previousConfiguration = UIButton.Configuration.plain()
        previousConfiguration.title = "上一题"
        previousConfiguration.baseForegroundColor = UIColor(hex: 0x14B1FF)
        previousConfiguration.contentInsets = NSDirectionalEdgeInsets(top: 2, leading: 10, bottom: 2, trailing: 10)
        previousButton.configuration = previousConfiguration
        previousButton.titleLabel?.font = UIFont(name: "PingFangSC-Regular", size: 12) ?? .systemFont(ofSize: 12)
        previousButton.backgroundColor = UIColor(hex: 0xE1F5FF)
        previousButton.layer.cornerRadius = 10
        previousButton.addTarget(self, action: #selector(didTapPrevious), for: .touchUpInside)

        progressLabel.font = UIFont(name: "PingFangSC-Regular", size: 14) ?? .systemFont(ofSize: 14)
        progressLabel.textColor = UIColor.black.withAlphaComponent(0.6)
        progressLabel.textAlignment = .right
        progressTrack.backgroundColor = UIColor(hex: 0xD8EEF2)
        progressTrack.layer.cornerRadius = 4
        progressFill.backgroundColor = UIColor(hex: 0x14B1FF)
        progressFill.layer.cornerRadius = 4

        questionLabel.font = UIFont(name: "PingFangSC-Semibold", size: 22) ?? .systemFont(ofSize: 22, weight: .semibold)
        questionLabel.textColor = .black
        questionLabel.numberOfLines = 0

        questionImageContainer.backgroundColor = UIColor(hex: 0xFFF0F0)
        questionImageContainer.layer.cornerRadius = 14
        questionImageContainer.layer.cornerCurve = .continuous
        questionImageContainer.clipsToBounds = true
        questionImageContainer.isHidden = true
        questionImageView.contentMode = .scaleAspectFit
        questionImageView.clipsToBounds = true
        questionImagePlaceholder.text = "图片区域"
        questionImagePlaceholder.font = .systemFont(ofSize: 20, weight: .semibold)
        questionImagePlaceholder.textColor = UIColor.black.withAlphaComponent(0.28)
        questionImagePlaceholder.textAlignment = .center

        optionsStack.axis = .vertical
        optionsStack.spacing = 8
        optionsStack.alignment = .fill

        submitButton.setTitle("提交", for: .normal)
        submitButton.setTitleColor(.white, for: .normal)
        submitButton.titleLabel?.font = UIFont(name: "PingFangSC-Semibold", size: 18) ?? .systemFont(ofSize: 18, weight: .semibold)
        submitButton.backgroundColor = UIColor(hex: 0x01AAFF)
        submitButton.layer.cornerRadius = 28
        submitButton.addTarget(self, action: #selector(didTapSubmit), for: .touchUpInside)
        submitButton.isHidden = true

        [backButton, cardView, submitButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(scrollView)
        scrollView.addSubview(contentView)
        [testTitleLabel, divider, previousButton, progressLabel, progressTrack, questionLabel, questionImageContainer, optionsStack].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
        [questionImageView, questionImagePlaceholder].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            questionImageContainer.addSubview($0)
        }
        progressFill.translatesAutoresizingMaskIntoConstraints = false
        progressTrack.addSubview(progressFill)

        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),
            submitButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            submitButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            submitButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            submitButton.heightAnchor.constraint(equalToConstant: 56),
            cardView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 18),
            cardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            cardView.bottomAnchor.constraint(equalTo: submitButton.topAnchor, constant: -11),
            scrollView.topAnchor.constraint(equalTo: cardView.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            testTitleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            testTitleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            testTitleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: contentView.leadingAnchor, constant: 16),
            divider.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 64),
            divider.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            divider.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            divider.heightAnchor.constraint(equalToConstant: 0.5),
            previousButton.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 84),
            previousButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            previousButton.heightAnchor.constraint(equalToConstant: 24),
            progressLabel.centerYAnchor.constraint(equalTo: previousButton.centerYAnchor),
            progressLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            progressTrack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 125),
            progressTrack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            progressTrack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            progressTrack.heightAnchor.constraint(equalToConstant: 8),
            progressFill.leadingAnchor.constraint(equalTo: progressTrack.leadingAnchor),
            progressFill.topAnchor.constraint(equalTo: progressTrack.topAnchor),
            progressFill.bottomAnchor.constraint(equalTo: progressTrack.bottomAnchor),
            questionLabel.topAnchor.constraint(equalTo: progressTrack.bottomAnchor, constant: 18),
            questionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            questionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            questionImageContainer.topAnchor.constraint(equalTo: questionLabel.bottomAnchor, constant: 16),
            questionImageContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            questionImageContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            questionImageView.topAnchor.constraint(equalTo: questionImageContainer.topAnchor),
            questionImageView.leadingAnchor.constraint(equalTo: questionImageContainer.leadingAnchor),
            questionImageView.trailingAnchor.constraint(equalTo: questionImageContainer.trailingAnchor),
            questionImageView.bottomAnchor.constraint(equalTo: questionImageContainer.bottomAnchor),
            questionImagePlaceholder.centerXAnchor.constraint(equalTo: questionImageContainer.centerXAnchor),
            questionImagePlaceholder.centerYAnchor.constraint(equalTo: questionImageContainer.centerYAnchor),
            optionsStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            optionsStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            optionsStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24)
        ])
        progressWidthConstraint = progressFill.widthAnchor.constraint(equalToConstant: 0)
        progressWidthConstraint?.isActive = true
        questionImageHeightConstraint = questionImageContainer.heightAnchor.constraint(equalToConstant: 0)
        questionImageHeightConstraint?.isActive = true
        optionsTopConstraint = optionsStack.topAnchor.constraint(equalTo: questionImageContainer.bottomAnchor)
        optionsTopConstraint?.isActive = true
    }

    override func bindViewModel() {
        viewModel.$viewState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self else { return }
                switch state {
                case .failed(let message): self.showError(title: "加载失败", message: message)
                case .loaded:
                    self.hideStateOverlay()
                    self.reloadQuestion()
                default: break
                }
            }
            .store(in: &cancellables)
    }

    private func reloadQuestion() {
        guard let question = viewModel.currentQuestion else { return }
        questionLabel.text = question.text
        updateQuestionImage(question.imageURL)
        progressLabel.attributedText = progressText()
        previousButton.isEnabled = viewModel.canGoPrevious
        previousButton.alpha = viewModel.canGoPrevious ? 1 : 0.45
        let showsConfirmationButton = question.isMultipleChoice || viewModel.indexIsLast
        submitButton.isHidden = !showsConfirmationButton
        submitButton.setTitle(viewModel.indexIsLast ? "提交" : "下一题", for: .normal)
        updateSubmitButtonState()

        optionsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for (index, option) in question.options.enumerated() {
            let button = QuizOptionButton(index: index, text: option.text)
            button.tag = index
            button.isSelected = viewModel.isOptionSelected(option.id)
            button.addTarget(self, action: #selector(didTapOption(_:)), for: .touchUpInside)
            optionsStack.addArrangedSubview(button)
            button.heightAnchor.constraint(equalToConstant: 56).isActive = true
        }
        AppInteractionFeedback.install(in: optionsStack)
        view.layoutIfNeeded()
        progressWidthConstraint?.constant = progressTrack.bounds.width * CGFloat(viewModel.progress)
        view.layoutIfNeeded()
        scrollView.setContentOffset(.zero, animated: false)
    }

    private func updateQuestionImage(_ url: URL?) {
        questionImageView.kf.cancelDownloadTask()
        representedQuestionImageURL = url
        questionImageAspectRatio = nil
        questionImageView.image = nil

        guard let url, url.scheme != nil else {
            questionImageContainer.isHidden = true
            questionImageHeightConstraint?.constant = 0
            optionsTopConstraint?.constant = 16
            return
        }

        questionImageContainer.isHidden = false
        questionImagePlaceholder.text = "图片区域"
        questionImagePlaceholder.isHidden = false
        questionImageHeightConstraint?.constant = 142
        optionsTopConstraint?.constant = 10

        if let cachedImage = ImageCache.default.retrieveImageInMemoryCache(forKey: url.cacheKey) {
            displayQuestionImage(cachedImage, representedURL: url)
            return
        }

        questionImageView.kf.setImage(
            with: url,
            options: [.transition(.fade(0.2)), .cacheOriginalImage]
        ) { [weak self] result in
            guard let self, self.representedQuestionImageURL == url else { return }
            switch result {
            case .success(let value):
                self.displayQuestionImage(value.image, representedURL: url)
            case .failure:
                self.questionImagePlaceholder.text = "图片加载失败"
            }
        }
    }

    private func displayQuestionImage(_ image: UIImage, representedURL url: URL) {
        guard representedQuestionImageURL == url,
              image.size.width > 0,
              image.size.height > 0 else { return }
        questionImageView.image = image
        questionImageAspectRatio = image.size.height / image.size.width
        questionImagePlaceholder.isHidden = true
        updateQuestionImageHeightIfNeeded()
        view.layoutIfNeeded()
    }

    private func updateQuestionImageHeightIfNeeded() {
        guard !questionImageContainer.isHidden,
              let aspectRatio = questionImageAspectRatio else { return }
        let availableWidth = questionImageContainer.bounds.width > 0
            ? questionImageContainer.bounds.width
            : max(0, contentView.bounds.width - 32)
        guard availableWidth > 0 else { return }
        let requiredHeight = availableWidth * aspectRatio
        if abs((questionImageHeightConstraint?.constant ?? 0) - requiredHeight) > 0.5 {
            questionImageHeightConstraint?.constant = requiredHeight
        }
    }

    private func progressText() -> NSAttributedString {
        let value = NSMutableAttributedString(string: "\(viewModel.progressText.replacingOccurrences(of: " ", with: ""))题")
        let currentLength = String(Int(viewModel.progress * Float(viewModel.questions.count))).count
        value.addAttributes([.foregroundColor: UIColor(hex: 0x14B1FF), .font: UIFont(name: "PingFangSC-Semibold", size: 14) as Any], range: NSRange(location: 0, length: currentLength))
        return value
    }

    @objc private func didTapOption(_ sender: UIButton) {
        viewModel.selectOption(at: sender.tag)

        // 选项变化时只刷新按钮状态。重建整道题会触发布局，并把当前的
        // scrollView 偏移量设回顶部，导致用户点击靠下的选项后页面突然跳动。
        updateOptionSelection()
        updateSubmitButtonState()
        guard !viewModel.indexIsLast, viewModel.currentQuestion?.isMultipleChoice == false else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) { [weak self] in
            self?.viewModel.goNext()
            self?.reloadQuestion()
        }
    }

    private func updateOptionSelection() {
        guard let question = viewModel.currentQuestion else { return }
        for (index, option) in question.options.enumerated() {
            guard optionsStack.arrangedSubviews.indices.contains(index),
                  let button = optionsStack.arrangedSubviews[index] as? QuizOptionButton else { continue }
            button.isSelected = viewModel.isOptionSelected(option.id)
        }
    }

    private func updateSubmitButtonState() {
        submitButton.isEnabled = viewModel.canGoNext
        submitButton.alpha = viewModel.canGoNext ? 1 : 0.45
    }

    @objc private func didTapSubmit() {
        guard viewModel.canGoNext else { return }
        guard viewModel.indexIsLast else {
            viewModel.goNext()
            reloadQuestion()
            return
        }
        do { onFinished?(try viewModel.submit()) }
        catch { showError(title: "提交失败", message: error.localizedDescription) }
    }

    @objc private func didTapPrevious() {
        viewModel.goPrevious()
        reloadQuestion()
    }

    @objc private func didTapExit() {
        ConfirmDialogPresenter.present(from: self, title: "退出测试？", message: "当前进度将不会保存", confirmTitle: "退出", destructive: true) { [weak self] in
            guard let self else { return }
            PABuryEventManager.shared.pa_recordPoint(name: "app_activity", params: [
                "activity_name": "心理测试题目",
                "content_name": self.viewModel.testTitle,
                "current_level": self.viewModel.currentQuestionNumber
            ])
            self.navigationController?.popViewController(animated: true)
        }
    }
}

private final class QuizOptionButton: UIButton {
    init(index: Int, text: String) {
        super.init(frame: .zero)
        var configuration = UIButton.Configuration.plain()
        configuration.attributedTitle = AttributedString(text, attributes: AttributeContainer([.font: UIFont(name: "PingFangSC-Regular", size: 15) ?? .systemFont(ofSize: 15)]))
        configuration.image = letterImage(index: index)
        configuration.imagePadding = 16
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16)
        configuration.baseForegroundColor = .black
        self.configuration = configuration
        contentHorizontalAlignment = .leading
        layer.cornerRadius = 16
        layer.cornerCurve = .continuous
        layer.masksToBounds = true
        clipsToBounds = true
        configurationUpdateHandler = { button in
            button.backgroundColor = button.isSelected ? UIColor(hex: 0xE1F5FF) : UIColor(hex: 0xF6F6F6)
            // UIButton.Configuration 在真机的状态刷新中可能重新布局背景，
            // 每次更新时都确保选中底色被限制在圆角内。
            button.layer.cornerRadius = 16
            button.layer.cornerCurve = .continuous
            button.layer.masksToBounds = true
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func letterImage(index: Int) -> UIImage? {
        let letter = String(UnicodeScalar(65 + index)!)
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 25, height: 24))
        return renderer.image { _ in
            (letter as NSString).draw(at: CGPoint(x: 0, y: 1), withAttributes: [.font: UIFont.systemFont(ofSize: 18, weight: .black), .foregroundColor: UIColor.black])
            UIColor.black.withAlphaComponent(0.1).setFill()
            UIBezierPath(rect: CGRect(x: 24, y: 4, width: 1, height: 16)).fill()
        }
    }
}

private extension QuizViewModel {
    var indexIsLast: Bool {
        guard let currentQuestion else { return false }
        return questions.last?.id == currentQuestion.id
    }
}
