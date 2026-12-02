

import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

final class AIExpressSearchResultViewController: UIViewController, UICollectionViewDelegate {

    private enum Constants {
        static let optionSpacing = adaptView(adapt: 12)
    }


    private let viewModel = AIExpressSearchViewModel()
    private var model: AIExpressSearchResultModel
    private var currentRequestId = UUID()
    private var hasTemporaryPremiumAccess = AccessPassportDepot.hub.hasLoungePass

    private let headerBackgroundView = FBLinearFadeGradientView(
        colors: [
            UIColor(hex: /* F2E6F5 */ "/dQ3cfPhayvQ8EVsti0/Ng==".qr_decrypt()),
            UIColor(hex: /* EEF2FF */ "+Zua7TR4DXZTzw4Rmw16UQ==".qr_decrypt()),
            UIColor(hex: /* EBEFFF */ "+3SCMW0lSGJOxGXa4Fh67A==".qr_decrypt())
        ],
        bottomFadeColor: UIColor(hex: /* F2F1F8 */ "iuAu2WSfbbLAxcl09uIRjg==".qr_decrypt())
    )

    private lazy var backButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.92)
        button.layer.cornerRadius = adaptView(adapt: 20)
        button.layer.shadowColor = UIColor.black.withAlphaComponent(0.06).cgColor
        button.layer.shadowOpacity = 1
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 10
        button.tintColor = UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt())
        button.setImage(UIImage(systemName: /* chevron.left */ "ipVuMSM4A2g8pooRuQb5vg==".qr_decrypt()), for: .normal)
        button.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        return button
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 18), weight: .medium)
        label.textColor = UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
        label.textAlignment = .center
        return label
    }()

    private let searchContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hex: /* FEFEFE */ "enbddvNfjR+POehtvcLdXQ==".qr_decrypt()).withAlphaComponent(0.77)
        view.layer.cornerRadius = adaptView(adapt: 18)
        view.layer.borderWidth = 2
        view.layer.borderColor = UIColor.white.cgColor
        return view
    }()

  //  private let cursorView: UIView = {
    //    let view = UIView()
      //  view.backgroundColor = UIColor(hex: "5A7BFF")
        //return view
  //  }()

    private let searchTextField: UITextField = {
        let textField = UITextField()
        textField.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        textField.textColor = UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
        textField.tintColor = UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt())
        textField.returnKeyType = .search
        textField.clearButtonMode = .whileEditing
        return textField
    }()



    private let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hex: /* FEFEFE */ "enbddvNfjR+POehtvcLdXQ==".qr_decrypt())
        view.layer.cornerRadius = adaptView(adapt: 16)
        view.layer.borderWidth = 2
        view.layer.borderColor = UIColor.white.cgColor
        view.layer.masksToBounds = true
        return view
    }()

    private let cardGradientView = FBLinearFadeGradientView(
        colors: [
            UIColor(hex: /* F7F0FF */ "oXT4SWk0b8e4nsB93XOILA==".qr_decrypt()),
            UIColor(hex: /* EFF4FF */ "QD5lNT+qZhy2JJCizB1Afw==".qr_decrypt()),
            UIColor(hex: /* F0FFFD */ "6fPHNIWU7DPZX7XHc8mY9g==".qr_decrypt())
        ],
        bottomFadeColor: UIColor(hex: /* FEFEFE */ "enbddvNfjR+POehtvcLdXQ==".qr_decrypt())
    )

    private let highlightedBubbleContainer = UIView()

    private let highlightedBubbleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .regular)
        label.textColor = .white
        label.textAlignment = .left
        label.numberOfLines = 0
        label.lineBreakMode = .byCharWrapping
        return label
    }()

    private let resultPanelView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt()).withAlphaComponent(0.10)
        view.layer.cornerRadius = adaptView(adapt: 16)
        return view
    }()

    private let resultIconView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: /* express_title_icon */ "AQH/oknNsmLWlZtz6gi7fHQxth7dRF4D5zZUJJXFCqw=".qr_decrypt()))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let resultTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 17), weight: .semibold)
        label.textColor = UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
        label.numberOfLines = 0
        label.lineBreakMode = .byWordWrapping
        return label
    }()

    private let optionsCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = Constants.optionSpacing
        layout.minimumInteritemSpacing = 0
        layout.estimatedItemSize = .zero

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.contentInset = .zero
        collectionView.register(
            AIReplySearchOptionCollectionViewCell.self,
            forCellWithReuseIdentifier: AIReplySearchOptionCollectionViewCell.reuseIdentifier
        )
        return collectionView
    }()

    private let loadingIndicatorView: UIActivityIndicatorView = {
        let indicatorView = UIActivityIndicatorView(style: .medium)
        indicatorView.color = UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt())
        indicatorView.hidesWhenStopped = true
        return indicatorView
    }()

    init(initialQuery: String) {
        let query = initialQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        self.model = AIExpressSearchResultModel.loading(query: query)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(hex: /* F2F1F8 */ "iuAu2WSfbbLAxcl09uIRjg==".qr_decrypt())
        setupViews()
        setupConstraints()
        configureStaticUI()
        applyModel()
        fetchResult(for: model.query)
    }

    private func setupViews() {
        view.addSubview(headerBackgroundView)

        view.addSubview(backButton)
        view.addSubview(titleLabel)
        view.addSubview(searchContainerView)
        searchContainerView.addSubview(searchTextField)


        view.addSubview(cardView)
        cardView.addSubview(cardGradientView)
        cardView.addSubview(highlightedBubbleContainer)
        highlightedBubbleContainer.addSubview(highlightedBubbleLabel)
        cardView.addSubview(resultPanelView)
        resultPanelView.addSubview(resultIconView)
        resultPanelView.addSubview(resultTitleLabel)
        resultPanelView.addSubview(optionsCollectionView)
        resultPanelView.addSubview(loadingIndicatorView)
    }

    private func setupConstraints() {
        headerBackgroundView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 249))
        }

        backButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(adaptView(adapt: 2))
            make.size.equalTo(CGSize(width: adaptView(adapt: 40), height: adaptView(adapt: 40)))
        }

        titleLabel.snp.makeConstraints { make in
            make.centerY.equalTo(backButton)
            make.centerX.equalToSuperview()
        }

        searchContainerView.snp.makeConstraints { make in
            make.top.equalTo(backButton.snp.bottom).offset(adaptView(adapt: 16))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.height.equalTo(adaptView(adapt: 36))
        }




        searchTextField.snp.makeConstraints { make in
           // make.leading.equalTo(cursorView.snp.trailing).offset(adaptView(adapt: 8))
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.trailing.equalToSuperview().offset(adaptView(adapt: -8))
            make.centerY.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 20))
        }

        cardView.snp.makeConstraints { make in
            make.top.equalTo(searchContainerView.snp.bottom).offset(adaptView(adapt: 20))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).inset(adaptView(adapt: 24))
        }

        cardGradientView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 164))
        }

        highlightedBubbleContainer.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 20))
            make.leading.equalToSuperview().inset(adaptView(adapt: 20))
            make.trailing.equalToSuperview().inset(adaptView(adapt: 20))
        }

        highlightedBubbleLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(
                top: adaptView(adapt: 13),
                left: adaptView(adapt: 12),
                bottom: adaptView(adapt: 13),
                right: adaptView(adapt: 12)
            ))
        }

        resultPanelView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 20))
            make.trailing.equalToSuperview().inset(adaptView(adapt: 20))
            make.top.equalTo(highlightedBubbleContainer.snp.bottom).offset(adaptView(adapt: 12))
            make.bottom.equalToSuperview().inset(adaptView(adapt: 24))
        }

        resultIconView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.top.equalToSuperview().offset(adaptView(adapt: 19))
            make.size.equalTo(CGSize(width: adaptView(adapt: 20), height: adaptView(adapt: 18)))
        }

        resultTitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(resultIconView.snp.trailing).offset(adaptView(adapt: 10))
            make.top.equalTo(resultIconView.snp.top).offset(adaptView(adapt: -1))
            make.trailing.lessThanOrEqualToSuperview().inset(adaptView(adapt: 16))
        }

        optionsCollectionView.snp.makeConstraints { make in
            make.top.equalTo(resultTitleLabel.snp.bottom).offset(adaptView(adapt: 18))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.bottom.equalToSuperview().inset(adaptView(adapt: 18))
        }

        loadingIndicatorView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(resultTitleLabel.snp.bottom).offset(adaptView(adapt: 180))
        }
    }

    private func configureStaticUI() {
        searchTextField.delegate = self
        optionsCollectionView.dataSource = self
        optionsCollectionView.delegate = self

        highlightedBubbleContainer.backgroundColor = UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt())
        highlightedBubbleContainer.layer.cornerRadius = adaptView(adapt: 12)
        highlightedBubbleContainer.layer.maskedCorners = [
            .layerMinXMinYCorner,
            .layerMinXMaxYCorner,
            .layerMaxXMaxYCorner
        ]
    }

    private func applyModel() {
        titleLabel.text = model.navigationTitle
        searchTextField.text = model.query
        highlightedBubbleLabel.text = model.highlightedReply
        resultTitleLabel.text = model.title
        optionsCollectionView.reloadData()
    }

    @objc
    private func backTapped() {
        navigationController?.popViewController(animated: true)
    }

    @objc
    private func searchTapped() {
        view.endEditing(true)
        hasTemporaryPremiumAccess = AccessPassportDepot.hub.hasLoungePass
        guard hasTemporaryPremiumAccess else {
            presentPayViewController()
            return
        }
        BuryUploadUtil.aiReplyTabActivity(
            activityState: "高情商表达-搜索",
            objectString1: searchTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        fetchResult(for: searchTextField.text ?? "")
    }

    private func fetchResult(for rawQuery: String) {
        let query = rawQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        let requestId = UUID()
        currentRequestId = requestId

        model = AIExpressSearchResultModel.loading(query: query)
        applyModel()
        setLoading(true)

        viewModel.search(query: query) { [weak self] result in
            guard let self, self.currentRequestId == requestId else { return }
            self.setLoading(false)

            switch result {
            case .success(let model):
                self.model = model
                self.applyModel()
                BuryUploadUtil.aiReplyTabActivity(
                    activityState: "高情商表达-结果展示",
                    objectString1: model.query
                )
            case .failure(let error):
                self.showError(error.localizedDescription)
            }
        }
    }

    private func setLoading(_ isLoading: Bool) {
        isLoading ? loadingIndicatorView.startAnimating() : loadingIndicatorView.stopAnimating()
    }

    private func showError(_ message: String) {
        let alertController = UIAlertController(title: /* 提示 */ "wptUcyWjNxQ/pl39A2cLZw==".qr_decrypt(), message: message, preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: /* 知道了 */ "tqDfGolTwUiY/E7+GUCsyA==".qr_decrypt(), style: .default))
        present(alertController, animated: true)
    }

    private func presentPayViewController() {
        let payViewController = FBPayViewController(openEntrance: "搜索高情商表达")
        payViewController.modalPresentationStyle = .fullScreen
        present(payViewController, animated: false)
    }
}

extension AIExpressSearchResultViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        searchTapped()
        textField.resignFirstResponder()
        return true
    }
}

extension AIExpressSearchResultViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        model.options.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: AIReplySearchOptionCollectionViewCell.reuseIdentifier,
            for: indexPath
        )

        guard let optionCell = cell as? AIReplySearchOptionCollectionViewCell else {
            return cell
        }

        optionCell.configure(with: model.options[indexPath.item]) { copiedText in
            BuryUploadUtil.aiReplyTabActivity(
                activityState: "高情商表达-结果复制",
                objectString1: copiedText
            )
        }
        return optionCell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let width = collectionView.bounds.width
        let height = AIReplySearchOptionCollectionViewCell.height(
            for: model.options[indexPath.item],
            width: width
        )
        return CGSize(width: width, height: height)
    }
}
