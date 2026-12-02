// 当前版本仅浏览和收藏；启用 REVIA_COMMERCE 后可恢复交易功能。
#if REVIA_COMMERCE
import UIKit
import SnapKit

final class CartController: WholesalePage {
    private let bar = UIView()
    override var pageBackground: UIColor { Palette.background }
    override var bottomInset: CGFloat { 200 }
    override func viewDidLoad() {
        super.viewDidLoad(); view.addSubview(bar); bar.backgroundColor = Palette.background
        bar.snp.makeConstraints { $0.leading.trailing.equalToSuperview(); $0.bottom.equalTo(view.safeAreaLayoutGuide).offset(-adapter.h(82)) }
        renderBar()
    }
    override func render() {
        super.render(); let a = adapter; let bill = store.quote()
        add(row([label("进货单", 26, a, weight: .bold), label("\(store.state.cart.count)款", 12, a, color: Palette.secondary), UIView(), textAction("混批规则", a) { [weak self] in self?.showMixRules() }]))
        if store.state.cart.isEmpty {
            add(empty("进货单还空着", subtitle: "", symbol: "basket") { [weak self] in self?.findGoods() })
        } else {
            let shops = Array(Set(store.state.cart.compactMap { store.product($0.productID)?.shop })).sorted()
            for shop in shops {
                let stack = column(spacing: a.h(16))
                stack.addArrangedSubview(row([icon("storefront", adapter: a, size: 17, color: Palette.pressed), label(shop, 13, a, weight: .semibold), UIView()]))
                let subtotal = bill.rows.filter { $0.product.shop == shop }.reduce(0) { $0 + $1.price * $1.quantity }
                let hint = subtotal >= 19_900 ? "已享同店包邮" : "再购 ¥\(money(19_900 - subtotal)) 包邮"
                stack.addArrangedSubview(label(hint, 10, a, color: Palette.pressed))
                for line in store.state.cart where store.product(line.productID)?.shop == shop {
                    guard let product = store.product(line.productID) else { continue }
                    stack.addArrangedSubview(cartRow(line, product: product, bill: bill))
                }
                add(pad(stack, a, x: 15, y: 17))
            }
            add(textAction("运费规则 ›", a) { [weak self] in self?.showFreight() })
        }
        if isViewLoaded { renderBar() }
    }
    func cartRow(_ line: ProcurementLine, product: WholesaleProduct, bill: PurchaseQuote) -> UIView {
        let a = adapter
        let check = ActionButton(symbol: line.checked ? "checkmark.circle.fill" : "circle", action: { [weak self] in self?.store.update { state in if let index = state.cart.firstIndex(where: { $0.id == line.id }) { state.cart[index].checked.toggle() } } }); check.tintColor = line.checked ? Palette.brand : Palette.tertiary; check.accessibilityLabel = "\(line.checked ? "取消勾选" : "勾选")\(product.title)\(line.variant)"; check.snp.makeConstraints { $0.width.equalTo(a.s(23)); $0.height.greaterThanOrEqualTo(44) }
        let image = photo(product, radius: a.s(12)); image.snp.makeConstraints { $0.size.equalTo(a.s(78)) }
        let photoButton = ActionButton(action: { [weak self] in self?.push(ProductDetailController(product: product)) }); photoButton.accessibilityLabel = product.title; photoButton.addSubview(image); image.snp.makeConstraints { $0.edges.equalToSuperview() }
        let quantity = store.state.cart.filter { $0.checked && $0.productID == product.id }.reduce(0) { $0 + $1.quantity }
        let trash = ActionButton(symbol: "trash", action: { [weak self] in self?.store.update { $0.cart.removeAll { $0.id == line.id } } }); trash.tintColor = Palette.tertiary; trash.accessibilityLabel = "移除\(product.title)\(line.variant)"; trash.snp.makeConstraints { $0.width.equalTo(30); $0.height.equalTo(32) }
        let title = label(product.title, 12, a, weight: .semibold, lines: 2)
        let stepper = QuantityControl(value: line.quantity, max: store.available(product.id), adapter: a) { [weak self] quantity in if let error = self?.store.changeQuantity(line, quantity: quantity) { self?.toast(error) } }
        let info = column([title, label(line.variant, 10, a, color: Palette.secondary), row([label("¥\(money(product.price(for: quantity))) /\(product.unit)", 14, a, weight: .bold), UIView(), trash]), row([UIView(), stepper])], spacing: a.h(5))
        return row([check, photoButton, info], spacing: a.w(9))
    }
    func renderBar() {
        guard bar.superview != nil else { return }
        bar.subviews.forEach { $0.removeFromSuperview() }; let a = adapter; let quote = store.quote()
        let all = !store.state.cart.isEmpty && store.state.cart.allSatisfy(\.checked)
        let check = ActionButton("全选", action: { [weak self] in
            self?.store.update { state in
                for i in state.cart.indices { state.cart[i].checked = !all }
            }
        })
        var checkStyle = UIButton.Configuration.plain()
        checkStyle.image = UIImage(systemName: all ? "checkmark.circle.fill" : "circle")?
            .withConfiguration(UIImage.SymbolConfiguration(pointSize: a.s(18), weight: .regular))
        checkStyle.imagePadding = a.w(6)
        checkStyle.contentInsets = .zero
        checkStyle.baseForegroundColor = all ? Palette.brand : Palette.secondary
        checkStyle.attributedTitle = AttributedString("全选", attributes: AttributeContainer([
            .font: a.font(12), .foregroundColor: Palette.secondary
        ]))
        check.configuration = checkStyle
        check.accessibilityLabel = "全选商品"
        check.accessibilityValue = all ? "已全选" : "未全选"
        check.snp.makeConstraints { $0.height.greaterThanOrEqualTo(44) }

        let price = row([
            label("合计", 11, a, color: Palette.secondary),
            label("¥" + money(quote.total), 18, a, weight: .semibold)
        ], spacing: a.w(5))
        price.alignment = .firstBaseline
        price.setContentCompressionResistancePriority(.required, for: .horizontal)
        let checkout = primary("去结算", a) { [weak self] in
            guard let self = self else { return }
            if let error = self.store.validate() { self.toast(error) }
            else { self.push(CheckoutController()) }
        }
        checkout.layer.cornerRadius = a.s(14)
        checkout.snp.makeConstraints { $0.width.equalTo(a.w(106)) }
        let stack = row([check, UIView(), price, checkout], spacing: a.w(12))
        bar.addSubview(stack)
        stack.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(UIEdgeInsets(
                top: a.h(16), left: a.w(24), bottom: a.h(14), right: a.w(24)
            ))
        }
        bar.isHidden = store.state.cart.isEmpty
    }
}

