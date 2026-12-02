//
//  MeasureViewModel.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2025/12/29.
//

import Foundation
import AMapNaviKit

/// 测量视图模型
/// 负责管理测量点、计算周长和面积
class MeasureViewModel {
    
    // MARK: - Properties
    
    /// 当前测量点列表
    private(set) var measurementPoints: [MeasurePointModel] = []
    
    /// 撤销栈（存储已删除的点，用于恢复）
    private(set) var undoStack: [MeasurePointModel] = []
    
    /// 当前测量结果（周长和面积）
    private(set) var currentMeasurement: PolygonMeasurement?
    
    /// 多边形覆盖物（用于地图显示）
    private(set) var polygonOverlay: MAPolygon?
    
    /// 折线覆盖物（用于地图显示，当点数少于3个时）
    private(set) var polylineOverlay: MAPolyline?
    
    /// 测量结果改变回调
    var onMeasurementChanged: ((PolygonMeasurement) -> Void)?
    
    // MARK: - 向后兼容属性（已废弃）
    
    /// 存储屏幕上已有的坐标点（已废弃，请使用 measurementPoints）
    @available(*, deprecated, renamed: "measurementPoints")
    var points: [MeasurePointModel] {
        get { return measurementPoints }
        set { measurementPoints = newValue }
    }
    
    /// 存储已删除的点（已废弃，请使用 undoStack）
    @available(*, deprecated, renamed: "undoStack")
    var removedPoints: [MeasurePointModel] {
        get { return undoStack }
        set { undoStack = newValue }
    }
    
    /// 存储周长和面积（已废弃，请使用 currentMeasurement）
    @available(*, deprecated, renamed: "currentMeasurement")
    var polygonMeasurement: PolygonMeasurement? {
        get { return currentMeasurement }
        set { currentMeasurement = newValue }
    }
    
    /// 图形（已废弃，请使用 polygonOverlay）
    @available(*, deprecated, renamed: "polygonOverlay")
    var polygon: MAPolygon? {
        get { return polygonOverlay }
        set { polygonOverlay = newValue }
    }
    
    /// 连线（已废弃，请使用 polylineOverlay）
    @available(*, deprecated, renamed: "polylineOverlay")
    var polyline: MAPolyline? {
        get { return polylineOverlay }
        set { polylineOverlay = newValue }
    }
    
    // MARK: - Initialization
    
    init() {
        TLLog("📐 MeasureViewModel 初始化")
    }
    
    // MARK: - Public Methods - 点管理
    
    /// 添加测量点
    /// - Parameter point: 测量点模型
    func addMeasurementPoint(_ point: MeasurePointModel) {
        measurementPoints.append(point)
        undoStack.removeAll() // 添加新点时清空撤销栈
        AnalyticsManager.track { builder in
            builder.withActivityTitle(/*测亩*/"RavBo+//cJKJMCdfGp2pAw==".dm_decrypt())
            builder.withActivityStatus(/*添加测量点*/"gpjjMtsbuyNJD+efZ7SxUw==".dm_decrypt())
        }
        TLLog("✅ 添加测量点 [\(measurementPoints.count)] - 坐标: (\(point.coordinate.latitude), \(point.coordinate.longitude))")
    }
    
    /// 撤销最后一个测量点
    /// - Returns: 被撤销的点，如果无点可撤销则返回 nil
    @discardableResult
    func undoLastPoint() -> MeasurePointModel? {
        guard !measurementPoints.isEmpty else {
            TLLog("⚠️ 无测量点可撤销")
            return nil
        }
        
        let removedPoint = measurementPoints.removeLast()
        undoStack.append(removedPoint)
        
        TLLog("↩️ 撤销测量点 [剩余: \(measurementPoints.count)] - 坐标: (\(removedPoint.coordinate.latitude), \(removedPoint.coordinate.longitude))")
        
        return removedPoint
    }
    
    /// 恢复最后一个被撤销的点
    /// - Returns: 恢复的点，如果无点可恢复则返回 nil
    @discardableResult
    func redoLastPoint() -> MeasurePointModel? {
        guard !undoStack.isEmpty else {
            TLLog("⚠️ 无测量点可恢复")
            return nil
        }
        
        let restoredPoint = undoStack.removeLast()
        measurementPoints.append(restoredPoint)
        
        TLLog("↪️ 恢复测量点 [当前: \(measurementPoints.count)] - 坐标: (\(restoredPoint.coordinate.latitude), \(restoredPoint.coordinate.longitude))")
        
        return restoredPoint
    }
    
