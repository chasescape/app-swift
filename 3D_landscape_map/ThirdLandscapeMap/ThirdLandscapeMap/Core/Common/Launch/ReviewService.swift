//
//  ReviewService.swift
//  BaseSDKDemo
//
//  Created by SDK Team on 12/29/25.
//

import Foundation
import Alamofire

/// 审核服务
class ReviewService {
    
    /// 审核状态缓存
    static var cachedReviewStatus = ReviewStatusModel()
    
    /// 获取审核状态
    /// - Returns: 审核状态模型
    static func fetchReviewStatus() async -> ReviewStatusModel? {
        let result = await NetworkService<ReviewStatusModel>.execute(method: .get, endpoint: .reviewStatus, parameters: [:])
        if let result = result {
            cachedReviewStatus = result
        }
        return result
    }
}

