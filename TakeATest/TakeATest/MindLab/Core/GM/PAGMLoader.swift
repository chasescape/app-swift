//
//  PAGMLoader.swift
//  TicketEase
//
//  Created by xuuuuuu on 2025/7/22.
//

import BUAdSDK

class PAGMLoader: NSObject, BUNativeAdsManagerDelegate, BUNativeAdDelegate, BUMNativeAdDelegate, BUMNativeExpressFullscreenVideoAdDelegate, BUMNativeExpressRewardedVideoAdDelegate, BUMSplashAdDelegate {
    
    private var splashPlacement:BUSplashAd?
    private var interstitialPlacement:BUNativeExpressFullscreenVideoAd?
    private var feedManager:BUNativeAdsManager?
    private var rewardPlacement:BUNativeExpressRewardedVideoAd?
    
    private var placementID:String?
    private weak var presentingController:UIViewController?
    private var adType:PAGMAdFormat?
    var feedContainer:UIView?
    
    var loadedFeedAds: [BUNativeAd]?
    var usesAlternateImpressionEvent = false
    private var feedIsClosed = false
    private weak var customFeedView: PACustomInfoflowView?
    
    public var onLoadSuccess:((PAGMLoader?)->Void)?
    public var onLoadError:((PAGMLoader?,Error?)->Void)?
    public var onClick:((PAGMLoader?)->Void)?
    public var onComplete:((PAGMLoader?)->Void)?
    public var onShowSuccess:((PAGMLoader?)->Void)?
    public var onShowError:((PAGMLoader?)->Void)?
    public var onFeedHeightChange: ((CGFloat) -> Void)?
    
    public var ecpmValue:Double?
    public var showEcpmInfo:BUMRitInfo?
    
    lazy var eventModel = PAGMEventData()
    
    
    init(placementID: String?, adType: PAGMAdFormat?, presentingController: UIViewController?, feedContainer: UIView? = nil, usesAlternateImpressionEvent: Bool = false) {
        super.init()
        guard let placementID = placementID else { return }
        self.placementID = placementID
        self.presentingController = presentingController
        self.adType = adType
        self.feedContainer = feedContainer
        self.usesAlternateImpressionEvent = usesAlternateImpressionEvent
        
        let slot = BUAdSlot()
        slot.id = placementID
        
        if self.adType == .splash {
            self.splashPlacement = BUSplashAd(slot: slot, adSize: .zero)
            self.splashPlacement?.delegate = self
            //        self.splashPlacement?.cardDelegate = self
            //        self.splashPlacement?.zoomOutDelegate = self
            
        }else if self.adType == .interstitial {
            self.interstitialPlacement = BUNativeExpressFullscreenVideoAd(slot: slot)
            self.interstitialPlacement?.delegate = self
            
            
        }else if self.adType == .feed {
            
            let imgSize = BUSize(by: .feed228_150)
            slot.imgSize = imgSize
            slot.mediation.mutedIfCan = false
            
            // 聚合维度：如果是模板广告，返回高度将不一定是300，而是按照414和对应代码位在平台的配置计算出的高度
            slot.adSize = .init(width: Int(self.feedContainer?.frame.size.width ?? UIScreen.main.bounds.width), height: 200)
            self.feedManager = BUNativeAdsManager(slot: slot)
            self.feedManager?.mediation?.rootViewController = presentingController
            self.feedManager?.delegate = self
            
        }else if self.adType == .rewarded {
            let model = BURewardedVideoModel()
            
            self.rewardPlacement = BUNativeExpressRewardedVideoAd(slot: slot, rewardedVideoModel: model)
            self.rewardPlacement?.delegate = self
        }
    }
    
