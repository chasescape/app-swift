//
//  skinHomeViewController.swift
//  Demo
//
//  Created by xmiles on 13/7/2026.
//

import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

final class SkinHomeViewController: UIViewController {

    private let pageTitles = [/* 皮肤 */ "VU98z04TxehwX34RLTZcEw==".qr_decrypt(), /* 候选字大小 */ "bFwm/vFQdkmEaL7HgXMYoQ==".qr_decrypt()]
    private lazy var pageViewControllers: [UIViewController] = [
        SkinViewController(),
        WordSizeViewController()
    ]

    private var currentIndex = 0

    private let headerBackgroundView = FBLinearFadeGradientView(
        colors: [
            UIColor(hex: /* EBEFFF */ "+3SCMW0lSGJOxGXa4Fh67A==".qr_decrypt()),
            UIColor(hex: /* EEF2FF */ "+Zua7TR4DXZTzw4Rmw16UQ==".qr_decrypt()),
            UIColor(hex: /* F2E6F5 */ "/dQ3cfPhayvQ8EVsti0/Ng==".qr_decrypt())
        ],
        bottomFadeColor: UIColor(hex: /* F2F1F8 */ "iuAu2WSfbbLAxcl09uIRjg==".qr_decrypt())
    )

    private let tabsContainerView = UIView()
    private var tabButtons: [UIButton] = []
    private var tabUnderlines: [UIImageView] = []

    private lazy var crownButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = .clear
        button.layer.cornerRadius = 12
        button.layer.shadowColor = UIColor.black.withAlphaComponent(0.05).cgColor
        button.layer.shadowOpacity = 1
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 4
        button.setImage(UIImage(named: /* VIP_icon */ "OQsOts7moXuX4JByn18GMQ==".qr_decrypt()), for: .normal)
        button.imageView?.contentMode = .scaleAspectFit
        return button
    }()

    private let contentContainerView = UIView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(hex: /* F2F1F8 */ "iuAu2WSfbbLAxcl09uIRjg==".qr_decrypt())
        setupViews()
        setupConstraints()
        updateTabSelection(animated: false)
        displayPage(at: 0, animated: false)
    }

    private func setupViews() {
        view.addSubview(headerBackgroundView)

        view.addSubview(tabsContainerView)
        view.addSubview(crownButton)
        view.addSubview(contentContainerView)

        pageTitles.enumerated().forEach { index, title in
            let underline = UIImageView(image: UIImage(named: /* selected_img */ "tPuoRYYSfBRiCQ+SAR0qJw==".qr_decrypt()))
            underline.contentMode = .scaleAspectFit
            underline.alpha = 0
            underline.isHidden = true
            tabsContainerView.addSubview(underline)
            tabUnderlines.append(underline)

            let button = UIButton(type: .custom)
            button.tag = index
            button.setTitle(title, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 20), weight: .semibold)
            button.addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
            tabsContainerView.addSubview(button)
            tabButtons.append(button)
        }

        crownButton.addTarget(self, action: #selector(handleCrownTap), for: .touchUpInside)
    }

    private func setupConstraints() {
        headerBackgroundView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 249))
        }

        tabsContainerView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(adaptView(adapt: 7))
            make.height.equalTo(adaptView(adapt: 48))
        }

        tabButtons[0].snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
        }

        tabButtons[1].snp.makeConstraints { make in
            make.leading.equalTo(tabButtons[0].snp.trailing).offset(adaptView(adapt: 18))
            make.top.bottom.trailing.equalToSuperview()
        }

        tabUnderlines.enumerated().forEach { index, underline in
            let button = tabButtons[index]
            underline.snp.makeConstraints { make in
                make.centerX.equalTo(button).offset(adaptView(adapt: 6))
                make.bottom.equalTo(button).offset(adaptView(adapt: -8))
                make.width.equalTo(adaptView(adapt: 63))
                make.height.equalTo(adaptView(adapt: 12))
            }
        }

        crownButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.centerY.equalTo(tabsContainerView)
            make.size.equalTo(CGSize(width: adaptView(adapt: 38), height: adaptView(adapt: 38)))
        }

        contentContainerView.snp.makeConstraints { make in
            make.top.equalTo(tabsContainerView.snp.bottom).offset(adaptView(adapt: 9))
            make.leading.trailing.bottom.equalToSuperview()
        }
    }

    private func updateTabSelection(animated: Bool) {
        tabButtons.enumerated().forEach { index, button in
            let isSelected = index == currentIndex
            button.setTitleColor(UIColor(hex: isSelected ? /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt() : /* 666666 */ "j7BPdL95Ew6qcUo2boXOZA==".qr_decrypt()), for: .normal)
            button.titleLabel?.font = .systemFont(
                ofSize: adaptView(adapt: 20),
                weight: isSelected ? .semibold : .regular
            )

            if isSelected {
                tabUnderlines[index].isHidden = false
            }
        }

        let updates = {
            self.tabUnderlines.enumerated().forEach { index, underline in
                underline.alpha = index == self.currentIndex ? 1 : 0
            }
        }

        let completion: (Bool) -> Void = { _ in
            self.tabUnderlines.enumerated().forEach { index, underline in
                underline.isHidden = index != self.currentIndex
            }
        }

        if animated {
            UIView.animate(withDuration: 0.2, animations: updates, completion: completion)
        } else {
            updates()
            completion(true)
        }
    }

    private func displayPage(at index: Int, animated: Bool) {
        let updates = {
            self.installPage(at: index)
        }

        if animated {
            UIView.transition(with: contentContainerView, duration: 0.2, options: .transitionCrossDissolve, animations: updates)
        } else {
            updates()
        }
    }

    private func installPage(at index: Int) {
        children.forEach { child in
            child.willMove(toParent: nil)
            child.view.removeFromSuperview()
            child.removeFromParent()
        }

        let viewController = pageViewControllers[index]
        addChild(viewController)
        contentContainerView.addSubview(viewController.view)
        viewController.view.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 0, left: adaptView(adapt: 16), bottom: 0, right: adaptView(adapt: 16)))
        }
        viewController.didMove(toParent: self)
    }

    @objc
    private func tabTapped(_ sender: UIButton) {
        guard sender.tag != currentIndex else { return }
        currentIndex = sender.tag
        updateTabSelection(animated: true)
        displayPage(at: sender.tag, animated: true)
    }

    @objc
    private func handleCrownTap() {
        let payViewController = FBPayViewController(openEntrance: "vip icon")
        payViewController.modalPresentationStyle = .fullScreen
        present(payViewController, animated: false)
    }
}
