//
//  MemberViewController.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/9/26.
//

import UIKit
import SnapKit

class MemberViewController: UIViewController{
    
    let viewModel: MemberViewModel
    
    private var tempViewModel: MemberViewModel?
    private var subscriptionStyleView: MemberBaseStyleView?
    
    init(viewModel: MemberViewModel){
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        self.viewModel.attachVc(self)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addCustomObservers()

        if viewModel.showFromType.isLaunch {
            // 原 AB 分流逻辑保留，当前启动订阅页固定使用旧版设计。
            // let launchView: MemberBaseStyleView = shouldUseSubscriptionVariantB
            //     ? MemberSubscriptionStyleViewB(viewModel: viewModel)
            //     : MemberSubscriptionStyleView(viewModel: viewModel)
            // 启动订阅页固定使用旧版设计，不参与 AB 实验分流。
            let launchView = MemberLaunchStyleView(viewModel: viewModel)
            subscriptionStyleView = launchView
            view.addSubview(launchView)
            launchView.snp.makeConstraints { make in
                make.edges.equalToSuperview()
            }

            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*启动流程*/"hAI7UpMnqRP9dPiOmizoZw==".dm_decrypt())
                builder.withActivityStatus(/*订阅页展示*/"nJz770+G3pc7+j5NFywKzg==".dm_decrypt())
            }

        } else {
            // 原 AB 分流逻辑保留，当前端内付费页固定使用旧版设计。
            // let internalView: MemberBaseStyleView = shouldUsePaymentVariantB
            //     ? MemberInternalStyleViewB(viewModel: viewModel)
            //     : MemberInternalStyleViewV2(viewModel: viewModel)
            let internalView = MemberInternalStyleView(viewModel: viewModel)
            view.addSubview(internalView)
            internalView.snp.makeConstraints { make in
                make.edges.equalToSuperview()
            }

            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*VIP订阅*/"yEHVQqfJa+9f2rpItQk0GQ==".dm_decrypt())
                builder.withActivityStatus(/*付费页展示*/"t4PUnQ7Ix9oOfc3h52r6CA==".dm_decrypt())
                builder.withEntryPoint(self.viewModel.showFromType.eventEntranceValue)
            }
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if viewModel.showFromType.isLaunch {
            subscriptionStyleView?.startCardPriceAnimation()
        } else {
            // 端内付费页不再展示付费前优惠弹窗。
            // showPrepayDiscountIfNeeded()
        }
    }
    
    private var hasShownPrepayDiscount = false

    private func makeStayViewModel() -> MemberViewModel {
        let vm = MemberViewModel(
            showFromType: viewModel.showFromType,
            forceFilterValue: MemberShowFromType.FilterValue.newUser.rawValue
        )
        vm.attachVc(self)
        return vm
    }

    private func makeDiscountViewModel() -> MemberViewModel {
        let vm = MemberViewModel(
            showFromType: viewModel.showFromType,
            forceFilterValue: MemberShowFromType.FilterValue.discount.rawValue
        )
        vm.attachVc(self)
        return vm
    }

    // 原启动订阅页 AB 分流条件；当前由固定旧版订阅页替代，暂保留供后续恢复。
    // private var shouldUseSubscriptionVariantB: Bool {
    //     MemberABHelper.shared.subscriptionVariant == .B
    // }

    // 原端内付费页 AB 分流条件；当前由固定旧版付费页替代，暂保留供后续恢复。
    // private var shouldUsePaymentVariantB: Bool {
    //     MemberABHelper.shared.paymentVariant == .B
    // }
    
    private func showPrepayDiscountIfNeeded() {
        guard !viewModel.showFromType.isLaunch,
              !hasShownPrepayDiscount,
              !MemberManager.shared.isMember,
              viewModel.pageConfigModel?.showRetention != false else { return }
        hasShownPrepayDiscount = true
        let discountView = MemberPrepayDiscountAlertView(viewModel: viewModel)
        discountView.show(superView: view)
    }
    
    private func addCustomObservers(){
        NotificationCenter.default.addObserver(forName: .memberClose, object: nil, queue: .main) { [weak self] _ in
            self?.dismiss(animated: true)
        }

        NotificationCenter.default.addObserver(forName: .showRenten, object: nil, queue: .main) { [weak self] _ in
            guard let self = self else { return }
            
            if self.viewModel.showFromType.isLaunch {
                self.showLaunchStayPage()
            } else {
                let tViewModel = self.makeDiscountViewModel()
                self.tempViewModel = tViewModel
                let retentView = MemberRetenAlertView(viewModel: tViewModel)
                retentView.show(superView: self.view)
            }
        }
    }

    /// 关闭订阅页后，将 window root 替换为挽留页
    private func showLaunchStayPage() {
        let stayVM = makeStayViewModel()
        tempViewModel = stayVM

        let stayVc = MemberStayAlertViewController(viewModel: stayVM)
        stayVc.onClaimTapped = {
            MemberAnalytics.trackSubscriptionStayClaim()
            MemberManager.shared.trackSubscriptionStayPayment = true
            let payment = stayVM.resolvePaymentProduct(commodityId: "", productId: "")
            stayVM.memberStart(
                comdtyId: payment.commodityId,
                productId: payment.productId
            )
        }
        stayVc.onCloseTapped = {
            MemberAnalytics.trackSubscriptionStayClose()
            MemberManager.shared.postNotificationMemberClose()
        }

        let navVc = BaseNavigationController(rootViewController: stayVc)
        navVc.modalPresentationStyle = .overFullScreen

        guard let window = view.window else { return }
        // 先移除订阅页，再通过 modal present 保留系统默认的底部滑入动画
        let hostVc = UIViewController()
        hostVc.view.backgroundColor = .clear
        window.rootViewController = hostVc
        window.makeKeyAndVisible()
        hostVc.present(navVc, animated: true)
    }
}
