//
//  PAGMEventEncoder.swift
//  TicketEase
//
//  Created by xuuuuuu on 2025/7/23.
//

import UIKit

class PAGMEventEncoder: NSObject {
    static func encode(event collectEvent:PAGMEventData?) -> [String:Any] {
        guard let params = PAGMManager.shared.configuration,
              let collectEvent = collectEvent else {
            return [:]
        }
        
        var paramsMap = [String:Any]()
        paramsMap["prd_id"] = params.productID ?? ""
        paramsMap["adpos_id"] = collectEvent.adPositionID
        paramsMap["adpos_name"] = collectEvent.adPositionName
        paramsMap["v_adpos_id"] = collectEvent.virtualPositionID
        paramsMap["v_adpos_name"] = collectEvent.virtualPositionName
        paramsMap["session_id"] = collectEvent.sessionID
        paramsMap["placement_id"] = collectEvent.placementID
        paramsMap["ad_ecpm_number"] = collectEvent.reportedEcpm
        paramsMap["ad_ecpm_real"] = collectEvent.actualEcpm
        paramsMap["app_version"] = collectEvent.versionCode
        paramsMap["app_version_name"] = collectEvent.versionName
        paramsMap["device_id"] = collectEvent.deviceID
        paramsMap["cur_channel"] = collectEvent.currentChannel
        paramsMap["source_id"] = collectEvent.sourceID
        paramsMap["ad_type"] = collectEvent.networkAdType
        paramsMap["ad_type_name"] = collectEvent.networkAdTypeName
        paramsMap["ad_pos_type"] = collectEvent.positionType
        paramsMap["result_code"] = collectEvent.resultCode
        paramsMap["result_info"] = collectEvent.resultDescription
        
        if let placement_request_id = collectEvent.placementRequestID {
            paramsMap["placement_request_id"] = placement_request_id
        }
        if let ad_show_time_callback_n = collectEvent.showCallbackTime {
            paramsMap["ad_show_time_callback_n"] = ad_show_time_callback_n
        }
        
        return paramsMap
    }
}
