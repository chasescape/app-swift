//
//  expressViewController.swift
//  Demo
//
//  Created by xmiles on 13/7/2026.
//

import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

final class expressViewController: UIViewController {

    var onContentHeightChange: ((CGFloat) -> Void)?
    var preferredContentHeight: CGFloat {
        resultCardHeight + adaptView(adapt: 50)
    }

    private let pageModel = AIReplyMockData.page
    private let expressModel = AIReplyMockData.express
    private let searchViewModel = AIExpressSearchViewModel()
    private var hasTemporaryPremiumAccess = AccessPassportDepot.hub.hasLoungePass
    private var currentRequestId = UUID()
    private var cardHeightConstraint: Constraint?
    private var isShowingSearchResult = false
    private var isLoadingSearchResult = false
    private var resultCardHeight = adaptView(adapt: 280)

    private let contentView = UIView()

    private let inputContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hex: /* FEFEFE */ "enbddvNfjR+POehtvcLdXQ==".qr_decrypt()).withAlphaComponent(0.77)
        view.layer.cornerRadius = adaptView(adapt: 18)
        view.layer.borderWidth = 2
        view.layer.borderColor = UIColor.white.cgColor
        view.layer.masksToBounds = true
        return view
    }()


    private let inputTextField: UITextField = {
        let textField = UITextField()
        textField.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        textField.textColor = UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
        textField.tintColor = UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt())
        textField.returnKeyType = .search
        textField.clearButtonMode = .whileEditing
        return textField
    }()

    private let searchButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor(hex: "5A7BFF")
        button.layer.cornerRadius = adaptView(adapt: 16)
        button.setTitle("立即生成", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        button.contentEdgeInsets = UIEdgeInsets(top: 0, left: adaptView(adapt: 14), bottom: 0, right: adaptView(adapt: 14))
        button.setContentHuggingPriority(.required, for: .horizontal)
        button.setContentCompressionResistancePriority(.required, for: .horizontal)
        return button
    }()

    private let searchIconView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "find_icon"))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()


    private let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hex: /* FEFEFE */ "enbddvNfjR+POehtvcLdXQ==".qr_decrypt()).withAlphaComponent(0.77)
        view.layer.cornerRadius = adaptView(adapt: 16)
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.white.cgColor
        view.layer.masksToBounds = true
        return view
    }()

    private let exampleScrollView = UIScrollView()
    private let exampleContentView = UIView()
    private var exampleHeightConstraint: Constraint?
    private let resultCardView = AIReplySearchResultCardView()

    private let exampleIconView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "example_icon"))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let suggestionContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt()).withAlphaComponent(0.10)
        view.layer.cornerRadius = adaptView(adapt: 16)
        return view
    }()

    private let titleIconView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "card_star_icon"))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .semibold)
        label.textColor = UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
        return label
    }()

    private let optionsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = adaptView(adapt: 7)
        return stackView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        setupViews()
        setupConstraints()
        configure()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        BuryUploadUtil.aiReplyTabActivity(activityState: "表达我-展示")
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard view.bounds.width > 0 else { return }
        let suggestionHeight = suggestionContainerView.systemLayoutSizeFitting(
            CGSize(width: max(view.bounds.width - adaptView(adapt: 40), 1), height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        ).height
        let exampleHeight = ceil(suggestionHeight + adaptView(adapt: 80 + 14))
        exampleHeightConstraint?.update(offset: exampleHeight)
        let height = isShowingSearchResult
            ? resultCardView.preferredHeight(for: view.bounds.width)
            : min(ceil(exampleHeight), adaptView(adapt: 280))
        guard abs(resultCardHeight - height) > 0.5 else { return }
        resultCardHeight = height
        cardHeightConstraint?.update(offset: height)
        onContentHeightChange?(preferredContentHeight)
    }

    private func setupViews() {
        view.addSubview(contentView)

        contentView.addSubview(inputContainerView)
        inputContainerView.addSubview(searchIconView)
        inputContainerView.addSubview(inputTextField)
        inputContainerView.addSubview(searchButton)

        contentView.addSubview(cardView)
        cardView.addSubview(exampleScrollView)
        exampleScrollView.showsVerticalScrollIndicator = false
        exampleScrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        exampleScrollView.addSubview(exampleContentView)
        exampleContentView.snp.makeConstraints { make in
            make.edges.equalTo(exampleScrollView.contentLayoutGuide)
            make.width.equalTo(exampleScrollView.frameLayoutGuide)
            exampleHeightConstraint = make.height.equalTo(adaptView(adapt: 280)).constraint
        }

        let incomingRowView = ExpressIncomingRowView(message: expressModel.leadingMessage)
        exampleContentView.addSubview(incomingRowView)
        incomingRowView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 24))
            make.leading.trailing.equalToSuperview()
        }

        exampleContentView.addSubview(exampleIconView)
        exampleContentView.addSubview(suggestionContainerView)
        suggestionContainerView.addSubview(titleIconView)
        suggestionContainerView.addSubview(titleLabel)
        suggestionContainerView.addSubview(optionsStackView)
    }

    private func setupConstraints() {
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        inputContainerView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 38))
        }

        searchButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 3))
            make.centerY.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 32))
            make.width.greaterThanOrEqualTo(adaptView(adapt: 63))
        }

        searchIconView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.centerY.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 20), height: adaptView(adapt: 20)))
        }

        inputTextField.snp.makeConstraints { make in
            make.leading.equalTo(searchIconView.snp.trailing).offset(adaptView(adapt: 4))
            make.centerY.equalToSuperview()
            make.trailing.equalTo(searchButton.snp.leading).offset(adaptView(adapt: -8))
            make.height.equalTo(adaptView(adapt: 20))
        }


        cardView.snp.makeConstraints { make in
            make.top.equalTo(inputContainerView.snp.bottom).offset(adaptView(adapt: 12))
            make.leading.trailing.equalToSuperview()
            cardHeightConstraint = make.height.equalTo(adaptView(adapt: 280)).constraint
        }

        suggestionContainerView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 80))
            make.leading.equalToSuperview().offset(adaptView(adapt: 24))
            make.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.bottom.equalToSuperview().inset(adaptView(adapt: 14))
        }

        exampleIconView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 1))
            make.trailing.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 45), height: adaptView(adapt: 20)))
        }

        titleIconView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.top.equalToSuperview().offset(adaptView(adapt: 14))
            make.size.equalTo(CGSize(width: adaptView(adapt: 20), height: adaptView(adapt: 18)))
        }

        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(titleIconView.snp.trailing).offset(adaptView(adapt: 2))
            make.centerY.equalTo(titleIconView)
        }

        optionsStackView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(adaptView(adapt: 12))
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.bottom.equalToSuperview().inset(adaptView(adapt: 10))
        }
    }

    private func configure() {
        inputTextField.placeholder = pageModel.expressPlaceholder
        inputTextField.delegate = self
        searchButton.addTarget(self, action: #selector(searchTapped), for: .touchUpInside)
        titleLabel.text = expressModel.title

        expressModel.options.forEach { option in
            let optionView = ExpressOptionView(option: option)
            optionsStackView.addArrangedSubview(optionView)
            optionView.snp.makeConstraints { make in
                make.height.equalTo(adaptView(adapt: 36))
            }
        }

        resultCardView.isHidden = true
        cardView.addSubview(resultCardView)
        resultCardView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        resultCardView.onRefresh = { [weak self] in
            guard let self, let query = self.inputTextField.text else { return }
            self.fetchResult(for: query)
        }
        resultCardView.onCopy = { copiedText in
            BuryUploadUtil.aiReplyTabActivity(activityState: "表达我-复制结果", objectString1: copiedText)
        }

    }

    @objc
    private func searchTapped() {
        hasTemporaryPremiumAccess = AccessPassportDepot.hub.hasLoungePass
       // hasTemporaryPremiumAccess = true
        let query = inputTextField.text ?? ""
        BuryUploadUtil.aiReplyTabActivity(
            activityState: "表达我-搜索",
            objectString1: query.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        guard hasTemporaryPremiumAccess else {
            presentPayViewController()
            return
        }

        view.endEditing(true)
        fetchResult(for: query)
    }

    private func fetchResult(for rawQuery: String) {
        let query = rawQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        let requestId = UUID()
        currentRequestId = requestId
        isShowingSearchResult = true
        isLoadingSearchResult = true
        resultCardView.isHidden = false
        resultCardView.update(query: query, title: "正在生成表达", options: [], isLoading: true)
        view.setNeedsLayout()

        searchViewModel.search(query: query) { [weak self] result in
            DispatchQueue.main.async {
                guard let self, self.currentRequestId == requestId else { return }
                switch result {
                case .success(let model):
                    self.isLoadingSearchResult = false
                    self.resultCardView.update(query: model.query, title: model.title, options: model.options, isLoading: false)
                    self.view.setNeedsLayout()
                case .failure(let error):
                    self.isLoadingSearchResult = false
                    self.resultCardView.update(query: query, title: "生成表达", options: [], isLoading: false)
                    self.view.setNeedsLayout()
                    self.showError(error.localizedDescription)
                }
            }
        }
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(title: "提示", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "知道了", style: .default))
        present(alert, animated: true)
    }

    private func presentPayViewController() {
        let payViewController = FBPayViewController(openEntrance: "搜索高情商表达")
        payViewController.modalPresentationStyle = .fullScreen
        present(payViewController, animated: false)
    }
}