    /// 清空所有测量点
    func clearAllPoints() {
        let count = measurementPoints.count
        measurementPoints.removeAll()
        undoStack.removeAll()
        
        //清空UI变化
        let emptyMeasurement = PolygonMeasurement(perimeter: 0, area: 0)
        currentMeasurement = emptyMeasurement
        onMeasurementChanged?(emptyMeasurement)
        
        TLLog("🗑️ 清空所有测量点 [已删除: \(count) 个]")
    }
    
    // MARK: - Public Methods - 测量计算
    
    /// 计算并更新测量结果
    /// - Parameter coordinates: 坐标数组
    func updateMeasurement(with coordinates: [CLLocationCoordinate2D]) {
        let measurement = calculateMeasurementResult(coordinates: coordinates)
        currentMeasurement = measurement
        
        TLLog("📊 更新测量结果 - 周长: \(String(format: "%.2f", measurement.perimeter))m, 面积: \(String(format: "%.2f", measurement.area))m²")
        
        onMeasurementChanged?(measurement)
    }
    
    /// 计算测量结果
    /// - Parameter coordinates: 坐标数组
    /// - Returns: 测量结果
    func calculateMeasurementResult(coordinates: [CLLocationCoordinate2D]) -> PolygonMeasurement {
        guard coordinates.count >= 2 else {
            TLLog("⚠️ 坐标点数量不足，无法计算测量结果 [数量: \(coordinates.count)]")
            return PolygonMeasurement(perimeter: 0, area: 0)
        }
        
        if coordinates.count == 2 {
            // 两点之间只计算距离
            let distance = calculateDistanceBetween(
                from: coordinates[0],
                to: coordinates[1]
            )
            let measurement = PolygonMeasurement(perimeter: distance, area: 0)
            
            TLLog("📏 两点测量 - 距离: \(String(format: "%.2f", distance))m")
            return measurement
        }
        
        // 三点及以上计算多边形周长和面积
        let perimeter = calculatePolygonPerimeter(coordinates: coordinates)
        let area = calculatePolygonArea(coordinates: coordinates)
        let measurement = PolygonMeasurement(perimeter: perimeter, area: area)
        
        TLLog("📐 多边形测量 - 点数: \(coordinates.count), 周长: \(String(format: "%.2f", perimeter))m, 面积: \(String(format: "%.2f", area))m²")
        
        return measurement
    }
    
    // MARK: - Public Methods - 覆盖物管理
    
    /// 设置多边形覆盖物
    /// - Parameter polygon: 多边形覆盖物
    func setPolygonOverlay(_ polygon: MAPolygon?) {
        polygonOverlay = polygon
        if polygon != nil {
            TLLog("🔷 设置多边形覆盖物")
        } else {
            TLLog("🔷 清除多边形覆盖物")
        }
    }
    
    /// 设置折线覆盖物
    /// - Parameter polyline: 折线覆盖物
    func setPolylineOverlay(_ polyline: MAPolyline?) {
        polylineOverlay = polyline
        if polyline != nil {
            TLLog("📏 设置折线覆盖物")
        } else {
            TLLog("📏 清除折线覆盖物")
        }
    }
    
    // MARK: - Private Methods - 距离计算
    
    /// 计算两点之间的距离
    /// - Parameters:
    ///   - from: 起始坐标
    ///   - to: 结束坐标
    /// - Returns: 距离（米）
    private func calculateDistanceBetween(
        from: CLLocationCoordinate2D,
        to: CLLocationCoordinate2D
    ) -> Double {
        let location1 = CLLocation(latitude: from.latitude, longitude: from.longitude)
        let location2 = CLLocation(latitude: to.latitude, longitude: to.longitude)
        let distance = location1.distance(from: location2)
        
        return distance
    }
    
    // MARK: - Private Methods - 多边形计算
    
