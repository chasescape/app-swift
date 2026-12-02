//
//  PAGMEvent.swift
//  Gromore-WebContainer
//
//  Created by xuuuuuu on 2025/8/6.
//

import Foundation

enum PAGMEvent {
    case presentationStarted
    case impression
    case presentationFailed
    case clicked
    case closed
    case alternateImpression
    
    var trackingName:String {
        switch self {
        case .presentationStarted:
            return "M_show_start"
        case .impression:
            return "Mustang_ad_impression"
        case .presentationFailed:
            return "Mustang_ad_impression_error"
        case .clicked:
            return "Mustang_ad_click"
        case .closed:
            return "Mustang_ad_close"
        case .alternateImpression:
            return "mustang_ad_impression_iOS"
        }
    }
    
}
