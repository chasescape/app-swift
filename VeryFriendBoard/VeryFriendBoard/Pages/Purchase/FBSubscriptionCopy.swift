import Foundation

/// B-flow copy stored as JSON in the existing group_rights_desc field.
struct FBSubscriptionCopy: Decodable {
    let type: String
    let title: String?
    let benefit: String?

    private struct Configuration: Decodable {
        let list: [FBSubscriptionCopy]
    }

    /// A still accepts the legacy plain-text field, but must never render
    /// B's JSON configuration as a list of user-visible benefits.
    static func legacyDescription(from content: String?) -> String? {
        guard let text = content?.trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty, text.first != "{", text.first != "[" else {
            return nil
        }
        return text
    }

    static func resolve(from content: String?, type: String) -> FBSubscriptionCopy? {
        guard let data = content?.data(using: .utf8),
              let configuration = try? JSONDecoder().decode(Configuration.self, from: data) else {
            return nil
        }
        return configuration.list.first {
            $0.type.trimmingCharacters(in: .whitespacesAndNewlines) == type
        }
    }

    var displayTitle: String {
        title?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    var benefits: [String] {
        (benefit ?? "").components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }
}
