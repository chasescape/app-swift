import Foundation

/// Keeps actual backend templates, never the local design-preview catalog.
@MainActor
final class HairFavoriteStore {
  struct Entry: Codable, Equatable {
    let template: HairRemoteTemplate
    let categoryName: String
    var id: Int { template.styleID }
  }

  static let shared = HairFavoriteStore()
  private let defaults: UserDefaults
  private let archiveKey = "favoriteTemplates.v1"
  private(set) var ids: Set<Int>
  private(set) var entries: [Entry]

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    // Older builds stored sample IDs 0...5. Keep real (negative) IDs only.
    ids = Set((defaults.array(forKey: "favoriteStyleIDs") as? [Int] ?? []).filter { $0 < 0 })
    let saved = defaults.data(forKey: archiveKey)
      .flatMap { try? JSONDecoder().decode([Entry].self, from: $0) } ?? []
    var seen = Set<Int>()
    entries = saved.filter { Self.isValid($0.template) && seen.insert($0.id).inserted }
    ids.formUnion(entries.map(\.id))
    persist()
  }

  var missingMainIDs: [Int] {
    ids.subtracting(entries.map(\.id)).sorted().map { -($0 + 1) }
  }

  @discardableResult
  func toggle(_ template: HairRemoteTemplate, categoryName: String) -> Bool {
    guard Self.isValid(template) else { return false }
    let id = template.styleID
    if ids.remove(id) != nil {
      entries.removeAll { $0.id == id }
    } else {
      ids.insert(id)
      entries.insert(Entry(template: template, categoryName: categoryName), at: 0)
    }
    persist()
    NotificationCenter.default.post(name: Notification.Name("hairFavoritesChanged"), object: nil)
    return ids.contains(id)
  }

  /// Recovers metadata for real favorites saved as IDs by previous builds.
  func remember(_ template: HairRemoteTemplate, categoryName: String) {
    guard Self.isValid(template), ids.contains(template.styleID) else { return }
    let entry = Entry(template: template, categoryName: categoryName)
    if let index = entries.firstIndex(where: { $0.id == entry.id }) {
      guard entries[index] != entry else { return }
      entries[index] = entry
    } else {
      entries.append(entry)
    }
    persist()
  }

  private static func isValid(_ template: HairRemoteTemplate) -> Bool {
    template.mainID >= 0 && !template.templateID.isEmpty
      && template.templateURL?.scheme == "https" && template.templateURL?.host != nil
  }

  private func persist() {
    if let data = try? JSONEncoder().encode(entries) { defaults.set(data, forKey: archiveKey) }
    defaults.set(Array(ids).sorted(), forKey: "favoriteStyleIDs")
  }
}
