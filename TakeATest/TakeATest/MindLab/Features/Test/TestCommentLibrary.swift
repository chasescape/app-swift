import Foundation

final class TestCommentLibrary {
    static let shared = TestCommentLibrary()

    private let commentsByCategory: [String: [String]]

    private init(bundle: Bundle = .main) {
        guard let url = bundle.url(forResource: "TestComments", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([String: [String]].self, from: data) else {
            commentsByCategory = [:]
            return
        }
        commentsByCategory = decoded
    }

    func comments(for categoryIds: [String], limit: Int = 20) -> [String] {
        let categories = Set(categoryIds.flatMap(Self.commentCategories(for:)))
        let pool = categories.flatMap { commentsByCategory[$0] ?? [] }
        let unique = Array(Set(pool))
        let fallback = commentsByCategory["other"] ?? []
        return Array((unique.isEmpty ? fallback : unique).shuffled().prefix(limit))
    }

    nonisolated private static func commentCategories(for categoryId: String) -> [String] {
        switch categoryId {
        case "eq", "emotion": return ["emotion"]
        case "self": return ["self"]
        case "relation", "social": return ["social"]
        case "career", "work": return ["career"]
        case "personality": return ["self", "other"]
        default: return ["other"]
        }
    }
}
