//
//  LookMapViewStateModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/9/26.
//

import Foundation

/// 地图视图状态模型
/// 用于解析和存储地图视角相关的 JSON 数据
struct LookMapViewStateModel: Codable {
    
    /// 经度
    var longitude: Double = 0
    
    /// 纬度
    var latitude: Double = 0
    
    /// 高度
    var height: Double = 0
    
    /// 航向（弧度）
    var heading: Double = 0
    
    /// 俯仰角（弧度）
    var pitch: Double = 0
    
    /// 翻滚角（弧度）
    var roll: Double = 0
    
    /// 航向角度（度）
    var headingDegrees: Double = 0
    
    /// 俯仰角度（度）
    var pitchDegrees: Double = 0
    
    /// 翻滚角度（度）
    var rollDegrees: Double = 0
    
    /// 视图模式（如："3D"）
    var viewMode: String = ""
    
    /// 地形是否启用
    var terrainEnabled: Bool = false
    
    // MARK: - Initialization
    
    enum CodingKeys: CodingKey{
        case longitude
        case latitude
        case height
        case heading
        case pitch
        case roll
        case headingDegrees
        case pitchDegrees
        case rollDegrees
        case viewMode
        case terrainEnabled
    }
    
    init() {}
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        longitude = (try? container.decode(Double.self, forKey: .longitude)) ?? 0
        latitude = (try? container.decode(Double.self, forKey: .latitude)) ?? 0
        height = (try? container.decode(Double.self, forKey: .height)) ?? 0
        heading = (try? container.decode(Double.self, forKey: .heading)) ?? 0
        pitch = (try? container.decode(Double.self, forKey: .pitch)) ?? 0
        roll = (try? container.decode(Double.self, forKey: .roll)) ?? 0
        headingDegrees = (try? container.decode(Double.self, forKey: .headingDegrees)) ?? 0
        pitchDegrees = (try? container.decode(Double.self, forKey: .pitchDegrees)) ?? 0
        rollDegrees = (try? container.decode(Double.self, forKey: .rollDegrees)) ?? 0
        viewMode = (try? container.decode(String.self, forKey: .viewMode)) ?? ""
        terrainEnabled = (try? container.decode(Bool.self, forKey: .terrainEnabled)) ?? false
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(longitude, forKey: .longitude)
        try container.encode(latitude, forKey: .latitude)
        try container.encode(height, forKey: .height)
        try container.encode(heading, forKey: .heading)
        try container.encode(pitch, forKey: .pitch)
        try container.encode(roll, forKey: .roll)
        try container.encode(headingDegrees, forKey: .headingDegrees)
        try container.encode(pitchDegrees, forKey: .pitchDegrees)
        try container.encode(rollDegrees, forKey: .rollDegrees)
        try container.encode(viewMode, forKey: .viewMode)
        try container.encode(terrainEnabled, forKey: .terrainEnabled)
    }
    
    // MARK: - Dictionary Conversion
    
    /// 转成字典
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [:]
        
        dict[/*longitude*/"ms4FzCITJwV3IUkjJzjJ3w==".zf_decrypt()] = longitude
        dict[/*latitude*/"6ngmyeUc/tsV6XOVD27tMQ==".zf_decrypt()] = latitude
        dict[/*height*/"19kuEVqc27MU1e4FkL2FWA==".zf_decrypt()] = height
        dict["heading"] = heading
        dict["pitch"] = pitch
        dict["roll"] = roll
        dict["headingDegrees"] = headingDegrees
        dict["pitchDegrees"] = pitchDegrees
        dict["rollDegrees"] = rollDegrees
        dict["viewMode"] = viewMode
        dict["terrainEnabled"] = terrainEnabled
        
        return dict
    }
    
    static func updateViewMode(jsonStr: String, viewMode: String) -> String{
        var dict = jsonStr.sdk_toDictionary()
        dict?["viewMode"] = viewMode
        return dict?.sdk_jsonString() ?? ""
    }
    
    /// 转成字典字符串（JSON 字符串）
    func toDictionaryString() -> String? {
        guard let jsonData = try? JSONSerialization.data(withJSONObject: toDictionary(), options: []) else {
            return nil
        }
        return String(data: jsonData, encoding: .utf8)
    }
    
    /// 从字典创建模型
    static func fromDictionary(_ dictionary: [String: Any]) -> LookMapViewStateModel? {
        guard let jsonData = try? JSONSerialization.data(withJSONObject: dictionary, options: []) else {
            return nil
        }
        let decoder = JSONDecoder()
        return try? decoder.decode(LookMapViewStateModel.self, from: jsonData)
    }
    
    /// 从 JSON 字符串创建模型
    static func fromJSONString(_ jsonString: String) -> LookMapViewStateModel? {
        guard let jsonData = jsonString.data(using: .utf8) else {
            return nil
        }
        let decoder = JSONDecoder()
        return try? decoder.decode(LookMapViewStateModel.self, from: jsonData)
    }
}
