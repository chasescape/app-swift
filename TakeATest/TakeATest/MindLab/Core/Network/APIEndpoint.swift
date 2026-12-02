import Foundation

protocol NetworkServiceProtocol {
    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T
}

enum APIEndpoint {
    case banners
    case tests(categoryId: String?)
    case testDetail(id: String)
    case testQuestions(id: String)
    case games(categoryId: String?)
    case gameDetail(id: String)
    case categories(kind: ContentKind)

    enum ContentKind { case test, game }
}

enum NetworkError: Error {
    case invalidResponse
    case decodingFailed
}
