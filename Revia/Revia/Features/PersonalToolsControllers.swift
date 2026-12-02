import UIKit
import SnapKit

class PersonalToolsPage: WholesalePage {
    let tools = PersonalToolsStore.shared
    private var toolsObserver: NSObjectProtocol?
    override var pageBackground: UIColor { Palette.background }
    override func viewDidLoad() {
        super.viewDidLoad()
        toolsObserver = NotificationCenter.default.addObserver(forName: PersonalToolsStore.changed, object: nil, queue: .main) { [weak self] _ in self?.toolsDidChange() }
    }
    deinit { if let toolsObserver = toolsObserver { NotificationCenter.default.removeObserver(toolsObserver) } }
    func toolsDidChange() { render() }
    func perform(_ action: () throws -> Void) {
        do { try action() } catch { toast(error.localizedDescription) }
    }
    func confirm(_ title: String, action: @escaping () throws -> Void) {
        let alert = UIAlertController(title: title, message: nil, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in self?.perform(action) })
        present(alert, animated: true)
    }
}

final class BrowsingHistoryController: PersonalToolsPage {
    override func viewDidLoad() { title = "浏览记录"; super.viewDidLoad() }
    override func render() {
        super.render(); let a = adapter
        if tools.visits.isEmpty {
            add(empty("还没有浏览记录", subtitle: "", symbol: "clock", actionTitle: "去看好货") { [weak self] in self?.findGoods() }); return
        }
        add(row([label("最近看过", 16, a, weight: .semibold), UIView(), textAction("清空", a) { [weak self] in
            self?.confirm("清空浏览记录？") { try PersonalToolsStore.shared.clearVisits() }
        }]))
        let formatter = DateFormatter(); formatter.locale = Locale(identifier: "zh_CN"); formatter.dateFormat = "M月d日 HH:mm"
        for visit in tools.visits {
            let product = store.product(visit.product.id) ?? visit.product
            let body = column([
                productRow(product, subtitle: formatter.string(from: visit.date), price: "¥" + money(product.tiers[0].price)) { [weak self] in self?.push(ProductDetailController(product: product)) },
                row([UIView(), textAction("移除", a) { [weak self] in self?.perform { try self?.tools.removeVisit(product.id) } }])
            ], spacing: 0)
            add(pad(body, a, x: 14, y: 10))
        }
    }
}