    public func showAd(from viewController: UIViewController? = nil){
        guard let vc = viewController ?? self.presentingController else { return }
        
        //业务主动调用show
        self.collectEvent(info: nil,infoList: nil,eventType: .presentationStarted)
        
        switch self.adType {
        case .splash:
            self.splashPlacement?.showSplashView(inRootViewController: vc)
        case .interstitial:
            self.interstitialPlacement?.show(fromRootViewController: vc)
        case .feed:
            if let item = self.loadedFeedAds?.first {
                self.feedIsClosed = false
                item.rootViewController = vc
                item.delegate = self
                if let mediation = item.mediation {
                    if mediation.isExpressAd {
                        mediation.render()
                    } else if let container = self.feedContainer {
                        let customView: PACustomInfoflowView
                        if let existing = container as? PACustomInfoflowView {
                            customView = existing
                        } else if let existing = self.customFeedView, existing.superview === container {
                            customView = existing
                        } else {
                            customView = PACustomInfoflowView(frame: container.bounds)
                            customView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
                            container.addSubview(customView)
                        }
                        self.customFeedView = customView
                        customView.onHeightChange = { [weak self, weak container, weak customView] height in
                            if let container = container, let customView = customView,
                               container !== customView, container.translatesAutoresizingMaskIntoConstraints {
                                container.frame.size.height = height
                            }
                            self?.onFeedHeightChange?(height)
                        }
                        customView.configure(ad: item) { [weak self, weak item] in
                            self?.finishFeedAd(item)
                        }
                    }
                    if mediation.isExpressAd {
                        self.feedContainer?.addSubview(mediation.canvasView)
                    }
                }
            }
        case .rewarded:
            self.rewardPlacement?.show(fromRootViewController: vc)
            
        case .none:
            break
        }
    }

    private func finishFeedAd(_ nativeAd: BUNativeAd?) {
        guard !feedIsClosed else { return }
        feedIsClosed = true
        feedContainer?.removeFromSuperview()
        let info = nativeAd?.mediation?.getShowEcpmInfo()
        let ecpmInfo = nativeAd?.mediation?.getCurrentBestEcpmInfo()
        collectEvent(info: info, infoFlowInfo: ecpmInfo, eventType: .closed)
        onComplete?(self)
    }

    
    public func loadAd(){
      
        switch self.adType {
        case .splash:
            self.splashPlacement?.loadData()
        case .interstitial:
            self.interstitialPlacement?.loadData()
        case .feed:
            self.feedManager?.loadAdData(withCount: 1)
        case .rewarded:
            self.rewardPlacement?.loadData()
        case .none:
            break
        }
        
        //生成 session_id
        if let params = PAGMManager.shared.configuration {
            eventModel.sessionID = Date().pa_millisecondText + (params.deviceID ?? "")
        }
        
    }
    
    private func placementName() -> String{
        guard let adDataMap = PAGMManager.shared.configuration?.placementNames else {
            return ""
        }
        
        if let adSceneId = self.placementID {
            return (adDataMap[adSceneId] as? String) ?? ""
        }
        return ""
    }
    
