import Foundation

struct CouponOffer: Codable {
    let originalPrice, discount: Int
    let salesVolume, brand, category, source, shipping, location: String
    let imageURLs: [String]
    let couponShareURL, promotionURL, command: String
    var destination: URL? { Self.webURL(couponShareURL) ?? Self.webURL(promotionURL) }
    static func webURL(_ value: String) -> URL? {
        let raw = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: raw.hasPrefix("//") ? "https:" + raw : raw),
              ["https", "http"].contains(url.scheme?.lowercased() ?? ""), url.host != nil else { return nil }
        return url
    }
}

