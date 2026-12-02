import UIKit
import SnapKit

final class ProfileController: WholesalePage {
    override var pageBackground: UIColor { UIColor(hex: 0xF8F7FB) }
    override func render() {
        super.render(); let a = adapter
        let avatar = profileAvatar(data: store.state.avatarData, size: 84, adapter: a) { [weak self] in self?.editProfile() }
        avatar.accessibilityLabel = "编辑个人资料"
        avatar.accessibilityHint = "轻点编辑资料"
        let name = label(store.state.nickname, 21, a, weight: .semibold, lines: 2)
        name.textAlignment = .center
        let heading = column([avatar, name], spacing: a.h(12))
        heading.alignment = .center
        heading.isLayoutMarginsRelativeArrangement = true
        heading.layoutMargins = UIEdgeInsets(top: a.h(24), left: 0, bottom: a.h(8), right: 0)
        add(heading)
        add(favoritesCard())
        let tools = column(spacing: 0)
        let toolItems: [(String, String, () -> Void)] = [
            ("浏览记录", "clock", { [weak self] in self?.push(BrowsingHistoryController()) }),
            ("商品比价", "arrow.left.arrow.right", { [weak self] in self?.push(ProductComparisonController()) }),
            ("摇一摇", "iphone.radiowaves.left.and.right", { [weak self] in self?.push(RandomProductController()) }),
            ("记账本", "book.closed", { [weak self] in self?.push(LedgerController()) })
        ]
        for (index, item) in toolItems.enumerated() {
            if index > 0 {
                let divider = UIView(); divider.backgroundColor = Palette.border; divider.snp.makeConstraints { $0.height.equalTo(0.5) }; tools.addArrangedSubview(divider)
            }
            tools.addArrangedSubview(serviceRow(item.0, symbol: item.1, action: item.2))
        }
        add(pad(tools, a, x: 16, y: 0, radius: 20))
        #if REVIA_COMMERCE
        let stats = row(spacing: 8, distribution: .fillEqually)
        for (i, data) in [(store.state.favorites.count, "收藏货源"), (store.state.coupon ? 1 : 0, "进货券"), (store.state.orders.count, "采购记录")].enumerated() {
            let button = ActionButton(action: { [weak self] in guard let self = self else { return }; if i == 0 { self.push(FavoritesController()) } else if i == 1 { self.showCoupons() } else { self.push(OrdersController()) } }); button.accessibilityLabel = "\(data.0)\(data.1)"
            let stack = column([label("\(data.0)", 24, a, weight: .bold), label(data.1, 11, a, color: Palette.secondary)], spacing: a.h(7)); stack.alignment = .center; stack.isUserInteractionEnabled = false; button.addSubview(stack); stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(a.h(5)) }; stats.addArrangedSubview(button)
        }
        add(stats)
        let orders = column(spacing: a.h(21))
        orders.addArrangedSubview(row([label("订单", 16, a, weight: .bold), UIView(), textAction("全部 ›", a) { [weak self] in self?.push(OrdersController()) }]))
        let statusRow = row(distribution: .fillEqually)
        for (status, symbol) in [(PurchaseStatus.payment, "creditcard"), (.shipment, "shippingbox"), (.receipt, "truck.box"), (.completed, "checkmark.seal")] {
            let button = ActionButton(action: { [weak self] in self?.push(OrdersController(filter: status)) }); button.accessibilityLabel = status.rawValue
            let mark = UIView(); mark.snp.makeConstraints { $0.height.equalTo(a.s(28)) }
            let image = icon(symbol, adapter: a, size: 25, color: UIColor(hex: 0x716181)); mark.addSubview(image); image.snp.makeConstraints { $0.center.equalToSuperview() }
            let count = store.state.orders.filter { $0.status == status }.count
            if count > 0 {
                let badge = label("\(count)", 9, a, color: .white); badge.backgroundColor = Palette.brand; badge.textAlignment = .center; badge.clipsToBounds = true; badge.layer.cornerRadius = a.s(7); mark.addSubview(badge); badge.snp.makeConstraints { $0.centerX.equalToSuperview().offset(a.s(15)); $0.top.equalToSuperview().offset(-5); $0.size.equalTo(a.s(15)) }
            }
            let stack = column([mark, label(status.rawValue, 11, a, color: Palette.secondary)], spacing: a.h(12)); stack.alignment = .center; stack.isUserInteractionEnabled = false; mark.snp.makeConstraints { $0.width.equalTo(a.s(38)) }; button.addSubview(stack); stack.snp.makeConstraints { $0.edges.equalToSuperview() }; statusRow.addArrangedSubview(button)
        }
        orders.addArrangedSubview(statusRow); add(pad(orders, a, x: 17, y: 19))
        #endif
        let services = column(spacing: 0)
        var items: [(String, String, () -> Void)] = [
            ("用户协议", "doc.text", { [weak self] in self?.push(LegalWebController(document: .terms)) }),
            ("隐私政策", "hand.raised", { [weak self] in self?.push(LegalWebController(document: .privacy)) }),
            ("意见反馈", "square.and.pencil", { [weak self] in self?.push(LegalWebController(document: .feedback)) })
        ]
        #if REVIA_COMMERCE
        items.insert(("地址管理", "mappin.and.ellipse", { [weak self] in self?.editAddress() }), at: 0)
        #endif
        for item in items {
            services.addArrangedSubview(serviceRow(item.0, symbol: item.1, action: item.2))
            let divider = UIView(); divider.backgroundColor = Palette.border.withAlphaComponent(0.7)
            divider.snp.makeConstraints { $0.height.equalTo(0.5) }
            services.addArrangedSubview(divider)
        }
        let version = row([icon("app.badge", adapter: a, size: 20, color: Palette.pressed), label("当前版本", 14, a), UIView(), label(appVersion, 12, a, color: Palette.secondary)], spacing: a.w(12))
        services.addArrangedSubview(pad(version, a, x: 0, y: 18, radius: 0))
        add(pad(services, a, x: 16, y: 0, radius: 20))
    }
    private func favoritesCard() -> UIView {
        let a = adapter
        let favorites = store.state.favorites.compactMap { store.product($0) }
        let card = ActionButton(action: { [weak self] in
            guard let self = self else { return }
            if favorites.isEmpty { self.findGoods() }
            else { self.push(FavoritesController()) }
        })
        card.backgroundColor = UIColor(hex: 0xEEE8FC)
        card.layer.cornerRadius = a.s(22)
        card.accessibilityLabel = favorites.isEmpty ? "我的收藏，暂无收藏，去发现好货" : "我的收藏，\(favorites.count)件商品，查看全部"
        let heading = row([
            icon("heart.fill", adapter: a, size: 17, color: Palette.pressed),
            label("我的收藏", 16, a, weight: .semibold), UIView(),
            label("\(favorites.count) 件", 12, a, color: Palette.pressed),
            icon("chevron.right", adapter: a, size: 11, color: Palette.pressed)
        ], spacing: a.w(8))
        let body = column([heading], spacing: a.h(17))
        if favorites.isEmpty {
            let action = row([label("去发现好货", 12, a, weight: .medium, color: .white), icon("arrow.right", adapter: a, size: 13, color: .white)], spacing: a.w(9))
            let pill = pad(action, a, x: 14, y: 10, color: Palette.brand, radius: 13)
            let copy = column([label("心动好货，随手收藏", 12, a, color: Palette.secondary), row([pill, UIView()], spacing: 0)], spacing: a.h(13))
            let illustration = UIView()
            illustration.snp.makeConstraints { $0.size.equalTo(a.s(76)) }
            let back = surface(a, color: .white.withAlphaComponent(0.45), radius: 18)
            illustration.addSubview(back)
            back.snp.makeConstraints { $0.size.equalTo(a.s(58)); $0.center.equalToSuperview().offset(a.s(5)) }
            back.transform = CGAffineTransform(rotationAngle: 0.18)
            let front = surface(a, color: .white, radius: 18)
            illustration.addSubview(front)
            front.snp.makeConstraints { $0.size.equalTo(a.s(60)); $0.center.equalToSuperview().offset(-a.s(3)) }
            let heart = icon("heart.fill", adapter: a, size: 27, color: Palette.brand)
            front.addSubview(heart); heart.snp.makeConstraints { $0.center.equalToSuperview() }
            front.transform = CGAffineTransform(rotationAngle: -0.10)
            body.addArrangedSubview(row([copy, illustration], spacing: a.w(12)))
        } else if favorites.count == 1, let product = favorites.first {
            let thumbnail = photo(product, radius: a.s(14))
            thumbnail.snp.makeConstraints { $0.size.equalTo(a.w(92)) }
            let text = column([
                label(product.title, 14, a, weight: .medium, lines: 2),
                label("¥\(money(product.tiers[0].price))" + (product.unit.isEmpty ? "" : " /" + product.unit), 13, a, weight: .semibold, color: Palette.pressed)
            ], spacing: a.h(10))
            body.addArrangedSubview(row([thumbnail, text], spacing: a.w(14)))
        } else {
            let previews = row(spacing: a.w(10), distribution: .fillEqually)
            for product in favorites.prefix(3) {
                let thumbnail = photo(product, radius: a.s(14))
                thumbnail.snp.makeConstraints { $0.height.equalTo(a.w(92)) }
                previews.addArrangedSubview(thumbnail)
            }
            body.addArrangedSubview(previews)
        }
        body.isUserInteractionEnabled = false
        card.addSubview(body)
        body.snp.makeConstraints { $0.edges.equalToSuperview().inset(a.w(18)) }
        return card
    }
    func editProfile() { showSheet(ProfileEditorController()) }
    private func serviceRow(_ title: String, symbol: String, action: @escaping () -> Void) -> UIView {
        let a = adapter
        let button = ActionButton(action: action); button.accessibilityLabel = title
        let stack = row([icon(symbol, adapter: a, size: 20, color: Palette.pressed), label(title, 14, a), UIView(), icon("chevron.right", adapter: a, size: 12, color: Palette.tertiary)], spacing: a.w(12))
        stack.isUserInteractionEnabled = false
        button.addSubview(stack)
        stack.snp.makeConstraints { $0.leading.trailing.equalToSuperview(); $0.top.bottom.equalToSuperview().inset(a.h(18)) }
        button.snp.makeConstraints { $0.height.greaterThanOrEqualTo(52) }
        return button
    }

}