    func collectEvent(info:BUMRitInfo?,infoList:[BUMAdLoadInfo]? = nil,infoFlowInfo:BUMRitInfo? = nil,eventType:PAGMEvent?) {
        
        guard let params = PAGMManager.shared.configuration else {
            return
        }
        var ecpm = 0.0
        
        if let fen = Double(info?.ecpm ?? "0") {
            let yuan = fen / 100.0
            // 四舍五入保留两位小数
            ecpm = ((yuan * 100).rounded() / 100)
        }

        eventModel.productID = PAGMManager.shared.configuration?.productID ?? ""
        eventModel.adPositionID = self.placementID
        eventModel.adPositionName = placementName()
        eventModel.virtualPositionID = self.placementID
        eventModel.virtualPositionName = placementName()
        eventModel.placementID = info?.slotID
        eventModel.reportedEcpm = ecpm
        eventModel.actualEcpm = ecpm
        eventModel.versionCode = Int(PAGMAppInfo.versionCode) ?? 100
        eventModel.versionName = PAGMAppInfo.versionName
        eventModel.deviceID = params.deviceID
        eventModel.currentChannel = "61"
        
        if let placement_request_id = info?.requestID {
            eventModel.placementRequestID = placement_request_id
        }
        
        eventModel.showCallbackTime = Date().pa_millisecondText
        
        var source_id = ""

        if let info = info {
            let name = info.adnName.lowercased()
            if name == "pangle" {
                source_id = "CSJ"
            }else if name == "gdt" {
                source_id = "GDT"
            }else if name == "ks" {
                source_id = "KuaiShou"
            }else if name == "baidu" {
                source_id = "baidu"
            }
        }
        
        //针对信息流
        if let infoFlowInfo = infoFlowInfo {
            let name = infoFlowInfo.adnName.lowercased()
            if name == "pangle" {
                source_id = "CSJ"
            }else if name == "gdt" {
                source_id = "GDT"
            }else if name == "ks" {
                source_id = "KuaiShou"
            }else if name == "baidu" {
                source_id = "baidu"
            }
        }
        eventModel.sourceID = source_id
        
        if source_id.lowercased() == "csj" {
            if self.adType == .feed {
                eventModel.networkAdTypeName = "信息流"
                eventModel.networkAdType = 16
            }else if self.adType == .interstitial {
                eventModel.networkAdTypeName = "新插屏"
                eventModel.networkAdType = 26
            }else if self.adType == .splash {
                eventModel.networkAdTypeName = "开屏"
                eventModel.networkAdType = 7
            }else if self.adType == .rewarded {
                eventModel.networkAdTypeName = "激励视频"
                eventModel.networkAdType = 2
                
            }
        }else if source_id.lowercased() == "gdt" {
            if self.adType == .feed {
                eventModel.networkAdTypeName = "动态信息流"
                eventModel.networkAdType = 3
            }else if self.adType == .interstitial {
                eventModel.networkAdTypeName = "插屏"
                eventModel.networkAdType = 9
            }else if self.adType == .splash {
                eventModel.networkAdTypeName = "开屏"
                eventModel.networkAdType = 8
            }else if self.adType == .rewarded {
                eventModel.networkAdTypeName = "激励视频"
                eventModel.networkAdType = 6
                
            }
        }else if source_id.lowercased() == "baidu" {
            if self.adType == .feed {
                eventModel.networkAdTypeName = "信息流智能优选_优选模板"
                eventModel.networkAdType = 9
            }else if self.adType == .interstitial {
                eventModel.networkAdTypeName = "插屏"
                eventModel.networkAdType = 10
            }else if self.adType == .splash {
                eventModel.networkAdTypeName = "开屏"
                eventModel.networkAdType = 2
            }else if self.adType == .rewarded {
                eventModel.networkAdTypeName = "激励视频"
                eventModel.networkAdType = 6
                
            }
        }else if source_id.lowercased() == "kuaishou" {
            if self.adType == .feed {
                eventModel.networkAdTypeName = "信息流"
                eventModel.networkAdType = 4
            }else if self.adType == .interstitial {
                eventModel.networkAdTypeName = "插屏"
                eventModel.networkAdType = 9
            }else if self.adType == .splash {
                eventModel.networkAdTypeName = "开屏"
                eventModel.networkAdType = 7
            }else if self.adType == .rewarded {
                eventModel.networkAdTypeName = "激励视频"
                eventModel.networkAdType = 1
                
            }
        }
        
        
        if self.adType == .feed {
            eventModel.positionType = 1
        }else if self.adType == .interstitial {
            eventModel.positionType = 3
        }else if self.adType == .splash {
            eventModel.positionType = 5
        }else if self.adType == .rewarded {
            eventModel.positionType = 6
        }
        
        //回调时间
        let dataMaps =  PAGMEventEncoder.encode(event: eventModel)
        if let eventType = eventType {
            PAGMManager.shared.eventHandler?(eventType,dataMaps)
        }
    }
    
    func updateEcpm(info:BUMRitInfo?){
        self.showEcpmInfo = info
        if let adEcpmValue = Double(info?.ecpm ?? "0") {
            self.ecpmValue = adEcpmValue
        }
    }
    
    @discardableResult
    func setLoadSuccessHandler(_ adLoadSuccess: ((PAGMLoader?)->Void)?) -> PAGMLoader {
        self.onLoadSuccess = adLoadSuccess
        return self
    }
    @discardableResult
    func setLoadErrorHandler(_ adLoadError: ((PAGMLoader?,Error?)->Void)?) -> PAGMLoader {
        self.onLoadError = adLoadError
        return self
    }
    @discardableResult
    func setClickHandler(_ adDidClick: ((PAGMLoader?)->Void)?) -> PAGMLoader {
        self.onClick = adDidClick
        return self
    }
    @discardableResult
    func setCompletionHandler(_ adDidComplete: ((PAGMLoader?)->Void)?) -> PAGMLoader {
        self.onComplete = adDidComplete
        return self
    }
    
