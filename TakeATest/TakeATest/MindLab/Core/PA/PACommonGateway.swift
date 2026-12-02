import Foundation

class PACommonGateway {

    /// 事件上报（神策）
    static let newUploadSAEvent = "/tool-route/api/tianshu/ios/quarantine/uploadShenceDataV2"
    
    /// 过审接口
    static let reviewEndpoint = "/tool-appbase-service/api/common/rftstatus/v2"

    /// Banner 列表
    static let bannerListEndpoint = "/tool-capability-service/api/cms/banner/list"

    /// 心理测试分类列表
    static let testCategoryListEndpoint = "/tool-capability-service/api/cms/category/list"

    /// 游戏详情
    static let gameDetailEndpoint = "/tool-capability-service/api/cms/game/detail"

    /// 游戏列表
    static let gameListEndpoint = "/tool-capability-service/api/cms/game/list"

    /// 心理测试详情
    static let psychDetailEndpoint = "/tool-capability-service/api/cms/psych/detail"

    /// 心理测试列表
    static let psychListEndpoint = "/tool-capability-service/api/cms/psych/list"
    
    /// 新归因接口
    static let newAttEndPoint = "/tool-bridging-service/api/tianshu/ios/quarantine/appAttribution"

    
    /// 批量上报（神策）
    static let batchEventUpload = "/tool-bridging-service/api/tianshu/ios/quarantine/uploadShenceDataBatch"
    
    
    ///推送上报
    static let uploadPushIdPath = "/push-service-api/api/pushId/post/v2"
    
    ///用户转化
    static let userConversion = "/tool-common-service/api/user/conversion/infoV2"
    
//
//    ///微信授权登录接口
//    static let wxUserInfo = "https://api.weixin.qq.com/sns/userinfo"
//    
//    ///上传步数
//    static let stepUpload = "/tool-step-service/api/ios/v2/step/update"
//    
//    ///检查微信状态
//    static let checkUserWXStatus = "/tool-appbase-service/api/wx/checkIsBindWx"
//    
//    ///更新微信用户状态
//    static let updateWxUserInfo = "/tool-appbase-service/api/wx/updateWxUserInfo"
    
    ///上报锚点
    static let uploadCommonBehavior = "/tool-bridging-service/api/tianshu/ios/quarantine/uploadCommonBehavior"
    
    /// 获取回传时间-加密
    static let firstHeartData = "/tool-appbase-service/api/firstHeart/getConfigV2"
    
    /// 广点通下发
    static let gdtConfigs = "/tool-ad-service/api/gdtSecretConfig/getSecret"
}


extension PACommonGateway {
    /// 请求过审状态
    static func pa_requestReviewStatus(completion: @escaping (String?) -> Void) {
        PANetworkClient().pa_sendRequest(
            PACommonGateway.reviewEndpoint,
            params: ["data": [:]],
            isHiddenPath: true
        ) { result in
            completion(result as? String)
        } failure: { _, _ in
        }
    }

    /// 请求 Banner 列表
    static func pa_requestBannerList(completion: @escaping ([BannerDTO]?) -> Void) {
        PANetworkClient().pa_sendRequest(
            PACommonGateway.bannerListEndpoint,
            params: ["data": [:]]
        ) { result in
            completion(pa_decode(result, as: [BannerDTO].self))
        } failure: { _, _ in
            completion(nil)
        }
    }

    /// 请求心理测试分类列表
    static func pa_requestTestCategoryList(completion: @escaping ([TestCategoryDTO]?) -> Void) {
        PANetworkClient().pa_sendRequest(
            PACommonGateway.testCategoryListEndpoint,
            params: ["data": [:]]
        ) { result in
            completion(pa_decode(result, as: [TestCategoryDTO].self))
        } failure: { _, _ in
            completion(nil)
        }
    }

    /// 请求游戏详情
    static func pa_requestGameDetail(id: String, completion: @escaping (GameDetailDTO?) -> Void) {
        let requestId: Any
        if let numericId = Int(id) {
            requestId = numericId
        } else {
            requestId = id
        }
#if DEBUG
        debugPrint("[GameDetailRequest] id:", requestId, "source:", id)
#endif
        PANetworkClient().pa_sendRequest(
            PACommonGateway.gameDetailEndpoint,
            params: ["data": ["id": requestId]]
        ) { result in
            let detail = pa_decode(result, as: GameDetailDTO.self)
            pa_logGameDetailMedia(detail, requestedId: id)
            completion(detail)
        } failure: { code, message in
            debugPrint("[-GameDetailError]", code as Any, message)
            completion(nil)
        }
    }

