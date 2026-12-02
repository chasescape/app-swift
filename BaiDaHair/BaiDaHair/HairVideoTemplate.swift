import Foundation

struct HairVideoTemplate: Codable, Equatable {
  let id: Int
  let name: String
  let coverURL: URL?
  let duration: Int
  let aspectRatio: String
  let authorName: String
  var supportsGeneration: Bool {
    duration > 0 && ["9:16", "16:9"].contains(aspectRatio)
  }

  static func parse(_ row: [String: Any]) -> Self? {
    let id = (row["id"] as? NSNumber)?.intValue ?? Int(row["id"] as? String ?? "")
    guard let id, id > 0 else { return nil }
    let name = ["templateName", "title"].compactMap { row[$0] as? String }
      .first { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } ?? "视频模板"
    let coverCandidates = [row["coverUrl"] as? String].compactMap { $0 }
      + (row["modelUrl"] as? [String] ?? [])
    let cover = coverCandidates.compactMap(URL.init(string:)).first {
      $0.scheme?.lowercased() == "https" && $0.host != nil
    }
    return Self(id: id, name: name,
      coverURL: cover,
      duration: (row["duration"] as? NSNumber)?.intValue ?? Int(row["duration"] as? String ?? "") ?? 10,
      aspectRatio: row["aspectRatio"] as? String ?? "9:16",
      authorName: row["authorName"] as? String ?? "")
  }
}

enum HairVideoTemplateList {
  /// The live endpoint returns flat templates; older documentation describes
  /// category groups. Support both without silently dropping populated data.
  static func parse(_ rows: [[String: Any]], categoryID: Int) throws -> [HairVideoTemplate] {
    var result: [HairVideoTemplate] = []
    for row in rows {
      let templates: [HairVideoTemplate]
      if row["templates"] != nil {
        guard let category = HairVideoTemplateCategory.parse(row) else {
          throw CocoaError(.coderReadCorrupt)
        }
        templates = category.id == categoryID ? category.templates : []
      } else {
        guard let template = HairVideoTemplate.parse(row) else {
          throw CocoaError(.coderReadCorrupt)
        }
        templates = [template]
      }
      for template in templates where !result.contains(where: { $0.id == template.id }) {
        result.append(template)
      }
    }
    return result
  }
}

struct HairVideoTemplateCategory {
  let id: Int
  let name: String
  let templates: [HairVideoTemplate]

  static func parse(_ row: [String: Any]) -> Self? {
    let id = (row["categoryId"] as? NSNumber)?.intValue ?? Int(row["categoryId"] as? String ?? "")
    guard let id, id > 0 else { return nil }
    return Self(id: id, name: row["name"] as? String ?? "视频模板",
      templates: (row["templates"] as? [[String: Any]] ?? []).compactMap { HairVideoTemplate.parse($0) })
  }
}
