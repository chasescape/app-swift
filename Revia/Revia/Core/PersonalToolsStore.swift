import Foundation

struct ProductVisit: Codable {
    let product: WholesaleProduct
    let date: Date
}
enum LedgerKind: String, Codable, CaseIterable {
    case income = "收入", expense = "支出"
    var categories: [String] { self == .income ? ["卖货", "退款", "其他收入"] : ["进货", "运费", "日常开销", "其他支出"] }
}
struct LedgerEntry: Codable, Identifiable {
    var id: UUID = UUID()
    var kind: LedgerKind
    var amount: Int
    var category: String
    var note: String
    var date: Date
}
struct LedgerSummary {
    let income: Int
    let expense: Int
    var balance: Int { income - expense }
    init(entries: [LedgerEntry]) {
        income = entries.filter { $0.kind == .income }.reduce(0) { $0 + $1.amount }
        expense = entries.filter { $0.kind == .expense }.reduce(0) { $0 + $1.amount }
    }
}
private struct PersonalToolsState: Codable {
    var visits: [ProductVisit] = []
    var searches: [String] = []
    var entries: [LedgerEntry] = []
}
enum PersonalToolsError: LocalizedError {
    case invalid(String)
    var errorDescription: String? { if case .invalid(let message) = self { return message }; return nil }
}
final class PersonalToolsStore {
    static let shared = PersonalToolsStore()
    static let changed = Notification.Name("PersonalToolsStore.changed")
    private var state = PersonalToolsState()
    private let fileURL: URL
    var visits: [ProductVisit] { state.visits }
    var searches: [String] { state.searches }
    var entries: [LedgerEntry] { state.entries.sorted { $0.date > $1.date } }
    init(directory: URL? = nil) {
        let directory = directory ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("YiwuWholesale", isDirectory: true)
        fileURL = directory.appendingPathComponent("personal-tools-v1.json")
        if let data = try? Data(contentsOf: fileURL), let saved = try? JSONDecoder().decode(PersonalToolsState.self, from: data) { state = saved }
    }
    private func update(_ change: (inout PersonalToolsState) -> Void) throws {
        var next = state; change(&next)
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(next).write(to: fileURL, options: .atomic)
        } catch { throw PersonalToolsError.invalid("保存失败，请检查可用空间后重试") }
        state = next
        NotificationCenter.default.post(name: Self.changed, object: self)
    }
    func recordVisit(_ product: WholesaleProduct, date: Date = Date()) throws {
        try update {
            $0.visits.removeAll { $0.product.id == product.id }
            $0.visits.insert(ProductVisit(product: product, date: date), at: 0)
            $0.visits = Array($0.visits.prefix(100))
        }
    }
    func removeVisit(_ id: String) throws { try update { $0.visits.removeAll { $0.product.id == id } } }
    func clearVisits() throws { try update { $0.visits = [] } }
    func recordSearch(_ text: String) throws {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }
        guard value.count <= 100 else { throw PersonalToolsError.invalid("搜索词最多100字") }
        try update {
            $0.searches.removeAll { $0.caseInsensitiveCompare(value) == .orderedSame }
            $0.searches.insert(value, at: 0); $0.searches = Array($0.searches.prefix(20))
        }
    }
    func clearSearches() throws { try update { $0.searches = [] } }
    static func cents(_ text: String) -> Int? {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard value.range(of: "^[0-9]{1,7}(\\.[0-9]{1,2})?$", options: .regularExpression) != nil,
              let decimal = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")) else { return nil }
        let cents = NSDecimalNumber(decimal: decimal * 100).intValue
        return cents > 0 ? cents : nil
    }
    func saveEntry(_ entry: LedgerEntry, editing: Bool) throws {
        guard entry.amount > 0, entry.amount <= 999_999_999, entry.kind.categories.contains(entry.category), entry.note.count <= 80,
              entry.date.timeIntervalSince1970.isFinite else { throw PersonalToolsError.invalid("请检查金额、分类和备注") }
        if editing && !state.entries.contains(where: { $0.id == entry.id }) { throw PersonalToolsError.invalid("这条记录已被删除") }
        if !editing && state.entries.contains(where: { $0.id == entry.id }) { throw PersonalToolsError.invalid("这笔记录已保存") }
        guard editing || state.entries.count < 10_000 else { throw PersonalToolsError.invalid("记录已满，请先整理已有记录") }
        try update {
            if editing { $0.entries.removeAll { $0.id == entry.id } }
            $0.entries.append(entry)
        }
    }
    func deleteEntry(_ id: UUID) throws { try update { $0.entries.removeAll { $0.id == id } } }
    func entries(in month: Date, calendar: Calendar = .current) -> [LedgerEntry] {
        entries.filter { calendar.isDate($0.date, equalTo: month, toGranularity: .month) }
    }
}

/// Each comparison flow owns its selection; nothing is written to disk or shared globally.
final class ComparisonSession {
    private(set) var products: [WholesaleProduct] = []
    func selectPair(_ products: [WholesaleProduct]) throws {
        guard products.count == 2, Set(products.map(\.id)).count == 2 else {
            throw PersonalToolsError.invalid("请选择两件不同的商品")
        }
        self.products = products
    }
}
