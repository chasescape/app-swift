
//
//  addSuccessViewController.swift
//  VeryFriendBoard
//

import UIKit
import SnapKit

final class addSuccessViewController: UIViewController {
    /// `true` when this screen belongs to Profile's add-persona flow.
    var managedPresentation = false
    var onCompletion: (() -> Void)?

    private var redirectTimer: Timer?
    private var hasCompleted = false
    private var remainingSeconds = 3

    private let backgroundImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "onboarding_style_bg"))
        imageView.contentMode = .scaleToFill
        return imageView
    }()
    private let managedHeaderBackgroundView = FBLinearFadeGradientView(
        colors: [UIColor(hex: "EBEFFF"), UIColor(hex: "EEF2FF"), UIColor(hex: "F2E6F5")],
        bottomFadeColor: UIColor(hex: "DFE1F8")
    )
    private let backButton = UIButton(type: .custom)

    private let successImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "add_style_success"))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "人设添加成功"
        label.font = .systemFont(ofSize: adaptView(adapt: 18), weight: .semibold)
        label.textColor = UIColor(hex: "333333")
        label.textAlignment = .center
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "TA 已经准备好了，快来开启对话吧"
        label.font = .systemFont(ofSize: adaptView(adapt: 14))
        label.textColor = UIColor(hex: "666666")
        label.textAlignment = .center
        return label
    }()

    private let useButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle("去使用", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .semibold)
        button.backgroundColor = UIColor(hex: "5A7BFF")
        button.layer.cornerRadius = adaptView(adapt: 22.5)
        return button
    }()

    private let redirectLabel: UILabel = {
        let label = UILabel()
        label.text = "3s后自动跳转"
        label.font = .systemFont(ofSize: adaptView(adapt: 12))
        label.textColor = UIColor(hex: "999999")
        label.textAlignment = .center
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(hex: "DFE1F8")
        setupViews()
        setupConstraints()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        scheduleRedirect()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        redirectTimer?.invalidate()
        redirectTimer = nil
    }

    private func setupViews() {
        [backgroundImageView, managedHeaderBackgroundView, backButton, successImageView, titleLabel, subtitleLabel, useButton, redirectLabel].forEach(view.addSubview)
        useButton.addTarget(self, action: #selector(complete), for: .touchUpInside)
        backButton.setImage(UIImage(named: "profile_back_btn"), for: .normal)
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        backgroundImageView.isHidden = managedPresentation
        managedHeaderBackgroundView.isHidden = !managedPresentation
        backButton.isHidden = !managedPresentation
    }

    private func setupConstraints() {
        backgroundImageView.snp.makeConstraints { $0.edges.equalToSuperview() }
        managedHeaderBackgroundView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 249))
        }
        backButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(adaptView(adapt: 4))
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.size.equalTo(CGSize(width: adaptView(adapt: 40), height: adaptView(adapt: 40)))
        }
        successImageView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(adaptView(adapt: 183))
            make.centerX.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 141), height: adaptView(adapt: 131)))
        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(successImageView.snp.bottom).offset(adaptView(adapt: 24))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
        }
        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(adaptView(adapt: 13))
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
        }
        useButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-adaptView(adapt: 23))
            make.height.equalTo(adaptView(adapt: 45))
        }
        redirectLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(useButton.snp.bottom).offset(adaptView(adapt: 8))
        }
    }

    private func scheduleRedirect() {
        guard !hasCompleted, redirectTimer == nil else { return }
        updateRedirectLabel()
        redirectTimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(updateRedirectCountdown), userInfo: nil, repeats: true)
    }

    @objc private func updateRedirectCountdown() {
        remainingSeconds -= 1
        guard remainingSeconds > 0 else {
            complete()
            return
        }
        updateRedirectLabel()
    }

    private func updateRedirectLabel() {
        redirectLabel.text = "\(remainingSeconds)s后自动跳转"
    }

    @objc private func complete() {
        guard !hasCompleted else { return }
        hasCompleted = true
        redirectTimer?.invalidate()
        redirectTimer = nil
        onCompletion?()
    }

    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }

    deinit {
        redirectTimer?.invalidate()
    }
}
