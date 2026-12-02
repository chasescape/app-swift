//
//  wordSizeAlertViewController.swift
//  Demo
//
//  Created by xmiles on 13/7/2026.
//

import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

final class WordSizeAlertViewController: UIViewController {

    var onCancel: (() -> Void)?
    var onConfirm: (() -> Void)?

    private let configuration: WordSizeAlertConfiguration
    private let trackedSizeTitle: String?

    private let dimmingView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        return view
    }()

    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = adaptView(adapt: 16)
        view.layer.masksToBounds = true
        return view
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 18), weight: .semibold)
        label.textColor = UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
        label.textAlignment = .center
        return label
    }()

    private let messageLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 15), weight: .regular)
        label.textColor = UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt())
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()


    private lazy var cancelButton: UIButton = makeActionButton(
        titleColor: UIColor(hex: /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt()),
        backgroundColor: UIColor(hex: /* F6F6F6 */ "K1hrdcO+n4awCOgml5YFCQ==".qr_decrypt()),
        font: .systemFont(ofSize: adaptView(adapt: 16), weight: .regular),
        action: #selector(cancelTapped)
    )

    private lazy var confirmButton: UIButton = makeActionButton(
        titleColor: .white,
        backgroundColor: UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt()),
        font: .systemFont(ofSize: adaptView(adapt: 15), weight: .regular),
        action: #selector(confirmTapped)
    )

    init(configuration: WordSizeAlertConfiguration) {
        self.configuration = configuration
        self.trackedSizeTitle = nil
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }

    convenience init(sizeTitle: String) {
        self.init(configuration: .default(sizeTitle: sizeTitle), trackedSizeTitle: sizeTitle)
    }

    init(configuration: WordSizeAlertConfiguration, trackedSizeTitle: String?) {
        self.configuration = configuration
        self.trackedSizeTitle = trackedSizeTitle
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }

    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        setupConstraints()
        applyConfiguration()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        BuryUploadUtil.skinTabActivity(
            activityState: "确认弹窗-展示",
            objectString2: trackedSizeTitle
        )
    }

    private func setupViews() {
        view.backgroundColor = .clear

        view.addSubview(dimmingView)
        view.addSubview(containerView)

        [
            titleLabel,
            messageLabel,
            cancelButton,
            confirmButton
        ].forEach {
            containerView.addSubview($0)
        }
    }

    private func setupConstraints() {
        dimmingView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        containerView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(
                CGSize(
                    width: adaptView(adapt: 293),
                    height: adaptView(adapt: 182)
                )
            )
        }

        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 28))
            make.centerX.equalToSuperview()
        }

        messageLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(adaptView(adapt: 10))
            make.centerX.equalToSuperview()
            make.width.equalTo(adaptView(adapt: 247))
        }

        cancelButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 17))
            make.bottom.equalToSuperview().inset(adaptView(adapt: 24))
            make.size.equalTo(CGSize(width: adaptView(adapt: 125), height: adaptView(adapt: 50)))
        }

        confirmButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 17))
            make.centerY.size.equalTo(cancelButton)
        }
    }

    private func applyConfiguration() {
        titleLabel.text = configuration.title
        messageLabel.text = configuration.message
        cancelButton.setTitle(configuration.cancelTitle, for: .normal)
        confirmButton.setTitle(configuration.confirmTitle, for: .normal)
    }

    private func makeActionButton(
        titleColor: UIColor,
        backgroundColor: UIColor,
        font: UIFont,
        action: Selector
    ) -> UIButton {
        let button = UIButton(type: .custom)
        button.backgroundColor = backgroundColor
        button.layer.cornerRadius = adaptView(adapt: 25)
        button.layer.masksToBounds = true
        button.setTitleColor(titleColor, for: .normal)
        button.titleLabel?.font = font
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }



    @objc
    private func cancelTapped() {
        dismiss(animated: true) { [weak self] in
            self?.onCancel?()
        }
    }

    @objc
    private func confirmTapped() {
        dismiss(animated: true) { [weak self] in
            self?.onConfirm?()
        }
    }
}
