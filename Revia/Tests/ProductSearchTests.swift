import Foundation

@main
struct ProductSearchTests {
    static func main() throws {
        let catalog = try JSONDecoder().decode([WholesaleProduct].self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("revia-search-tests-" + UUID().uuidString)
        let store = WholesaleStore(directory: directory, catalog: catalog)
        let model = CatalogViewModel(store: store)
        func check(_ condition: @autoclosure () -> Bool, _ message: String) {
            guard condition() else { fatalError(message) }
            print("PASS: " + message)
        }
        func ids(_ query: String) -> [String] { model.keyword = query; return model.products.map(\.id) }
        check(ids("").count == catalog.count, "empty query preserves full catalog")
        check(ids("   ").count == catalog.count, "whitespace preserves full catalog")
        check(ids("玻璃杯").first == "cup", "Chinese title substring ranks first")
        check(ids("杯 玻璃").first == "cup", "multiple keywords match in any order")
        check(ids("bolibei").first == "cup", "pinyin matches Chinese title")
        check(ids("ＢＯＬＩＢＥＩ").first == "cup", "case and full-width pinyin normalize")
        check(ids("blb").contains("cup"), "pinyin initials match")
        check(ids("玻杯").contains("cup"), "short Chinese query tolerates missing characters")
        check(ids("玻离杯").contains("cup"), "same-sounding Chinese typo matches")
        check(ids("bolibe").contains("cup"), "partial pinyin matches")
        check(ids("bolixbei").contains("cup"), "single pinyin insertion is tolerated")
        check(ids("玻璃 不存在的商品").isEmpty, "every query token is required")
        check(ids("zzznomatch").isEmpty, "unrelated query keeps empty results")
        check(ids("???").isEmpty, "punctuation alone does not match everything")
        check(ids("450ml").contains("cup"), "model and capacity queries still match")
        model.maxPrice = 500
        check(ids("bolibei").isEmpty, "fuzzy search respects price filter")
        model.maxPrice = nil; model.category = "饰品配件"
        check(ids("bolibei").isEmpty, "fuzzy search respects category")
        model.category = "全部"; model.sort = "单价最低"; model.keyword = "杯"
        check(model.products.map { $0.tiers[0].price } == model.products.map { $0.tiers[0].price }.sorted(), "explicit price sort wins over relevance")
        print("All 18 product search checks passed.")
    }
}
