//
//  LookViewModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/7/26.
//

import Foundation

class LookViewModel{
    
    var isHasMore = true
    var pageNum = 0
    
    private var resultModels: [LookTouritModel] = []
    private lazy var searchViewModel: NavSearchViewModel = {
        let viewModel = NavSearchViewModel()
        return viewModel
    }()
    
    func fetchTourist() async -> [LookTouritModel]{
        
        guard isHasMore else {
            return resultModels
        }
        
        pageNum += 1
        
        let params: [String: Any] = [
            "cityId": 12000,
            "limit": 20,
            "pageNum": pageNum
        ]
        
        let model = await SDKCoreService<LookTouristReponseModel>.request(path: .requestPath(.fetchTouristAttraction), parameters: params)
        
        isHasMore = model?.haveMore ?? false
        
        let models = model?.listModels ?? []
        models.forEach { item in
            resultModels.append(item)
        }
        return resultModels
    }
    
    func search(on keyword: String) async -> [LocationInformationModel] {
        return await withCheckedContinuation { continuation in
            searchViewModel.searchPOI(keyword: keyword, location: ComMapHelper.shared.currentCoordinate) { result in
                switch result {
                case .success(let models):
                    continuation.resume(returning: models)
                case .failure(_):
                    continuation.resume(returning: [])
                }
            }
        }
    }
}
