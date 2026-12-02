//
//  CityManager.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/9.
//

import Foundation

class CityManager {
    //单例模式
    static let shared = CityManager()
    private init() {}
    
    //缓存
    var cityData: [String: Any] = [:]

    //获取城市数据并保存到本地
    func getAreaData() async -> Void {
        var data = await AltitudeRequest.getAreaData(effectCode: "2")
        
        if !data.isEmpty {
            //更新缓存数据
            self.cityData = data
            //同步保å存到本地
            CityStorageManager.shared.saveCityDataToPlist(dict: data)
        }
    }
    
    //App启动时调用，加载
    func preloadData() {
        if let local = CityStorageManager.shared.loadCityDataFromPlist() {
            self.cityData = local
        }
    }
    
    func getElevationByCity(cityName: String) async -> Double {
        // /*commonAreaDtoList*/"BXZ8gvNxim/aC12UWLct4N92+nYUC/BSg3HCVeTT1Z8=".dm_decrypt() 是你服务器返回数据里的列表 Key
        // 第一步：如果内存为空，尝试读本地 Plist
        if cityData.isEmpty {
            preloadData()
        }
        
        // 第二步：如果读完本地还是空（第一次安装），则去请求网络
        if cityData.isEmpty {
            await getAreaData()
        }
        
        // 第三步：现在 cityData 应该有值了，开始查找
        guard let list = cityData[/*commonAreaDtoList*/"BXZ8gvNxim/aC12UWLct4N92+nYUC/BSg3HCVeTT1Z8=".dm_decrypt()] as? [[String: Any]] else {
            print("❌ 错误：无法在数据中找到 commonAreaDtoList 字段")
            return 0
        }
        
        print("3")
        let matched = list.first { item in
            let name = (item[/*nameCn*/"kGE6r3qfhs1MLQJ5rhkVRw==".dm_decrypt()] as? String) ?? ""
            return name.contains(cityName) || cityName.contains(name)
        }
        
        if let alt = matched?[/*elevation*/"Av3ZY/coKHIgEqlWC5nnKA==".dm_decrypt()] as? Int { return Double(alt) }
        if let altStr = matched?[/*elevation*/"Av3ZY/coKHIgEqlWC5nnKA==".dm_decrypt()] as? String { return Double(altStr) ?? 0 }
        return 0
    }
}