final class CheckoutController: WholesalePage {
    private var isSubmitting = false
    private var useCoupon = true
    private var selectedAddressID: String?
    private let remark = UITextField()
    private let bar = UIView()
    override var bottomInset: CGFloat { 110 }
    override func viewDidLoad() {
        title = "确认订单"; selectedAddressID = store.state.defaultAddress?.id; super.viewDidLoad(); view.addSubview(bar); bar.backgroundColor = .white
        bar.snp.makeConstraints { $0.leading.trailing.bottom.equalToSuperview() }; renderBar()
    }
    override func render() {
        super.render(); let a = adapter; let bill = store.quote(useCoupon: useCoupon)
        let address = ActionButton(action: { [weak self] in
            guard let self = self else { return }
            self.push(AddressBookController(selectedID: self.selectedAddressID) { [weak self] value in self?.selectedAddressID = value.id; self?.render() })
        }); address.accessibilityLabel = "选择收货地址"
        let selected = store.shippingAddress(selectedAddressID)
        let addressText = selected.map { value in
            column([label(value.recipient + " · " + value.phone, 14, a, weight: .semibold), label(value.location, 13, a, color: Palette.secondary, lines: 0)], spacing: a.h(8))
        } ?? column([label("请选择收货地址", 14, a, weight: .semibold)], spacing: 0)
        let addressRow = row([icon("mappin.and.ellipse", adapter: a, color: Palette.brand), addressText, icon("chevron.right", adapter: a, size: 12)], spacing: a.w(12)); addressRow.isUserInteractionEnabled = false; address.addSubview(addressRow); addressRow.snp.makeConstraints { $0.edges.equalToSuperview().inset(a.s(16)) }; address.backgroundColor = Palette.soft; address.layer.cornerRadius = a.s(20); add(address)
        for shop in bill.shops {
            let stack = column([label(shop, 14, a, weight: .semibold)], spacing: a.h(17))
            for line in bill.rows where line.product.shop == shop { stack.addArrangedSubview(productRow(line.product, subtitle: "\(line.variant) · \(line.quantity)\(line.product.unit)", price: "¥\(money(line.price * line.quantity))") { [weak self] in self?.push(ProductDetailController(product: line.product)) }) }
            add(stack)
        }
        if store.state.coupon && bill.subtotal >= 10_000 {
            let button = ActionButton(useCoupon ? "✓ 使用满100减10进货券" : "使用满100减10进货券", action: { [weak self] in self?.useCoupon.toggle(); self?.render() }); button.setTitleColor(Palette.pressed, for: .normal); button.titleLabel?.font = a.font(13); button.snp.makeConstraints { $0.height.greaterThanOrEqualTo(44) }; add(button)
        }
        add(pad(costs(bill), a, color: Palette.background), label("采购备注", 13, a, weight: .semibold))
        remark.removeFromSuperview(); remark.placeholder = "选填"; remark.font = a.font(13); remark.borderStyle = .roundedRect; remark.snp.remakeConstraints { $0.height.greaterThanOrEqualTo(46) }; add(remark)
        if bar.superview != nil { renderBar() }
    }
    func renderBar() {
        bar.subviews.forEach { $0.removeFromSuperview() }; let a = adapter
        let button = primary(isSubmitting ? "处理中…" : "提交订单", a) { [weak self] in self?.confirmLocalPurchase() }
        button.isEnabled = !isSubmitting
        button.alpha = isSubmitting ? 0.6 : 1
        let stack = row([column([label("应付合计", 10, a, color: Palette.secondary), label("¥" + money(store.quote(useCoupon: useCoupon).total), 23, a, weight: .bold)], spacing: 5), UIView(), button]); bar.addSubview(stack)
        stack.snp.makeConstraints { $0.leading.trailing.equalToSuperview().inset(a.w(20)); $0.top.equalToSuperview().offset(a.h(12)); $0.bottom.equalTo(view.safeAreaLayoutGuide).offset(-a.h(9)) }
    }
    private func confirmLocalPurchase() {
        guard !isSubmitting else { return }
        guard let addressID = selectedAddressID, store.shippingAddress(addressID) != nil else { toast("请选择收货地址"); return }
        view.endEditing(true)
        isSubmitting = true; renderBar()
        switch store.submit(useCoupon: useCoupon, remark: remark.text ?? "", addressID: addressID) {
        case .failure(let error): isSubmitting = false; renderBar(); toast(error.message)
        case .success(let order):
            let controller = OrderDetailController(id: order.id)
            if let nav = navigationController {
                nav.setViewControllers([nav.viewControllers[0], controller], animated: true)
                // Persist and display the unpaid order before opening the payment sheet.
                controller.pay()
            }
        }
    }

}

