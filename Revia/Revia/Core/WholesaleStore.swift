import Foundation

struct PriceTier: Codable { let min: Int; let price: Int }
struct WholesaleProduct: Codable, Identifiable {
    let id, title, subtitle, image, category, shop, location, unit: String
    let moq, step, stock, retail: Int
    let tiers: [PriceTier]
    let variants, tags: [String]
    let description: String
    var offer: CouponOffer? = nil
    var asset: String { URL(fileURLWithPath: image).deletingPathExtension().lastPathComponent }
    func price(for quantity: Int) -> Int { tiers.last(where: { quantity >= $0.min })?.price ?? tiers[0].price }
}
struct ProcurementLine: Codable, Identifiable {
    let productID, variant: String
    var quantity: Int
    var checked: Bool = true
    var id: String { productID + "-" + variant }
}
struct PurchaseLine: Codable { let product: WholesaleProduct; let variant: String; let quantity, price: Int }
enum PurchaseStatus: String, Codable, CaseIterable {
    case payment = "待付款", shipment = "待发货", receipt = "待收货", completed = "已完成", cancelled = "已取消"
}
struct PurchaseOrder: Codable, Identifiable {
    let id: String
    let lines: [PurchaseLine]
    let subtotal, shipping, discount: Int
    var status: PurchaseStatus
    let created: Date
    let address, remark: String
    var paidAt: Date? = nil
    var transactionID: String? = nil
    var paymentPending: Bool? = nil
    var total: Int { subtotal + shipping - discount }
    var quantity: Int { lines.reduce(0) { $0 + $1.quantity } }
}
struct SupplierMessage: Codable, Identifiable {
    let id: UUID
    let shop, text: String
    let created: Date
}
struct ShippingAddress: Codable, Identifiable, Equatable {
    var id = UUID().uuidString
    var recipient: String
    var phone: String
    var region: String
    var detail: String
    var tag: String = ""
    // Preserve the previous free-form address without guessing its administrative regions.
    var legacyText: String? = nil
    var location: String { [region, detail].filter { !$0.isEmpty }.joined(separator: " ") }
    var formatted: String { legacyText ?? "\(recipient) · \(phone)\n\(location)" }
    static func migrate(_ raw: String) -> ShippingAddress {
        let lines = raw.components(separatedBy: "\n")
        let contact = (lines.first ?? "").components(separatedBy: "·").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        return ShippingAddress(recipient: contact.count > 1 ? contact[0] : "已有地址", phone: contact.count > 1 ? contact[1] : "", region: "", detail: lines.count > 1 ? lines.dropFirst().joined(separator: " ") : raw, legacyText: raw)
    }
}
struct WholesaleState: Codable {
    var cart: [ProcurementLine] = []
    var favorites: [String] = []
    var orders: [PurchaseOrder] = []
    var messages: [SupplierMessage] = []
    var coupon = false
    var nickname = "小满的杂货铺"
    var savedProducts: [WholesaleProduct] = []
    var avatarData: Data?
    var addresses: [ShippingAddress] = []
    var defaultAddressID: String?
    var defaultAddress: ShippingAddress? { addresses.first { $0.id == defaultAddressID } ?? addresses.first }
    var address: String { defaultAddress?.formatted ?? "" }
    init() {}
    enum CodingKeys: String, CodingKey { case cart, favorites, orders, messages, coupon, nickname, avatarData, address, addresses, defaultAddressID, savedProducts }
    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        cart = try values.decodeIfPresent([ProcurementLine].self, forKey: .cart) ?? []
        favorites = try values.decodeIfPresent([String].self, forKey: .favorites) ?? []
        savedProducts = try values.decodeIfPresent([WholesaleProduct].self, forKey: .savedProducts) ?? []
        orders = try values.decodeIfPresent([PurchaseOrder].self, forKey: .orders) ?? []
        messages = try values.decodeIfPresent([SupplierMessage].self, forKey: .messages) ?? []
        coupon = try values.decodeIfPresent(Bool.self, forKey: .coupon) ?? false
        nickname = try values.decodeIfPresent(String.self, forKey: .nickname) ?? "小满的杂货铺"
        avatarData = try values.decodeIfPresent(Data.self, forKey: .avatarData)
        if let saved = try values.decodeIfPresent([ShippingAddress].self, forKey: .addresses) { addresses = saved }
        else if let legacy = try values.decodeIfPresent(String.self, forKey: .address), !legacy.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { addresses = [.migrate(legacy)] }
        defaultAddressID = try values.decodeIfPresent(String.self, forKey: .defaultAddressID)
        if !addresses.contains(where: { $0.id == defaultAddressID }) { defaultAddressID = addresses.first?.id }
    }
    func encode(to encoder: Encoder) throws {
        var values = encoder.container(keyedBy: CodingKeys.self)
        try values.encode(cart, forKey: .cart); try values.encode(favorites, forKey: .favorites)
        try values.encode(savedProducts, forKey: .savedProducts)
        try values.encode(orders, forKey: .orders); try values.encode(messages, forKey: .messages)
        try values.encode(coupon, forKey: .coupon); try values.encode(nickname, forKey: .nickname)
        try values.encodeIfPresent(avatarData, forKey: .avatarData)
        try values.encode(addresses, forKey: .addresses); try values.encodeIfPresent(defaultAddressID, forKey: .defaultAddressID)
        try values.encode(address, forKey: .address)
    }
}
struct PurchaseQuote {
    let rows: [PurchaseLine]
    var subtotal: Int { rows.reduce(0) { $0 + $1.price * $1.quantity } }
    var shops: [String] { Array(Set(rows.map { $0.product.shop })).sorted() }
    var shipping: Int { shops.reduce(0) { sum, shop in sum + (rows.filter { $0.product.shop == shop }.reduce(0) { $0 + $1.price * $1.quantity } >= 19_900 ? 0 : 800) } }
    var discount = 0
    var total: Int { subtotal + shipping - discount }
    var savings: Int { rows.reduce(0) { $0 + ($1.product.retail - $1.price) * $1.quantity } + discount }
}

