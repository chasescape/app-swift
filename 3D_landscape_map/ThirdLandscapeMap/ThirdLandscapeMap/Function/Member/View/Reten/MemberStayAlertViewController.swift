//
//  MemberStayAlertViewController.swift
//  ThirdLandscapeMap
//
//  启动订阅挽留页容器 VC
//

import UIKit
import SnapKit

class MemberStayAlertViewController: UIViewController {

    var onCloseTapped: (() -> Void)?
    var onClaimTapped: (() -> Void)?

    private let stayView: MemberStayAlertView

    init(viewModel: MemberViewModel) {
        self.stayView = MemberStayAlertView(viewModel: viewModel)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        view.addSubview(stayView)
        stayView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        stayView.onCloseTapped = { [weak self] in
            self?.onCloseTapped?()
        }
        stayView.onClaimTapped = { [weak self] in
            self?.onClaimTapped?()
        }
        stayView.onOpenWebPage = { [weak self] url in
            let webVC = BaseWebViewController()
            webVC.urlString = url
            self?.navigationController?.pushViewController(webVC, animated: true)
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        MemberAnalytics.trackSubscriptionStayShow()
    }
}