    @discardableResult
    func setShowSuccessHandler(_ adDidShowSuccess: ((PAGMLoader?)->Void)?) -> PAGMLoader {
        self.onShowSuccess = adDidShowSuccess
        return self
    }
    @discardableResult
    func setShowErrorHandler(_ adDidShowError: ((PAGMLoader?)->Void)?) -> PAGMLoader {
        self.onShowError = adDidShowError
        return self
    }


    // MARK: - BUNativeAdsManagerDelegate

    func nativeAdsManagerSuccess(toLoad adsManager: BUNativeAdsManager, nativeAds nativeAdDataArray: [BUNativeAd]?) {
        self.loadedFeedAds = nativeAdDataArray
        self.onLoadSuccess?(self)
    }

    func nativeAdsManager(_ adsManager: BUNativeAdsManager, didFailWithError error: (any Error)?) {
        self.onLoadError?(self, error)
    }

    // MARK: - BUNativeAdDelegate

    func nativeAdDidLoad(_ nativeAd: BUNativeAd, view: UIView?) {
        self.onLoadSuccess?(self)
    }

    func nativeAd(_ nativeAd: BUNativeAd, didFailWithError error: (any Error)?) {
        self.onLoadError?(self, error)
    }

    func nativeAdDidClick(_ nativeAd: BUNativeAd, with view: UIView?) {
        let info = nativeAd.mediation?.getShowEcpmInfo()
        let ecpmInfo = nativeAd.mediation?.getCurrentBestEcpmInfo()
        self.collectEvent(info: info, infoFlowInfo: ecpmInfo, eventType: .clicked)
        self.onClick?(self)
    }

    func nativeAdDidBecomeVisible(_ nativeAd: BUNativeAd) {
        let info = nativeAd.mediation?.getShowEcpmInfo()
        let ecpmInfo = nativeAd.mediation?.getCurrentBestEcpmInfo()
        if let ecpm = Double(info?.ecpm ?? "0") {
            self.ecpmValue = ecpm
        }
        self.showEcpmInfo = info
        self.collectEvent(info: info, infoFlowInfo: ecpmInfo, eventType: self.usesAlternateImpressionEvent ? .alternateImpression : .impression)
        self.onShowSuccess?(self)
    }

    func nativeAd(_ nativeAd: BUNativeAd?, adContainerViewDidRemoved adContainerView: UIView) {
        finishFeedAd(nativeAd)
    }

    // MARK: - BUMNativeAdDelegate

    func nativeAdWillPresentFullScreenModal(_ nativeAd: BUNativeAd) {}

    func nativeAdExpressViewRenderSuccess(_ nativeAd: BUNativeAd) {}

    func nativeAdExpressViewRenderFail(_ nativeAd: BUNativeAd, error: (any Error)?) {
        let info = nativeAd.mediation?.getShowEcpmInfo()
        let infoFlowInfo = nativeAd.mediation?.getCurrentBestEcpmInfo()
        if let err = error as? NSError {
            eventModel.resultCode = err.code
            eventModel.resultDescription = err.description
        }
        self.collectEvent(info: info, infoFlowInfo: infoFlowInfo, eventType: .presentationFailed)
    }

    func nativeAdVideo(_ nativeAd: BUNativeAd?, stateDidChanged playerState: BUPlayerPlayState) {}
    func nativeAdVideoDidClick(_ nativeAd: BUNativeAd?) {}
    func nativeAdVideoDidPlayFinish(_ nativeAd: BUNativeAd?) {}
    func nativeAdShakeViewDidDismiss(_ nativeAd: BUNativeAd?) {}
    func nativeAdVideo(_ nativeAdView: BUNativeAd?, rewardDidCountDown countDown: Int) {}

    // MARK: - BUNativeExpressFullscreenVideoAdDelegate

