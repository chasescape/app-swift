//
//  CityStorageManager.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/12.
//

import Foundation

class CityStorageManager {
    static let shared = CityStorageManager()
    private init() {}
    
    //获取沙盒中Plist的文件路径
    private var plistPath: URL {
        let manager = FileManager.default
        let url = manager.urls(for: .documentDirectory, in: .userDomainMask).first!
        //拼接文件名
        return url.appendingPathComponent("CityData")
    }
    
    //将字典保存到Plist
    func saveCityDataToPlist(dict: [String: Any]) {
        // 在 iOS 中，Dictionary 如果要存入 Plist，其 Key 必须是 String，
        // Value 必须是 Plist 支持的类型（String, Number, Date, Data, Array, Dictionary）
        let nsDict = dict as NSDictionary
        
        // atomically: true 表示先写入一个临时文件，成功后再替换原文件，防止写入一半时崩溃导致数据损坏
        let success = nsDict.write(to: plistPath, atomically: true)
        if success {
            print("成功保存城市数据到沙盒")
        } else {
            print("保存城市数据到沙盒失败")
        }
    }
    
    func loadCityDataFromPlist() -> [String: Any]? {
        guard FileManager.default.fileExists(atPath: plistPath.path) else {
            print("本地没有缓存citydata")
            return nil
        }
        
        if let nsDict = NSDictionary(contentsOf: plistPath) {
            return nsDict as? [String: Any]
        }
        
        return nil
    }
}
