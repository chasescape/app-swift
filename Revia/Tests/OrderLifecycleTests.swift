import Foundation

@main
struct OrderLifecycleTests {
    static func main() throws {
        let catalog = try JSONDecoder().decode([WholesaleProduct].self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("revia-orders-" + UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let directory = root.appendingPathComponent("state")
        let store = WholesaleStore(directory: directory, catalog: catalog)
        let product = catalog.first!
        var checks = 0
        func check(_ condition: @autoclosure () -> Bool, _ message: String) {
            guard condition() else { fatalError(message) }
            checks += 1; print("PASS: " + message)
        }
        _ = store.saveAddress(ShippingAddress(recipient: "收货人", phone: "13800000000", region: "浙江省金华市义乌市", detail: "商城路1号"), makeDefault: true)
        func order() throws -> PurchaseOrder {
            _ = store.add(product, variant: product.variants[0], quantity: product.moq)
            return try store.submit(useCoupon: false, remark: "").get()
        }
        let unpaid = try order()
        check(unpaid.status == .payment && store.state.orders.count == 1, "submission persists an unpaid order before payment")
        check(store.state.cart.isEmpty && unpaid.paidAt == nil, "submitted cart is consumed once without marking payment")
        let reload = WholesaleStore(directory: directory, catalog: catalog)
        check(reload.state.orders.first?.id == unpaid.id && reload.state.orders.first?.status == .payment, "unpaid order survives restart and cancelled payment")
        store.refreshShipmentStatuses(now: Date().addingTimeInterval(10 * 86_400))
        check(store.state.orders[0].status == .payment, "unpaid order never ships just because time passes")
        store.advance(unpaid.id, to: .shipment)
        check(store.state.orders[0].status == .payment, "status transition cannot bypass verified payment recording")
        let paidAt = Date()
        check(store.recordPayment(unpaid.id, transactionID: "tx-1", at: paidAt), "verified payment moves existing order into awaiting shipment")
        check(store.state.orders[0].status == .shipment && store.state.orders[0].paidAt == paidAt && store.state.orders.count == 1, "payment does not create a duplicate order")
        check(store.recordPayment(unpaid.id, transactionID: "tx-1", at: paidAt.addingTimeInterval(100)), "duplicate transaction callback is accepted idempotently")
        check(store.state.orders[0].paidAt == paidAt, "duplicate callback never restarts the shipment clock")
        store.refreshShipmentStatuses(now: paidAt.addingTimeInterval(WholesaleStore.shipmentDelay - 1))
        check(store.state.orders[0].status == .shipment, "order remains awaiting shipment before three hours")
        store.refreshShipmentStatuses(now: paidAt.addingTimeInterval(WholesaleStore.shipmentDelay))
        check(store.state.orders[0].status == .receipt, "order becomes awaiting receipt at the three-hour boundary")
        store.advance(unpaid.id, to: .completed)
        store.refreshShipmentStatuses(now: paidAt.addingTimeInterval(86_400))
        check(store.state.orders[0].status == .completed, "completed order is never moved backwards by time refresh")
        let next = try order()
        check(!store.recordPayment(next.id, transactionID: "tx-1"), "one transaction cannot pay two different orders")
        store.markPaymentPending(next.id)
        check(store.state.orders[0].status == .payment && store.state.orders[0].paymentPending == true, "pending approval stays under unpaid orders")
        store.advance(next.id, to: .cancelled)
        check(store.state.orders[0].status == .payment, "pending approval cannot be cancelled while payment is unresolved")
        check(store.recordPayment(next.id, transactionID: "tx-2", at: Date().addingTimeInterval(-WholesaleStore.shipmentDelay - 10)), "late approved transaction updates its original order")
        let relaunched = WholesaleStore(directory: directory, catalog: catalog)
        check(relaunched.state.orders.first?.status == .receipt, "relaunch catches up an elapsed shipment deadline")
        let cancelled = try order()
        store.advance(cancelled.id, to: .cancelled)
        check(!store.recordPayment(cancelled.id, transactionID: "tx-cancelled"), "cancelled order cannot silently become paid")
        var legacy = try JSONSerialization.jsonObject(with: JSONEncoder().encode(store.state)) as! [String: Any]
        var oldOrders = legacy["orders"] as! [[String: Any]]
        for index in oldOrders.indices {
            oldOrders[index].removeValue(forKey: "paidAt")
            oldOrders[index].removeValue(forKey: "transactionID")
            oldOrders[index].removeValue(forKey: "paymentPending")
        }
        legacy["orders"] = oldOrders
        let migrated = try JSONDecoder().decode(WholesaleState.self, from: JSONSerialization.data(withJSONObject: legacy))
        check(migrated.orders.count == store.state.orders.count && migrated.orders.allSatisfy { $0.paidAt == nil }, "older orders without payment fields remain readable")
        let blocked = root.appendingPathComponent("not-a-directory")
        try Data().write(to: blocked)
        let failing = WholesaleStore(directory: blocked, catalog: catalog)
        failing.update { $0 = store.state; $0.orders = []; $0.cart = [ProcurementLine(productID: product.id, variant: product.variants[0], quantity: product.moq)] }
        check(failing.state.orders.isEmpty && failing.state.cart.isEmpty && failing.persistenceError != nil, "failed persistence rolls back in-memory mutations")
        let failureDirectory = root.appendingPathComponent("failure-state")
        try FileManager.default.createDirectory(at: failureDirectory, withIntermediateDirectories: true)
        var fixture = store.state
        fixture.orders = []
        fixture.cart = [ProcurementLine(productID: product.id, variant: product.variants[0], quantity: product.moq)]
        try JSONEncoder().encode(fixture).write(to: failureDirectory.appendingPathComponent("wholesale-v1.json"))
        let failedSubmit = WholesaleStore(directory: failureDirectory, catalog: catalog)
        try FileManager.default.removeItem(at: failureDirectory)
        try Data().write(to: failureDirectory)
        if case .failure = failedSubmit.submit(useCoupon: false, remark: "") {
            check(failedSubmit.state.orders.isEmpty && failedSubmit.state.cart.count == 1, "failed order save preserves cart and never creates a payable order")
        } else { fatalError("failed save must reject submission") }
        print("All \(checks) order lifecycle checks passed.")
    }
}
