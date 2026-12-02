import Foundation

/// 将 Repository 使用的 async/await 接口桥接到项目统一的 PA 网络层。
final class PAGatewayNetworkService: NetworkServiceProtocol {
    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        switch endpoint {
        case .banners:
            let value: [BannerDTO] = try await pa_await(PACommonGateway.pa_requestBannerList)
            return try pa_cast(value, to: T.self)

        case .categories(kind: .test):
            let value: [TestCategoryDTO] = try await pa_await(PACommonGateway.pa_requestTestCategoryList)
            return try pa_cast(value, to: T.self)

        case .categories(kind: .game):
            // 后端暂未提供游戏分类接口，Repository 会继续使用本地备用分类。
            throw NetworkError.invalidResponse

        case .games:
            let value: [GameDetailDTO] = try await pa_await(PACommonGateway.pa_requestGameList)
            return try pa_cast(value, to: T.self)

        case .gameDetail(let id):
            let value: GameDetailDTO = try await pa_await { completion in
                PACommonGateway.pa_requestGameDetail(id: id, completion: completion)
            }
            return try pa_cast(value, to: T.self)

        case .tests(let categoryId):
            let value: [PsychListItemDTO] = try await pa_await { completion in
                PACommonGateway.pa_requestPsychList(categoryId: categoryId, completion: completion)
            }
            return try pa_cast(value, to: T.self)

        case .testDetail(let id), .testQuestions(let id):
            let value: PsychDetailDTO = try await pa_await { completion in
                PACommonGateway.pa_requestPsychDetail(id: id, completion: completion)
            }
            return try pa_cast(value, to: T.self)
        }
    }

    private func pa_await<Value>(
        _ request: (@escaping (Value?) -> Void) -> Void
    ) async throws -> Value {
        try await withCheckedThrowingContinuation { continuation in
            request { value in
                guard let value else {
                    continuation.resume(throwing: NetworkError.invalidResponse)
                    return
                }
                continuation.resume(returning: value)
            }
        }
    }

    private func pa_cast<Value, Output>(_ value: Value, to type: Output.Type) throws -> Output {
        guard let output = value as? Output else {
            throw NetworkError.decodingFailed
        }
        return output
    }
}
