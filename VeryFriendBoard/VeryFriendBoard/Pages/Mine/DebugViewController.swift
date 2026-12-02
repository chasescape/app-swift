//
//  DebugViewController.swift
//  VeryFriendBoard
//
//  Adapted from another project for the current app runtime.
//

import UIKit
import SnapKit
import BoardCoreKit
import VeryFriendlyBoardBaseSDK
import AdSupport
import AppTrackingTransparency

final class DebugViewController: UIViewController {

    private struct DebugBackgroundOption {
        let type: Int
        let title: String
    }

    private static let backgroundOptions: [DebugBackgroundOption] = [
        .init(type: 1, title: /* 燃情冰雪 */ "K2lyIxXOYWC1VYCdXbamJg==".qr_decrypt()),
        .init(type: 2, title: /* 铃兰花语 */ "HCVhM+aQUlKz8TccecXBKQ==".qr_decrypt()),
        .init(type: 3, title: /* 背景 3 */ "4z7C2TD0iPiCL3P34Rkq/Q==".qr_decrypt()),
        .init(type: 4, title: /* 背景 4 */ "pUwpz1uxXvs6H4Evu50+jg==".qr_decrypt()),
        .init(type: 5, title: /* 背景 5 */ "gtcZtK5y/IUUdGIFacWJZA==".qr_decrypt()),
        .init(type: 6, title: /* 背景 6 */ "LtTCEVHNF87N20fTG3pOSg==".qr_decrypt()),
        .init(type: 7, title: /* 背景 7 */ "ibwrMpv6GrJe8i6n3y/AHg==".qr_decrypt()),
        .init(type: 8, title: /* 背景 8 */ "Tqsq/77LuvyDNj35BkjHcA==".qr_decrypt())
    ]

    private let share = AngularveinGenusgalax.representMultiplicationKissoflife

    private lazy var textField: UITextField = {
        let textField = UITextField()
        textField.placeholder = /* 请输入设备号 */ "cpLP9l8vecEtrmMwFAMqkQIgzIsn/RuLdJr1kd6R50w=".qr_decrypt()
        textField.borderStyle = .roundedRect
        return textField
    }()

    private lazy var label: UILabel = {
        let label = UILabel()
        label.text = /* 设备号 */ "660UWHyDXvSxAJu9MCE80w==".qr_decrypt()
        label.font = UIFont.systemFont(ofSize: 16)
        label.numberOfLines = 0
        return label
    }()

    private lazy var submitButton: UIButton = makeActionButton(
        title: /* 更改设备号 */ "kBVtNykKdof6YF/HLdfHew==".qr_decrypt(),
        color: .systemGreen,
        action: #selector(submitBtnTapped)
    )

    private lazy var closeButton: UIButton = makeActionButton(
        title: /* 关闭 */ "MnpCWD5FhU+SoKn2FqsjAA==".qr_decrypt(),
        color: .systemRed,
        action: #selector(closeButtonTapped)
    )

    private lazy var restartGuideButton: UIButton = makeActionButton(
        title: /* 重走启动流程 */ "uFz02JkyBDHZX1m4KY1bRn030KAqEu1MElGoqamxQ6M=".qr_decrypt(),
        color: .systemBlue,
        action: #selector(restartGuideButtonTapped)
    )

    private lazy var clearReviewButton: UIButton = makeActionButton(
        title: /* 清除好评 */ "cbU/KI/f11gZAHp1yijhYQ==".qr_decrypt(),
        color: .systemOrange,
        action: #selector(clearReviewButtonTapped)
    )

    private lazy var clearCacheButton: UIButton = makeActionButton(
        title: /* 清除缓存 */ "112qkPrzwTEB+la6BUDKtQ==".qr_decrypt(),
        color: .systemPurple,
        action: #selector(clearCacheButtonTapped)
    )

    private lazy var switchBackgroundButton: UIButton = makeActionButton(
        title: /* 切换背景 */ "VG6ylyxduJlMXwXPzlo4IA==".qr_decrypt(),
        color: .systemTeal,
        action: #selector(switchBackgroundButtonTapped)
    )