extension expressViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        searchTapped()
        textField.resignFirstResponder()
        return true
    }
}

private final class ExpressIncomingRowView: UIView {

    private let avatarView = UIImageView(image: FBPersonaArtwork.roundAvatar(for: "暖心治愈"))
    private let bubbleView = UIView()
    private let textLabel = UILabel()

    init(message: AIReplyChatBubbleModel) {
        super.init(frame: .zero)
        setupViews()
        textLabel.text = message.text
    }

    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    private func setupViews() {
        addSubview(avatarView)
        addSubview(bubbleView)
        bubbleView.addSubview(textLabel)

        bubbleView.backgroundColor = UIColor(hex: /* F0F1F5 */ "AxFOXIA7NzQW1TLUKMM8Uw==".qr_decrypt())
        bubbleView.layer.cornerRadius = adaptView(adapt: 12)
        bubbleView.layer.maskedCorners = [
            .layerMaxXMinYCorner,
            .layerMaxXMaxYCorner,
            .layerMinXMaxYCorner
        ]

        textLabel.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        textLabel.textColor = UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())

        avatarView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 44), height: adaptView(adapt: 44)))
        }

        bubbleView.snp.makeConstraints { make in
            make.leading.equalTo(avatarView.snp.trailing).offset(adaptView(adapt: 8))
            make.top.equalToSuperview().offset(adaptView(adapt: 1))
        }

        textLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(
                top: adaptView(adapt: 13),
                left: adaptView(adapt: 12),
                bottom: adaptView(adapt: 13),
                right: adaptView(adapt: 12)
            ))
        }
    }
}