    func nativeExpressFullscreenVideoAdDidLoad(_ fullscreenVideoAd: BUNativeExpressFullscreenVideoAd) {
        self.onLoadSuccess?(self)
    }

    func nativeExpressFullscreenVideoAd(_ fullscreenVideoAd: BUNativeExpressFullscreenVideoAd, didFailWithError error: Error?) {
        self.onLoadError?(self, error)
    }

    func nativeExpressFullscreenVideoAdDidClose(_ fullscreenVideoAd: BUNativeExpressFullscreenVideoAd) {
        let info = fullscreenVideoAd.mediation?.getShowEcpmInfo()
        let list = fullscreenVideoAd.mediation?.getAdLoadInfoList()
        self.collectEvent(info: info, infoList: list, eventType: .closed)
        self.onComplete?(self)
    }

    func nativeExpressFullscreenVideoAdDidPlayFinish(_ fullscreenVideoAd: BUNativeExpressFullscreenVideoAd, didFailWithError error: (any Error)?) {
        self.onLoadError?(self, error)
    }

    func nativeExpressFullscreenVideoAdDidClick(_ fullscreenVideoAd: BUNativeExpressFullscreenVideoAd) {
        let info = fullscreenVideoAd.mediation?.getShowEcpmInfo()
        let list = fullscreenVideoAd.mediation?.getAdLoadInfoList()
        self.collectEvent(info: info, infoList: list, eventType: .clicked)
        self.onClick?(self)
    }

    func nativeExpressFullscreenVideoAdDidVisible(_ fullscreenVideoAd: BUNativeExpressFullscreenVideoAd) {
        let info = fullscreenVideoAd.mediation?.getShowEcpmInfo()
        let list = fullscreenVideoAd.mediation?.getAdLoadInfoList()
        if let ecpm = Double(info?.ecpm ?? "0") {
            self.ecpmValue = ecpm
        }
        self.showEcpmInfo = info
        self.collectEvent(info: info, infoList: list, eventType: self.usesAlternateImpressionEvent ? .alternateImpression : .impression)
        self.onShowSuccess?(self)
    }

    func nativeExpressFullscreenVideoAdViewRenderFail(_ fullscreenVideoAd: BUNativeExpressFullscreenVideoAd, error: (any Error)?) {
        self.onShowError?(self)
    }

    func nativeExpressFullscreenVideoAdDidShowFailed(_ fullscreenVideoAd: BUNativeExpressFullscreenVideoAd, error: any Error) {
        let info = fullscreenVideoAd.mediation?.getShowEcpmInfo()
        let list = fullscreenVideoAd.mediation?.getAdLoadInfoList()
        let err = error as NSError
        eventModel.resultCode = err.code
        eventModel.resultDescription = err.description
        self.collectEvent(info: info, infoList: list, eventType: .presentationFailed)
        self.onShowError?(self)
    }

    // MARK: - BUMNativeExpressRewardedVideoAdDelegate

    func nativeExpressRewardedVideoAdDidLoad(_ rewardedVideoAd: BUNativeExpressRewardedVideoAd) {
        self.onLoadSuccess?(self)
    }

    func nativeExpressRewardedVideoAd(_ rewardedVideoAd: BUNativeExpressRewardedVideoAd, didFailWithError error: (any Error)?) {
        self.onLoadError?(self, error)
    }

    func nativeExpressRewardedVideoAdDidClose(_ rewardedVideoAd: BUNativeExpressRewardedVideoAd) {
        let info = rewardedVideoAd.mediation?.getShowEcpmInfo()
        let list = rewardedVideoAd.mediation?.getAdLoadInfoList()
        self.collectEvent(info: info, infoList: list, eventType: .closed)
        self.onComplete?(self)
    }

    func nativeExpressRewardedVideoAdViewRenderSuccess(_ rewardedVideoAd: BUNativeExpressRewardedVideoAd) {
        self.onShowSuccess?(self)
    }

    func nativeExpressRewardedVideoAdWillVisible(_ rewardedVideoAd: BUNativeExpressRewardedVideoAd) {}

