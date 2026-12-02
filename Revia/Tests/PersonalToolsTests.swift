import Foundation

@main
struct PersonalToolsTests {
    static func main() throws {
        let products = try JSONDecoder().decode([WholesaleProduct].self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("revia-tools-" + UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let tools = PersonalToolsStore(directory: directory)
        var checks = 0
        func check(_ value: @autoclosure () -> Bool, _ message: String) { guard value() else { fatalError(message) }; checks += 1; print("PASS: " + message) }
        func rejects(_ message: String, _ action: () throws -> Void) { do { try action(); fatalError(message) } catch { checks += 1; print("PASS: " + message) } }
        check(tools.visits.isEmpty && tools.searches.isEmpty && tools.entries.isEmpty, "new install starts with no invented records")
        try tools.recordVisit(products[0], date: Date(timeIntervalSince1970: 1))
        try tools.recordVisit(products[1], date: Date(timeIntervalSince1970: 2))
        try tools.recordVisit(products[0], date: Date(timeIntervalSince1970: 3))
        check(tools.visits.count == 2 && tools.visits.first?.product.id == products[0].id && tools.visits.first?.date == Date(timeIntervalSince1970: 3), "repeat visit moves to front without duplicates")
        try tools.recordSearch("  玻璃杯  "); try tools.recordSearch("bag"); try tools.recordSearch("BAG"); try tools.recordSearch("  ")
        check(tools.searches == ["BAG", "玻璃杯"], "searches trim blanks and deduplicate ignoring case")
        for index in 0..<25 { try tools.recordSearch("词\(index)") }
        check(tools.searches.count == 20 && tools.searches.first == "词24", "search history is bounded and newest first")
        check(PersonalToolsStore.cents("0.01") == 1 && PersonalToolsStore.cents("12.90") == 1290 && PersonalToolsStore.cents("9999999.99") == 999999999, "amounts convert to exact integer cents")
        check(["0", "-1", "1.001", "1e4", "nan", "10000000", ""].allSatisfy { PersonalToolsStore.cents($0) == nil }, "invalid, zero, negative and excessive amounts are rejected")
        var calendar = Calendar(identifier: .gregorian); calendar.timeZone = TimeZone(secondsFromGMT: 8 * 3600)!
        let november = calendar.date(from: DateComponents(year: 2026, month: 11, day: 20))!
        let october = calendar.date(from: DateComponents(year: 2026, month: 10, day: 31))!
        let income = LedgerEntry(kind: .income, amount: 9990, category: "卖货", note: "商品款", date: november)
        var expense = LedgerEntry(kind: .expense, amount: 3510, category: "进货", note: "补货", date: november)
        try tools.saveEntry(income, editing: false); try tools.saveEntry(expense, editing: false)
        try tools.saveEntry(LedgerEntry(kind: .expense, amount: 100, category: "运费", note: "", date: october), editing: false)
        let summary = LedgerSummary(entries: tools.entries(in: november, calendar: calendar))
        check(summary.income == 9990 && summary.expense == 3510 && summary.balance == 6480, "monthly totals separate income, expense and balance without crossing months")
        expense.amount = 4010; try tools.saveEntry(expense, editing: true)
        check(tools.entries.count == 3 && LedgerSummary(entries: tools.entries(in: november, calendar: calendar)).balance == 5980, "editing replaces the same entry and recomputes totals")
        rejects("duplicate save cannot double count a ledger entry") { try tools.saveEntry(income, editing: false) }
        var invalid = expense; invalid.amount = -1
        rejects("negative ledger amounts cannot be saved") { try tools.saveEntry(invalid, editing: true) }
        invalid = expense; invalid.category = "卖货"
        rejects("category must belong to the selected income or expense type") { try tools.saveEntry(invalid, editing: true) }
        invalid = expense; invalid.note = String(repeating: "字", count: 81)
        rejects("overlong notes are rejected") { try tools.saveEntry(invalid, editing: true) }
        let restored = PersonalToolsStore(directory: directory)
        check(restored.visits.count == 2 && restored.searches.count == 20 && restored.entries.count == 3, "history and accounting survive relaunch with product snapshots")
        try tools.deleteEntry(expense.id)
        rejects("deleted entry cannot be silently recreated by an old editor") { try tools.saveEntry(expense, editing: true) }
        check(tools.entries.count == 2, "delete removes only the chosen ledger entry")
        try tools.clearSearches(); try tools.clearVisits()
        check(tools.searches.isEmpty && tools.visits.isEmpty && tools.entries.count == 2, "clearing history preserves accounting")
        let session = ComparisonSession()
        try session.selectPair([products[0], products[1]])
        check(session.products.map(\.id) == [products[0].id, products[1].id], "starting comparison updates only the current session pair")
        rejects("cannot start comparison with one item") { try session.selectPair([products[0]]) }
        rejects("cannot compare a product against itself") { try session.selectPair([products[0], products[0]]) }
        check(session.products.map(\.id) == [products[0].id, products[1].id], "invalid selections leave the previous comparison intact")
        check(ComparisonSession().products.isEmpty, "reentering comparison starts with no previous selection")
        let savedJSON = try String(contentsOf: directory.appendingPathComponent("personal-tools-v1.json"), encoding: .utf8)
        check(!savedJSON.contains("comparisons"), "comparison results are never written into persistent data")
        let blocked = directory.appendingPathComponent("not-a-directory")
        try Data([1]).write(to: blocked)
        let failing = PersonalToolsStore(directory: blocked)
        rejects("disk write failures are surfaced") { try failing.saveEntry(income, editing: false) }
        check(failing.entries.isEmpty, "failed save does not mutate in-memory totals")
        print("All \(checks) personal tools checks passed.")
    }
}