    /// 计算多边形周长
    /// - Parameter coordinates: 坐标数组
    /// - Returns: 周长（米）
    private func calculatePolygonPerimeter(coordinates: [CLLocationCoordinate2D]) -> Double {
        guard coordinates.count >= 3 else {
            return 0
        }
        
        var totalPerimeter: Double = 0
        
        for i in 0..<coordinates.count {
            let current = coordinates[i]
            let next = coordinates[(i + 1) % coordinates.count]
            let segmentDistance = calculateDistanceBetween(from: current, to: next)
            totalPerimeter += segmentDistance
        }
        
        return totalPerimeter
    }
    
    /// 计算多边形面积（使用球面几何）
    /// - Parameter coordinates: 坐标数组
    /// - Returns: 面积（平方米）
    private func calculatePolygonArea(coordinates: [CLLocationCoordinate2D]) -> Double {
        guard coordinates.count >= 3 else {
            return 0
        }
        
        let earthRadius: Double = 6371000.0 // 地球半径（米）
        var accumulatedArea: Double = 0
        let pointCount = coordinates.count
        
        for i in 0..<pointCount {
            let j = (i + 1) % pointCount
            
            // 转换为弧度
            let lat1Radians = coordinates[i].latitude * .pi / 180.0
            let lon1Radians = coordinates[i].longitude * .pi / 180.0
            let lon2Radians = coordinates[j].longitude * .pi / 180.0
            
            // 球面几何面积计算
            accumulatedArea += (lon2Radians - lon1Radians) * sin(lat1Radians)
        }
        
        // 计算最终面积
        let finalArea = abs(accumulatedArea * earthRadius * earthRadius / 2.0)
        
        return finalArea
    }
    
    // MARK: - 向后兼容方法（已废弃）
    
    /// 添加坐标点（已废弃，请使用 addMeasurementPoint）
    @available(*, deprecated, renamed: "addMeasurementPoint")
    func addCoordinatePoint(point: MeasurePointModel) {
        addMeasurementPoint(point)
    }
    
    /// 后退坐标点（已废弃，请使用 undoLastPoint）
    /// - Parameter point: 要删除的点（已忽略，实际删除最后一个点）
    @available(*, deprecated, renamed: "undoLastPoint")
    func removeCoordinatePoint(point: MeasurePointModel) {
        TLLog("⚠️ removeCoordinatePoint 已废弃，请使用 undoLastPoint")
        _ = undoLastPoint()
    }
    
    /// 恢复坐标点（已废弃，请使用 redoLastPoint）
    /// - Parameter point: 要恢复的点（已忽略，实际恢复最后一个被撤销的点）
    @available(*, deprecated, renamed: "redoLastPoint")
    func redoCoordinatePoint(point: MeasurePointModel) {
        TLLog("⚠️ redoCoordinatePoint 已废弃，请使用 redoLastPoint")
        _ = redoLastPoint()
    }
    
    /// 清空坐标点（已废弃，请使用 clearAllPoints）
    @available(*, deprecated, renamed: "clearAllPoints")
    func removeAllCoordinatePoint() {
        clearAllPoints()
    }
    
    /// 计算多边形的周长和面积（已废弃，请使用 updateMeasurement）
    @available(*, deprecated, renamed: "updateMeasurement")
    func calculatePolygonMeasurement(on coordinates: [CLLocationCoordinate2D]) {
        updateMeasurement(with: coordinates)
    }
    
    /// 计算多边形的周长和面积（已废弃，请使用 calculateMeasurementResult）
    @available(*, deprecated, renamed: "calculateMeasurementResult")
    func calculatePolygonMeasurement(coordinates: [CLLocationCoordinate2D]) -> PolygonMeasurement {
        return calculateMeasurementResult(coordinates: coordinates)
    }
    
    /// 计算周长（已废弃，请使用 calculateDistanceBetween）
    @available(*, deprecated, renamed: "calculateDistanceBetween")
    func calculateDistance(coord1: CLLocationCoordinate2D, coord2: CLLocationCoordinate2D) -> Double {
        return calculateDistanceBetween(from: coord1, to: coord2)
    }
    
    /// 计算球面多边形面积（已废弃，请使用 calculatePolygonArea）
    @available(*, deprecated, renamed: "calculatePolygonArea")
    func calculateSphericalArea(coordinates: [CLLocationCoordinate2D]) -> Double {
        return calculatePolygonArea(coordinates: coordinates)
    }
}

//多边形结果结构体
struct PolygonMeasurement {
    let perimeter: Double //周长(m)
    let area: Double //面积(m2)平方
}
