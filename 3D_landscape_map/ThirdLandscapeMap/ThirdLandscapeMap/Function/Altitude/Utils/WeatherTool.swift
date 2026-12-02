//
//  WeatherTool.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/6.
//

import Foundation

class WeatherTool {
    
    static func fetchWeatherDataWith(adCode: String) async -> WeatherModel {
        
        guard let rawDict = await WeatherRequest.getWeatherData(adCode: adCode) else {
            return WeatherModel.empty()
        }
        print("rawDict: ", rawDict)
        
        return self.parseToWeatherModel(dict: rawDict)
    }
    
    private static func parseToWeatherModel(dict: [String: Any]) -> WeatherModel {
        
        // 1. 提取【实时天气】模块 (对应日志中的 /*realTimeWeather*/"IgWzE2r2ILfWOEQFklq15A==".dm_decrypt())
        // 注意：日志里没有 "ma" 前缀，直接用 /*realTimeWeather*/"IgWzE2r2ILfWOEQFklq15A==".dm_decrypt()
        let realTime = dict[/*realTimeWeather*/"IgWzE2r2ILfWOEQFklq15A==".dm_decrypt()] as? [String: Any] ?? [:]
        
        // 2. 提取【24小时预报】模块 (对应日志中的 /*forecast15DayHourWeather*/"Mng4H3Nd7RzOTuIBfYee9yiPtyjJGBB8WOYWoiysvdM=".dm_decrypt())
        let hourlyContainer = dict[/*forecast15DayHourWeather*/"Mng4H3Nd7RzOTuIBfYee9yiPtyjJGBB8WOYWoiysvdM=".dm_decrypt()] as? [String: Any] ?? [:]
        let hourlyList = hourlyContainer[/*forecast24HourWeathers*/"uOg2ohVnio3xWwB8dROe3j+6l9zhXMQMi30Cwn6eKFs=".dm_decrypt()] as? [[String: Any]] ?? []
        _ = hourlyList.first ?? [:]
        
        // --- 特殊处理：气压 (Pressure) ---
        let rawPressure = realTime[/*pressure*/"E8l5mSobGYQqtmMfjob02Q==".dm_decrypt()] as? String ?? "--"
        
        // --- 特殊处理：温度 ---
        let rawTempAny = realTime[/*temperature*/"ophHZ9Il8qsQUmviZ9Vxcg==".dm_decrypt()]
        var formattedTemp = "--"
        
        if let tempValue = rawTempAny {
            // 兼容 String、Double 或 Int 类型
            var doubleValue: Double?
            if let str = tempValue as? String {
                doubleValue = Double(str)
            } else if let num = tempValue as? Double {
                doubleValue = num
            } else if let num = tempValue as? Int {
                doubleValue = Double(num)
            }
            
            // 执行四舍五入并转为整数
            if let val = doubleValue {
                formattedTemp = String(format: "%.0f", val) // %.0f 会自动进行四舍五入
            }
        }
        
        // 3. 组装 WeatherModel
        // 这里的 Key 必须和日志里的字符串完全一致
        return WeatherModel(
            landscapeTemperature: formattedTemp,
            landscapeHumidit: realTime[/*humidity*/"cjBvVS5l2JyDKOPZa7v+cQ==".dm_decrypt()] as? String, // 日志里是 "53%"
            landscapeWindDirection: realTime[/*windDirection*/"rMFZ+MJxI57Lro4GB4pSww==".dm_decrypt()] as? String, // 日志里是 "北风"
            landscapeWindLevel: realTime[/*windLevel*/"r0nwaD+OoxyvB2pLFlL6TA==".dm_decrypt()] as? String, // 日志里是 "3级"
            landscapePressure: rawPressure, // 日志里是 "1020hpa"
            landscapeSunriseTime: realTime[/*sunriseTime*/"m0E9kmqGfdL931e/cwhEDA==".dm_decrypt()] as? String, // 日志里是 "07:08"
            landscapeSunsettime: realTime[/*sunsetTime*/"Z8Hzq8pSrDQ5DOdKOtB4Bw==".dm_decrypt()] as? String   // 日志里是 "17:55"
        )
    }
}
