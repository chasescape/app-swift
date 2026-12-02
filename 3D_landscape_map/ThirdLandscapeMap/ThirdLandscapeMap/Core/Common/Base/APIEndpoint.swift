//
//  APIEndpoint.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation

/// API端点枚举
enum APIEndpoint: String {
    // 启动相关
    case reviewStatus
    case attribution
    
    // 订阅相关
    case productList
    case memberInfo
    case createOrder
    case restoreOrder
    case uploadPaymentStatus
    case verifyOrder
    
    // 埋点上报
    case uploadAnalyticsBatch
    case uploadBehavior
    
    // 其他
    case rateConfig
    case abTestConfig
    
    var rawValue: String{
        switch self {
        case .reviewStatus:
            return /*/tool-appbase-service/api/common/rftstatus/v2*/"TOxiFlkdKVHGttAUwP7MEEL2MOjQkLC2PybWbxQwne2Bq+5hd08eDlmYmKI0bHvW".dm_decrypt()
        case .attribution:
            return /*/tool-bridging-service/api/tianshu/ios/quarantine/appAttribution*/"CW2Cx4FwmDafRhAQj42JBggKypN3+mwVW13Ohvqwj/W9vJffYkOQNJUsR+JNQvfb39IEIwIk1rdyOw/cIMOhAcNUvZBFpwTEurheMP2pkfM=".dm_decrypt()
        case .productList:
            return /*/tool-flow-service/api/payMember/ios/queryIosCommodityInfo/v2*/"MdlRxVuZ0cY18Z1p+IAhoC8vx+3OvPg4PfE5HfAEe90NnYssWlR26SAErvh7GM7r8u2LSaBzRP0HuHJh91vVBg==".dm_decrypt()
        case .memberInfo:
            return /*/tool-flow-service/api/payMember/getPayMemberInfo/v2*/"MdlRxVuZ0cY18Z1p+IAhoC8vx+3OvPg4PfE5HfAEe914UXm8i1ASd5W01vKHwfGIH/XNNT6/aYz4X2/S6eJ75w==".dm_decrypt()
        case .createOrder:
            return /*/tool-bridging-service/api/tianshu/ios/quarantine/addOrderV2*/"CW2Cx4FwmDafRhAQj42JBggKypN3+mwVW13Ohvqwj/W9vJffYkOQNJUsR+JNQvfbZ1YbyAxUyKPXLBFcybHLQg==".dm_decrypt()
        case .restoreOrder:
            return /*/tool-bridging-service/api/tianshu/ios/quarantine/recover*/"CW2Cx4FwmDafRhAQj42JBggKypN3+mwVW13Ohvqwj/W9vJffYkOQNJUsR+JNQvfbTT29ljk9ZvvNlFqcV815NA==".dm_decrypt()
        case .uploadPaymentStatus:
            return /*/tool-bridging-service/api/tianshu/ios/quarantine/reportStateV2*/"CW2Cx4FwmDafRhAQj42JBggKypN3+mwVW13Ohvqwj/W9vJffYkOQNJUsR+JNQvfb91mRLVj7RKzvH6UKbsj7rw==".dm_decrypt()
        case .verifyOrder:
            return /*/tool-bridging-service/api/tianshu/ios/quarantine/verifyOrderV2*/"CW2Cx4FwmDafRhAQj42JBggKypN3+mwVW13Ohvqwj/W9vJffYkOQNJUsR+JNQvfb44jumpWY2ctKCACgULoxbQ==".dm_decrypt()
        case .uploadAnalyticsBatch:
            return /*/tool-bridging-service/api/tianshu/ios/quarantine/uploadShenceDataBatch*/"CW2Cx4FwmDafRhAQj42JBggKypN3+mwVW13Ohvqwj/W9vJffYkOQNJUsR+JNQvfbRpGUZDv6yWXs23Ry8/XlH6OEc2p/zGcQrmzAQ8ff8pI=".dm_decrypt()
        case .uploadBehavior:
            return /*/tool-appbase-service/api/ios/rb/findBook/v2*/"TOxiFlkdKVHGttAUwP7MEFNI71LS5/JL9Utu0mWCot5g/Xi6hMIK0L4SLHsrlF0U".dm_decrypt()
        case .rateConfig:
            return /*/tool-appbase-service/api/action/config/get/v2*/"TOxiFlkdKVHGttAUwP7MELQoehj8WeuYqLUEnsz8GWC/sTgmFUMGQ6udfc13sGeI".dm_decrypt()
        case .abTestConfig:
            return /*/tool-ab-service/api/abTest/getListGroupingConfigE/v2*/"bLRW5VMXOqVd/L4Uyr7aEgR+A37TW8jhEB+y03E2QTtuwN5S1W1Fasb/5Yx60ev5FQ5AbhWUX2AJHX5LGHhWgA==".dm_decrypt()
        }
    }
}
