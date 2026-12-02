import Foundation

@main
struct AddressBookTests {
    static func main() throws {
        let catalog = try JSONDecoder().decode([WholesaleProduct].self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("revia-address-tests-" + UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = WholesaleStore(directory: directory, catalog: catalog)
        var checks = 0
        func check(_ value: @autoclosure () -> Bool, _ message: String) {
            guard value() else { fatalError(message) }
            checks += 1; print("PASS: " + message)
        }
        check(store.state.addresses.isEmpty && store.state.defaultAddress == nil, "fresh installation starts without a fabricated address")
        let product = catalog[0]
        _ = store.add(product, variant: product.variants[0], quantity: product.moq)
        if case .success = store.submit(useCoupon: false, remark: "") { fatalError("address required") }
        check(store.state.orders.isEmpty && !store.state.cart.isEmpty, "missing address blocks submit without losing cart")
        let first = ShippingAddress(recipient: " 测试甲 ", phone: "13800000000", region: "浙江省 金华市 义乌市", detail: "测试路1号", tag: "家")
        let second = ShippingAddress(recipient: "测试乙", phone: "13900000000", region: "浙江省 杭州市 西湖区", detail: "测试路2号", tag: "店铺")
        check(store.saveAddress(first, makeDefault: false) == nil && store.state.defaultAddressID == first.id, "first address automatically becomes default")
        check(store.state.addresses[0].recipient == "测试甲", "form whitespace normalized")
        check(store.saveAddress(second, makeDefault: false) == nil && store.state.defaultAddressID == first.id, "multiple addresses preserve default")
        let restored = WholesaleStore(directory: directory, catalog: catalog)
        check(restored.state.addresses.count == 2 && restored.state.defaultAddressID == first.id, "address book and default persist")
        let order = try store.submit(useCoupon: false, remark: "地址快照", addressID: second.id).get()
        check(order.address == second.formatted && store.state.defaultAddressID == first.id, "checkout selection does not overwrite default")
        var edited = second; edited.detail = "测试路3号"
        check(store.saveAddress(edited, makeDefault: true) == nil && store.state.addresses.count == 2 && store.state.defaultAddressID == second.id, "editing keeps identity and can set default")
        check(store.state.orders[0].address == second.formatted, "address edits do not alter historical order snapshot")
        store.setDefaultAddress(first.id)
        check(store.state.defaultAddressID == first.id, "set default from address list")
        store.deleteAddress(first.id)
        check(store.state.defaultAddressID == second.id && store.state.addresses.count == 1, "deleting default promotes a remaining address")
        store.deleteAddress(second.id)
        check(store.state.defaultAddressID == nil && store.state.addresses.isEmpty, "deleting final address clears default")
        let emptyRestored = WholesaleStore(directory: directory, catalog: catalog)
        check(emptyRestored.state.addresses.isEmpty && emptyRestored.state.address.isEmpty, "deleted addresses do not return through legacy fallback")
        check(store.state.orders[0].address == second.formatted, "deleting address preserves historical order")
        var invalid = first; invalid.phone = "123"
        check(store.saveAddress(invalid, makeDefault: true) != nil && store.state.addresses.isEmpty, "invalid phone does not persist")
        invalid = first; invalid.region = " "
        check(store.saveAddress(invalid, makeDefault: true) != nil && store.state.addresses.isEmpty, "region required")
        invalid = first; invalid.detail = "1"
        check(store.saveAddress(invalid, makeDefault: true) != nil, "street address required")
        _ = store.add(product, variant: product.variants[0], quantity: product.moq)
        if case .success = store.submit(useCoupon: false, remark: "", addressID: second.id) { fatalError("stale selection accepted") }
        check(store.state.orders.count == 1, "deleted checkout selection cannot submit")
        _ = store.saveAddress(first, makeDefault: true); _ = store.saveAddress(second, makeDefault: false)
        _ = store.saveAddress(first, makeDefault: false)
        check(store.state.defaultAddressID == second.id, "switching off current default selects another address")
        store.update { $0.nickname = "保留昵称"; $0.favorites = [product.id]; $0.coupon = true }
        let legacyText = "旧收货人 · 138****0000\n浙江省金华市义乌市 · 原有收货点"
        var legacy = try JSONSerialization.jsonObject(with: JSONEncoder().encode(store.state)) as! [String: Any]
        legacy.removeValue(forKey: "addresses"); legacy.removeValue(forKey: "defaultAddressID"); legacy["address"] = legacyText
        let legacyDirectory = directory.appendingPathComponent("legacy")
        try FileManager.default.createDirectory(at: legacyDirectory, withIntermediateDirectories: true)
        try JSONSerialization.data(withJSONObject: legacy).write(to: legacyDirectory.appendingPathComponent("wholesale-v1.json"))
        let migrated = WholesaleStore(directory: legacyDirectory, catalog: catalog)
        check(migrated.state.addresses.count == 1 && migrated.state.address == legacyText, "legacy free-form address migrates without losing text")
        check(migrated.state.orders.count == 1 && migrated.state.nickname == "保留昵称" && migrated.state.coupon && migrated.state.favorites == [product.id], "migration preserves orders and other existing user data")
        migrated.update { $0.nickname = "迁移后" }
        let migratedAgain = WholesaleStore(directory: legacyDirectory, catalog: catalog)
        check(migratedAgain.state.defaultAddressID == migrated.state.defaultAddressID && migratedAgain.state.addresses.count == 1, "migration persists a stable address identity")
        print("All \(checks) address checks passed.")
    }
}
