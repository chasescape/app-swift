import Foundation

@main
struct HairFavoriteStoreTests {
  @MainActor static func main() throws {
    let suite = "HairFavoriteStoreTests-" + UUID().uuidString
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    func template(_ mainID: Int, name: String = "真实发型") -> HairRemoteTemplate {
      HairRemoteTemplate(mainID: mainID, templateID: "template-\(mainID)", name: name,
        categoryID: 30, sourceType: "HS_IMAGE_CREATE",
        templateURL: URL(string: "https://example.com/\(mainID).jpg"), tags: "hair", extJSON: "{}")
    }

    let fresh = HairFavoriteStore(defaults: defaults)
    assert(fresh.ids.isEmpty && fresh.entries.isEmpty)

    defaults.set([0, 1, 5, -68], forKey: "favoriteStyleIDs")
    let migrated = HairFavoriteStore(defaults: defaults)
    assert(migrated.ids == [-68])
    assert(migrated.entries.isEmpty && migrated.missingMainIDs == [67])
    assert(defaults.array(forKey: "favoriteStyleIDs") as? [Int] == [-68])
    migrated.remember(template(67), categoryName: "推荐")
    assert(migrated.missingMainIDs.isEmpty)
    assert(migrated.entries.first?.template.templateID == "template-67")
    assert(migrated.entries.first?.categoryName == "推荐")

    assert(migrated.toggle(template(68), categoryName: "女生"))
    let reopened = HairFavoriteStore(defaults: defaults)
    assert(reopened.entries.map(\.id) == [-69, -68])
    assert(reopened.entries.first?.template.templateURL == template(68).templateURL)
    assert(reopened.entries.first?.template.tags == "hair")

    reopened.remember(template(68, name: "更新后的名称"), categoryName: "女生")
    assert(reopened.entries.count == 2)
    assert(reopened.entries.first?.template.name == "更新后的名称")
    assert(!reopened.toggle(template(68), categoryName: "女生"))
    // A delayed metadata response must not re-add a removed favorite.
    reopened.remember(template(68), categoryName: "女生")
    assert(reopened.entries.map(\.id) == [-68])
    assert(HairFavoriteStore(defaults: defaults).ids == [-68])
    assert(!reopened.toggle(template(67), categoryName: "推荐"))
    let emptied = HairFavoriteStore(defaults: defaults)
    assert(emptied.ids.isEmpty && emptied.entries.isEmpty)
    print("HairFavoriteStoreTests: passed")
  }
}