    private lazy var toastLabel: UILabel = {
        let label = UILabel()
        label.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        label.textColor = .white
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 14)
        label.layer.cornerRadius = 8
        label.layer.masksToBounds = true
        label.alpha = 0
        label.numberOfLines = 0
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = /* 调试 */ "PFbaEmHj0cfRhJNHnBxTIA==".qr_decrypt()
        view.backgroundColor = .white
        setupNavigationItems()
        setupViews()
        requestIDFAAndUpdateLabel()
        let count = (UserDefaults.standard.value(forKey: "appleCount")  as? Int) ?? 0
        switchBackgroundButton.setTitle("切换背景 商品个数 \(count)）", for: .normal)
    }

    private func setupNavigationItems() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: /* 返回 */ "tX0w5km14QwpMk22ePgFoA==".qr_decrypt(),
            style: .plain,
            target: self,
            action: #selector(closeButtonTapped)
        )
    }

    private func setupViews() {
        view.addSubview(textField)
        textField.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(24)
            make.left.equalTo(16)
            make.right.equalTo(-16)
            make.height.equalTo(44)
        }
        textField.text = share.unstapleSlipBodylotion

        view.addSubview(label)
        label.snp.makeConstraints { make in
            make.top.equalTo(textField.snp.bottom).offset(8)
            make.left.equalTo(16)
            make.right.equalTo(-16)
        }

        layoutActionButtons()

        view.addSubview(toastLabel)
        toastLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.left.greaterThanOrEqualTo(40)
            make.right.lessThanOrEqualTo(-40)
            make.height.greaterThanOrEqualTo(40)
        }
    }

    private func layoutActionButtons() {
        let buttons: [(UIButton, CGFloat)] = [
            (submitButton, 100),
            (restartGuideButton, 150),
            (clearReviewButton, 150),
            (clearCacheButton, 150),
            (switchBackgroundButton, 150),
            (closeButton, 100)
        ]

        var previousView: UIView = label
        for (index, item) in buttons.enumerated() {
            let button = item.0
            let width = item.1
            let topOffset: CGFloat = index == 0 ? 80 : (button === closeButton ? 20 : 16)

            view.addSubview(button)
            button.snp.makeConstraints { make in
                make.centerX.equalToSuperview()
                make.top.equalTo(previousView.snp.bottom).offset(topOffset)
                make.height.equalTo(44)
                make.width.equalTo(width)
            }
            previousView = button
        }
    }

    private func makeActionButton(title: String, color: UIColor, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = color
        button.layer.cornerRadius = 8
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }

    @objc
    private func switchBackgroundButtonTapped() {
        let currentType = BoardManager.shared.getBackType()
        guard let currentIndex = Self.backgroundOptions.firstIndex(where: { $0.type == currentType }) else {
            applyBackground(Self.backgroundOptions[0])
            return
        }

        let nextIndex = (currentIndex + 1) % Self.backgroundOptions.count
        applyBackground(Self.backgroundOptions[nextIndex])
    }

    private func applyBackground(_ option: DebugBackgroundOption) {
        BoardManager.shared.setBackType(type: option.type)
        showToast(message: "已切换到: \(option.title)\n背景类型: \(option.type)")
    }

    private func showToast(message: String) {
        toastLabel.text = message

        UIView.animate(withDuration: 0.3, animations: {
            self.toastLabel.alpha = 1
        }) { _ in
            UIView.animate(withDuration: 0.3, delay: 1.5, options: [], animations: {
                self.toastLabel.alpha = 0
            })
        }
    }

    @objc
    private func restartGuideButtonTapped() {
        let keysToRemove = [
            /* hasshownReview */ "x5TK2GdZNhLl9GiqzOEsnw==".qr_decrypt(),
            /* isGudieFirst */ "fBpgl2QRuF5Hac/t3PMfxg==".qr_decrypt(),
            /* isfirst */ "rMnnmkBGJ5HrjXI0mBMgWw==".qr_decrypt(),
            FBLoadAppDataViewController.didCompleteKey
        ]
        keysToRemove.forEach { UserDefaults.standard.removeObject(forKey: $0) }
        UserDefaults.standard.synchronize()

        share.unstapleSlipBodylotion = textField.text ?? ""

        if let appDelegate = UIApplication.shared.delegate as? AppDelegate,
           let window = appDelegate.window {
            appDelegate.hasSwitchedFromSplash = false
            appDelegate.hasSwitchedToSubscribe = false
            window.rootViewController = appDelegate.makePostSplashViewController()
            UIView.transition(
                with: window,
                duration: 0.25,
                options: .transitionCrossDissolve,
                animations: nil
            )
        }

        showToast(message: /* 已重置启动流程 */ "p04NG25VqttxP/JI5WdN4oWA8GFz+MLxLCE85yAP7D4=".qr_decrypt())
    }

    @objc
    private func clearReviewButtonTapped() {
        let keysToRemove = [
            /* hasshownReview */ "x5TK2GdZNhLl9GiqzOEsnw==".qr_decrypt(),
            /* AWHomeWeatherViewController_Praise */ "p/BkcqDccu82Xii68AZ5Ck29SjwCMajTRuepQqTEOQlc1zOJK0Tggl1zaJNs/s3N".qr_decrypt(),
            /* hasRatedApp */ "g7t4RcqyaDzdCxPvyqBCgQ==".qr_decrypt(),
            /* lastRatingPromptDate */ "fg4eiczZtj77N2G9A9syf7kVruvZ22n4CuKYqFu41Ko=".qr_decrypt(),
            /* SKStoreReviewControllerLastPromptTimestamp */ "o5CE8+e+drGa+IWRxJzPFCEDjEPPCTN1B9CKtB6l1J8e0ilj6S3D90jLN5ZSfqVD".qr_decrypt()
        ]

        keysToRemove.forEach { UserDefaults.standard.removeObject(forKey: $0) }
        UserDefaults.standard.synchronize()

        showToast(message: /* 已清除好评记录 */ "Li0SXHJau1ODYHOKaHrwL5nS8X2FGaex+Y4Q2ibFs3g=".qr_decrypt())
    }

    @objc
    private func clearCacheButtonTapped() {
        var clearedItems: [String] = []

        if let bundleID = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: bundleID)
            clearedItems.append(/* UserDefaults */ "fw8PLvNKKyIVTxQlUY/6Sw==".qr_decrypt())
        }
        UserDefaults.standard.synchronize()

        let fileManager = FileManager.default

        if let cachePath = NSSearchPathForDirectoriesInDomains(.cachesDirectory, .userDomainMask, true).first,
           let cacheFiles = try? fileManager.contentsOfDirectory(atPath: cachePath) {
            for file in cacheFiles {
                let filePath = (cachePath as NSString).appendingPathComponent(file)
                try? fileManager.removeItem(atPath: filePath)
            }
            clearedItems.append(/* 缓存文件 */ "yuboGlmTRX9/P/1rahRJ4w==".qr_decrypt())
        }

        let tempPath = NSTemporaryDirectory()
        if let tempFiles = try? fileManager.contentsOfDirectory(atPath: tempPath) {
            for file in tempFiles {
                let filePath = (tempPath as NSString).appendingPathComponent(file)
                try? fileManager.removeItem(atPath: filePath)
            }
            clearedItems.append(/* 临时文件 */ "VSp4g3lP0ziVipfpqYvrnQ==".qr_decrypt())
        }

        if let cookies = HTTPCookieStorage.shared.cookies, !cookies.isEmpty {
            cookies.forEach { HTTPCookieStorage.shared.deleteCookie($0) }
            clearedItems.append(/* Cookies */ "/ubttyr5mz7Q2Oal8WJDMQ==".qr_decrypt())
        }

        URLCache.shared.removeAllCachedResponses()
        clearedItems.append(/* URL缓存 */ "vm5BorfbGsMwl5On+6jtSA==".qr_decrypt())

        showToast(message: "已清除: \(clearedItems.joined(separator: "、"))")
    }

    @objc
    private func closeButtonTapped() {
        if let navigationController = navigationController,
           navigationController.viewControllers.first != self {
            navigationController.popViewController(animated: true)
            return
        }

        if presentingViewController != nil {
            dismiss(animated: true)
        } else {
            navigationController?.popViewController(animated: true)
        }
    }

    private func requestIDFAAndUpdateLabel() {
        if #available(iOS 14.5, *) {
            ATTrackingManager.requestTrackingAuthorization { [weak self] _ in
                DispatchQueue.main.async {
                    self?.updateLabelWithIDFA()
                }
            }
        } else {
            updateLabelWithIDFA()
        }
    }

    private func updateLabelWithIDFA() {
        let idfaManager = ASIdentifierManager.shared()
        let idfaUUIDStr = idfaManager.advertisingIdentifier.uuidString
        var idfaText = "\(idfaUUIDStr) 未授权"

        if #available(iOS 14.5, *) {
            switch ATTrackingManager.trackingAuthorizationStatus {
            case .authorized:
                idfaText = idfaUUIDStr
            case .denied:
                idfaText = "\(idfaUUIDStr) 用户拒绝授权"
            case .notDetermined:
                idfaText = "\(idfaUUIDStr) 未决定"
            case .restricted:
                idfaText = "\(idfaUUIDStr) 受限"
            @unknown default:
                idfaText = "\(idfaUUIDStr) 未知状态"
            }
        } else if !idfaManager.isAdvertisingTrackingEnabled {
            idfaText = "\(idfaUUIDStr) 广告跟踪已关闭"
        }

        let baseMessage = """
        产品号: \(share.divertHeckleSevillaHardness)
        设备号: \(share.unstapleSlipBodylotion)
        IDFA: \(idfaText)
        审核状态: \(share.formaliseGnashDegreeoffreemKoreastrait ? "是" : "否")
        是否VIP: \(vfIsVip ? "是" : "否")  截止日期: \(AccessPassportDepot.hub.fetchVipExpireTimeText())

        域名: \(BoardRuntimePalette.serviceGateway)
        """
        label.text = baseMessage
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        view.endEditing(true)
    }

    @objc
    private func submitBtnTapped() {
        share.unstapleSlipBodylotion = textField.text ?? ""
        updateLabelWithIDFA()
        showToast(message: /* 设备号已更新 */ "q5hoDXyLxzhDsHYtQw4HJpu2m4RMrRweTBu7y9g5y6k=".qr_decrypt())
    }
}