final class OrdersController: WholesalePage {
    var filter: PurchaseStatus?
    init(filter: PurchaseStatus? = nil) { self.filter = filter; super.init(nibName: nil, bundle: nil); title = "采购订单" }
    required init?(coder: NSCoder) { fatalError() }
    override var bottomInset: CGFloat { 30 }
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "chart.bar"), primaryAction: UIAction { [weak self] _ in
            guard let self = self else { return }
            let model = ProfileViewModel()
            self.info("采购统计", paragraphs: ["累计采购 \(self.store.state.orders.count) 笔",
                "已完成 \(model.completed.count) 笔", "比参考零售价省 ¥\(money(model.savings))"])
        })
        navigationItem.rightBarButtonItem?.accessibilityLabel = "采购统计"
    }
    override func render() {
        super.render(); let a = adapter
        add(chipRail(["全部"] + PurchaseStatus.allCases.map(\.rawValue), selected: filter?.rawValue ?? "全部") { [weak self] value in self?.filter = PurchaseStatus(rawValue: value); self?.render() })
        let orders = store.state.orders.filter { filter == nil || $0.status == filter }
        if orders.isEmpty { add(empty("还没有这类订单", subtitle: "") { [weak self] in self?.findGoods() }) }
        for order in orders {
            let button = ActionButton(action: { [weak self] in self?.push(OrderDetailController(id: order.id)) }); button.accessibilityLabel = "采购单\(order.id.suffix(6)) \(order.status.rawValue)"
            let stack = column([row([label("采购单 · \(order.id.suffix(6))", 12, a, weight: .semibold), UIView(), label(order.status.rawValue, 12, a, color: Palette.pressed)])], spacing: a.h(16))
            if let first = order.lines.first {
                let image = photo(first.product, radius: a.s(13)); image.snp.makeConstraints { $0.size.equalTo(a.s(72)) }
                stack.addArrangedSubview(row([image, column([label(first.product.title, 13, a, weight: .medium, lines: 2), label("共\(order.lines.count)款 · \(order.quantity)件", 11, a, color: Palette.secondary)], spacing: 7), label("¥" + money(order.total), 16, a, weight: .bold)], spacing: a.w(12)))
            }
            stack.isUserInteractionEnabled = false; button.addSubview(stack); stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(a.s(16)) }; button.backgroundColor = Palette.background; button.layer.cornerRadius = a.s(20); add(button)
        }
    }
}
final class OrderDetailController: WholesalePage {
    let id: String
    private var isPaying = false
    init(id: String) { self.id = id; super.init(nibName: nil, bundle: nil); title = "订单详情" }
    required init?(coder: NSCoder) { fatalError() }
    override var bottomInset: CGFloat { 30 }
    override func render() {
        super.render(); let a = adapter
        guard let order = store.state.orders.first(where: { $0.id == id }) else { add(label("订单不存在", 20, a)); return }
        let statusIcon: String = order.status == .cancelled ? "xmark.circle" : order.status == .completed ? "checkmark.seal" : "shippingbox"
        add(row([icon(statusIcon, adapter: a, size: 26, color: Palette.brand), label(order.status.rawValue, 22, a, weight: .semibold), UIView()], spacing: a.w(10)), pad(column([label(order.address, 13, a, color: Palette.secondary, lines: 0)], spacing: 9), a, color: Palette.soft))
        if !order.remark.isEmpty { add(label("采购备注：" + order.remark, 12, a, color: Palette.secondary, lines: 0)) }
        for line in order.lines { add(productRow(line.product, subtitle: "\(line.variant) · \(line.quantity)\(line.product.unit)", price: "¥\(money(line.price * line.quantity))") { [weak self] in self?.push(ProductDetailController(product: line.product)) }) }
        let bill = column([costRow("商品金额", value: order.subtotal), costRow("运费", value: order.shipping)], spacing: a.h(13))
        if order.discount > 0 { bill.addArrangedSubview(costRow("优惠", value: -order.discount)) }
        bill.addArrangedSubview(costRow(order.status == .completed ? "实付" : "合计", value: order.total, emphasized: true))
        bill.addArrangedSubview(label("YW" + order.id, 9, a, color: Palette.tertiary, lines: 2))
        add(pad(bill, a, color: Palette.background))
        switch order.status {
        case .payment:
            let button = primary(isPaying ? "付款中…" : order.paymentPending == true ? "付款待确认" : "立即付款 ¥" + money(order.total), a) { [weak self] in self?.pay() }
            button.isEnabled = !isPaying && order.paymentPending != true
            button.alpha = button.isEnabled ? 1 : 0.6
            add(button)
        case .shipment: break
        case .receipt: add(primary("确认收货", a) { [weak self] in self?.store.advance(order.id, to: .completed) })
        case .completed, .cancelled: break
        }
        if order.status == .payment && !isPaying && order.paymentPending != true { add(textAction("取消订单", a) { [weak self] in self?.cancel(order) }) }
        add(textAction("联系供货商", a) { [weak self] in guard let shop = order.lines.first?.product.shop else { return }; self?.push(ChatController(shop: shop)) })
    }
    func pay() {
        guard !isPaying, let order = store.state.orders.first(where: { $0.id == id }), order.status == .payment, order.paymentPending != true else { return }
        isPaying = true
        if isViewLoaded { render() }
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            defer { self.isPaying = false; if self.isViewLoaded { self.render() } }
            do {
                switch try await LocalInAppPurchase.shared.purchase(orderID: self.id) {
                case .completed: break
                case .cancelled: self.toast("已取消付款，订单保留在待付款")
                case .pending: self.toast("付款待确认，订单保留在待付款")
                }
            } catch { self.toast(error.localizedDescription) }
        }
    }
    func statusText(_ status: PurchaseStatus) -> String {
        switch status { case .payment: return "订单已提交，请完成付款"; case .shipment: return "付款成功，等待商家发货"; case .receipt: return "货品已发出，等待确认收货"; case .completed: return "这次采购完成，下次补货还来这里"; case .cancelled: return "本次采购已取消，库存已释放" }
    }
    func cancel(_ order: PurchaseOrder) {
        let alert = UIAlertController(title: "取消本次采购？", message: "取消后，使用的进货券将退回券包。", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "继续采购", style: .cancel)); alert.addAction(UIAlertAction(title: "取消订单", style: .destructive) { [weak self] _ in self?.store.advance(order.id, to: .cancelled) }); present(alert, animated: true)
    }
}
extension WholesalePage {
    func costs(_ quote: PurchaseQuote) -> UIView {
        let rows = column([costRow("商品金额", value: quote.subtotal), costRow("运费", value: quote.shipping)], spacing: adapter.h(14))
        if quote.discount > 0 { rows.addArrangedSubview(costRow("优惠", value: -quote.discount)) }
        return rows
    }
    func costRow(_ name: String, value: Int, emphasized: Bool = false) -> UIView { row([label(name, emphasized ? 14 : 12, adapter, weight: emphasized ? .semibold : .regular, color: emphasized ? Palette.ink : Palette.secondary), UIView(), label((value < 0 ? "−¥" : "¥") + money(abs(value)), emphasized ? 21 : 13, adapter, weight: emphasized ? .bold : .medium)]) }
}

#endif