final class ProductComparisonController: PersonalToolsPage {
    let session: ComparisonSession
    init(session: ComparisonSession = ComparisonSession()) { self.session = session; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { fatalError() }
    private var cards: [UIView] = []
    private var result: UIView?
    private var animatedPair: [String] = []
    override func viewDidLoad() { title = "商品比价"; super.viewDidLoad() }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        let pair = session.products.map(\.id)
        guard pair.count == 2, pair != animatedPair else { return }
        animatedPair = pair
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        view.layoutIfNeeded()
        for (index, card) in cards.enumerated() {
            card.alpha = 0
            card.transform = CGAffineTransform(translationX: index == 0 ? -24 : 24, y: 0)
            UIView.animate(withDuration: 0.38, delay: 0.06 * Double(index), options: [.curveEaseOut, .allowUserInteraction]) {
                card.alpha = 1; card.transform = .identity
            }
        }
        result?.alpha = 0
        UIView.animate(withDuration: 0.3, delay: 0.28, options: [.curveEaseOut, .allowUserInteraction]) { self.result?.alpha = 1 }
    }
    override func render() {
        super.render(); let a = adapter; cards = []; result = nil
        let products = session.products.map { store.product($0.id) ?? $0 }
        add(row([label("两件好货，放一起比", 16, a, weight: .semibold), UIView(), textAction("重新选择", a, color: Palette.pressed) { [weak self] in self?.push(ComparisonPickerController(session: self?.session ?? ComparisonSession())) }]))
        guard products.count == 2 else {
            let slots = row(distribution: .fillEqually)
            for name in ["商品 A", "商品 B"] {
                let body = column([icon("plus", adapter: a, size: 28, color: Palette.brand), label(name, 14, a, color: Palette.secondary)], spacing: a.h(16)); body.alignment = .center
                slots.addArrangedSubview(pad(body, a, y: 42, color: Palette.soft))
            }
            add(slots, primary("选择两件商品", a) { [weak self] in self?.push(ComparisonPickerController(session: self?.session ?? ComparisonSession())) }); return
        }
        let values = products.map { $0.tiers[0].price }
        let difference = abs(values[0] - values[1])
        let summary = difference == 0 ? "两件商品价格相同" : "商品 \(values[0] < values[1] ? "A" : "B") 便宜 ¥" + money(difference)
        let banner = pad(column([label("到手价对比", 11, a, color: Palette.secondary), label(summary, 20, a, weight: .semibold, color: Palette.pressed)], spacing: a.h(8)), a, y: 20, color: Palette.soft)
        let pair = row(spacing: a.w(10), distribution: .fillEqually); pair.alignment = .top
        for (index, product) in products.enumerated() {
            let price = values[index], offer = product.offer
            let name = index == 0 ? "商品 A" : "商品 B"
            let image = photo(product, radius: a.s(12)); image.contentMode = .scaleAspectFit
            image.snp.makeConstraints { $0.height.equalTo(a.h(130)) }
            let title = label(product.title, 13, a, weight: .medium, lines: 3)
            title.snp.makeConstraints { $0.height.equalTo(a.font(13, .medium).lineHeight * 3) }
            let badge = difference == 0 ? "价格相同" : price == values.min() ? "价格较低" : ""
            let badgeLabel = label(badge, 11, a, color: Palette.pressed)
            badgeLabel.snp.makeConstraints { $0.height.equalTo(a.font(11).lineHeight) }
            let fields: [(String, String)] = [("到手价", "¥" + money(price)), ("优惠", offer.map { "¥" + money($0.discount) } ?? "未提供"), ("运费", offer?.shipping.isEmpty == false ? offer!.shipping : "未提供"), ("来源", offer?.source ?? "未提供"), ("品牌", offer?.brand.isEmpty == false ? offer!.brand : "未提供")]
            let body = column([label(name, 14, a, weight: .semibold), image, title, badgeLabel], spacing: a.h(12))
            for (key, value) in fields {
                let field = column([label(key, 10, a, color: Palette.secondary), label(value, key == "到手价" ? 19 : 12, a, weight: key == "到手价" ? .semibold : .regular, color: key == "到手价" ? Palette.pressed : Palette.ink, lines: 2)], spacing: a.h(5))
                field.snp.makeConstraints { $0.height.equalTo(a.h(key == "到手价" ? 50 : 48)) }
                body.addArrangedSubview(field)
            }
            body.addArrangedSubview(textAction("查看详情", a, color: Palette.pressed) { [weak self] in self?.push(ProductDetailController(product: product)) })
            let card = pad(body, a, x: 12, y: 16, radius: 18); cards.append(card); pair.addArrangedSubview(card)
        }
        add(banner, pair)
        result = banner
    }
}