final class InboxController: WholesalePage, UIContextMenuInteractionDelegate {
    let model = InboxViewModel()
    override func render() {
        super.render(); let a = adapter
        add(row([label("消息", 26, a, weight: .bold), UIView(), textAction("新会话 +", a, color: Palette.pressed) { [weak self] in self?.findGoods() }]))
        content.setCustomSpacing(a.h(26), after: content.arrangedSubviews.last!)
        #if REVIA_COMMERCE
        let notice = ActionButton(action: { [weak self] in self?.push(OrdersController()) }); notice.accessibilityLabel = "订单动态"
        let mark = pad(icon("bell", adapter: a, size: 21, color: Palette.pressed), a, x: 12, y: 12, radius: 15)
        let last = store.state.orders.first
        let message = last.map { $0.status.rawValue + " · " + ($0.lines.first?.product.title ?? "采购订单") } ?? "暂无订单"
        let stack = row([mark, column([label("订单动态", 14, a, weight: .semibold), label(message, 11, a, color: Palette.secondary)], spacing: 6), icon("chevron.right", adapter: a, size: 12, color: Palette.tertiary)], spacing: a.w(13)); stack.isUserInteractionEnabled = false
        notice.addSubview(stack); stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(a.s(17)) }; notice.backgroundColor = UIColor(hex: 0xF6F3FD); notice.layer.cornerRadius = a.s(20); add(notice)
        #endif
        if model.shops.isEmpty {
            add(empty("还没有会话", subtitle: "", symbol: "bubble.left.and.bubble.right", actionTitle: "去挑好货") { [weak self] in self?.findGoods() })
        } else {
            for shop in model.shops {
                let button = ActionButton(action: { [weak self] in self?.push(ChatController(shop: shop)) }); button.accessibilityLabel = shop
                button.accessibilityIdentifier = shop
                button.accessibilityHint = "长按可删除会话"
                button.addInteraction(UIContextMenuInteraction(delegate: self))
                button.accessibilityCustomActions = [UIAccessibilityCustomAction(name: "删除会话") { [weak self] _ in
                    self?.confirmDeleteConversation(shop); return true
                }]
                let text = column([label(shop, 15, a, weight: .semibold), label(model.last(shop)?.text ?? "", 12, a, color: Palette.secondary)], spacing: a.h(6))
                let stack = row([text, icon("chevron.right", adapter: a, size: 12, color: Palette.tertiary)], spacing: a.w(13))
                if let item = store.products.first(where: { $0.shop == shop }) { let image = photo(item, radius: a.s(18)); image.snp.makeConstraints { $0.size.equalTo(a.s(54)) }; stack.insertArrangedSubview(image, at: 0) }
                stack.isUserInteractionEnabled = false; button.addSubview(stack); stack.snp.makeConstraints { $0.leading.trailing.equalToSuperview(); $0.top.bottom.equalToSuperview().inset(a.h(18)) }
                let separator = UIView(); separator.backgroundColor = Palette.border; button.addSubview(separator); separator.snp.makeConstraints { $0.leading.trailing.bottom.equalToSuperview(); $0.height.equalTo(0.5) }; add(button)
            }
        }
    }
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
        guard let shop = interaction.view?.accessibilityIdentifier else { return nil }
        return UIContextMenuConfiguration(identifier: shop as NSString, previewProvider: nil) { [weak self] _ in
            UIMenu(children: [UIAction(title: "删除会话", image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] _ in
                self?.confirmDeleteConversation(shop)
            }])
        }
    }
    private func confirmDeleteConversation(_ shop: String) {
        let alert = UIAlertController(title: "删除会话？", message: "将清空与「\(shop)」的聊天记录。", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            guard let self = self else { return }
            if let error = self.store.deleteConversation(with: shop) { self.toast(error) }
        })
        present(alert, animated: true)
    }

}

