import Foundation

struct ProductSearchQuery {
    let tokens: [(text: String, latin: String)]
    let isBlank: Bool
    init(_ value: String) {
        isBlank = value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        tokens = value.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .map { (SearchText.compact($0), SearchText.latin($0)) }
    }
}

/// Built once per product; typing never retransliterates the catalog.
struct ProductSearchEntry {
    private let fields: [String]
    private let latin: [String]
    private let initials: [String]
    init(product: WholesaleProduct) {
        let values = [product.title, product.category, product.shop, product.subtitle] + product.tags + product.variants
        fields = values.map(SearchText.compact)
        let transliterated = values.map { $0.applyingTransform(.toLatin, reverse: false) ?? $0 }
        latin = transliterated.map(SearchText.compact)
        initials = transliterated.map { value in
            value.components(separatedBy: CharacterSet.alphanumerics.inverted)
                .compactMap { $0.first }.map(String.init).joined().lowercased()
        }
    }
    func score(for query: ProductSearchQuery) -> Int? {
        if query.isBlank { return 0 }
        guard !query.tokens.isEmpty else { return nil }
        var total = 0
        for token in query.tokens {
            let rank: Int
            if fields.first == token.text { rank = 0 }
            else if fields.first?.contains(token.text) == true { rank = 1 }
            else if fields.contains(where: { $0.contains(token.text) }) { rank = 2 }
            else if token.latin.count >= 2 && latin.contains(where: { $0.contains(token.latin) }) { rank = 3 }
            else if token.text.count >= 2 && token.text.allSatisfy({ $0.isASCII }) && initials.contains(where: { $0.contains(token.text) }) { rank = 4 }
            else if token.text.count >= 2 && !token.text.allSatisfy({ $0.isASCII }) && fields.contains(where: { SearchText.matchesWithGaps(token.text, in: $0) }) { rank = 5 }
            else if (3...32).contains(token.text.count) && (!token.text.allSatisfy({ $0.isASCII }) || token.text.count >= 4) && (fields + latin).contains(where: { SearchText.hasNearSubstring(token.text, in: $0) }) { rank = 6 }
            else { return nil }
            total += rank
        }
        return total
    }
}

private enum SearchText {
    static func compact(_ value: String) -> String {
        String(value.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: Locale(identifier: "en_US_POSIX")).filter { $0.isLetter || $0.isNumber })
    }
    static func latin(_ value: String) -> String { compact(value.applyingTransform(.toLatin, reverse: false) ?? value) }
    static func matchesWithGaps(_ query: String, in text: String) -> Bool {
        let query = Array(query), text = Array(text)
        guard query.count <= text.count else { return false }
        for start in text.indices where text[start] == query[0] {
            var index = 1, cursor = start + 1, skipped = 0
            while cursor < text.count && index < query.count && skipped <= 2 {
                if text[cursor] == query[index] { index += 1 } else { skipped += 1 }
                cursor += 1
            }
            if index == query.count && skipped <= 2 { return true }
        }
        return false
    }
    static func hasNearSubstring(_ query: String, in text: String) -> Bool {
        let query = Array(query), text = Array(text)
        for length in (query.count - 1)...(query.count + 1) where length <= text.count {
            for start in 0...(text.count - length) {
                if withinOneEdit(query, Array(text[start..<(start + length)])) { return true }
            }
        }
        return false
    }
    private static func withinOneEdit(_ lhs: [Character], _ rhs: [Character]) -> Bool {
        var i = 0, j = 0, edits = 0
        while i < lhs.count && j < rhs.count {
            if lhs[i] == rhs[j] { i += 1; j += 1; continue }
            edits += 1
            if edits > 1 { return false }
            if lhs.count >= rhs.count { i += 1 }
            if rhs.count >= lhs.count { j += 1 }
        }
        return edits + (lhs.count - i) + (rhs.count - j) <= 1
    }
}