final class ComparisonPickerController: PersonalToolsPage, UITextFieldDelegate, UIScrollViewDelegate {
    private let search = UISearchTextField()
    private let results = UIStackView()
    private let selection = UIStackView()
    private let footer = UIView()
    private var startButton: ActionButton?
    private var draft: [WholesaleProduct]
    private let session: ComparisonSession
    private var feedObserver: NSObjectProtocol?
    init(seed: WholesaleProduct? = nil, session: ComparisonSession = ComparisonSession()) {
        self.session = session
        if let seed = seed { draft = [seed] }
        else { draft = session.products }
        super.init(nibName: nil, bundle: nil); title = "选择两件商品"
    }
    required init?(coder: NSCoder) { fatalError() }
    override var bottomInset: CGFloat { 24 }
    override func viewDidLoad() {
        super.viewDidLoad(); scroll.delegate = self
        footer.backgroundColor = .white; view.addSubview(footer)
        selection.axis = .vertical; selection.spacing = adapter.h(10)
        footer.addSubview(selection)
        selection.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview().inset(adapter.s(16)); $0.bottom.equalTo(view.safeAreaLayoutGuide).offset(-adapter.h(10)) }
        footer.snp.makeConstraints { $0.leading.trailing.bottom.equalToSuperview() }
        scroll.snp.remakeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide); $0.leading.trailing.equalToSuperview(); $0.bottom.equalTo(footer.snp.top) }
        updateSelection()
        feedObserver = NotificationCenter.default.addObserver(forName: CouponCatalog.changed, object: nil, queue: .main) { [weak self] _ in self?.updateResults() }
        CouponCatalog.shared.loadIfNeeded()
    }
    deinit { if let feedObserver = feedObserver { NotificationCenter.default.removeObserver(feedObserver) } }
    override func render() {
        super.render(); let a = adapter
        search.placeholder = "搜索已加载商品"; search.font = a.font(14); search.delegate = self; search.returnKeyType = .search
        search.removeTarget(self, action: #selector(updateResults), for: .editingChanged)
        search.addTarget(self, action: #selector(updateResults), for: .editingChanged)
        search.snp.remakeConstraints { $0.height.greaterThanOrEqualTo(44) }
        results.axis = .vertical; results.spacing = a.h(10)
        add(search, label("勾选两件，再点开始比价", 12, a, color: Palette.secondary), results); updateResults()
    }
    override func storeDidChange() { updateResults() }
    override func toolsDidChange() { /* Keep selection local until the user starts comparison. */ }
    @objc private func updateResults() {
        results.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let query = ProductSearchQuery(search.text ?? "")
        let products = store.products.filter { ProductSearchEntry(product: $0).score(for: query) != nil }
        if products.isEmpty { results.addArrangedSubview(label("暂无匹配商品", 14, adapter, color: Palette.secondary)) }
        for product in products {
            let selected = draft.contains { $0.id == product.id }
            let button = ActionButton { [weak self] in self?.toggle(product) }
            button.accessibilityLabel = "\(selected ? "取消选择" : "选择")，\(product.title)，\(money(product.tiers[0].price))元"
            button.accessibilityTraits = selected ? [.button, .selected] : .button
            let thumbnail = photo(product, radius: adapter.s(10)); thumbnail.snp.makeConstraints { $0.size.equalTo(adapter.s(58)) }
            let mark = icon(selected ? "checkmark.circle.fill" : "circle", adapter: adapter, size: 23, color: selected ? Palette.brand : Palette.tertiary)
            let text = column([label(product.title, 13, adapter, weight: .medium, lines: 2), label("¥" + money(product.tiers[0].price), 14, adapter, weight: .semibold, color: Palette.pressed)], spacing: adapter.h(6))
            let body = row([thumbnail, text, mark], spacing: adapter.w(10)); body.isUserInteractionEnabled = false
            button.addSubview(body); body.snp.makeConstraints { $0.edges.equalToSuperview().inset(adapter.s(12)) }
            button.backgroundColor = selected ? Palette.soft : .white; button.layer.cornerRadius = adapter.s(16)
            results.addArrangedSubview(button)
        }
        let feed = CouponCatalog.shared
        if feed.lastError != nil { results.addArrangedSubview(textAction("加载失败，点击重试", adapter) { feed.load(refresh: feed.page == 0) }) }
        else if feed.haveMore { results.addArrangedSubview(label("正在加载…", 12, adapter, color: Palette.secondary)) }
        DispatchQueue.main.async { [weak self] in self?.view.layoutIfNeeded(); self?.loadNextPageIfNeeded() }
    }
    private func toggle(_ product: WholesaleProduct) {
        if let index = draft.firstIndex(where: { $0.id == product.id }) { draft.remove(at: index) }
        else {
            guard draft.count < 2 else { toast("已选两件，可先取消一件再更换"); return }
            draft.append(product)
        }
        UISelectionFeedbackGenerator().selectionChanged()
        updateResults(); updateSelection()
        if !UIAccessibility.isReduceMotionEnabled, let button = startButton {
            button.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
            UIView.animate(withDuration: 0.22) { button.transform = .identity }
        }
    }
    private func updateSelection() {
        selection.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let slots = row(spacing: adapter.w(12), distribution: .fillEqually)
        for index in 0..<2 {
            let name = index == 0 ? "商品 A" : "商品 B"
            if index < draft.count {
                let product = draft[index]
                let image = photo(product, radius: adapter.s(8)); image.snp.makeConstraints { $0.size.equalTo(adapter.s(38)) }
                let remove = ActionButton(symbol: "xmark.circle.fill") { [weak self] in self?.toggle(product) }
                remove.accessibilityLabel = "移除已选\(name)"; remove.tintColor = Palette.secondary
                remove.snp.makeConstraints { $0.size.equalTo(32) }
                slots.addArrangedSubview(row([image, label(name, 11, adapter), remove], spacing: 4))
            } else { slots.addArrangedSubview(label("\(name) · 待选择", 12, adapter, color: Palette.tertiary)) }
        }
        let button = primary("开始比价（\(draft.count)/2）", adapter) { [weak self] in self?.start() }
        button.isEnabled = draft.count == 2; button.alpha = button.isEnabled ? 1 : 0.45
        startButton = button; selection.addArrangedSubview(slots); selection.addArrangedSubview(button)
    }
    private func start() {
        do {
            let pair = draft.map { store.product($0.id) ?? $0 }
            try session.selectPair(pair); view.endEditing(true)
            guard let nav = navigationController else { return }
            if let existing = nav.viewControllers.first(where: { ($0 as? ProductComparisonController)?.session === session }) { nav.popToViewController(existing, animated: true) }
            else { nav.setViewControllers(Array(nav.viewControllers.dropLast()) + [ProductComparisonController(session: session)], animated: true) }
        } catch { toast(error.localizedDescription) }
    }
    func scrollViewDidScroll(_ scrollView: UIScrollView) { loadNextPageIfNeeded() }
    private func loadNextPageIfNeeded() {
        let feed = CouponCatalog.shared
        guard view.window != nil, navigationController?.topViewController === self, feed.page > 0, !feed.loading, feed.haveMore, feed.lastError == nil else { return }
        if scroll.contentOffset.y + scroll.bounds.height >= scroll.contentSize.height - 250 { feed.load() }
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool { textField.resignFirstResponder(); return true }
}

final class RandomProductController: WholesalePage {
    private var selected: WholesaleProduct?
    private var lastDraw = Date.distantPast
    override var pageBackground: UIColor { Palette.background }
    override var canBecomeFirstResponder: Bool { true }
    override func viewDidLoad() { title = "摇一摇"; super.viewDidLoad(); CouponCatalog.shared.loadIfNeeded() }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); becomeFirstResponder() }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); resignFirstResponder() }
    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) { if motion == .motionShake { draw() } }
    override func render() {
        super.render(); let a = adapter
        if selected == nil {
            let mark = icon("iphone.radiowaves.left.and.right", adapter: a, size: 58, color: Palette.brand)
            let heading = column([mark, label("摇一摇，发现一件好物", 19, a, weight: .semibold)], spacing: a.h(20)); heading.alignment = .center
            let prompt = surface(a, color: Palette.soft)
            prompt.addSubview(heading)
            heading.snp.makeConstraints { $0.center.equalToSuperview(); $0.leading.trailing.equalToSuperview().inset(a.w(16)) }
            prompt.snp.makeConstraints { $0.height.equalTo(a.h(360)) }
            add(prompt)
        }
        if let product = selected {
            let image = photo(product, radius: a.s(18), fitsOriginalAspect: true)
            let body = column([image, label(product.title, 16, a, weight: .semibold, lines: 2), label("¥" + money(product.tiers[0].price), 22, a, weight: .semibold, color: Palette.pressed), primary("查看商品", a) { [weak self] in self?.push(ProductDetailController(product: product)) }], spacing: a.h(14))
            add(pad(body, a))
        }
        if selected == nil {
            add(primary("随机抽一件", a) { [weak self] in self?.draw() })
        } else {
            let hint = textAction("摇一摇再抽一件", a) { [weak self] in self?.draw() }
            hint.titleLabel?.font = a.font(12)
            hint.snp.makeConstraints { $0.height.greaterThanOrEqualTo(44) }
            add(hint)
        }
    }
    private func draw() {
        guard Date().timeIntervalSince(lastDraw) > 0.7 else { return }
        guard !store.products.isEmpty else { CouponCatalog.shared.loadIfNeeded(); toast("商品还在路上，请稍后再试"); return }
        let candidates = store.products.count > 1 ? store.products.filter { $0.id != selected?.id } : store.products
        selected = candidates.randomElement(); lastDraw = Date()
        UIImpactFeedbackGenerator(style: .light).impactOccurred(); render()
    }
}

