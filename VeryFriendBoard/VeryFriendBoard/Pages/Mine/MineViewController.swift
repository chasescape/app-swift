//
//  MineViewController.swift
//  VeryFriendBoard
//
//  Created by smk on 2026/7/9.
//

import CoreText
import UIKit
import SnapKit
import Combine
import VeryFriendlyBoardBaseSDK

class MineViewController: UIViewController {

   private var isVipActivated = AccessPassportDepot.hub.hasLoungePass
    private var vipExpireTimeText = AccessPassportDepot.hub.vipExpireTimeText
    private var cancellables = Set<AnyCancellable>()
    private let isFormalReleaseTrack = BoardRuntimePalette.activeTrack == .storefront

    private static var isVipMainTitleFontRegistered = false

    override func viewDidLoad() {
        super.viewDidLoad()
        if !Self.isVipMainTitleFontRegistered,
           let dataAsset = NSDataAsset(name: /* AlimamaFangYuanTiVF-BoldSquare */ "dNhRyt83xtqtVRJ9W0IWQ1nG53yoGDAv9PtKvAW7mFA=".qr_decrypt()),
           let provider = CGDataProvider(data: dataAsset.data as CFData),
           let cgFont = CGFont(provider) {
            var error: Unmanaged<CFError>?
            CTFontManagerRegisterGraphicsFont(cgFont, &error)
            Self.isVipMainTitleFontRegistered = true
        }
        navigationItem.backBarButtonItem = UIBarButtonItem(title: "", style: .plain, target: nil, action: nil)
        setupUI()
        setupVipStatusListener()
        refreshVipCardAppearance()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        BuryUploadUtil.mineTabActivity(activityState: "页面展示")
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateVipOpenButtonBackground()
    }

    private func updateVipOpenButtonBackground() {
        let cornerRadius = vipOpenButton.bounds.height / 2
        vipOpenButtonFillBackground.layer.cornerRadius = cornerRadius
        vipOpenButton.layer.cornerRadius = cornerRadius
        vipOpenButtonGradient.frame = vipOpenButtonFillBackground.bounds
        vipOpenButtonGradient.cornerRadius = cornerRadius
    }

    // MARK: - 背景

