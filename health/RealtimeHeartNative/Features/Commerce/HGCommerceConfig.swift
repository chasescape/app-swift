import Foundation
import HelaGuadSDK

/// 国内商业化运行时配置（产品号 / 网关对齐桌面 TTRouSDK Demo；敏感项 `lb_decrypt` 与 HelaGuadSDK 同钥）
enum HGCommerceConfig {
    /// 测试环境：选 Scheme **RealtimeHeartNative-Staging**（Debug / Archive=Release-Staging，含 `STAGING`）。
    /// 正式环境：选 **RealtimeHeartNative-Production**（Release，prdId 171490 + 正式网关）。
    static var isStaging: Bool {
        #if STAGING
        return true
        #else
        return false
        #endif
    }

    static var gatewayHost: String {
        isStaging ? stagingGatewayHost : productionGatewayHost
    }

    /// 产品号 prdId（健康守护官：测试 171491 / 正式 171490）
    static var productIdentifier: String {
        isStaging ? stagingProductIdentifier : productionProductIdentifier
    }

    /// Bugly AppId（TTRouSDK Demo）
    static var buglyAppId: String {
        /*97e1b1c011*/"BGnXcWhWqO63Epf4fAO+ow==".lb_decrypt()
    }

    /// 内购商品延迟加载秒数
    static let iapPrefetchDelaySeconds: Double = 2

    /// 好评弹窗：`CL_MARK` + **`action/config/get/v2`（GET，`?serviceCode=`）**
    static var ratingGuideServiceCode: String {
        /*CL_MARK*/"VkKIXCQM0U5rUjy0xsoA7A==".lb_decrypt()
    }

    static var ratingGuideActionConfigPath: String {
        /*/tool-appbase-service/api/action/config/get/v2*/"l4zQ6B+AutRXZ+fWPHrznPaqMLniIDtR6qhJ5WfgxEhPZoosijgYu5MTU/D5TUF7".lb_decrypt()
    }

    /// 会员侧用户行为配置：**`action/config/get/v3`**
    static var memberActionConfigPath: String {
        /*/tool-appbase-service/api/action/config/get/v3*/"l4zQ6B+AutRXZ+fWPHrznPaqMLniIDtR6qhJ5WfgxEjODVxNGW7G5z+td5f/WDdN".lb_decrypt()
    }

    /// 订阅挽留链样式 AB：测试 1322 / 正式 1323。
    static var subscriptionStyleABCode: Int {
        isStaging ? 1322 : 1323
    }

    /// 联调正式会员设备号；`nil` 走 SDK 默认 UUID。
    static let temporaryDeviceIdOverride: String? = nil

    private static let stagingGatewayHost =
        /*https://iostesthuyitool.jidiandian.cn*/"mzC5qrSQpM9bz1v4xN109xN1/JAehta2t37HnIvRPWR8vOf39zr03x0elKz4oaXO".lb_decrypt()
    private static let productionGatewayHost =
        /*http://app.gzshenyuewl.com*/"ZrmuwunQkINc9mv2ikEyrZ6PpOuVrC/TYrcYDXPivzs=".lb_decrypt()
    private static let stagingProductIdentifier =
        /*171491*/"184E5FhmaIrnmGauFFMyKQ==".lb_decrypt()
    private static let productionProductIdentifier =
        /*171490*/"Ccy/efRvOg3zfOK6hMV4XA==".lb_decrypt()
}