final class LedgerController: PersonalToolsPage {
    private var month = Date()
    private var filter = "全部"
    override func viewDidLoad() { title = "记账本"; super.viewDidLoad() }
    override func render() {
        super.render(); let a = adapter
        let formatter = DateFormatter(); formatter.locale = Locale(identifier: "zh_CN"); formatter.dateFormat = "yyyy年M月"
        let previous = textAction("‹", a) { [weak self] in self?.moveMonth(-1) }; previous.accessibilityLabel = "上个月"
        let next = textAction("›", a) { [weak self] in self?.moveMonth(1) }; next.accessibilityLabel = "下个月"
        add(row([previous, UIView(), label(formatter.string(from: month), 16, a, weight: .semibold), UIView(), next]))
        let entries = tools.entries(in: month)
        let summary = LedgerSummary(entries: entries)
        let totals = row(distribution: .fillEqually)
        for (name, amount) in [("收入", summary.income), ("支出", summary.expense), ("结余", summary.balance)] {
            totals.addArrangedSubview(column([label(name, 11, a, color: Palette.secondary), label((amount < 0 ? "−¥" : "¥") + money(abs(amount)), 17, a, weight: .semibold)], spacing: a.h(8)))
        }
        add(pad(totals, a, y: 22, color: Palette.soft))
        add(primary("记一笔 +", a) { [weak self] in self?.showSheet(LedgerEditorController(entry: nil)) })
        add(chipRail(["全部", "收入", "支出"], selected: filter) { [weak self] in self?.filter = $0; self?.render() })
        let visible = entries.filter { filter == "全部" || $0.kind.rawValue == filter }
        if visible.isEmpty { add(label("本月暂无\(filter == "全部" ? "流水" : filter)记录", 14, a, color: Palette.secondary)) }
        formatter.dateFormat = "M月d日 HH:mm"
        for entry in visible {
            let button = ActionButton { [weak self] in self?.showSheet(LedgerEditorController(entry: entry)) }
            button.accessibilityLabel = "\(entry.category)，\(entry.kind.rawValue)\(money(entry.amount))元，编辑"
            let title = column([label(entry.category, 15, a, weight: .medium), label([formatter.string(from: entry.date), entry.note].filter { !$0.isEmpty }.joined(separator: " · "), 11, a, color: Palette.secondary, lines: 2)], spacing: a.h(6))
            let amount = label((entry.kind == .income ? "+¥" : "−¥") + money(entry.amount), 17, a, weight: .semibold, color: entry.kind == .income ? Palette.pressed : Palette.ink)
            amount.setContentCompressionResistancePriority(.required, for: .horizontal)
            let body = row([title, UIView(), amount, icon("chevron.right", adapter: a, size: 10)]); body.isUserInteractionEnabled = false
            button.addSubview(body); body.snp.makeConstraints { $0.edges.equalToSuperview().inset(a.s(16)) }
            add(pad(button, a, x: 0, y: 0, radius: 16))
        }
    }
    private func moveMonth(_ offset: Int) { if let date = Calendar.current.date(byAdding: .month, value: offset, to: month) { month = date; render() } }
}