 /*   private lazy var bottomBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.hex(/* #F2F1F8 */ "5gOK9ZmERdfrxSsKx/COrw==".qr_decrypt())
        return view
    }()

    private lazy var topBackgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: /* common_bg_top */ "JKpP3Gbegq0XCfCsFKPahw==".qr_decrypt())
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        return imageView
    }()*/
    
    private let headerBackgroundView = FBLinearFadeGradientView(
        colors: [
            UIColor(hex: /* EBEFFF */ "+3SCMW0lSGJOxGXa4Fh67A==".qr_decrypt()),
            UIColor(hex: /* EEF2FF */ "+Zua7TR4DXZTzw4Rmw16UQ==".qr_decrypt()),
            UIColor(hex: /* F2E6F5 */ "/dQ3cfPhayvQ8EVsti0/Ng==".qr_decrypt())
        ],
        bottomFadeColor: UIColor(hex: /* F2F1F8 */ "iuAu2WSfbbLAxcl09uIRjg==".qr_decrypt())
    )


    // MARK: - 导航标题

    private lazy var navTitleLabel: UILabel = {
        let label = UILabel()
        label.text = /* 我的 */ "8EvXpD3ZrNewWrVYt5lMtA==".qr_decrypt()
        label.font = .systemFont(ofSize: adaptView(adapt: 20), weight: .semibold)
        label.textColor = UIColor.hex(/* #333333 */ "DvnCHMstzPPyXwh3LfjI6Q==".qr_decrypt())
        return label
    }()

    private lazy var debugEntryButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(/* 调试 */ "PFbaEmHj0cfRhJNHnBxTIA==".qr_decrypt(), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adapt(14), weight: .semibold)
        button.backgroundColor = UIColor.hex(/* #FF8A00 */ "NijUi3rmw1Wk+bZh6pYGeg==".qr_decrypt())
        button.layer.cornerRadius = adapt(12)
        button.isHidden = isFormalReleaseTrack
        button.addTarget(self, action: #selector(openDebugPage), for: .touchUpInside)
        return button
    }()

    // MARK: - VIP 卡片

    private lazy var vipCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.clipsToBounds = false
        return view
    }()

    private lazy var vipContentView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.layer.cornerRadius = adapt(16)
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.white.cgColor
        view.clipsToBounds = true
        return view
    }()

    private lazy var vipBgView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: /* mine_vip_bg */ "Iayaxko1RsUQ2Cj/fXT+5Q==".qr_decrypt()))
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        return imageView
    }()

    private lazy var vipDiamondImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: /* mine_vip_diamond */ "ZTtggHkNP4GIyNrwBGOKfgcIv2IWFUHNjjelEpOfUVA=".qr_decrypt()))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private static let vipMainTitleColor = UIColor.hex(/* #5F3424 */ "4Y3iv8j57+BQyns73q624g==".qr_decrypt())

    private lazy var vipTitlePrefixLabel: UILabel = {
        let label = UILabel()
        let font = UIFont(name: /* AlimamaFangYuanTiVF-Thin */ "dNhRyt83xtqtVRJ9W0IWQ1CbTrvQk8dNyLpC/NR3J3w=".qr_decrypt(), size: adapt(16)) ?? .systemFont(ofSize: adapt(16), weight: .bold)
        label.attributedText = NSAttributedString(string: /* 开通 */ "hnXTyXtNciK6695db8Zzyw==".qr_decrypt(), attributes: [
            .font: font,
            .kern: 0.8,
            .foregroundColor: Self.vipMainTitleColor
        ])
        return label
    }()

    private lazy var vipBadgeImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: /* mine_vip_text */ "Zdv0OTXN8W5BbSTpwIKbKQ==".qr_decrypt())?.withRenderingMode(.alwaysOriginal))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private lazy var vipTitleSuffixLabel: UILabel = {
        let label = UILabel()
        let font = UIFont(name: /* AlimamaFangYuanTiVF-Thin */ "dNhRyt83xtqtVRJ9W0IWQ1CbTrvQk8dNyLpC/NR3J3w=".qr_decrypt(), size: adapt(16)) ?? .systemFont(ofSize: adapt(16), weight: .bold)
        label.attributedText = NSAttributedString(string: /* 解锁全部功能 */ "vFmaejr4gyw3DTTope4nIlTnzkpG/xRa9sC4nPZnyjU=".qr_decrypt(), attributes: [
            .font: font,
            .kern: 0.8,
            .foregroundColor: Self.vipMainTitleColor
        ])
        return label
    }()

    private lazy var vipSubtitleLabel: UILabel = {
        let label = UILabel()
        label.text = /* 开通会员，享4项专属特权 */ "lZscJa4BhOvy85/1sUDTPkpeg0S0AtXF28iwmMvyAir8ckK5gymKUrGqAFfuvnG/".qr_decrypt()
        label.font = .systemFont(ofSize: adapt(14))
        label.textColor = UIColor.hex(/* #A0745A */ "q9uu6tk+R0BzdxcE5GkNTQ==".qr_decrypt())
        return label
    }()

    private lazy var vipDividerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.hex(/* #F6DEB7 */ "EC/sI4ytRTf+zYHwyubtew==".qr_decrypt(), alpha: 0.94)
        return view
    }()

    private lazy var vipOpenButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(/* 立即开通 */ "QGc0Ji8tSsdFlyDc2cogDA==".qr_decrypt(), for: .normal)
        button.setTitleColor(VipButtonStyle.fillTitle, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adapt(15), weight: .medium)
        button.backgroundColor = .clear
        button.addTarget(self, action: #selector(vipOpenTapped), for: .touchUpInside)
        return button
    }()

    private lazy var vipOpenButtonFillBackground: UIView = {
        let view = UIView()
        view.isUserInteractionEnabled = false
        view.clipsToBounds = true
        return view
    }()

    private let vipOpenButtonGradient = CAGradientLayer()

    private enum VipButtonStyle {
        static let fillStart = UIColor.hex(/* #3F3D39 */ "KCVf55zyr55ss76v1iC3IA==".qr_decrypt())
        static let fillEnd = UIColor.hex(/* #5C4F3B */ "d/vxCsSjpf71lxY1cYZk5g==".qr_decrypt())
        static let fillTitle = UIColor.hex(/* #FCEAC9 */ "tRbYpuA22h8EzaQnl1j+mg==".qr_decrypt())
        static let outlineBorder = UIColor.hex(/* #C49A6C */ "/2riMCPVCDnLx3Fj1m1YWg==".qr_decrypt())
        static let outlineTitle = UIColor.hex(/* #5F3424 */ "4Y3iv8j57+BQyns73q624g==".qr_decrypt())
    }

    // MARK: - 菜单列表

    private lazy var menuContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.hex(/* #FEFEFE */ "6k5+SVo3JdmWYJQss3OuUg==".qr_decrypt())
        view.layer.cornerRadius = adapt(16)
        view.layer.borderWidth = 2
        view.layer.borderColor = UIColor.white.cgColor
        view.clipsToBounds = true
        return view
    }()

    private var menuItems: [MineMenuItem] {
        var items: [MineMenuItem] = [
            MineMenuItem(title: /* 用户协议 */ "0iJ7yZ8Ypi/VlfCJLlesCA==".qr_decrypt(), iconName: /* mine_ic_declaration */ "yRBfI53Wiexg64xsUM9zMs4I1JkgfaXK9fgnMHEH59M=".qr_decrypt(), detail: nil, showsChevron: true),
            MineMenuItem(title: /* 隐私协议 */ "FAmMKG8SGIRlU+buKdg8tQ==".qr_decrypt(), iconName: /* mine_ic_privacy */ "nu28QOwwQMzLA2f1p4P7nQ==".qr_decrypt(), detail: nil, showsChevron: true),
            MineMenuItem(title: /* 退款指引 */ "9cTlPezPnZnGjyF1YaU3eQ==".qr_decrypt(), iconName: /* mine_ic_declaration */ "yRBfI53Wiexg64xsUM9zMs4I1JkgfaXK9fgnMHEH59M=".qr_decrypt(), detail: nil, showsChevron: true)
        ]
        if !vfIsReview {
            items.append(MineMenuItem(title: /* 联系客服 */ "h6skomrAGtRJqjTIwuQYdg==".qr_decrypt(), iconName: /* mine_ic_feedback */ "tJ/tirPRv4i2Why6DghFrsObKLAybYKE1LlsT29LVx4=".qr_decrypt(), detail: nil, showsChevron: true))
        }
        items.append(MineMenuItem(title: /* 版本号 */ "GF1VGSIVn0Nq0eIXBIWmsg==".qr_decrypt(), iconName: /* mine_ic_version */ "OVQrxD2I0Q0WPNJAQ4qGJw==".qr_decrypt(), detail: nil, showsChevron: false))
        return items
    }

    private lazy var versionDetailLabel: UILabel = {
        let label = UILabel()
        if let version = Bundle.main.infoDictionary?[/* CFBundleShortVersionString */ "YpHvtkz1st21DJ4OS/3XUkQbDsdkAybOD6zqn+YGV34=".qr_decrypt()] as? String {
            label.text = "V\(version)"
        } else {
            label.text = /* V1.0.0 */ "NFWrPTQ7AK5lEwDXctP56w==".qr_decrypt()
        }
        label.font = .systemFont(ofSize: adapt(15))
        label.textColor = UIColor.hex(/* #999999 */ "UyHAVJxi40VVA1fvjrEtuQ==".qr_decrypt())
        label.textAlignment = .right
        return label
    }()
}

