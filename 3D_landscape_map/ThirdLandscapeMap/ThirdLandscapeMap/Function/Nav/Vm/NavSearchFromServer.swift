//
//  NavSearchFromServer.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/4/26.
//

import Foundation
import CoreLocation

class NavSearchFromServer{
    
    private var lastServerTask: DispatchWorkItem?
    private var keyword = ""
    
    /// 根据关键词搜索POI
    /// - Parameters:
    ///   - keyword: 搜索关键词
    ///   - location: 中心点坐，用于距离排序
    ///   - Returns: LocationInformationModel数组或错误
    func searchPOI(
        keyword: String,
        location: CLLocationCoordinate2D
    ) async -> Result<[LocationInformationModel], Error> {
        return await withCheckedContinuation { continuation in
            searchPOI(keyword: keyword, location: location) { result in
                continuation.resume(returning: result)
            }
        }
    }
    
    /// 根据关键词搜索POI
    /// - Parameters:
    ///   - keyword: 搜索关键词
    ///   - location: 中心点坐，用于距离排序
    ///   - completion: 完成回调
    func searchPOI(
        keyword: String,
        location: CLLocationCoordinate2D,
        completion: @escaping (Result<[LocationInformationModel], Error>) -> Void
    ) {
        guard !keyword.isEmpty else{
            completion(.failure(POISearchError.emptyKeyword))
            return
        }
        self.keyword = keyword
        self.searchFromServer(keyword: keyword, location: location, completion: completion)
    }
    
    /// 获取可用地图key
    func fetchCanUseMapKeyw() async -> Result<NavMapKeyFromServerModel, Error> {
        let params: [String: Any] = [:]
        let model = await SDKCoreService<NavMapKeyFromServerModel>.request(path: .requestPath(.tdtFetchCanUseMapKey), parameters: params)
        return model == nil ? .failure(POISearchError.emptyResponse) : .success(model!)
    }
    
    /// 上传不可用地图key
    func uploadLimitedMapKey() async -> Result<NavMapKeyFromServerModel, Error> {
        let params: [String: Any] = [
            "limitAccess": true
        ]
        
        let model = await SDKCoreService<NavMapKeyFromServerModel>.request(path: .requestPath(.tdtUploadNoCanUseMapKey), parameters: params)
        return model == nil ? .failure(POISearchError.emptyResponse) : .success(model!)
    }
    
    /// 从服务器搜索POI
    /// - Parameters:
    ///   - keyword: 搜索关键词
    ///   - location: 中心点坐标
    ///   - completion: 完成回调
    private func searchFromServer(keyword: String,
                                  location: CLLocationCoordinate2D,
                                  completion: @escaping  (Result<[LocationInformationModel], Error>) -> Void) {
        let params: [String: Any] = [
            /*currentPage*/"tnJP4CO47w0dDeo+rOomYA==".dm_decrypt(): 1,
            /*keyword*/"0xaGuJyLMLVYVFra33tHIA==".dm_decrypt(): keyword,
            /*pointLonlat*/"gIyyzPbxB724B5kGJEHhnA==".dm_decrypt(): "\(location.longitude),\(location.latitude)"
        ]
        Task{
            let model = await SDKCoreService<NavSearchFromServerModel>.request(path: .requestPath(.tdtSearchFromServer), parameters: params)
            await MainActor.run {
                if let model = model{
                    completion(.success(model.searchItems.map{self.convertPOIToLocationModel($0, keyword: keyword)}))
                }else{
                    completion(.failure(POISearchError.searchAPINotAvailable))
                }
            }
        }
    }
    
    /// 将AMapPOI转换为LocationInformationModel
    /// - Parameters:
    ///   - poi: 服务器POI对象
    ///   - keyword: 搜索关键词
    private func convertPOIToLocationModel(_ poi: NavSearchFromServerItemModel,
                                           keyword: String) -> LocationInformationModel {
        // 构建LocationInformationModel
        let locationModel = LocationInformationModel(
            id: UUID().uuidString,
            name: poi.name,
            address: poi.address,
            coordinate: poi.location,
            cityCode: "",
            cityName: "",
            adCode: "",
            keyword: keyword,
            isCurrentLocation: false
        )
        return locationModel
    }
}