private final class ExpressOptionView: UIView {

    private let backgroundCardView = UIView()
    private var optionText: String = ""
    private let copyButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "copy_icon"), for: .normal)
        button.imageView?.contentMode = .scaleAspectFit
        return button
    }()
    private let textLabel = UILabel()

    init(option: AIReplyExpressOptionModel) {
        super.init(frame: .zero)
        setupViews()
        optionText = option.text
        textLabel.text = option.text
    }

    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    private func setupViews() {
        addSubview(backgroundCardView)
        backgroundCardView.addSubview(copyButton)
        backgroundCardView.addSubview(textLabel)
        copyButton.addTarget(self, action: #selector(copyTapped), for: .touchUpInside)

        backgroundCardView.backgroundColor = UIColor(hex: /* 7B95FF */ "4VgqKR/0mIH7CZAN3QrK4A==".qr_decrypt())
        backgroundCardView.layer.cornerRadius = adaptView(adapt: 18)

        textLabel.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        textLabel.textColor = .white
        textLabel.textAlignment = .left
        textLabel.numberOfLines = 1

        backgroundCardView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        copyButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 10))
            make.centerY.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 20), height: adaptView(adapt: 20)))
        }

        textLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 12))
            make.trailing.equalTo(copyButton.snp.leading).offset(adaptView(adapt: -8))
            make.centerY.equalToSuperview()
        }
    }

    @objc
    private func copyTapped() {
        AICopyToastPresenter.copy(optionText, in: self)
    }
}