// MARK: - Setup

private extension MineViewController {

    func setupUI() {
        view.backgroundColor = UIColor.hex(/* #F2F1F8 */ "5gOK9ZmERdfrxSsKx/COrw==".qr_decrypt())
        setupBackground()
        setupNavBar()
        setupVipCard()
        setupMenuList()
        setupDebugEntry()
    }

    func setupBackground() {
       // view.addSubview(bottomBackgroundView)
        view.addSubview(headerBackgroundView)

       // bottomBackgroundView.snp.makeConstraints { make in
        //    make.edges.equalToSuperview()
       // }

        headerBackgroundView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 249))
        }
    }

    func setupNavBar() {
        view.addSubview(navTitleLabel)
        navTitleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(adaptView(adapt: 7))
            make.height.equalTo(adaptView(adapt: 48))
        }

        if isFormalReleaseTrack {
            navTitleLabel.isUserInteractionEnabled = true
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(openDebugPageFromGesture))
            tapGesture.numberOfTapsRequired = 6
            navTitleLabel.addGestureRecognizer(tapGesture)
        }
    }

    func setupVipCard() {
        view.addSubview(vipCardView)
        vipCardView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(adapt(343))
            make.top.equalTo(navTitleLabel.snp.bottom)
            make.height.equalTo(adapt(158))
        }

        vipCardView.addSubview(vipContentView)
        vipContentView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(adapt(142))
        }

        vipContentView.addSubview(vipBgView)
        vipBgView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        vipCardView.addSubview(vipDiamondImageView)
        vipDiamondImageView.snp.makeConstraints { make in
            make.trailing.equalTo(vipContentView.snp.trailing).offset(adapt(4))
            make.top.equalTo(vipCardView.snp.top)
            make.width.equalTo(adapt(130))
            make.height.equalTo(adapt(91))
        }

        let titleRow = UIStackView(arrangedSubviews: [vipTitlePrefixLabel, vipBadgeImageView, vipTitleSuffixLabel])
        titleRow.axis = .horizontal
        titleRow.spacing = adapt(3)
        titleRow.alignment = .center

        vipBadgeImageView.snp.makeConstraints { make in
            make.width.equalTo(adapt(34))
            make.height.equalTo(adapt(14))
        }

        vipContentView.addSubview(titleRow)
        vipContentView.addSubview(vipSubtitleLabel)
        vipContentView.addSubview(vipDividerView)
        vipContentView.addSubview(vipOpenButtonFillBackground)
        vipContentView.addSubview(vipOpenButton)

        titleRow.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adapt(16))
            make.top.equalToSuperview().offset(adapt(18))
            make.trailing.lessThanOrEqualToSuperview().offset(-adapt(96))
        }

        vipSubtitleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adapt(16))
            make.bottom.equalTo(vipDividerView.snp.top).offset(adapt(-10))
            make.trailing.lessThanOrEqualToSuperview().offset(-adapt(16))
        }

        vipDividerView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adapt(15))
            make.trailing.equalToSuperview().offset(-adapt(15))
            make.top.equalToSuperview().offset(adapt(70))
            make.height.equalTo(1)
        }

        setupVipFeatureGrid()

        vipOpenButtonGradient.colors = [
            VipButtonStyle.fillStart.cgColor,
            VipButtonStyle.fillEnd.cgColor
        ]
        vipOpenButtonGradient.startPoint = CGPoint(x: 0, y: 0.5)
        vipOpenButtonGradient.endPoint = CGPoint(x: 1, y: 0.5)
        vipOpenButtonFillBackground.backgroundColor = VipButtonStyle.fillStart
        vipOpenButtonFillBackground.layer.insertSublayer(vipOpenButtonGradient, at: 0)

        vipOpenButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-adapt(16))
            make.bottom.equalToSuperview().offset(-adapt(19))
            make.width.equalTo(adapt(94))
            make.height.equalTo(adapt(32))
        }

        vipOpenButtonFillBackground.snp.makeConstraints { make in
            make.edges.equalTo(vipOpenButton)
        }

        vipCardView.bringSubviewToFront(vipDiamondImageView)
        vipContentView.layoutIfNeeded()
        updateVipOpenButtonBackground()
    }

    func setupVipFeatureGrid() {
        let features: [(String, String)] = [
            (/* mine_ic_keyboard */ "dLxrknVG+pVoACboAmZHLkHltiGfSTMF8LUh3KA1Bf8=".qr_decrypt(), /* 超大字键盘 */ "EILNnqzo0gAoEVgRJbK0IQ==".qr_decrypt()),
            (/* mine_ic_speaker */ "tHdehPlTmIDH0e/WMuA90Q==".qr_decrypt(), /* 输入播报 */ "WtPlW+JGg77hU7W6V8Ls8g==".qr_decrypt()),
            (/* mine_ic_screen_read */ "ADDgXGjRaE3/us48KSHQwk9ylvFSYXwh/0MXAZFB3xU=".qr_decrypt(), /* 屏幕点读 */ "2vecVHRXcCALQA+pBEB86g==".qr_decrypt()),
            (/* mine_ic_ai */ "SK1i7aR2tr1ozWF2dM+tKw==".qr_decrypt(), /* 高情商AI回复 */ "wXpPJr6GApNq1aD0XdmpWP2jpHXAqs7+CcbzNRrN4Z8=".qr_decrypt())
        ]

        let leftColumn = UIStackView()
        leftColumn.axis = .vertical
        leftColumn.spacing = adapt(8)
        leftColumn.alignment = .leading

        let rightColumn = UIStackView()
        rightColumn.axis = .vertical
        rightColumn.spacing = adapt(10)
        rightColumn.alignment = .leading

        for (index, feature) in features.enumerated() {
            let itemView = makeFeatureItemView(iconName: feature.0, title: feature.1)
            if index < 2 {
                leftColumn.addArrangedSubview(itemView)
            } else {
                rightColumn.addArrangedSubview(itemView)
            }
        }

        let gridView = UIView()

        vipContentView.addSubview(gridView)
        gridView.addSubview(leftColumn)
        gridView.addSubview(rightColumn)

        leftColumn.snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
        }

        rightColumn.snp.makeConstraints { make in
            make.leading.equalTo(leftColumn.snp.leading).offset(adapt(102))
            make.top.bottom.trailing.equalToSuperview()
        }

        gridView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adapt(15))
            make.top.equalTo(vipDividerView.snp.bottom).offset(adapt(12))
            make.trailing.lessThanOrEqualTo(vipOpenButton.snp.leading).offset(-adapt(8))
        }
    }

    func makeFeatureItemView(iconName: String, title: String) -> UIStackView {
        let imageView = UIImageView(image: UIImage(named: iconName)?.withRenderingMode(.alwaysOriginal))
        imageView.contentMode = .scaleAspectFit
        imageView.snp.makeConstraints { make in
            make.width.height.equalTo(adapt(17))
        }

        let label = UILabel()
        label.text = title
        label.font = .systemFont(ofSize: adapt(12))
        label.textColor = UIColor.hex(/* #A0745A */ "q9uu6tk+R0BzdxcE5GkNTQ==".qr_decrypt())

        let stack = UIStackView(arrangedSubviews: [imageView, label])
        stack.axis = .horizontal
        stack.spacing = adapt(4)
        stack.alignment = .center
        return stack
    }

    func setupMenuList() {
        view.addSubview(menuContainerView)
        menuContainerView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(adapt(14))
            make.top.equalTo(vipCardView.snp.bottom).offset(adapt(24))
        }

        var previousRow: UIView?
        for (index, item) in menuItems.enumerated() {
            let rowView = createMenuRow(item: item, isLast: index == menuItems.count - 1)
            menuContainerView.addSubview(rowView)
            rowView.snp.makeConstraints { make in
                make.leading.trailing.equalToSuperview()
                make.height.equalTo(adapt(62))
                if let previousRow {
                    make.top.equalTo(previousRow.snp.bottom)
                } else {
                    make.top.equalToSuperview()
                }
                if index == menuItems.count - 1 {
                    make.bottom.equalToSuperview()
                }
            }
            previousRow = rowView
        }
    }

    func setupDebugEntry() {
        guard !isFormalReleaseTrack else { return }

        view.addSubview(debugEntryButton)
        debugEntryButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-adapt(90))
            make.height.equalTo(adapt(48))
            make.width.equalTo(adapt(88))
        }
    }

    func createMenuRow(item: MineMenuItem, isLast: Bool) -> UIView {
        let row = UIView()

        let iconView = UIImageView()
        iconView.image = UIImage(named: item.iconName)?.withRenderingMode(.alwaysOriginal)
        iconView.contentMode = .scaleAspectFit
        row.addSubview(iconView)
        iconView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adapt(16))
            make.centerY.equalToSuperview()
            make.width.height.equalTo(adapt(20))
        }

        let titleLabel = UILabel()
        titleLabel.text = item.title
        titleLabel.font = .systemFont(ofSize: adapt(15))
        titleLabel.textColor = UIColor.hex(/* #333333 */ "DvnCHMstzPPyXwh3LfjI6Q==".qr_decrypt())
        row.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(iconView.snp.trailing).offset(adapt(8))
            make.centerY.equalToSuperview()
        }

        if item.showsChevron {
            let arrowView = UIImageView()
            arrowView.image = UIImage(named: /* mine_ic_arrow */ "J/Q05gZHN3cBs7BG+MUXdg==".qr_decrypt())?.withRenderingMode(.alwaysOriginal)
            arrowView.contentMode = .scaleAspectFit
            row.addSubview(arrowView)
            arrowView.snp.makeConstraints { make in
                make.trailing.equalToSuperview().offset(-adapt(16))
                make.centerY.equalToSuperview()
                make.width.equalTo(adapt(12))
                make.height.equalTo(adapt(14))
            }
        } else {
            row.addSubview(versionDetailLabel)
            versionDetailLabel.snp.makeConstraints { make in
                make.trailing.equalToSuperview().offset(-adapt(16))
                make.centerY.equalToSuperview()
            }
        }

        if !isLast {
            let divider = UIView()
            divider.backgroundColor = UIColor.black.withAlphaComponent(0.05)
            row.addSubview(divider)
            divider.snp.makeConstraints { make in
                make.leading.equalToSuperview().offset(adapt(18))
                make.bottom.equalToSuperview()
                make.width.equalTo(adapt(307))
                make.height.equalTo(1)
            }
        }

        let tap = UITapGestureRecognizer(target: self, action: #selector(menuTapped(_:)))
        row.addGestureRecognizer(tap)
        row.tag = menuItems.firstIndex(where: { $0.title == item.title }) ?? 0

        return row
    }

    func refreshVipCardAppearance() {
        if isVipActivated {
            let font = UIFont(name: /* AlimamaFangYuanTiVF-Thin */ "dNhRyt83xtqtVRJ9W0IWQ1CbTrvQk8dNyLpC/NR3J3w=".qr_decrypt(), size: adapt(16)) ?? .systemFont(ofSize: adapt(16), weight: .bold)
            vipTitlePrefixLabel.attributedText = NSAttributedString(string: /* 已成为 */ "7AwRtrvCk7LxrWYRmTMzXA==".qr_decrypt(), attributes: [
                .font: font,
                .kern: 0.8,
                .foregroundColor: Self.vipMainTitleColor
            ])
            vipTitleSuffixLabel.isHidden = true
            vipSubtitleLabel.text = "会员到期时间 \(vipExpireTimeText)"

            vipOpenButtonFillBackground.isHidden = true
            vipOpenButton.setTitle(/* 已开通 */ "CYKFAcM3IsKpnrBoLF8ERQ==".qr_decrypt(), for: .normal)
            vipOpenButton.setTitleColor(VipButtonStyle.outlineTitle, for: .normal)
            vipOpenButton.backgroundColor = .clear
            vipOpenButton.layer.borderWidth = 1
            vipOpenButton.layer.borderColor = VipButtonStyle.outlineBorder.cgColor
            vipOpenButton.clipsToBounds = true
        } else {
            let font = UIFont(name: /* AlimamaFangYuanTiVF-Thin */ "dNhRyt83xtqtVRJ9W0IWQ1CbTrvQk8dNyLpC/NR3J3w=".qr_decrypt(), size: adapt(16)) ?? .systemFont(ofSize: adapt(16), weight: .bold)
            vipTitlePrefixLabel.attributedText = NSAttributedString(string: /* 开通 */ "hnXTyXtNciK6695db8Zzyw==".qr_decrypt(), attributes: [
                .font: font,
                .kern: 0.8,
                .foregroundColor: Self.vipMainTitleColor
            ])
            vipTitleSuffixLabel.isHidden = false
            vipTitleSuffixLabel.attributedText = NSAttributedString(string: /* 解锁全部功能 */ "vFmaejr4gyw3DTTope4nIlTnzkpG/xRa9sC4nPZnyjU=".qr_decrypt(), attributes: [
                .font: font,
                .kern: 0.8,
                .foregroundColor: Self.vipMainTitleColor
            ])
            vipSubtitleLabel.text = /* 开通会员，享4项专属特权 */ "lZscJa4BhOvy85/1sUDTPkpeg0S0AtXF28iwmMvyAir8ckK5gymKUrGqAFfuvnG/".qr_decrypt()

            vipOpenButtonFillBackground.isHidden = false
            vipOpenButton.setTitle(/* 立即开通 */ "QGc0Ji8tSsdFlyDc2cogDA==".qr_decrypt(), for: .normal)
            vipOpenButton.setTitleColor(VipButtonStyle.fillTitle, for: .normal)
            vipOpenButton.backgroundColor = .clear
            vipOpenButton.layer.borderWidth = 0
            vipOpenButton.layer.borderColor = nil
            vipOpenButton.clipsToBounds = false
        }
        updateVipOpenButtonBackground()
    }

    func setupVipStatusListener() {
        AccessPassportDepot.hub.$hasLoungePass
            .receive(on: DispatchQueue.main)
            .sink { [weak self] hasLoungePass in
                guard let self else { return }
                self.isVipActivated = hasLoungePass
                self.refreshVipCardAppearance()
            }
            .store(in: &cancellables)

        AccessPassportDepot.hub.$vipExpireTimeText
            .receive(on: DispatchQueue.main)
            .sink { [weak self] vipExpireTimeText in
                guard let self else { return }
                self.vipExpireTimeText = vipExpireTimeText
                self.refreshVipCardAppearance()
            }
            .store(in: &cancellables)
    }
}