final class ChatController: WholesalePage, UITextFieldDelegate {
    let shop: String
    private let composer = UIView()
    private let field = UITextField()
    init(shop: String) { self.shop = shop; super.init(nibName: nil, bundle: nil); title = shop }
    required init?(coder: NSCoder) { fatalError() }
    override var bottomInset: CGFloat { 20 }
    override func viewDidLoad() {
        super.viewDidLoad(); let a = adapter
        composer.backgroundColor = .white; view.addSubview(composer)
        composer.snp.makeConstraints { $0.leading.trailing.equalToSuperview(); $0.bottom.equalTo(view.keyboardLayoutGuide.snp.top) }
        let stack = column(spacing: a.h(10)); composer.addSubview(stack); stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: a.h(10), left: a.w(16), bottom: a.h(10), right: a.w(16))) }
        stack.addArrangedSubview(chipRail(["能混色吗？", "有优惠吗？", "何时发货？"], selected: "") { [weak self] text in self?.send(text) })
        field.placeholder = "输入消息"; field.font = a.font(13); field.backgroundColor = Palette.background; field.layer.cornerRadius = a.s(14); field.borderStyle = .roundedRect; field.returnKeyType = .send; field.delegate = self
        field.snp.makeConstraints { $0.height.greaterThanOrEqualTo(44) }
        stack.addArrangedSubview(row([field, primary("发送", a) { [weak self] in self?.send(self?.field.text ?? "") }]))
        scroll.snp.remakeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide); $0.leading.trailing.equalToSuperview(); $0.bottom.equalTo(composer.snp.top) }
    }
    override func render() {
        super.render(); let a = adapter
        if let product = store.products.first(where: { $0.shop == shop }) { add(productRow(product, subtitle: "\(product.moq)\(product.unit)起批", price: "¥\(money(product.tiers[0].price))起") { [weak self] in self?.push(ProductDetailController(product: product)) }) }
        for message in store.state.messages.filter({ $0.shop == shop }) {
            let text = label(message.text, 14, a, color: UIColor(hex: 0x71647F), lines: 0)
            let bubble = pad(text, a, x: 14, y: 12, color: Palette.soft, radius: 17)
            let line = UIView(); line.addSubview(bubble); bubble.snp.makeConstraints { $0.top.bottom.trailing.equalToSuperview(); $0.width.lessThanOrEqualToSuperview().multipliedBy(0.84); $0.leading.greaterThanOrEqualToSuperview() }; add(line)
        }
    }
    func send(_ value: String) {
        guard !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        guard value.count <= 1000 else { toast("每条消息最多1000字"); return }
        store.send(to: shop, text: value); field.text = ""; view.endEditing(true)
        view.layoutIfNeeded(); let y = max(-scroll.adjustedContentInset.top, scroll.contentSize.height - scroll.bounds.height + scroll.adjustedContentInset.bottom); scroll.setContentOffset(CGPoint(x: 0, y: y), animated: true)
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool { send(textField.text ?? ""); return true }
}

