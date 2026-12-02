//
//  MeasureMapView.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2025/12/29.
//

import UIKit
import AMapNaviKit

class MeasureMapView: UIView {
    
    //地图(set)外部可以读取，但是只有内部可以修改
    private(set) lazy var mapView: MAMapView = {
        let mapView = MAMapView()
        mapView.delegate = self
        //不展示比例尺
        mapView.showsScale = false
        //自动布局掩码（当父视图大小变化时，地图会自动伸缩以天聪宽度和高度
        mapView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        //地图类型.standard（街道）, .satellite（卫星）, .standarNight(夜间）
        mapView.mapType = .satellite
        //缩放级别：设置初始的方法程度
        mapView.zoomLevel = 16
        return mapView
    }()
    
    private var viewModel = MeasureViewModel()
    
    var onMeasurementUpdate: ((PolygonMeasurement) -> Void)? {
        didSet {
            viewModel.onMeasurementChanged = onMeasurementUpdate
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.addSubview(mapView)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        mapView.frame = self.bounds
        mapView.userTrackingMode = .follow
    }
    
    //添加
    func addSingleMeasureAnnotation(_ item: MeasurePointModel) {
        let annotation = MeasurePointAnnotation() //地图标注
        annotation.point = item //赋值给Model坐标
        annotation.coordinate = item.coordinate //Model坐标给标注赋值
        mapView.addAnnotation(annotation) //给地图加上标注
        viewModel.addCoordinatePoint(point: item) //VM对数据进行修改
        drawPolygon() //绘制
    }
    
    //删除
    func removeSingleMeasureAnnotation() {
        //获取最后一个坐标
        guard let lastModelPoint = viewModel.points.last else { return }
        //获取最后一个标注
        let lastAnnotation = mapView.annotations.compactMap{ $0 as? MeasurePointAnnotation}.first { an in
            return an.point?.id == lastModelPoint.id
        }
        if let annotation = lastAnnotation {
            //删除地图上的标注
            mapView.removeAnnotation(annotation)
        }
        //删除数据模型里的坐标点
        viewModel.removeCoordinatePoint(point: lastModelPoint)
        drawPolygon()
    }
    
    //恢复
    func redoSingleAnnotation() {
        //创建一个标注
        let annotation = MeasurePointAnnotation()
        //获取最后一个坐标
        guard let annotationPoint = viewModel.removedPoints.last else { return }
        annotation.point = annotationPoint
        annotation.coordinate = annotationPoint.coordinate
        mapView.addAnnotation(annotation)
        viewModel.redoCoordinatePoint(point: annotationPoint)
        drawPolygon()
    }
    
    //清空坐标点
    func removeAllAnnotation() {
        viewModel.removeAllCoordinatePoint()
        let allAnnotations = mapView.annotations.compactMap{ $0 as? MeasurePointAnnotation}
        mapView.removeAnnotations(allAnnotations)
        removePolygon()
    }
    
    //画图
    func drawPolygon() {
        self.removePolygon() //先清除旧图
        let coordinates = viewModel.points.compactMap{
            $0.coordinate
        } //获取已存在的坐标点
        //计算周长和面积
        viewModel.calculatePolygonMeasurement(on: coordinates)
        guard viewModel.points.count >= 3 else {
            drawPolyline(coordinates: coordinates)
            return
        } //如果点没有超过3个就画线
        let polygon = createPolygon(coordinates: coordinates)
        mapView.add(polygon)
        viewModel.polygon = polygon
    }
    
    //画线
    func drawPolyline(coordinates: [CLLocationCoordinate2D]) {
        guard coordinates.count > 1 && coordinates.count < 3 else { return
        }
        let polyline = createPolyline(coordinates: coordinates)
        viewModel.polyline = polyline
        mapView.add(polyline)
    }
    
    //创建线条
    func createPolyline(coordinates: [CLLocationCoordinate2D]) -> MAPolyline? {
        var mutableCoordinates = coordinates // 创建可变副本
        return MAPolyline(coordinates: &mutableCoordinates, count: UInt(mutableCoordinates.count)) //返回创建的线段
    }
    
    //创建多边形
    func createPolygon(coordinates: [CLLocationCoordinate2D]) -> MAPolygon? {
        var coords = coordinates // 创建可变副本
        return coords.withUnsafeMutableBytes { mutableRawBufferPointer in
            guard let baseAddress = mutableRawBufferPointer.baseAddress else {return nil}
            let mutablpointer = baseAddress.assumingMemoryBound(to: CLLocationCoordinate2D.self)
            return MAPolygon(coordinates: mutablpointer, count: UInt(coordinates.count))
        }
    }
    //移除多边形
    private func removePolygon() {
        if let polygon = viewModel.polygon {
            mapView.remove(polygon)
            viewModel.polygon = nil
        }
        removePolyline()
    }
    
    //移除线条
    private func removePolyline() {
        if let polyline = viewModel.polyline {
            mapView.remove(polyline)
            viewModel.polyline = nil
        }
    }
    
    
    
}


extension MeasureMapView: MAMapViewDelegate {
    func mapView(_ mapView: MAMapView!, didSingleTappedAt coordinate: CLLocationCoordinate2D) {
        //点击地图获取到坐标点
        let item = MeasurePointModel(coordinate: coordinate)
        self.addSingleMeasureAnnotation(item)
    }
    
    func mapView(_ mapView: MAMapView!, rendererFor overlay: (any MAOverlay)!) -> MAOverlayRenderer! {
        if let polyline = overlay as? MAPolyline {
            let renderer =  MAPolylineRenderer(polyline: polyline)
            renderer?.lineWidth = 2
            renderer?.strokeColor = UIColor(red: 0, green: 0.817, blue: 1, alpha: 1)
            return renderer
        }
        if let polygon = overlay as? MAPolygon {
            let renderer = MAPolygonRenderer(polygon: polygon)
            renderer?.fillColor = UIColor(red: 0.13, green: 0.71, blue: 1, alpha: 0.3)
            renderer?.strokeColor = UIColor(red: 0.13, green: 0.71, blue: 1, alpha: 1.0)
            renderer?.lineWidth = 2
            renderer?.lineJoinType = kMALineJoinRound
            renderer?.lineCapType = kMALineCapRound
            return renderer
        }
        return nil
    }
    
    func mapView(_ mapView: MAMapView!, viewFor annotation: (any MAAnnotation)!) -> MAAnnotationView! {
        if let measureAnno = annotation as? MeasurePointAnnotation {
            let reuseID = "MeasureBubbleAnnotation"
            //从缓存池获取
            var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: reuseID) as? MeasureAnnotationView
            
            if annotationView == nil {
                //如果缓存池没有，就新建
                annotationView = MeasureAnnotationView(annotation: measureAnno, reuseIdentifier: reuseID)
            }
            //刷新
            annotationView?.annotation = measureAnno
            
            return annotationView
        }
        return nil
    }
}

