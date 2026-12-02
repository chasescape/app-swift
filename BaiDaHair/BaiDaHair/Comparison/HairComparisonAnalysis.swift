import Foundation

/// Keeps the server's text intact if it does not follow the requested section format.
struct HairComparisonAnalysis {
  struct Section {
    let title: String
    let content: String
    let symbol: String
  }

  let sections: [Section]

  init?(content: String) {
    let text = content.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !text.isEmpty else { return nil }
    var json = text
    if json.hasPrefix("```"), json.hasSuffix("```"), let firstLine = json.firstIndex(of: "\n") {
      json = String(json[json.index(after: firstLine)...].dropLast(3))
    }
    let fields = json.data(using: .utf8)
      .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
    let dimensions = [
      ("style", "风格", "paintpalette.fill"),
      ("maintenance", "打理难度", "scissors"),
      ("overallFeeling", "整体感觉", "heart.fill")
    ]
    let parsed = dimensions.compactMap { key, title, symbol -> Section? in
      guard let value = fields?[key] as? String,
        !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
      return Section(title: title, content: value, symbol: symbol)
    }
    sections = parsed.count == dimensions.count
      ? parsed : [Section(title: "", content: text, symbol: "")]
  }
}