final class LedgerEditorController: PersonalToolsPage, UITextFieldDelegate {
    private let original: LedgerEntry?
    private let entryID: UUID
    private let amount = UITextField()
    private let note = UITextField()
    private let date = UIDatePicker()
    private let categories = UIStackView()
    private var kind: LedgerKind
    private var category: String
    init(entry: LedgerEntry?) {
        original = entry; entryID = entry?.id ?? UUID(); kind = entry?.kind ?? .expense; category = entry?.category ?? "进货"
        super.init(nibName: nil, bundle: nil); title = entry == nil ? "记一笔" : "编辑流水"
    }
    required init?(coder: NSCoder) { fatalError() }
    override var bottomInset: CGFloat { 30 }
    override func render() {
        guard content.arrangedSubviews.isEmpty else { return }
        super.render(); let a = adapter
        let kinds = UISegmentedControl(items: LedgerKind.allCases.map(\.rawValue)); kinds.selectedSegmentIndex = kind == .income ? 0 : 1
        kinds.addAction(UIAction { [weak self, weak kinds] _ in
            guard let self = self, let kinds = kinds else { return }; self.kind = kinds.selectedSegmentIndex == 0 ? .income : .expense
            self.category = self.kind.categories[0]; self.renderCategories()
        }, for: .valueChanged)
        amount.placeholder = "0.00"; amount.text = original.map { money($0.amount) }; amount.keyboardType = .decimalPad; amount.font = a.font(30, .semibold); amount.accessibilityLabel = "金额"
        amount.snp.makeConstraints { $0.height.greaterThanOrEqualTo(54) }
        note.placeholder = "备注（选填，最多80字）"; note.text = original?.note; note.font = a.font(14); note.accessibilityLabel = "备注"; note.borderStyle = .roundedRect; note.returnKeyType = .done; note.delegate = self
        note.snp.makeConstraints { $0.height.greaterThanOrEqualTo(46) }
        date.datePickerMode = .dateAndTime; date.preferredDatePickerStyle = .compact; date.locale = Locale(identifier: "zh_CN"); date.maximumDate = Date(); date.date = original?.date ?? Date(); date.accessibilityLabel = "记账时间"
        categories.axis = .vertical; renderCategories()
        add(kinds, pad(row([label("¥", 22, a, color: Palette.pressed), amount]), a, color: Palette.soft), label("分类", 13, a, weight: .medium), categories, row([label("时间", 13, a), UIView(), date]), note,
            primary("保存", a) { [weak self] in self?.save() })
        if let original = original {
            add(textAction("删除这笔记录", a, color: Palette.danger) { [weak self] in
                self?.confirm("删除这笔记录？") { [weak self] in
                    try PersonalToolsStore.shared.deleteEntry(original.id); self?.dismiss(animated: true)
                }
            })
        }
    }
    private func renderCategories() {
        categories.arrangedSubviews.forEach { $0.removeFromSuperview() }
        categories.addArrangedSubview(chipRail(kind.categories, selected: category) { [weak self] in self?.category = $0; self?.renderCategories() })
    }
    override func toolsDidChange() {}
    override func storeDidChange() {}
    private func save() {
        guard let cents = PersonalToolsStore.cents(amount.text ?? "") else { toast("请输入大于0的金额，最多两位小数"); return }
        let entry = LedgerEntry(id: entryID, kind: kind, amount: cents, category: category, note: (note.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines), date: date.date)
        do { try tools.saveEntry(entry, editing: original != nil); view.endEditing(true); dismiss(animated: true) }
        catch { toast(error.localizedDescription) }
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool { textField.resignFirstResponder(); return true }
}
