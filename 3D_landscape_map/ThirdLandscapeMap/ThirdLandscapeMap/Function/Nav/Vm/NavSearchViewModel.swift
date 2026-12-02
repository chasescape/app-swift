//
//  NavSearchViewModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/4/26.
//

import Foundation
import AMapSearchKit
import CoreLocation

/// 导航搜索ViewModel
/// 负责POI搜索功能
class NavSearchViewModel: NSObject {
    
    // MARK: - Properties
    
    /// 高德搜索API
    private lazy var searchAPI: AMapSearchAPI? = {
        let api = AMapSearchAPI()
        api?.delegate = self
        return api
    }()
    
    private lazy var serverAPI: NavSearchFromServer = {
        let server = NavSearchFromServer()
        return server
    }()
    
    /// POI搜索回调
    private var poiSearchCompletion: ((Result<[LocationInformationModel], Error>) -> Void)?
    
    /// 当前搜索关键词
    private var currentKeyword: String?
    private var mapKeyIsLimit = false
    private var lastServerTask: DispatchWorkItem?
    
    var location: LocationInformationModel = .initLocation
    
    var isOrigin = false
    var origin: LocationInformationModel?
    var destination: LocationInformationModel?
    
    // MARK: - Initialization
    
    override init() {
        super.init()
    }
    
    // MARK: - 获取搜索记录
    func fetchHistoryItems() async -> [LocationInformationModel]{
        let models = try? LocationInformationDAO.shared.queryAll()
        models?.forEach( { $0.keyword = nil } )
        return models ?? []
    }
    
    // MARK: - 添加搜索记录
    func addSearchHistory(_ item: LocationInformationModel){
        let _ = try? LocationInformationDAO.shared.insert(item)
    }
    
    // MARK: - 删除搜索记录
    func deleteAllSearchHistory(){
        let _ = try? LocationInformationDAO.shared.deleteAll()
    }
    
    // MARK: - Public Methods
    
    /// 根据关键词搜索POI
    /// - Parameters:
    ///   - keyword: 搜索关键词
    ///   - city: 城市名称（可选），可选值：cityname（中文或中文全拼）、citycode、adcode
    ///   - cityLimit: 是否强制城市限制，默认false
    ///   - location: 中心点坐标（可选），用于距离排序
    ///   - page: 当前页数，默认1
    ///   - offset: 每页记录数，默认20
    ///   - completion: 完成回调
    func searchPOI(
        keyword: String,
        location: CLLocationCoordinate2D? = nil,
        page: Int = 1,
        offset: Int = 20,
        completion: @escaping (Result<[LocationInformationModel], Error>) -> Void
    ) {
        lastServerTask?.cancel()
        lastServerTask = nil
        
        let task = DispatchWorkItem { [weak self] in
            self?.internalSearchPOI(
                keyword: keyword,
                location: location,
                completion: completion
            )
        }
        lastServerTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7, execute: task)
    }
    
    /// 取消所有搜索请求
    func cancelAllRequests() {
        searchAPI?.cancelAllRequests()
        poiSearchCompletion = nil
    }
    
    private func internalSearchPOI(
        keyword: String,
        city: String? = nil,
        cityLimit: Bool = false,
        location: CLLocationCoordinate2D? = nil,
        completion: @escaping (Result<[LocationInformationModel], Error>) -> Void
    ){
        guard !keyword.isEmpty else {
            completion(.failure(POISearchError.emptyKeyword))
            return
        }
        
        guard let api = searchAPI else {
            completion(.failure(POISearchError.searchAPINotAvailable))
            return
        }
        
        if !self.mapKeyIsLimit && DebugSettingsManager.shared.shouldSimulateMapKeyLimit{
            self.mapKeyIsLimit = true
            self.uploadMapKeyLimit()
        }
        
        if mapKeyIsLimit{
            serverAPI.searchPOI(keyword: keyword, location: location ?? self.location.coordinate ?? .initCoordinate, completion: completion)
            return
        }
        
        // 保存回调
        poiSearchCompletion = { [weak self] in
            if case .failure(let error) = $0{
                if let ter = error as? POISearchError, ter == .searchLimit{
                    self?.searchPOI(keyword: keyword,
                                   location: location,
                                   completion: completion)
                }else{
                    completion($0)
                }
            }else{
                completion($0)
            }
        }
        currentKeyword = keyword
        
        // 创建POI关键字搜索请求
        let request = AMapPOIKeywordsSearchRequest()
        request.keywords = keyword
        
        // 发起搜索
        api.aMapPOIKeywordsSearch(request)
    }
    
    private func uploadMapKeyLimit(){
        Task{
            let result = await serverAPI.uploadLimitedMapKey()
            if case .success(let model) = result {
                BaseConfig.cacheServerMapKey(model.canUsedKey)
            }
        }
    }
}

