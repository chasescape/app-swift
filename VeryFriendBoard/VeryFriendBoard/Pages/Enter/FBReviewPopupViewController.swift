//
//  FBReviewPopupViewController.swift
//  VeryFriendBoard
//
//  Created by xmiles on 29/7/2026.
//

import UIKit
import SnapKit
import StoreKit
import VeryFriendlyBoardBaseSDK

enum FBReviewPopupPresentationResult {
    case presented
    case skipped
    case deferred
    case configUnavailable
}

enum FBReviewPopupState {
    static let hasShownKey = /* hasshownReview */ "x5TK2GdZNhLl9GiqzOEsnw==".qr_decrypt()
    static let hasRequestedConfigKey = "friendBoardHasRequestedReviewConfig"
    static let legacyPraiseKey = /* AWHomeWeatherViewController_Praise */ "p/BkcqDccu82Xii68AZ5Ck29SjwCMajTRuepQqTEOQlc1zOJK0Tggl1zaJNs/s3N".qr_decrypt()
    static let hasRatedKey = /* hasRatedApp */ "g7t4RcqyaDzdCxPvyqBCgQ==".qr_decrypt()
    static let lastPromptDateKey = /* lastRatingPromptDate */ "fg4eiczZtj77N2G9A9syf7kVruvZ22n4CuKYqFu41Ko=".qr_decrypt()
    static let storeKitPromptTimestampKey = /* SKStoreReviewControllerLastPromptTimestamp */ "o5CE8+e+drGa+IWRxJzPFCEDjEPPCTN1B9CKtB6l1J8e0ilj6S3D90jLN5ZSfqVD".qr_decrypt()

    static func hasRequestedRemoteConfig() -> Bool {
        UserDefaults.standard.bool(forKey: hasRequestedConfigKey)
    }

    static func hasConsumedLaunchChance() -> Bool {
        UserDefaults.standard.bool(forKey: hasShownKey)
    }

    static func hasCompletedReview() -> Bool {
        UserDefaults.standard.bool(forKey: hasRatedKey) || UserDefaults.standard.bool(forKey: legacyPraiseKey)
    }

    static func markLaunchChanceConsumed() {
        UserDefaults.standard.set(true, forKey: hasShownKey)
    }

    static func markRemoteConfigRequested() {
        UserDefaults.standard.set(true, forKey: hasRequestedConfigKey)
    }

    static func markReviewed() {
        let now = Date()
        UserDefaults.standard.set(true, forKey: hasRatedKey)
        UserDefaults.standard.set(true, forKey: legacyPraiseKey)
        UserDefaults.standard.set(now, forKey: lastPromptDateKey)
        UserDefaults.standard.set(now.timeIntervalSince1970, forKey: storeKitPromptTimestampKey)
    }

    static func shouldDisplay(from remoteConfig: [String: Any]) -> Bool {
        let displayKey = "display"
        guard let value = remoteConfig[displayKey] else { return false }

        if let value = value as? Bool {
            return value
        }

        if let value = value as? Int {
            return value == 1
        }

        return false
    }

}

enum FBReviewPopupPresenter {
    static func maybePresent(on viewController: UIViewController, display: Bool) -> FBReviewPopupPresentationResult {
        guard !FBReviewPopupState.hasConsumedLaunchChance(), !FBReviewPopupState.hasCompletedReview() else {
            return .skipped
        }

        guard display, !vfIsReview else {
            return .skipped
        }

        guard viewController.viewIfLoaded?.window != nil, viewController.presentedViewController == nil else {
            return .deferred
        }

        FBReviewPopupState.markLaunchChanceConsumed()

        let popupViewController = FBReviewPopupViewController()
        popupViewController.modalPresentationStyle = .overFullScreen
        popupViewController.modalTransitionStyle = .crossDissolve
        viewController.present(popupViewController, animated: true)
        return .presented
    }
}

final class FBReviewPopupViewController: UIViewController {
    private let dimmingView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        return view
    }()

    private let contentView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "pingjia_bg"))
        imageView.contentMode = .scaleToFill
        imageView.isUserInteractionEnabled = true
        imageView.layer.cornerRadius = adapt(16)
        imageView.layer.masksToBounds = true
        return imageView
    }()

    private let illustrationView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "pingjia_img"))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "我的表现怎么样?"
        label.textColor = UIColor(hex: "333333")
        label.font = .systemFont(ofSize: adapt(20), weight: .semibold)
        label.textAlignment = .center
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "你的意见对我们十分重要～"
        label.textColor = UIColor(hex: "666666")
        label.font = .systemFont(ofSize: adapt(14), weight: .regular)
        label.textAlignment = .center
        return label
    }()

    private lazy var starsView: UIImageView = {
            let imageView = UIImageView(image: UIImage(named: "star_icon"))
            imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let actionButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor(hex: "5A7BFF")
        button.setTitle("五星好评", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adapt(14), weight: .medium)
        button.layer.cornerRadius = adapt(23)
        button.layer.masksToBounds = true
        return button
    }()

    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.layer.cornerRadius = adapt(11.5)
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.white.withAlphaComponent(0.85).cgColor
        button.tintColor = .white
        button.setImage(UIImage(systemName: "xmark"), for: .normal)
        button.imageView?.contentMode = .scaleAspectFit
        button.contentEdgeInsets = UIEdgeInsets(top: adapt(4), left: adapt(4), bottom: adapt(4), right: adapt(4))
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        setupConstraints()
        actionButton.addTarget(self, action: #selector(handleActionTap), for: .touchUpInside)
        closeButton.addTarget(self, action: #selector(handleCloseTap), for: .touchUpInside)
    }

    private func setupViews() {
        view.backgroundColor = .clear
        view.addSubview(dimmingView)
        view.addSubview(contentView)
        view.addSubview(closeButton)

        contentView.addSubview(illustrationView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(starsView)
        contentView.addSubview(actionButton)
    }

    private func setupConstraints() {
        dimmingView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        contentView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(adapt(277))
            make.height.equalTo(adapt(348))
        }

        illustrationView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adapt(18))
            make.centerX.equalToSuperview()
            make.width.equalTo(adapt(135))
            make.height.equalTo(adapt(123))
        }

        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adapt(153))
            make.centerX.equalToSuperview()
        }

        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(adapt(8))
            make.centerX.equalToSuperview()
        }

        starsView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adapt(218))
            make.centerX.equalToSuperview()
        }

        actionButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(adapt(49))
            make.bottom.equalToSuperview().inset(adapt(26))
            make.height.equalTo(adapt(46))
        }

        closeButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(contentView.snp.bottom).offset(adapt(16))
            make.size.equalTo(CGSize(width: adapt(23), height: adapt(23)))
        }
    }

    @objc
    private func handleActionTap() {
        FBReviewPopupState.markReviewed()
        requestStoreReview()
        dismiss(animated: true)
    }

    @objc
    private func handleCloseTap() {
        dismiss(animated: true)
    }

    private func requestStoreReview() {
        if #available(iOS 14.0, *) {
            if let windowScene = view.window?.windowScene {
                SKStoreReviewController.requestReview(in: windowScene)
            } else if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                SKStoreReviewController.requestReview(in: windowScene)
            }
        } else {
            SKStoreReviewController.requestReview()
        }
    }
}