    func nativeExpressRewardedVideoAdDidVisible(_ rewardedVideoAd: BUNativeExpressRewardedVideoAd) {
        let info = rewardedVideoAd.mediation?.getShowEcpmInfo()
        let list = rewardedVideoAd.mediation?.getAdLoadInfoList()
        if let ecpm = Double(info?.ecpm ?? "0") {
            self.ecpmValue = ecpm
        }
        self.showEcpmInfo = info
        self.collectEvent(info: info, infoList: list, eventType: self.usesAlternateImpressionEvent ? .alternateImpression : .impression)
    }

    func nativeExpressRewardedVideoAdDidShowFailed(_ rewardedVideoAd: BUNativeExpressRewardedVideoAd, error: any Error) {
        let info = rewardedVideoAd.mediation?.getShowEcpmInfo()
        let list = rewardedVideoAd.mediation?.getAdLoadInfoList()
        let err = error as NSError
        eventModel.resultCode = err.code
        eventModel.resultDescription = err.description
        self.collectEvent(info: info, infoList: list, eventType: .presentationFailed)
    }

    func nativeExpressRewardedVideoAdDidClick(_ rewardedVideoAd: BUNativeExpressRewardedVideoAd) {
        let info = rewardedVideoAd.mediation?.getShowEcpmInfo()
        let list = rewardedVideoAd.mediation?.getAdLoadInfoList()
        self.collectEvent(info: info, infoList: list, eventType: .clicked)
        self.onClick?(self)
    }

    // MARK: - BUSplashAdDelegate

    func splashAdLoadSuccess(_ splashAd: BUSplashAd) {
        self.onLoadSuccess?(self)
    }

    func splashAdLoadFail(_ splashAd: BUSplashAd, error: BUAdError?) {
        self.onLoadError?(self, error)
    }

    func splashAdRenderSuccess(_ splashAd: BUSplashAd) {
        let info = splashAd.mediation?.getShowEcpmInfo()
        updateEcpm(info: info)
        self.onShowSuccess?(self)
    }

    func splashAdRenderFail(_ splashAd: BUSplashAd, error: BUAdError?) {
        let info = splashAd.mediation?.getShowEcpmInfo()
        let list = splashAd.mediation?.getAdLoadInfoList()
        if let error = error {
            eventModel.resultCode = error.code
            eventModel.resultDescription = error.description
        }
        self.collectEvent(info: info, infoList: list, eventType: .presentationFailed)
        self.onShowError?(self)
    }

    func splashAdDidShowFailed(_ splashAd: BUSplashAd, error: Error) {
        self.onShowError?(self)
    }

    func splashAdWillShow(_ splashAd: BUSplashAd) {
        let info = splashAd.mediation?.getShowEcpmInfo()
        let list = splashAd.mediation?.getAdLoadInfoList()
        if let ecpm = Double(info?.ecpm ?? "0") {
            self.ecpmValue = ecpm
        }
        self.collectEvent(info: info, infoList: list, eventType: self.usesAlternateImpressionEvent ? .alternateImpression : .impression)
    }

    func splashAdDidShow(_ splashAd: BUSplashAd) {}

    func splashAdDidClick(_ splashAd: BUSplashAd) {
        let info = splashAd.mediation?.getShowEcpmInfo()
        let list = splashAd.mediation?.getAdLoadInfoList()
        self.collectEvent(info: info, infoList: list, eventType: .clicked)
        self.onClick?(self)
    }

    func splashAdDidClose(_ splashAd: BUSplashAd, closeType: BUSplashAdCloseType) {
        splashAd.mediation?.destoryAd()
        let info = splashAd.mediation?.getShowEcpmInfo()
        let list = splashAd.mediation?.getAdLoadInfoList()
        self.collectEvent(info: info, infoList: list, eventType: .closed)
        self.onComplete?(self)
    }

    func splashAdViewControllerDidClose(_ splashAd: BUSplashAd) {}

    func splashDidCloseOtherController(_ splashAd: BUSplashAd, interactionType: BUInteractionType) {}

    func splashVideoAdDidPlayFinish(_ splashAd: BUSplashAd, didFailWithError error: (any Error)?) {}
}
