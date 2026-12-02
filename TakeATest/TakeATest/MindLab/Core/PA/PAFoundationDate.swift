//
//  PADate.swift
//  PAIAPurchaseSDK
//
//  Created by xuuuuuu on 2025/3/1.
//

import Foundation

extension Date {
    /// 获取当前 毫秒级 时间戳 - 13位
    var pa_millisecondText: String {
        let timeInterval: TimeInterval = self.timeIntervalSince1970
        let millisecond = CLongLong(round(timeInterval * 1000))
        return "\(millisecond)"
    }
    
    var pa_currentTime: Int {
        return Int(self.timeIntervalSince1970)
    }
    
    var pa_millisecondValue: Int {
        let timeInterval: TimeInterval = self.timeIntervalSince1970
        let fsGenericityMillisecond = CLongLong(round(timeInterval * 1000))
        return Int(fsGenericityMillisecond)
    }
    
    static func pa_formattedDate(dateFormat:String = "yyyy-MM-dd") -> String{
         
        // 创建一个DateFormatter实例
        let dateFormatter = DateFormatter()
         
        // 设置日期格式
        dateFormatter.dateFormat = dateFormat
         
        // 获取当前日期
        let currentDate = Date()
         
        // 将日期格式化为字符串
        let formattedDate = dateFormatter.string(from: currentDate)
         
        return formattedDate
    }
}
