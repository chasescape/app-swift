//
//  SettingViewController.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/7.
//

import UIKit
import SnapKit
import SafariServices

class SettingViewController: UIViewController {
    
    private var isVip: Bool {
        MemberManager.shared.isMember
    }
    
    var settingItems: [SettingModel]{
        if SDKCore.shared.reviewStatus(){
            [
                SettingModel(iconName: "setting_privacy",
                             iconLabel: /*隐私协议*/"O9LZmT6R0Tjea7ACoN2T8A==".dm_decrypt(),
                             right: .arrow,
                             type: .privacy),
                SettingModel(iconName: "setting_user_agreement",
                             iconLabel: /*用户协议*/"/T/keBxD7/ZYM0i2/ceH4w==".dm_decrypt(),
                             right: .arrow,
                             type: .user),
                SettingModel(iconName: "setting_refund",
                             iconLabel: "退款指引",
                             right: .arrow,
                             type: .refund),
                SettingModel(iconName: "setting_current_version",
                             iconLabel: /*当前版本*/"3Lo8ZX9dGDX43yUYj11XCA==".dm_decrypt(),
                             right: .version("V\(BaseConfig.appVersion)"),
                             type: .version)
            ]
        }else{
            [
                SettingModel(iconName: "setting_feedback",
                             iconLabel: /*意见反馈*/"yM2F+5/dnm7Vu7390IJrxQ==".dm_decrypt(),
                             right: .arrow,
                             type: .service),
                SettingModel(iconName: "setting_privacy",
                             iconLabel: /*隐私协议*/"O9LZmT6R0Tjea7ACoN2T8A==".dm_decrypt(),
                             right: .arrow,
                             type: .privacy),
                SettingModel(iconName: "setting_user_agreement",
                             iconLabel: /*用户协议*/"/T/keBxD7/ZYM0i2/ceH4w==".dm_decrypt(),
                             right: .arrow,
                             type: .user),
                SettingModel(iconName: "setting_refund",
                             iconLabel: "退款指引",
                             right: .arrow,
                             type: .refund),
                SettingModel(iconName: "setting_current_version",
                             iconLabel: /*当前版本*/"3Lo8ZX9dGDX43yUYj11XCA==".dm_decrypt(),
                             right: .version("V\(BaseConfig.appVersion)"),
                             type: .version)
            ]
        }
    }

    private var settingListHeight: CGFloat {
        CGFloat(settingItems.count) * 56
    }
    
    private lazy var bgImage: UIImageView = {
        let bg = UIImageView()
        bg.image = UIImage(named: "setting_bg")
        return bg
    }()
    
