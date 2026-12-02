import Foundation

/// memberIosStyleDto.extraConfigJson uses Interest[].name to identify each branch.
struct FBPaywallVideoConfiguration: Decodable {
    struct Interest: Decodable {
        let name: String
        let pageMaterialUrl: String?
    }

    let interests: [Interest]

    private enum CodingKeys: String, CodingKey {
        case interests = "Interest"
    }

    static func resolve(interestConfiguration: String?, type: String?, defaultURL: String?) -> URL? {
        guard let type else { return videoURL(from: defaultURL) }
        guard let data = interestConfiguration?.data(using: .utf8),
              let configuration = try? JSONDecoder().decode(Self.self, from: data),
              let interest = configuration.interests.first(where: {
                  $0.name.trimmingCharacters(in: .whitespacesAndNewlines)
                      == type.trimmingCharacters(in: .whitespacesAndNewlines)
              }) else {
            return nil
        }
        // Missing interest footage must not play another branch's common video.
        return videoURL(from: interest.pageMaterialUrl)
    }

    private static func videoURL(from value: String?) -> URL? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines),
              !value.isEmpty,
              let url = URL(string: value),
              let scheme = url.scheme?.lowercased(),
              ["https", "http"].contains(scheme),
              let host = url.host, !host.isEmpty else { return nil }
        return url
    }
}