extension WholesalePage {
    func editAddress() { push(AddressBookController()) }
    func showMixRules() { info("混批规则", paragraphs: ["同款多色合并计算起批量与阶梯价。", "不同款分别起批，未勾选的商品不计入。"]) }
    func showFreight() { info("运费规则", paragraphs: ["同店满199元包邮，不满收8元。", "不同商家分别计算，优惠券不影响包邮门槛。"]) }
    #if REVIA_COMMERCE
    func showCoupons() { showSheet(CouponController()) }
    #endif
    func productRow(_ product: WholesaleProduct, subtitle: String, price: String, action: @escaping () -> Void) -> UIView {
        let a = adapter; let button = ActionButton(action: action); button.accessibilityLabel = product.title
        let image = photo(product, radius: a.s(13)); image.snp.makeConstraints { $0.size.equalTo(a.s(72)) }
        let text = column([label(product.title, 13, a, weight: .medium, lines: 2)], spacing: a.h(7))
        if !subtitle.isEmpty { text.addArrangedSubview(label(subtitle, 11, a, color: Palette.secondary, lines: 2)) }
        text.addArrangedSubview(label(price, 14, a, weight: .semibold))
        let stack = row([image, text, UIView()], spacing: a.w(12)); stack.isUserInteractionEnabled = false; button.addSubview(stack); stack.snp.makeConstraints { $0.edges.equalToSuperview() }; return button
    }
}