    private lazy var gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor(red: 0.958, green: 0.982, blue: 1, alpha: 1).cgColor,
            UIColor(red: 0.957, green: 0.981, blue: 1, alpha: 0.8).cgColor,
            UIColor(red: 0.957, green: 0.98, blue: 1, alpha: 0).cgColor
        ]
        layer.startPoint = CGPoint(x: 0.5, y: 0)
        layer.endPoint = CGPoint(x: 0.5, y: 1)
        return layer
    }()
    
    private lazy var gradientHeadView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.layer.insertSublayer(gradientLayer, at: 0)
        return view
    }()
    
    private lazy var backButton: UIButton = {
        let back = UIButton()
        back.setImage(.settingBack, for: .normal)
        back.addTarget(self, action: #selector(onBackButtonTapped), for: .touchUpInside)
        return back
    }()
    
    private lazy var titleLabel: UILabel = {
        let title = UILabel()
        title.text = "个人中心"
        title.textColor = UIColor(red: 0.122, green: 0.122, blue: 0.122, alpha: 1)
        title.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        title.isUserInteractionEnabled = true
        let tapGes = UITapGestureRecognizer(target: self, action: #selector(debugTap))
        title.addGestureRecognizer(tapGes)
        return title
    }()
    
    private lazy var vipView = VIPView()
    private lazy var noVipView = NoVIPView()
    private var count = 0
    
    private lazy var settingItemsCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: UIScreen.main.bounds.width, height: 56)
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .white
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(SettingItemCollectionViewCell.self, forCellWithReuseIdentifier: "SettingCell")
        
        return collectionView
    }()
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupVipView()
        setupTap()
        setupNotifications()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = gradientHeadView.bounds
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshVipUI()
    }
    
    private func setupUI() {
        view.backgroundColor = .white
        view.addSubview(bgImage)
        view.addSubview(backButton)
        view.addSubview(titleLabel)
        view.addSubview(vipView)
        view.addSubview(noVipView)
        view.addSubview(settingItemsCollectionView)
        
        bgImage.snp.makeConstraints{ make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(200)
        }
        
        backButton.snp.makeConstraints{ make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(10)
            make.leading.equalToSuperview().offset(16)
            make.size.equalTo(24)
        }
        
        titleLabel.snp.makeConstraints{ make in
            make.centerX.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(9)
        }
        
        vipView.snp.makeConstraints{ make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(56)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(90)
        }
        
        noVipView.snp.makeConstraints{ make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(56)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(162)
        }
        
        settingItemsCollectionView.snp.makeConstraints{ make in
            make.top.equalTo(self.isVip ? vipView.snp.bottom : noVipView.snp.bottom).offset(20)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(settingListHeight)
        }
    }
    
    private func setupVipView() {
        vipView.isHidden = !self.isVip
        noVipView.isHidden = self.isVip
    }
    
    private func setupTap() {
        noVipView.didSettingSub = {
            MemberManager.shared.internalPresentMemberPage(from: self, showFromType: .setting)
        }
    }
    
    private func setupNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleMemberStatusChange), name: .memberStatusChange, object: nil)
    }
    
    @objc private func handleMemberStatusChange() {
        DispatchQueue.main.async {
            self.refreshVipUI()
        }
    }
    
    private func refreshVipUI() {
        vipView.isHidden = !isVip
        noVipView.isHidden = isVip
        
        // 2. 重新布局 collectionView
        settingItemsCollectionView.snp.remakeConstraints { make in
            make.top.equalTo(isVip ? vipView.snp.bottom : noVipView.snp.bottom).offset(20)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(settingListHeight)
        }
        
        // 3. 刷新设置项
        settingItemsCollectionView.reloadData()
    }
    
    private func openWebPage(urlStr: String) {
        guard let url = URL(string: urlStr) else {
            print("无效url")
            return
        }
        
        //初始化Safari控制器
        let webVC = BaseWebViewController()
        webVC.urlString = urlStr
        //可以通过这个属性改变进度条颜色和按钮颜色,来匹配你的App主题颜色
        //webVC.title = ""
        
        //弹出页面
        self.navigationController?.pushViewController(webVC, animated: true)
    }

    private func openRefundGuidePage() {
        let webVC = BaseWebViewController()
        webVC.htmlFileName = "refund_guide"
        webVC.pageTitle = "退款指引"
        navigationController?.pushViewController(webVC, animated: true)
    }
    
    @objc private func onBackButtonTapped() {
        self.navigationController?.popViewController(animated: true)
    }
    
    @objc private func debugTap(){
        self.count += 1
        if Debug.isDebug {
            self.count = 16
        }
        if self.count > 15{
            let vc = DebugSettingsViewController()
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

extension SettingViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return settingItems.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SettingCell", for: indexPath) as! SettingItemCollectionViewCell
        
        let model = settingItems[indexPath.item]
        
        cell.configure(with: model)
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let model = settingItems[indexPath.item]
        
        switch model.type {
        case .service:
            let urlString = SDKCore.shared.feedbackURLString()
            openWebPage(urlStr: urlString)
        case .privacy:
            openWebPage(urlStr: BaseConfig.userPrivacyURLStr)
        case .user:
            openWebPage(urlStr: BaseConfig.userProtocolURLStr)
        case .refund:
            openRefundGuidePage()
        case .version:
            break
        }
    }
    
}