    /// 请求游戏列表
    static func pa_requestGameList(completion: @escaping ([GameDetailDTO]?) -> Void) {
        PANetworkClient().pa_sendRequest(
            PACommonGateway.gameListEndpoint,
            params: ["data": [:]]
        ) { result in
            let games = pa_decode(result, as: [GameDetailDTO].self)
#if DEBUG
            debugPrint(
                "[GameListDecoded] count:", games?.count ?? 0,
                "ids:", games?.map(\.id) ?? []
            )
#endif
            completion(games)
        } failure: { code, message in
            debugPrint("[-GameListError]", code as Any, message)
            completion(nil)
        }
    }

    /// 请求心理测试详情
    static func pa_requestPsychDetail(id: String, completion: @escaping (PsychDetailDTO?) -> Void) {
        let requestId: Any
        if let numericId = Int(id) {
            requestId = numericId
        } else {
            requestId = id
        }
        PANetworkClient().pa_sendRequest(
            PACommonGateway.psychDetailEndpoint,
            params: ["data": ["id": requestId]]
        ) { result in
            completion(pa_decode(result, as: PsychDetailDTO.self))
        } failure: { code, message in
            debugPrint("[-PsychDetailError]", code as Any, message)
            completion(nil)
        }
    }

    /// 请求心理测试列表；categoryId 不传时获取全部
    static func pa_requestPsychList(
        categoryId: String? = nil,
        completion: @escaping ([PsychListItemDTO]?) -> Void
    ) {
        var data: [String: Any] = [:]
        if let categoryId {
            data["categoryId"] = categoryId
        }
        PANetworkClient().pa_sendRequest(
            PACommonGateway.psychListEndpoint,
            params: ["data": data]
        ) { result in
            completion(pa_decode(result, as: [PsychListItemDTO].self))
        } failure: { code, message in
            debugPrint("[-PsychListError]", code as Any, message)
            completion(nil)
        }
    }

    private static func pa_decode<T: Decodable>(_ result: Any, as type: T.Type) -> T? {
        let data: Data
        if let json = result as? String {
            data = Data(json.utf8)
        } else {
            let payload = (result as? [String: Any])?["mainKey"] ?? result
            guard JSONSerialization.isValidJSONObject(payload),
                  let jsonData = try? JSONSerialization.data(withJSONObject: payload) else {
                return nil
            }
            data = jsonData
        }
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            debugPrint("[-DecodeError] \(String(describing: type))", error)
            return nil
        }
    }

    /// 调试游戏视频下发字段，便于区分“后端没有配置”和“播放器加载失败”。
    private static func pa_logGameDetailMedia(_ detail: GameDetailDTO?, requestedId: String) {
#if DEBUG
        guard let detail else {
            debugPrint("[-GameDetailDecodeFailed] requestedId:", requestedId)
            return
        }

        debugPrint("[GameDetailMedia] requestedId:", requestedId)
        debugPrint("[GameDetailMedia] responseId:", detail.id)
        debugPrint("[GameDetailMedia] title:", detail.title)
        debugPrint("[GameDetailMedia] redirectType:", detail.redirectType ?? "<nil>")
        debugPrint("[GameDetailMedia] tutorialVideo:", detail.tutorialVideo ?? "<nil>")
        debugPrint("[GameDetailMedia] levelCount:", detail.levels.count)

        for (levelIndex, level) in detail.levels.enumerated() {
            debugPrint(
                "[GameDetailMedia] level[\(levelIndex)]",
                "id:", level.id,
                "title:", level.title,
                "resultMedia:", level.resultPage?.media ?? "<nil>",
                "resultMediaType:", level.resultPage?.mediaType ?? "<nil>",
                "resultMode:", level.resultPage?.mode ?? "<nil>",
                "stageCount:", level.stages.count
            )

            for (stageIndex, stage) in level.stages.enumerated() {
                debugPrint(
                    "[GameDetailMedia] level[\(levelIndex)].stage[\(stageIndex)]",
                    "id:", stage.id,
                    "answerType:", stage.answerType ?? "<nil>",
                    "mediaCount:", stage.mediaList.count
                )
                for (mediaIndex, media) in stage.mediaList.enumerated() {
                    debugPrint(
                        "[GameDetailMedia] media[\(mediaIndex)]",
                        "id:", media.id ?? "<nil>",
                        "type:", media.type ?? "<nil>",
                        "url:", media.url ?? "<nil>",
                        "playMode:", media.playMode ?? "<nil>",
                        "seconds:", media.seconds as Any
                    )
                }
            }
        }
#endif
    }
}
