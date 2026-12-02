//
//  replyViewController.swift
//  Demo
//
//  Created by xmiles on 13/7/2026.
//

import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

final class replyViewController: UIViewController {

    var onContentHeightChange: ((CGFloat) -> Void)?
    var preferredContentHeight: CGFloat {
        resultCardHeight + adaptView(adapt: 50)
    }

    private let pageModel = AIReplyMockData.page
    private let replyModel = AIReplyMockData.reply
    private let searchViewModel = AIReplySearchViewModel()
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

    private let searchIconView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "find_icon"))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let searchButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt())
        button.layer.cornerRadius = adaptView(adapt: 16)
        button.setTitle("立即生成", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        button.contentEdgeInsets = UIEdgeInsets(top: 0, left: adaptView(adapt: 14), bottom: 0, right: adaptView(adapt: 14))
        button.setContentHuggingPriority(.required, for: .horizontal)
        button.setContentCompressionResistancePriority(.required, for: .horizontal)
        return button
    }()

    private let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.77)
        view.layer.cornerRadius = adaptView(adapt: 16)
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.white.cgColor
         view.layer.masksToBounds = true
        return view
    }()

    private let cardBackgroundView = FBLinearFadeGradientView(
        colors: [
            UIColor(hex: /* F7F0FF */ "oXT4SWk0b8e4nsB93XOILA==".qr_decrypt()),
            UIColor(hex: /* EFF4FF */ "QD5lNT+qZhy2JJCizB1Afw==".qr_decrypt()),
            UIColor(hex: /* F0FFFD */ "6fPHNIWU7DPZX7XHc8mY9g==".qr_decrypt())
        ],
        bottomFadeColor: UIColor(hex: /* FEFEFE */ "enbddvNfjR+POehtvcLdXQ==".qr_decrypt())
    )

    private let resultCardView = AIReplySearchResultCardView()

    private let messagesScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        return scrollView
    }()

    private let messagesStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = adaptView(adapt: 13)
        return stackView
    }()

    private let exampleIconView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "example_icon"))
        imageView.contentMode = .scaleAspectFit
        return imageView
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
        BuryUploadUtil.aiReplyTabActivity(activityState: "回复TA-展示")
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard view.bounds.width > 0 else { return }
        let exampleHeight = messagesStackView.systemLayoutSizeFitting(
            CGSize(width: view.bounds.width, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        ).height + adaptView(adapt: 44)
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
        cardView.addSubview(messagesScrollView)
        messagesScrollView.addSubview(messagesStackView)
        cardView.addSubview(exampleIconView)

    }

    private func setupConstraints() {
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        inputContainerView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 38))
        }

        searchIconView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.centerY.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 20), height: adaptView(adapt: 20)))
        }

        searchButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 3))
            make.centerY.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 32))
            make.width.greaterThanOrEqualTo(adaptView(adapt: 63))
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

        messagesScrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        exampleIconView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 1))
            make.leading.equalToSuperview().offset(adaptView(adapt: 298))
            make.size.equalTo(CGSize(width: adaptView(adapt: 45), height: adaptView(adapt: 20)))
        }

        messagesStackView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 22))
            make.leading.trailing.equalToSuperview()
            make.width.equalTo(messagesScrollView)
            make.bottom.equalToSuperview().inset(adaptView(adapt: 22))
        }
    }

    private func configure() {
        inputTextField.placeholder = pageModel.replyPlaceholder
        inputTextField.delegate = self
        searchButton.addTarget(self, action: #selector(searchTapped), for: .touchUpInside)

        replyModel.messages.forEach { message in
            if message.isIncoming {
                messagesStackView.addArrangedSubview(ReplyIncomingRowView(message: message))
            } else {
                messagesStackView.addArrangedSubview(ReplyOutgoingRowView(message: message))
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
            BuryUploadUtil.aiReplyTabActivity(activityState: "回复TA-复制结果", objectString1: copiedText)
        }

    }

    @objc
    private func searchTapped() {
        hasTemporaryPremiumAccess = AccessPassportDepot.hub.hasLoungePass
        //hasTemporaryPremiumAccess = true
        let query = inputTextField.text ?? ""
        BuryUploadUtil.aiReplyTabActivity(
            activityState: "回复TA-搜索",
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
        resultCardView.update(query: query, title: "正在生成回复", options: [], isLoading: true)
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
                    self.resultCardView.update(query: query, title: "生成回复", options: [], isLoading: false)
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
        let payViewController = FBPayViewController(openEntrance: "搜索高情商回复")
        payViewController.modalPresentationStyle = .fullScreen
        present(payViewController, animated: false)
    }

}

extension replyViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        searchTapped()
        textField.resignFirstResponder()
        return true
    }
}

private final class ReplyIncomingRowView: UIView {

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
        textLabel.numberOfLines = 0
        textLabel.lineBreakMode = .byCharWrapping

        avatarView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.top.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 44), height: adaptView(adapt: 44)))
            make.bottom.lessThanOrEqualToSuperview()
        }

        bubbleView.snp.makeConstraints { make in
            make.leading.equalTo(avatarView.snp.trailing).offset(adaptView(adapt: 8))
            make.top.equalToSuperview().offset(adaptView(adapt: 1))
            make.bottom.equalToSuperview()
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

private final class ReplyOutgoingRowView: UIView {

    private let avatarView = UIImageView(image: FBPersonaArtwork.roundAvatar(for: "坦率直白"))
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

        bubbleView.backgroundColor = UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt()).withAlphaComponent(0.10)
        bubbleView.layer.cornerRadius = adaptView(adapt: 12)
        bubbleView.layer.maskedCorners = [
            .layerMinXMinYCorner,
            .layerMinXMaxYCorner,
            .layerMaxXMaxYCorner
        ]

        textLabel.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        textLabel.textColor = UIColor(hex: "1F4AF5")
        textLabel.numberOfLines = 0
        textLabel.lineBreakMode = .byCharWrapping
        textLabel.setContentCompressionResistancePriority(.required, for: .vertical)

        avatarView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.top.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 44), height: adaptView(adapt: 44)))
            make.bottom.lessThanOrEqualToSuperview()
        }

        bubbleView.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualToSuperview().offset(adaptView(adapt: 20))
            make.trailing.equalTo(avatarView.snp.leading).offset(adaptView(adapt: -8))
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            make.width.lessThanOrEqualTo(adaptView(adapt: 254))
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


   
