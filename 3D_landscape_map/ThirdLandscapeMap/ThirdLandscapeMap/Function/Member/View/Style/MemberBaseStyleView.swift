//
//  MemberBaseStyleView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/9/26.
//

import UIKit
import SnapKit
import Kingfisher

class MemberBaseStyleView: UIView {
    
    private(set) lazy var contentView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        return view
    }()
    
    private(set) lazy var videoView: VideoView = {
        let view = VideoView()
        return view
    }()
    
    private(set) lazy var bgImageView: UIImageView = {
        let view = UIImageView()
        view.contentMode = .scaleAspectFill
        return view
    }()
    
    private(set) lazy var bottomMaskImageView: UIImageView = {
        let view = UIImageView()
        return view
    }()

    private(set) lazy var closeButton: UIButton = {
        var configuration = UIButton.Configuration.plain()
        configuration.imagePadding = 8
        let button = UIButton(configuration: configuration)
        button.setImage(.memClose, for: .normal)
        button.addTarget(self, action: #selector(closeAction), for: .touchUpInside)
        return button
    }()

    private(set) lazy var retoreButton: UIButton = {
        let button = UIButton()
        button.setTitle("恢复购买", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        button.backgroundColor = .black.withAlphaComponent(0.4)
        button.layer.cornerRadius = 17
        button.addTarget(self, action: #selector(restoreAction), for: .touchUpInside)
        return button
    }()
    
    private(set) lazy var membenButton: MemberContinueButton = {
        let button = MemberContinueButton()
        button.isBreathingAnimationEnabled = true
        button.isShineAnimationEnabled = true
        button.onTapped = { [weak self] in
            guard let self = self else { return }
            self.menberButtonAction()
        }
        return button
    }()
    
    private(set) lazy var protocolCheckboxView: MemberAgreementCheckboxView = {
        let view = MemberAgreementCheckboxView()
        view.onServiceAgreementTapped = { [weak self] in
            self?.toMemberService()
        }
        
        view.onAutoRenewalAgreementTapped = { [weak self] in
            self?.toMemberAutoProtocol()
        }
        
        view.onCheckboxChanged = { [weak self] isSelected in
            if self?.viewModel?.showFromType.isLaunch == true {
                AnalyticsManager.track { builder in
                    builder.withActivityTitle(/*启动流程*/"hAI7UpMnqRP9dPiOmizoZw==".dm_decrypt())
                    builder.withActivityStatus(isSelected ? /*订阅页协议点击勾选*/"C5AIj1Zy2sfwa1HQvbYcYHZXCmJ1a64/Gtirv9YfPh0=".dm_decrypt() : /*订阅页协议取消勾选*/"QNQmoAOm+sApj8rfI/63S8MkrdJKdvJkC6BRZXhGIgE=".dm_decrypt())
                }
            }
        }
        
        return view
    }()
    
    weak var viewModel: MemberViewModel?
    
    init(viewModel: MemberViewModel){
        super.init(frame: .zero)
        self.viewModel = viewModel
        self.addViews()
        self.addConstraints()
        self.initData()
        self.addCustomObserver()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func addSubview(_ view: UIView) {
        if view == self.contentView{
            super.addSubview(view)
            return
        }
        self.contentView.addSubview(view)
    }
    
    func addViews(){
        self.addSubview(self.contentView)
        self.addSubview(self.videoView)
        self.addSubview(self.bgImageView)
        self.addSubview(self.bottomMaskImageView)
        self.addSubview(self.closeButton)
        self.addSubview(self.retoreButton)
        self.addSubview(self.membenButton)
        self.addSubview(self.protocolCheckboxView)
    }
    
    func addConstraints(){
        self.contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        self.videoView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        self.bgImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        self.bottomMaskImageView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        self.closeButton.snp.makeConstraints { make in
            make.top.equalTo(self.safeAreaLayoutGuide.snp.top).offset(6)
            make.leading.equalToSuperview().offset(12)
            make.size.equalTo(32)
        }
        
        self.retoreButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-12)
            make.centerY.equalTo(self.closeButton)
            make.width.equalTo(72)
            make.height.equalTo(34)
        }
        
        self.membenButton.snp.makeConstraints { make in
            make.bottom.equalTo(self.protocolCheckboxView.snp.top).offset(-8)
            make.height.equalTo(56)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.protocolCheckboxView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(self.safeAreaLayoutGuide.snp.bottom)
        }
    }
    
    private func toMemberService(){
        let urlStr = BaseConfig.memberServiceURLStr
        let vc = BaseWebViewController()
        vc.urlString = urlStr
        self.viewModel?.memberVc?.navigationController?.pushViewController(vc, animated: true)
    }
    
    private func toMemberAutoProtocol(){
        let urlStr = BaseConfig.memberAutoURLStr
        let vc = BaseWebViewController()
        vc.urlString = urlStr
        self.viewModel?.memberVc?.navigationController?.pushViewController(vc, animated: true)
    }

    func updateProtocolAutoRenewalVisibility(for product: ProductModel?) {
        protocolCheckboxView.showsAutoRenewalAgreement = product?.requiresAutoRenewalAgreement ?? false
    }
    
    private func showAgreeAlert(continuteCallback: @escaping () -> ()){
        
        if self.viewModel?.showFromType.isLaunch == true{
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*启动流程*/"hAI7UpMnqRP9dPiOmizoZw==".dm_decrypt())
                builder.withActivityStatus(/*协议确认弹窗展示*/"6R9wsCvu2pC/FnsHnmZls3w3AnU0+omk3cTvFojG2ZI=".dm_decrypt())
            }
        }
        
        // 方式1：直接创建并显示
        let sheetView = MemberAgreementSheetView.show(in: self, animated: true)
        sheetView.showsAutoRenewalAgreement = protocolCheckboxView.showsAutoRenewalAgreement
        sheetView.onAgreeTapped = {
            TLLog("用户点击了同意")
            continuteCallback()
        }
        sheetView.onDisagreeTapped = {
            TLLog("用户点击了不同意")
        }
        
        sheetView.onServiceAgreementTapped = { [weak self] in
            TLLog("用户点击了服务协议")
            self?.toMemberService()
        }

        sheetView.onAutoRenewalAgreementTapped = { [weak self] in
            TLLog("用户点击了自动续期协议")
            self?.toMemberAutoProtocol()
        }
    }
    
    func addCustomObserver(){
        NotificationCenter.default.addObserver(forName: .retenContinuteClick, object: nil, queue: .main) { [weak self] _ in
            self?.protocolCheckboxView.isSelected = true
        }
    }
    
    func initData(){
        let closeAlpha = self.viewModel?.pageConfigModel?.pageStyle?.closeButtonAlpha ?? 1.0
        let closeDelay = self.viewModel?.pageConfigModel?.closeDelay ?? 0
        self.closeButton.alpha = closeAlpha
        self.closeButton.isHidden = true
        DispatchQueue.main.asyncAfter(wallDeadline: .now() + .seconds(closeDelay), execute: {
            self.closeButton.isHidden = false
        })
        
        let continuteTitle = self.viewModel?.pageConfigModel?.pageStyle?.mainButtonTitle ?? "继续"
        self.membenButton.setTitle(continuteTitle)
        
        let isAgree = self.viewModel?.pageConfigModel?.defaultAgreeProtocol ?? false
        self.protocolCheckboxView.isSelected = isAgree
        
        let videoURlString = self.viewModel?.pageConfigModel?.pageStyle?.pageVideoURL ?? ""
        if videoURlString.isEmpty || videoURlString.isImageURL(){
            let bgURLString = videoURlString.isImageURL() ? videoURlString : self.viewModel?.pageConfigModel?.pageStyle?.backgroundImageURL ?? ""
            self.videoView.isHidden = true
            self.bgImageView.isHidden = false
            self.bgImageView.kf.setImage(with: URL(string: bgURLString))
        }else{
            self.videoView.isHidden = false
            self.bgImageView.isHidden = true
            if let localUrlString = VideoManager.shared.getCachedVideoURLString(for: videoURlString) {
                self.videoView.configure(url:  URL(fileURLWithPath: localUrlString))
                self.videoView.play()
            }else{
                if let url = URL(string: videoURlString){
                    self.videoView.configure(url: url)
                    self.videoView.play()
                    Task{
                        let _ = try? await VideoManager.shared.downloadVideo(urlString: videoURlString)
                    }
                }
            }
        }
        
        self.bottomMaskImageView.image = self.viewModel?.showFromType.isLaunch == true ? .memLaunchBMask : .memInternalBMask
        
        if self.viewModel?.showFromType.isLaunch == true && self.protocolCheckboxView.isSelected == false{
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*启动流程*/"hAI7UpMnqRP9dPiOmizoZw==".dm_decrypt())
                builder.withActivityStatus(/*订阅页展示_协议未勾选*/"3JRU6Y+JwS4K98vaJYsbEL5mFp7rBU0uGlK8cCeqHnE=".dm_decrypt())
            }
        }
    }
    
    func getComdtyId() -> String{
        return ""
    }
    
    func getProductId() -> String{
        return ""
    }

    /// 启动卡片价格动画（子类按需 override，默认 no-op）
    func startCardPriceAnimation() { }
    
    @objc private func closeAction(){
        self.viewModel?.memberClose()
    }
    
    @objc private func restoreAction(){
        self.viewModel?.memberRestore()
    }
    
    private func menberButtonAction(){
        if self.protocolCheckboxView.isSelected{
            self.memberStart()
            return
        }
        self.showAgreeAlert { [weak self] in
            self?.protocolCheckboxView.isSelected = true
            self?.memberStart()
        }
    }
    
    private func memberStart(){
        self.viewModel?.memberStart(comdtyId: self.getComdtyId(), productId: self.getProductId())
    }
}