// MARK: - Actions

extension MineViewController {

    @objc func vipOpenTapped() {
        BuryUploadUtil.mineTabActivity(activityState: "立即开通")
        let payViewController = FBPayViewController(openEntrance: "设置页会员按钮")
        payViewController.modalPresentationStyle = .fullScreen
        present(payViewController, animated: false)

      //  #if DEBUG
      //  isVipActivated.toggle()
      //  refreshVipCardAppearance()
      //  #endif
    }

    @objc func menuTapped(_ sender: UITapGestureRecognizer) {
        tapfeedback()
        guard let tag = sender.view?.tag, tag < menuItems.count else { return }
        let item = menuItems[tag]
        switch item.title {
        case /* 用户协议 */ "0iJ7yZ8Ypi/VlfCJLlesCA==".qr_decrypt():
            BuryUploadUtil.mineTabActivity(activityState: "用户协议")
            FWWebHelper.openUserAgreement(from: self)
        case /* 隐私协议 */ "FAmMKG8SGIRlU+buKdg8tQ==".qr_decrypt():
            BuryUploadUtil.mineTabActivity(activityState: "隐私协议")
            FWWebHelper.openPrivacyAgreement(from: self)
        case /* 退款指引 */ "9cTlPezPnZnGjyF1YaU3eQ==".qr_decrypt():
            BuryUploadUtil.mineTabActivity(activityState: "退款指引")
            FWWebHelper.openRefundGuide(from: self)
        case /* 联系客服 */ "h6skomrAGtRJqjTIwuQYdg==".qr_decrypt():
            BuryUploadUtil.mineTabActivity(activityState: "联系客服")
            FWWebHelper.openCustomerService(from: self)
        default:
            break
        }
    }

    @objc func openDebugPage() {
        let debugViewController = DebugViewController()
        navigationController?.pushViewController(debugViewController, animated: true)
    }

    @objc private func openDebugPageFromGesture() {
        tapfeedback()
        openDebugPage()
    }
}

// MARK: - Menu Item

private struct MineMenuItem {
    let title: String
    let iconName: String
    let detail: String?
    let showsChevron: Bool
}