// MARK: - AMapSearchDelegate

extension NavSearchViewModel: AMapSearchDelegate {
    
    func onPOISearchDone(_ request: AMapPOISearchBaseRequest!, response: AMapPOISearchResponse!) {
        guard let response = response else {
            poiSearchCompletion?(.failure(POISearchError.emptyResponse))
            poiSearchCompletion = nil
            return
        }
        
        // 转换POI数组为LocationInformationModel数组
        let locationModels = response.pois?.compactMap { poi -> LocationInformationModel? in
            return convertPOIToLocationModel(poi, keyword: currentKeyword)
        } ?? []
        
        poiSearchCompletion?(.success(locationModels))
        poiSearchCompletion = nil
    }
    
    func aMapSearchRequest(_ request: Any!, didFailWithError error: Error!) {
        let errorStr = "USER_DAILY_QUERY_OVER_LIMIT"
        let errorCode = (error as NSError).code
        guard errorCode == 10044 || error.localizedDescription.lowercased().contains(errorStr.lowercased()) else{
            poiSearchCompletion?(.failure(error ?? POISearchError.searchFailed))
            poiSearchCompletion = nil
            return
        }
        mapKeyIsLimit = true
        poiSearchCompletion?(.failure(error ?? POISearchError.searchLimit))
        poiSearchCompletion = nil
        uploadMapKeyLimit()
    }
}

// MARK: - Helper Methods

extension NavSearchViewModel {
    
    /// 将AMapPOI转换为LocationInformationModel
    /// - Parameters:
    ///   - poi: 高德POI对象
    ///   - keyword: 搜索关键词
    /// - Returns: LocationInformationModel对象
    private func convertPOIToLocationModel(_ poi: AMapPOI, keyword: String?) -> LocationInformationModel {
        // 转换坐标
        var coordinate: CLLocationCoordinate2D?
        if let location = poi.location {
            coordinate = CLLocationCoordinate2D(
                latitude: Double(location.latitude),
                longitude: Double(location.longitude)
            )
        }
        
        // 构建LocationInformationModel
        let locationModel = LocationInformationModel(
            id: poi.uid ?? UUID().uuidString,
            name: poi.name,
            address: poi.address,
            coordinate: coordinate,
            cityCode: poi.citycode,
            cityName: poi.city,
            adCode: poi.adcode,
            keyword: keyword,
            isCurrentLocation: false
        )
        
        return locationModel
    }
}

// MARK: - POISearchError

/// POI搜索错误
enum POISearchError: LocalizedError {
    case emptyKeyword
    case searchAPINotAvailable
    case emptyResponse
    case searchFailed
    case searchLimit
    
    var errorDescription: String? {
        switch self {
        case .emptyKeyword:
            return /*搜索关键词不能为空*/"AK8oe9IndynDoznSQaiwetscFDVbVN2uQD7WTe9hPZw=".dm_decrypt()
        case .searchAPINotAvailable:
            return /*搜索API不可用*/"J7uNUdxSE21a6V7T0Fn5sJGD5Khi0qvHnZbCR3IdeTU=".dm_decrypt()
        case .emptyResponse:
            return /*搜索结果为空*/"5wAhoZ7bEBT39w+ubvRG/HbMxm+I55W38fLXXxjHJl0=".dm_decrypt()
        case .searchFailed:
            return /*搜索失败*/"rD2smdqt7wlpbvj1pYFoKQ==".dm_decrypt()
        case .searchLimit:
            return /*搜索次数超限*/"NyeErHFVkfe096oOulmU5/svu8wAqrCsRPNo6lidLtA=".dm_decrypt()
        }
    }
}