/// The single source of truth shared by all page view models. Amounts are integer cents.
final class WholesaleStore {
    static let shared = WholesaleStore()
    static let changed = Notification.Name("WholesaleStore.changed")
    static let shipmentDelay: TimeInterval = 3 * 60 * 60
    private(set) var products: [WholesaleProduct]
    private(set) var state: WholesaleState
    private let fileURL: URL
    private let catalogURL: URL
    private(set) var persistenceError: String?

    init(directory: URL? = nil, catalog: [WholesaleProduct]? = nil) {
        let directory = directory ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("YiwuWholesale", isDirectory: true)
        fileURL = directory.appendingPathComponent("wholesale-v1.json")
        catalogURL = directory.appendingPathComponent("coupon-catalog-v1.json")
        if let catalog = catalog { products = catalog }
        else if let data = try? Data(contentsOf: catalogURL), let cached = try? JSONDecoder().decode([WholesaleProduct].self, from: data) { products = cached }
        else { products = [] }
        if let data = try? Data(contentsOf: fileURL), let saved = try? JSONDecoder().decode(WholesaleState.self, from: data) { state = saved }
        else { state = WholesaleState() }
        #if REVIA_COMMERCE
        refreshShipmentStatuses()
        #endif
    }
    func product(_ id: String) -> WholesaleProduct? { products.first { $0.id == id } ?? state.savedProducts.first { $0.id == id } }
    func replaceCatalog(_ items: [WholesaleProduct]) {
        var seen = Set<String>()
        products = items.filter { seen.insert($0.id).inserted }
        try? FileManager.default.createDirectory(at: catalogURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        if let data = try? JSONEncoder().encode(products) { try? data.write(to: catalogURL, options: .atomic) }
        NotificationCenter.default.post(name: Self.changed, object: self)
    }
    func available(_ id: String) -> Int {
        guard let product = product(id) else { return 0 }
        let reserved = state.orders.filter { $0.status != .cancelled }.flatMap(\.lines).filter { $0.product.id == id }.reduce(0) { $0 + $1.quantity }
        return max(0, product.stock - reserved)
    }
    func update(_ body: (inout WholesaleState) -> Void) {
        let previous = state
        body(&state)
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(state).write(to: fileURL, options: .atomic)
            persistenceError = nil
        } catch { state = previous; persistenceError = "本地保存失败，请检查可用空间。" }
        NotificationCenter.default.post(name: Self.changed, object: self)
    }
    func quote(useCoupon: Bool = true) -> PurchaseQuote {
        let chosen = state.cart.filter(\.checked)
        let rows = chosen.compactMap { line -> PurchaseLine? in
            guard let product = product(line.productID) else { return nil }
            let count = chosen.filter { $0.productID == product.id }.reduce(0) { $0 + $1.quantity }
            return PurchaseLine(product: product, variant: line.variant, quantity: line.quantity, price: product.price(for: count))
        }
        var quote = PurchaseQuote(rows: rows)
        quote.discount = useCoupon && state.coupon && quote.subtotal >= 10_000 ? 1000 : 0
        return quote
    }
    func toggleFavorite(_ product: WholesaleProduct) {
        update { state in
            if state.favorites.contains(product.id) {
                state.favorites.removeAll { $0 == product.id }
                state.savedProducts.removeAll { $0.id == product.id }
            } else {
                state.favorites.insert(product.id, at: 0)
                state.savedProducts.removeAll { $0.id == product.id }
                state.savedProducts.append(product)
            }
        }
    }
    func removeFavorites(_ ids: Set<String>) -> String? {
        guard !ids.isEmpty else { return nil }
        update { state in
            state.favorites.removeAll { ids.contains($0) }
            state.savedProducts.removeAll { ids.contains($0.id) }
        }
        return persistenceError
    }
    func add(_ product: WholesaleProduct, variant: String, quantity: Int) -> String? {
        guard quantity >= product.moq else { return "本款至少\(product.moq)\(product.unit)起批" }
        let existing = state.cart.filter { $0.productID == product.id }.reduce(0) { $0 + $1.quantity }
        guard quantity + existing <= available(product.id) else { return "超过可采购库存，请调整数量" }
        update { state in
            if let index = state.cart.firstIndex(where: { $0.productID == product.id && $0.variant == variant }) {
                state.cart[index].quantity += quantity
                state.cart[index].checked = true
            } else { state.cart.append(ProcurementLine(productID: product.id, variant: variant, quantity: quantity)) }
        }
        return nil
    }
    func changeQuantity(_ line: ProcurementLine, quantity: Int) -> String? {
        guard quantity >= 1 else { return nil }
        let other = state.cart.filter { $0.productID == line.productID && $0.id != line.id }.reduce(0) { $0 + $1.quantity }
        guard quantity + other <= available(line.productID) else { return "已达到可采购库存" }
        update { state in if let index = state.cart.firstIndex(where: { $0.id == line.id }) { state.cart[index].quantity = quantity } }
        return nil
    }
    func validate() -> String? {
        let quote = quote()
        guard !quote.rows.isEmpty else { return "请先勾选要采购的商品" }
        for id in Set(quote.rows.map { $0.product.id }) {
            guard let product = product(id) else { continue }
            let quantity = quote.rows.filter { $0.product.id == id }.reduce(0) { $0 + $1.quantity }
            if quantity < product.moq { return "\(product.title)至少\(product.moq)\(product.unit)起批" }
            if quantity > available(id) { return "\(product.title)库存不足" }
        }
        return nil
    }
    func shippingAddress(_ id: String?) -> ShippingAddress? {
        guard let id = id else { return nil }
        return state.addresses.first { $0.id == id }
    }
    func saveAddress(_ address: ShippingAddress, makeDefault: Bool) -> String? {
        var value = address
        value.recipient = value.recipient.trimmingCharacters(in: .whitespacesAndNewlines)
        value.phone = value.phone.trimmingCharacters(in: .whitespacesAndNewlines)
        value.region = value.region.trimmingCharacters(in: .whitespacesAndNewlines)
        value.detail = value.detail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.recipient.isEmpty, value.recipient.count <= 30 else { return "请填写收货人，最多30个字" }
        guard value.phone.range(of: "^[0-9]{11}$", options: .regularExpression) != nil else { return "请填写11位手机号码" }
        guard !value.region.isEmpty, value.region.count <= 80 else { return "请填写省、市、区" }
        guard value.detail.count >= 3, value.detail.count <= 200 else { return "详细地址请输入3至200个字" }
        value.legacyText = nil
        update { state in
            if let index = state.addresses.firstIndex(where: { $0.id == value.id }) { state.addresses[index] = value }
            else { state.addresses.append(value) }
            if makeDefault || state.defaultAddressID == nil { state.defaultAddressID = value.id }
            else if state.defaultAddressID == value.id { state.defaultAddressID = state.addresses.first { $0.id != value.id }?.id ?? value.id }
        }
        return persistenceError
    }
    func setDefaultAddress(_ id: String) {
        guard shippingAddress(id) != nil else { return }
        update { $0.defaultAddressID = id }
    }
    func deleteAddress(_ id: String) {
        update { state in
            state.addresses.removeAll { $0.id == id }
            if state.defaultAddressID == id || !state.addresses.contains(where: { $0.id == state.defaultAddressID }) { state.defaultAddressID = state.addresses.first?.id }
        }
    }
    func submit(useCoupon: Bool, remark: String, addressID: String? = nil) -> Result<PurchaseOrder, StoreError> {
        if let error = validate() { return .failure(StoreError(message: error)) }
        let shipping = addressID == nil ? state.defaultAddress : shippingAddress(addressID)
        guard let shipping = shipping else { return .failure(StoreError(message: "请选择收货地址")) }
        let quote = quote(useCoupon: useCoupon)
        let order = PurchaseOrder(id: UUID().uuidString, lines: quote.rows, subtotal: quote.subtotal, shipping: quote.shipping, discount: quote.discount, status: .payment, created: Date(), address: shipping.formatted, remark: remark)
        update { state in
            state.orders.insert(order, at: 0)
            state.cart.removeAll { $0.checked }
            if order.discount > 0 { state.coupon = false }
        }
        if let error = persistenceError { return .failure(StoreError(message: error)) }
        return .success(order)
    }
    /// Called only after verifying the StoreKit transaction. Repeated callbacks are idempotent.
    @discardableResult
    func recordPayment(_ orderID: String, transactionID: String, at date: Date = Date()) -> Bool {
        guard !transactionID.isEmpty, let index = state.orders.firstIndex(where: { $0.id == orderID }) else { return false }
        if state.orders[index].transactionID == transactionID { return true }
        guard state.orders[index].status == .payment,
              !state.orders.contains(where: { $0.transactionID == transactionID }) else { return false }
        update {
            $0.orders[index].status = .shipment
            $0.orders[index].paidAt = date
            $0.orders[index].transactionID = transactionID
            $0.orders[index].paymentPending = false
        }
        return persistenceError == nil
    }
    func markPaymentPending(_ orderID: String) {
        guard let index = state.orders.firstIndex(where: { $0.id == orderID }), state.orders[index].status == .payment else { return }
        update { $0.orders[index].paymentPending = true }
    }
    func refreshShipmentStatuses(now: Date = Date()) {
        guard state.orders.contains(where: { $0.status == .shipment && ($0.paidAt.map { now.timeIntervalSince($0) >= Self.shipmentDelay } ?? true) }) else { return }
        update { state in
            for index in state.orders.indices where state.orders[index].status == .shipment {
                // Old orders have no payment timestamp. Start their waiting period now.
                guard let paidAt = state.orders[index].paidAt else { state.orders[index].paidAt = now; continue }
                if now.timeIntervalSince(paidAt) >= Self.shipmentDelay { state.orders[index].status = .receipt }
            }
        }
    }
    func advance(_ orderID: String, to status: PurchaseStatus) {
        guard let order = state.orders.first(where: { $0.id == orderID }) else { return }
        let allowed: [PurchaseStatus: [PurchaseStatus]] = [.payment: [.cancelled], .shipment: [.receipt, .cancelled], .receipt: [.completed]]
        guard allowed[order.status]?.contains(status) == true, order.paymentPending != true else { return }
        update { state in
            guard let index = state.orders.firstIndex(where: { $0.id == orderID }) else { return }
            state.orders[index].status = status
            if status == .cancelled && order.discount > 0 { state.coupon = true }
        }
    }
    @discardableResult
    func deleteConversation(with shop: String) -> String? {
        guard state.messages.contains(where: { $0.shop == shop }) else { return nil }
        update { $0.messages.removeAll { $0.shop == shop } }
        return persistenceError
    }
    func send(to shop: String, text: String) {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        update { $0.messages.append(SupplierMessage(id: UUID(), shop: shop, text: text, created: Date())) }
    }
}
struct StoreError: Error { let message: String }
func money(_ cents: Int) -> String { String(format: "%.2f", Double(cents) / 100) }
