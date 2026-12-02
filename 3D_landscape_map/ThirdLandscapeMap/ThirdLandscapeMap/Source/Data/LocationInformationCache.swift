//
//  LocationInformationCache.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/4/26.
//

import Foundation
import GRDB
import CoreLocation

/// 位置信息缓存模型
/// 用于GRDB数据库存储，与LocationInformationModel相互转换
struct LocationInformationCache: Codable {
    /// 唯一标识符
    var id: String
    
    /// 城市代码
    var cityCode: String?
    
    /// 城市名称
    var cityName: String?
    
    /// 行政区划代码
    var adCode: String?
    
    /// 位置名称
    var name: String?
    
    /// 详细地址
    var address: String?
    
    /// 纬度
    var latitude: Double?
    
    /// 经度
    var longitude: Double?
    
    /// 搜索关键词
    var keyword: String?
    
    /// 是否为当前位置
    var isCurrentLocation: Bool
    
    /// 创建时间戳
    var createdAt: Date
    
    /// 更新时间戳
    var updatedAt: Date
}

// MARK: - GRDB TableRecord

extension LocationInformationCache: TableRecord {
    static let databaseTableName = "location_information"
}

// MARK: - GRDB FetchableRecord

extension LocationInformationCache: FetchableRecord {
    init(row: Row) {
        id = row["id"]
        cityCode = row[/*cityCode*/"KeAHnnw0ZJ8tu1IzjMRODg==".dm_decrypt()]
        cityName = row["cityName"]
        adCode = row["adCode"]
        name = row[/*name*/"+sYAHKVbZPNzrKC7jMmNqg==".dm_decrypt()]
        address = row[/*address*/"kiwBvigT9AyPOvxBuI8f7A==".dm_decrypt()]
        latitude = row[/*latitude*/"6ngmyeUc/tsV6XOVD27tMQ==".zf_decrypt()]
        longitude = row[/*longitude*/"ms4FzCITJwV3IUkjJzjJ3w==".zf_decrypt()]
        keyword = row[/*keyword*/"0xaGuJyLMLVYVFra33tHIA==".dm_decrypt()]
        isCurrentLocation = row["isCurrentLocation"]
        createdAt = row["createdAt"]
        updatedAt = row["updatedAt"]
    }
}

// MARK: - GRDB PersistableRecord

extension LocationInformationCache: PersistableRecord {
    func encode(to container: inout PersistenceContainer) throws {
        container["id"] = id
        container[/*cityCode*/"KeAHnnw0ZJ8tu1IzjMRODg==".dm_decrypt()] = cityCode
        container["cityName"] = cityName
        container["adCode"] = adCode
        container[/*name*/"+sYAHKVbZPNzrKC7jMmNqg==".dm_decrypt()] = name
        container[/*address*/"kiwBvigT9AyPOvxBuI8f7A==".dm_decrypt()] = address
        container[/*latitude*/"6ngmyeUc/tsV6XOVD27tMQ==".zf_decrypt()] = latitude
        container[/*longitude*/"ms4FzCITJwV3IUkjJzjJ3w==".zf_decrypt()] = longitude
        container[/*keyword*/"0xaGuJyLMLVYVFra33tHIA==".dm_decrypt()] = keyword
        container["isCurrentLocation"] = isCurrentLocation
        container["createdAt"] = createdAt
        container["updatedAt"] = updatedAt
    }
}

// MARK: - 数据库迁移

extension LocationInformationCache {
    /// 创建数据库表
    static func createTable(in db: Database) throws {
        try db.create(table: databaseTableName, ifNotExists: true) { t in
            t.column("id", .text).primaryKey()
            t.column(/*cityCode*/"KeAHnnw0ZJ8tu1IzjMRODg==".dm_decrypt(), .text)
            t.column("cityName", .text)
            t.column("adCode", .text)
            t.column(/*name*/"+sYAHKVbZPNzrKC7jMmNqg==".dm_decrypt(), .text)
            t.column(/*address*/"kiwBvigT9AyPOvxBuI8f7A==".dm_decrypt(), .text)
            t.column(/*latitude*/"6ngmyeUc/tsV6XOVD27tMQ==".zf_decrypt(), .double)
            t.column(/*longitude*/"ms4FzCITJwV3IUkjJzjJ3w==".zf_decrypt(), .double)
            t.column(/*keyword*/"0xaGuJyLMLVYVFra33tHIA==".dm_decrypt(), .text)
            t.column("isCurrentLocation", .boolean).notNull().defaults(to: false)
            t.column("createdAt", .datetime).notNull()
            t.column("updatedAt", .datetime).notNull()
        }
    }
}

// MARK: - 模型转换

extension LocationInformationCache {
    /// 从LocationInformationModel创建缓存模型
    init(from model: LocationInformationModel) {
        self.id = model.id
        self.cityCode = model.cityCode
        self.cityName = model.cityName
        self.adCode = model.adCode
        self.name = model.name
        self.address = model.address
        self.latitude = model.coordinate?.latitude
        self.longitude = model.coordinate?.longitude
        self.keyword = model.keyword
        self.isCurrentLocation = model.isCurrentLocation
        let now = Date()
        self.createdAt = now
        self.updatedAt = now
    }
    
    /// 转换为LocationInformationModel
    func toLocationInformationModel() -> LocationInformationModel {
        var coordinate: CLLocationCoordinate2D?
        if let lat = latitude, let lon = longitude {
            coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lon)
        }
        
        return LocationInformationModel(
            id: id,
            name: name,
            address: address,
            coordinate: coordinate,
            cityCode: cityCode,
            cityName: cityName,
            adCode: adCode,
            keyword: keyword,
            isCurrentLocation: isCurrentLocation
        )
    }
}

