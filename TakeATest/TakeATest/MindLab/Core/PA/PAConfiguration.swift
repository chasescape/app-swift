//
//  FFConfigs.swift
//  FlashFlights
//
//  Created by xuuuuuu on 2025/7/21.
//

import UIKit
import FCUUID

class PAConfiguration: NSObject {
    
    //是否测试环境
    private static var isDev:Bool {
        PACoreConstants.bundleIdentifier.contains(".test")
    }
    
    /// 产品号【正式】
    static let productCode = isDev ? "133015" : "133015"
    
    /// 根据包名切换测试／正式环境域名
    static let dominName = isDev ? "https://iostesthuyitool.jidiandian.cn" : "https://app.sakuramilexinxi.com"
    
    static let gmid = "5926542"
    
    static let gmADMap = [
            "104776113" : "开屏-冷启动 20",
            "104775584" : "开屏-热启动 22",
            "104775767" : "启动进首页_插屏 20006",
            "104775299" : "首页中部信息流 20010",
            "104775298" : "首页底部信息流 20012",
            "104775768" : "次页信息流 20011"
        ]
    
    //广告位
    enum GMAdCode:String {
        case coldSplash
        case hotSplash
        case interstitial_main
        case infoflow_middle_main
        case infoflow_bottom_main
        case infoflow_middle
        
        var code:String {
            switch self {
            case .coldSplash:
                return "104776113"
            case .hotSplash:
                return "104775584"
            case .interstitial_main:
                return "104775767"
            case .infoflow_middle_main:
                return "104775299"
            case .infoflow_bottom_main:
                return "104775298"
            case .infoflow_middle:
                return "104775768"
            }
        }
    }
    
    // 个推配置【正式】
    enum PAGTCenter {
        static let appId = "qBWWBnPiME8BAVBChBNtY4"
        static let appKey = "aJOnFufzgY6sXXDbSRvzE7"
        static let appSecret = "fjazdqlEy19Bci8XxUU5T"
    }
    
    /*>>>>>>>>>>>>>>>>>>>>>>>>>>>>以下不用修改<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<*/
    
    static var customerUrl:String  {
        get {
            
            let encodeStr = "prdId" + "=\(PAClientManager.default().params?.prdId ?? "")&" + "deviceId" + "=\(PAClientManager.default().params?.deviceId ?? "")&" + "timestamp" + "=\(Date().pa_millisecondText)&key=\(PACoreConstants.pa_primaryAESKey)"
            let signatureD = encodeStr.pa_md5Digest(encodeStr)
            
            let pa_isUnderReview = PARuntimeContext.default().pa_isUnder ? "1" : "0"
            
            let url = dominName + "/itool_frontend_service/iCustomerServiceSub?prdId=" + (PAClientManager.default().params?.prdId ?? "") + "&" + "deviceId=" + (PAClientManager.default().params?.deviceId ?? "") + "&" + "appVersion=" + PACoreConstants.appVersion + "&" + "appVersionCode=" + PACoreConstants.appVerisonCode + "&" + "activityChannel=" + (PAClientManager.default().params?.activityChannel ?? "") + "&" + "currentChannel=" + (PAClientManager.default().params?.currentChannel ?? "") + "&" + "signatureD=" + signatureD + "&" + "visibleTipsModal=" + "1" + "&" + "isReviewing=" + pa_isUnderReview
            return url
        }
    }
    
}
