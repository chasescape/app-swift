//
//  SettingItemModel.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/7.
//

import Foundation

enum SettingRight {
    case arrow //显示箭头
    case version(String) //显示版本号字符串
}

struct SettingModel {
    let iconName: String
    let iconLabel: String
    let right: SettingRight
    let type: ItemType
    
    enum ItemType: String{
        case privacy
        case service
        case user
        case refund
        case version
    }
}
