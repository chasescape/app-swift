//
//  CoordinateConverter.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 3/4/26.
//

import Foundation
import CoreLocation

/// 坐标系转换工具类
/// 支持 WGS-84 (国际标准/GPS) 与 GCJ-02 (火星坐标系/高德、腾讯、谷歌中国) 互转
public class CoordinateConverter: NSObject {
    
    // MARK: - 常量定义
    private static let a = 6378245.0              // 克拉索夫斯基椭球体长半轴
    private static let ee = 0.00669342162296594323 // 克拉索夫斯基椭球体第一偏心率平方
    
    // 中国范围边界
    private static let RANGE_LON_MIN = 72.004
    private static let RANGE_LON_MAX = 137.8347
    private static let RANGE_LAT_MIN = 0.8293
    private static let RANGE_LAT_MAX = 55.8271
    
    // MARK: - 公开方法
    
    /// WGS-84 转 GCJ-02 (国际标准GPS坐标 → 火星坐标)
    /// - Parameter wgsLoc: WGS-84 坐标
    /// - Returns: GCJ-02 坐标
    public static func wgs84ToGcj02(_ wgsLoc: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
        // 如果在中国范围外，直接返回原坐标
        if outOfChina(wgsLoc) {
            return wgsLoc
        }
        
        var dLat = transformLat(wgsLoc.longitude - 105.0, y: wgsLoc.latitude - 35.0)
        var dLon = transformLon(wgsLoc.longitude - 105.0, y: wgsLoc.latitude - 35.0)
        
        let radLat = wgsLoc.latitude / 180.0 * .pi
        var magic = sin(radLat)
        magic = 1 - ee * magic * magic
        let sqrtMagic = sqrt(magic)
        
        dLat = (dLat * 180.0) / ((a * (1 - ee)) / (magic * sqrtMagic) * .pi)
        dLon = (dLon * 180.0) / (a / sqrtMagic * cos(radLat) * .pi)
        
        return CLLocationCoordinate2D(
            latitude: wgsLoc.latitude + dLat,
            longitude: wgsLoc.longitude + dLon
        )
    }
    
    /// GCJ-02 转 WGS-84 (火星坐标 → 国际标准GPS坐标)
    /// - Note: 此方法有1-2米左右的误差，通过迭代算法提高精度 [citation:8]
    /// - Parameter gcjLoc: GCJ-02 坐标
    /// - Returns: WGS-84 坐标
    public static func gcj02ToWgs84(_ gcjLoc: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
        // 如果在中国范围外，直接返回原坐标
        if outOfChina(gcjLoc) {
            return gcjLoc
        }
        
        // 使用迭代法逼近真实值
        var wgsLoc = gcjLoc
        var dLoc = wgs84ToGcj02(wgsLoc)
        
        var maxIter = 10 // 最大迭代次数
        while maxIter > 0 {
            let latDiff = dLoc.latitude - gcjLoc.latitude
            let lonDiff = dLoc.longitude - gcjLoc.longitude
            
            if fabs(latDiff) < 1e-9 && fabs(lonDiff) < 1e-9 {
                break
            }
            
            wgsLoc = CLLocationCoordinate2D(
                latitude: wgsLoc.latitude - latDiff,
                longitude: wgsLoc.longitude - lonDiff
            )
            dLoc = wgs84ToGcj02(wgsLoc)
            maxIter -= 1
        }
        
        return wgsLoc
    }
    
    /// 快速转换 GCJ-02 转 WGS-84 (一次计算，精度稍低但速度快)
    /// - Parameter gcjLoc: GCJ-02 坐标
    /// - Returns: WGS-84 坐标
    public static func gcj02ToWgs84Fast(_ gcjLoc: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
        if outOfChina(gcjLoc) {
            return gcjLoc
        }
        
        let wgsLoc = wgs84ToGcj02(gcjLoc)
        return CLLocationCoordinate2D(
            latitude: gcjLoc.latitude * 2 - wgsLoc.latitude,
            longitude: gcjLoc.longitude * 2 - wgsLoc.longitude
        )
    }
    
    // MARK: - 辅助方法
    
    /// 判断坐标是否在中国范围外 [citation:2][citation:8]
    static func outOfChina(_ coordinate: CLLocationCoordinate2D) -> Bool {
        let lon = coordinate.longitude
        let lat = coordinate.latitude
        
        if lon < RANGE_LON_MIN || lon > RANGE_LON_MAX {
            return true
        }
        if lat < RANGE_LAT_MIN || lat > RANGE_LAT_MAX {
            return true
        }
        return false
    }
    
    /// 纬度偏移量计算 [citation:2][citation:8]
    private static func transformLat(_ x: Double, y: Double) -> Double {
        var ret = -100.0 + 2.0 * x + 3.0 * y + 0.2 * y * y + 0.1 * x * y + 0.2 * sqrt(fabs(x))
        ret += (20.0 * sin(6.0 * x * .pi) + 20.0 * sin(2.0 * x * .pi)) * 2.0 / 3.0
        ret += (20.0 * sin(y * .pi) + 40.0 * sin(y / 3.0 * .pi)) * 2.0 / 3.0
        ret += (160.0 * sin(y / 12.0 * .pi) + 320.0 * sin(y * .pi / 30.0)) * 2.0 / 3.0
        return ret
    }
    
    /// 经度偏移量计算 [citation:2][citation:8]
    private static func transformLon(_ x: Double, y: Double) -> Double {
        var ret = 300.0 + x + 2.0 * y + 0.1 * x * x + 0.1 * x * y + 0.1 * sqrt(fabs(x))
        ret += (20.0 * sin(6.0 * x * .pi) + 20.0 * sin(2.0 * x * .pi)) * 2.0 / 3.0
        ret += (20.0 * sin(x * .pi) + 40.0 * sin(x / 3.0 * .pi)) * 2.0 / 3.0
        ret += (150.0 * sin(x / 12.0 * .pi) + 300.0 * sin(x / 30.0 * .pi)) * 2.0 / 3.0
        return ret
    }
}

// MARK: - CLLocationCoordinate2D 扩展，方便调用
public extension CLLocationCoordinate2D {
    
    /// 将当前坐标从 WGS-84 转换为 GCJ-02 (适用于中科星图 → 高德)
    var toGcj02: CLLocationCoordinate2D {
        return CoordinateConverter.wgs84ToGcj02(self)
    }
    
    /// 将当前坐标从 GCJ-02 转换为 WGS-84 (适用于高德 → 中科星图)
    var toWgs84: CLLocationCoordinate2D {
        return CoordinateConverter.gcj02ToWgs84(self)
    }
    
    /// 快速转换为 WGS-84 (精度稍低但速度快)
    var toWgs84Fast: CLLocationCoordinate2D {
        return CoordinateConverter.gcj02ToWgs84Fast(self)
    }
    
    /// 判断坐标是否在中国大陆范围
    var isInChina: Bool {
        return !CoordinateConverter.outOfChina(self)
    }
}
