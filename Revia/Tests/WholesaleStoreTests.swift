import Foundation

@main
struct WholesaleStoreTests {
    static func main() throws {
        let catalog = try JSONDecoder().decode([WholesaleProduct].self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("revia-store-tests-" + UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = WholesaleStore(directory: directory, catalog: catalog)
        _ = store.saveAddress(ShippingAddress(recipient: "测试收货人", phone: "13800000000", region: "浙江省金华市义乌市", detail: "测试路1号"), makeDefault: true)
        let cup = catalog.first { $0.id == "cup" }!, gift = catalog.first { $0.id == "bag-gift" }!
        func check(_ value: @autoclosure () -> Bool, _ message: String) {
            guard value() else { fatalError(message) }
            print("PASS: " + message)
        }
        check(store.add(cup, variant: "奶油黄", quantity: 30) == nil, "add first variant")
        check(store.add(cup, variant: "鼠尾草绿", quantity: 20) == nil, "add mixed variant")
        check(store.quote().subtotal == 29_000 && store.quote().rows.allSatisfy { $0.price == 580 }, "mixed colors use combined 50-unit tier")
        check(store.quote().shipping == 0, "same supplier reaches free-shipping threshold")
        store.update { $0.cart[1].checked = false }
        check(store.quote().subtotal == 20_400 && store.quote().rows[0].price == 680, "unchecked units do not qualify for tier")
        store.update { $0.cart[1].checked = true; $0.coupon = true }
        check(store.quote().discount == 1000 && store.quote().total == 28_000, "coupon applies after threshold")
        check(store.validate() == nil, "valid cart passes MOQ and stock validation")
        let order = try store.submit(useCoupon: true, remark: "演示混色").get()
        check(store.state.cart.isEmpty && !store.state.coupon && store.available(cup.id) == 4950, "submit consumes coupon and reserves inventory")
        store.advance(order.id, to: .completed)
        check(store.state.orders[0].status == .payment, "invalid order transition rejected")
        store.recordPayment(order.id, transactionID: "domain-transaction"); store.advance(order.id, to: .receipt); store.advance(order.id, to: .completed)
        check(store.state.orders[0].status == .completed, "payment-shipment-receipt-completion flow")
        check(store.add(gift, variant: "米白款", quantity: 1) != nil, "below MOQ cannot be added")
        check(store.add(gift, variant: "米白款", quantity: 5) == nil, "small batch added")
        check(store.quote().shipping == 800 && store.quote().total == 2250, "small order includes transparent freight")
        let second = try store.submit(useCoupon: true, remark: "").get(); store.advance(second.id, to: .cancelled)
        check(store.available(gift.id) == gift.stock, "cancellation releases stock")
        store.send(to: cup.shop, text: "支持混色吗？"); store.toggleFavorite(cup)
        let restored = WholesaleStore(directory: directory, catalog: catalog)
        check(restored.state.orders.count == 2 && restored.state.messages.count == 1 && restored.state.favorites == [cup.id], "Codable file persistence restores orders, chat and favorites")
        check(restored.persistenceError == nil, "atomic local persistence succeeds")
        let clip = catalog.first { $0.id == "clip" }!
        _ = store.add(clip, variant: clip.variants[0], quantity: 20)
        _ = store.add(gift, variant: gift.variants[0], quantity: 5)
        check(store.quote().shipping == 1600, "freight calculated separately for each supplier")
        check(restored.state.avatarData == nil, "existing profiles without an avatar remain readable")
        let avatar = Data([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4])
        store.update { $0.avatarData = avatar; $0.nickname = "新的采购昵称" }
        let avatarRestored = WholesaleStore(directory: directory, catalog: catalog)
        check(avatarRestored.state.avatarData == avatar && avatarRestored.state.nickname == "新的采购昵称" && avatarRestored.state.orders.count == 2 && avatarRestored.state.favorites == [cup.id], "avatar and nickname persist without losing other profile data")
        var legacy = try JSONSerialization.jsonObject(with: JSONEncoder().encode(avatarRestored.state)) as! [String: Any]
        legacy.removeValue(forKey: "avatarData")
        let migrated = try JSONDecoder().decode(WholesaleState.self, from: JSONSerialization.data(withJSONObject: legacy))
        check(migrated.avatarData == nil && migrated.nickname == "新的采购昵称" && migrated.orders.count == 2, "missing avatar field decodes with existing account records intact")
        store.send(to: "另一家商行", text: "保留这条消息")
        check(store.deleteConversation(with: cup.shop) == nil && !store.state.messages.contains(where: { $0.shop == cup.shop }), "deleting a conversation clears all its messages")
        let deletedRestored = WholesaleStore(directory: directory, catalog: catalog)
        check(deletedRestored.state.messages.count == 1 && deletedRestored.state.messages[0].shop == "另一家商行" && deletedRestored.state.orders.count == 2 && deletedRestored.state.favorites == [cup.id], "conversation deletion persists without affecting other chats, orders or favorites")
        store.deleteConversation(with: "另一家商行")
        check(InboxViewModel(store: store).shops.isEmpty && WholesaleStore(directory: directory, catalog: catalog).state.messages.isEmpty, "deleting the final conversation persists an empty inbox")
        store.toggleFavorite(clip); store.toggleFavorite(gift)
        check(store.removeFavorites([cup.id, clip.id]) == nil && store.state.favorites == [gift.id], "bulk unfavorite removes selected IDs and preserves other favorites")
        let bulkRestored = WholesaleStore(directory: directory, catalog: catalog)
        check(bulkRestored.state.favorites == [gift.id] && bulkRestored.state.savedProducts.map(\.id) == [gift.id], "bulk unfavorite persists and removes only the selected product snapshots")
        _ = store.removeFavorites([cup.id]); _ = store.removeFavorites([])
        check(store.state.favorites == [gift.id], "unfavorite never toggles absent products back into favorites")
        let failureDirectory = directory.appendingPathComponent("bulk-failure")
        let failingStore = WholesaleStore(directory: failureDirectory, catalog: catalog)
        failingStore.toggleFavorite(cup)
        let stateFile = failureDirectory.appendingPathComponent("wholesale-v1.json")
        try FileManager.default.removeItem(at: stateFile)
        try FileManager.default.createDirectory(at: stateFile, withIntermediateDirectories: true)
        check(failingStore.removeFavorites([cup.id]) != nil && failingStore.state.favorites == [cup.id] && failingStore.state.savedProducts.count == 1, "failed bulk save preserves favorites and reports the persistence error")
        print("All 27 native domain checks passed.")
    }
}
