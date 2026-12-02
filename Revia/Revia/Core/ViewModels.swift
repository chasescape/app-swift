import Foundation

final class CatalogViewModel {
    let store: WholesaleStore
    private var searchEntries: [String: ProductSearchEntry] = [:]
    private var searchVersions: [String: String] = [:]
    var keyword = ""
    var category = "全部"
    var quick = "全部"
    var sort = "精选"
    var maxPrice: Int?
    var maxMOQ: Int?
    private var selectedSource = "全部"
    var availableSources: [String] {
        var seen = Set<String>()
        return ["全部"] + store.products.compactMap { $0.offer?.source }
            .filter { !$0.isEmpty && $0 != "全部" && seen.insert($0).inserted }
    }
    var source: String {
        get { availableSources.contains(selectedSource) ? selectedSource : "全部" }
        set { selectedSource = newValue }
    }
    init(store: WholesaleStore = .shared) {
        self.store = store

    }
    var products: [WholesaleProduct] {
        for product in store.products {
            let version = [product.title, product.subtitle, product.category, product.shop].joined(separator: "|")
            if searchVersions[product.id] != version {
                searchEntries[product.id] = ProductSearchEntry(product: product); searchVersions[product.id] = version
            }
        }
        let query = ProductSearchQuery(keyword)
        let scores = Dictionary(uniqueKeysWithValues: store.products.compactMap { product -> (String, Int)? in
            guard let score = searchEntries[product.id]?.score(for: query) else { return nil }
            return (product.id, score)
        })
        let activeSource = source
        let values = store.products.filter { product in
            (category == "全部" || product.category == category) &&
            (activeSource == "全部" || product.offer?.source == activeSource) &&
            (quick != "有优惠" || (product.offer?.discount ?? 0) > 0) &&
            (quick != "20元以内" || product.tiers[0].price <= 2000) &&
            (quick != "包邮" || product.offer?.shipping == "包邮") &&
            scores[product.id] != nil &&
            (maxPrice == nil || product.tiers[0].price <= maxPrice!) &&
            (maxMOQ == nil || product.moq <= maxMOQ!) &&
            (quick != "1元好货" || product.tiers[0].price <= 100) &&
            (quick != "5元以内" || product.tiers[0].price <= 500) &&
            (quick != "小单起批" || product.moq <= 10)
        }
        if sort == "优惠最多" { return values.sorted { ($0.offer?.discount ?? 0) > ($1.offer?.discount ?? 0) } }
        if sort == "销量最高" { return values.sorted { (Double($0.offer?.salesVolume ?? "") ?? 0) > (Double($1.offer?.salesVolume ?? "") ?? 0) } }
        if sort == "单价最低" || sort == "到手价最低" { return values.sorted { $0.tiers[0].price < $1.tiers[0].price } }
        if sort == "起批量最少" { return values.sorted { $0.moq < $1.moq } }
        if !query.isBlank {
            return values.enumerated().sorted {
                let lhs = scores[$0.element.id] ?? Int.max, rhs = scores[$1.element.id] ?? Int.max
                return lhs == rhs ? $0.offset < $1.offset : lhs < rhs
            }.map(\.element)
        }
        return values
    }
}
struct ProfileViewModel {
    let store: WholesaleStore
    init(store: WholesaleStore = .shared) { self.store = store }
    var completed: [PurchaseOrder] { store.state.orders.filter { $0.status == .completed } }
    var savings: Int { completed.reduce(0) { $0 + $1.lines.reduce(0) { $0 + ($1.product.retail - $1.price) * $1.quantity } + $1.discount } }
}
struct InboxViewModel {
    let store: WholesaleStore
    init(store: WholesaleStore = .shared) { self.store = store }
    var shops: [String] {
        var seen = Set<String>()
        return store.state.messages.reversed().map(\.shop).filter { seen.insert($0).inserted }
    }
    func last(_ shop: String) -> SupplierMessage? { store.state.messages.last { $0.shop == shop } }
}
