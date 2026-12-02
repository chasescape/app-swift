//
//  LocationInformationModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/31/25.
//

import Foundation
import CoreLocation

/// 位置信息模型
/// 用于存储POI（兴趣点）的详细信息，包括地理位置、城市信息、业务属性等
public class LocationInformationModel {
    
    // MARK: - 基础标识
    
    /// 唯一标识符
    public var id: String
    
    // MARK: - 行政区域信息
    
    /// 城市代码
    public var cityCode: String?
    
    /// 城市名称
    public var cityName: String?
    
    /// 行政区划代码
    public var adCode: String?
    
    // MARK: - 地理位置信息
    
    /// 位置名称
    public var name: String?
    
    /// 详细地址
    public var address: String?
    
    /// 地理坐标（修复拼写错误：coorniate -> coordinate）
    public var coordinate: CLLocationCoordinate2D?
    
    // MARK: - 搜索相关
    
    /// 搜索关键词
    public var keyword: String?
    
    // MARK: - 状态标识
    
    /// 是否为当前位置
    public var isCurrentLocation: Bool
    
    public var initHeight: Double?
    
    // MARK: - 初始化方法
    
    /// 初始化位置信息模型
    /// - Parameters:
    ///   - id: 唯一标识符，默认为UUID
    ///   - name: 位置名称
    ///   - address: 详细地址
    ///   - coordinate: 地理坐标
    ///   - cityCode: 城市代码
    ///   - cityName: 城市名称
    ///   - adCode: 行政区划代码
    ///   - keyword: 搜索关键词
    ///   - isCurrentLocation: 是否为当前位置
    ///   - matchType: POI匹配类型
    ///   - coverImageURL: 封面图片URL
    ///   - price: 价格信息
    ///   - distance: 距离信息
    ///   - fishType: 鱼类信息
    public init(
        id: String = UUID().uuidString,
        name: String? = nil,
        address: String? = nil,
        coordinate: CLLocationCoordinate2D? = nil,
        cityCode: String? = nil,
        cityName: String? = nil,
        adCode: String? = nil,
        keyword: String? = nil,
        isCurrentLocation: Bool = false,
        initHeight: Double? = nil
    ) {
        self.id = id
        self.name = name
        self.address = address
        self.coordinate = coordinate
        self.cityCode = cityCode
        self.cityName = cityName
        self.adCode = adCode
        self.keyword = keyword
        self.isCurrentLocation = isCurrentLocation
        self.initHeight = initHeight
    }
    
    // MARK: - 便利初始化器
    
    /// 从坐标创建位置信息模型
    /// - Parameters:
    ///   - coordinate: 地理坐标
    ///   - name: 位置名称
    ///   - address: 详细地址
    public convenience init(
        coordinate: CLLocationCoordinate2D,
        name: String? = nil,
        address: String? = nil
    ) {
        self.init(
            name: name,
            address: address,
            coordinate: coordinate
        )
    }
}

// MARK: - 扩展方法

extension LocationInformationModel {
    
    /// 未授权时默认位置（天安门）
    public static let initLocation = LocationInformationModel(
        name: /*天安门*/"mKLU4DHqRL+KcX7okum1cQ==".dm_decrypt(),
        address: /*天安门广场*/"0lJP/H6eIk5kp1j5s9FcWg==".dm_decrypt(),
        coordinate: .initCoordinate,
        cityCode: /*110000*/"MoQSGpTOzTmsfivBOcrsbQ==".dm_decrypt(),
        cityName: /*北京市*/"Jl5lqgZhyn96AgHqj/mLSg==".dm_decrypt(),
        adCode: /*110101*/"yKj4ESvd8CbDgim6ydBS4A==".dm_decrypt(),
        isCurrentLocation: true,
        initHeight: 10000
    )
    
    /// 检查是否包含有效的坐标信息
    public var hasValidCoordinate: Bool {
        guard let coordinate = coordinate else { return false }
        return CLLocationCoordinate2DIsValid(coordinate)
    }
    
    /// 检查是否包含完整的基础信息
    public var hasBasicInfo: Bool {
        return name != nil && address != nil && hasValidCoordinate
    }
}

// MARK: - CLLocationCoordinate2D 扩展

extension CLLocationCoordinate2D {
    /// 默认坐标（天安门）
    public static let initCoordinate = CLLocationCoordinate2D(
        latitude: 39.9042,
        longitude: 116.4074
    )
}

// MARK: - NearPOIMatchType 枚举定义（如果尚未定义）

/// POI匹配类型枚举
public enum NearPOIMatchType {
    case exact      // 精确匹配
    case fuzzy      // 模糊匹配
    case nearby     // 附近匹配
}
