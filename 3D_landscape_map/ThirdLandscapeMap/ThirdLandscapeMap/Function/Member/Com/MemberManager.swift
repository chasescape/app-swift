//
//  MemberManager.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/9/26.
//

enum MemberShowFromType: String{
    case launchFirst
    case launchNoFirst
    case homeTop
    case compass
    case look
    case search
    case area
    case altitude
    case setting
    case zkLimit
    
    enum FilterValue: String{
        case launch
        case `internal`
        case discount
        case newUser
        
        var rawValue: String{
            switch self{
            case .launch:
                return /*startGroup*/"SRGBw+ELUKdrCzNLk5UeWA==".dm_decrypt()
            case .internal:
                return /*defaultGroup*/"P2p0sMatAmdyRuXM2KIc7A==".dm_decrypt()
            case .discount:
                return /*discountGroup*/"yBceyL3rLMBBhFHjMHaVGg==".dm_decrypt()
            case .newUser:
                return /*newUserGroup*/"QTlS5YDV+r6yDeFXiBz3RQ==".dm_decrypt()
            }
        }
    }
    
    var filterKeyWord: String{
        switch self{
        case .launchFirst, .launchNoFirst:
            return FilterValue.launch.rawValue
        default:
            return FilterValue.internal.rawValue
        }
    }
    
    var isLaunch: Bool{
        switch self{
        case .launchFirst, .launchNoFirst:
            return true
        default:
            return false
        }
    }
    
    var eventEntranceValue: String{
        switch self {
        case .homeTop:
            return /*首页icon*/"bGo2sYm/di3Ey/srptMwZQ==".dm_decrypt()
        case .setting:
            return /*设置页*/"DQM8ZpZfVXkujfcZ6Di40A==".dm_decrypt()
        case .launchFirst, .launchNoFirst:
            return ""
        default:
            return /*各付费功能调起*/"cu4/ZpegfkmlczxoU8H6H9gslpvWDdgvzB6Op6uMoME=".dm_decrypt()
        }
    }
}

extension Notification.Name{
    static let memberClose = Notification.Name("memberClose")
    
    static let showRenten = Notification.Name("showRenten")
    
    static let retenContinuteClick = Notification.Name("retenContinuteClick")
    
    static let memberStatusChange = Notification.Name("memberStatusChange")
}

class MemberManager {
    static let shared = MemberManager()

    /// v106 埋点：从首页 Banner 进入付费页
    var trackHomeBannerPayment = false
    /// v106 埋点：已展示付费页前折扣弹窗
    var trackPrepayDiscountPayment = false
    /// v106 埋点：订阅页挽留页点击领取
    var trackSubscriptionStayPayment = false
    
    var isMember: Bool{
        return DebugSettingsManager.shared.isMember ?? (PaymentProcessor.shared.memberInfo?.isVipUser ?? false)
    }
    var memberExpireDateStr: String{
        return DebugSettingsManager.shared.expireDateStr ?? PaymentProcessor.shared.memberInfo?.expirationDate ?? ""
    }
    
    private init() { }
    
    func postNotificationMemberClose(){
        clearTrackingFlags()
        NotificationCenter.default.post(name: .memberClose, object: nil)
    }

    func clearTrackingFlags() {
        trackHomeBannerPayment = false
        trackPrepayDiscountPayment = false
        trackSubscriptionStayPayment = false
    }
    
    func showNofiticaionShowRenten(){
        NotificationCenter.default.post(name: .showRenten, object: nil)
    }
    
    func internalPresentMemberPage(from viewController: UIViewController, showFromType: MemberShowFromType){
        let memberVc = MemberViewController(viewModel: MemberViewModel(showFromType: showFromType))
        let navVc = BaseNavigationController(rootViewController: memberVc)
        navVc.modalPresentationStyle = .overFullScreen
        viewController.present(navVc, animated: true)
    }
    
    func postNotificationMemberStatusChange(){
        NotificationCenter.default.post(name: .memberStatusChange, object: nil)
    }
}
