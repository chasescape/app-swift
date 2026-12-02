//
//  SplashView.swift
//  Demo
//
//  Created by xmiles on 10/7/2026.
//
import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK
#if !targetEnvironment(simulator)
import Bugly
#endif


final class SplashViewController: UIViewController {
    var onCompletion: (() -> Void)?

    private let displayDuration: TimeInterval = 1.2
    private var hasScheduledTransition = false

    private let bgImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: /* LaunchPage */ "hljnyLBtgCLzQvZgcWLI+Q==".qr_decrypt()))
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        return imageView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(hex: /* F9F9FB */ "Llz/wXNoqi1HAORqcSkyQw==".qr_decrypt())
        setupUI()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        guard !hasScheduledTransition else { return }
        hasScheduledTransition = true
        BuryUploadUtil.splashPageShow()

        DispatchQueue.main.asyncAfter(deadline: .now() + displayDuration) { [weak self] in
            self?.onCompletion?()
        }
        
#if !targetEnvironment(simulator)
#if DEBUG //测试环境
//        Bugly.start(withAppId: "97e1b1c011")
#else
        Bugly.start(withAppId: "b45d5bae20")
#endif
#endif
    }

    private func setupUI() {
        view.addSubview(bgImageView)

        bgImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
}
