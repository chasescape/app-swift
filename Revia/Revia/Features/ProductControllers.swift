import UIKit
import SnapKit

final class ProductDetailController: WholesalePage {
    let product: WholesaleProduct
    private var favoriteButton: ActionButton?
    init(product: WholesaleProduct) { self.product = product; super.init(nibName: nil, bundle: nil); title = "商品详情" }
    required init?(coder: NSCoder) { fatalError() }
    override var bottomInset: CGFloat { 110 }
    override var pageBackground: UIColor { Palette.background }
    override func viewDidLoad() {
        super.viewDidLoad()
        do { try PersonalToolsStore.shared.recordVisit(product) } catch { toast(error.localizedDescription) }
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "比价", primaryAction: UIAction { [weak self] _ in
            guard let self = self else { return }
            self.push(ComparisonPickerController(seed: self.product))
        })
        navigationItem.rightBarButtonItem?.accessibilityLabel = "加入商品比价"
        if let offer = product.offer { configureOfferBar(offer); return }
        let a = adapter
        let bar = UIView(); bar.backgroundColor = Palette.background; view.addSubview(bar)
        let buttons = row(spacing: a.w(12))
        let contact = textAction("问商家", a) { [weak self] in guard let self = self else { return }; self.push(ChatController(shop: self.product.shop)) }
        contact.setImage(UIImage(systemName: "bubble.left"), for: .normal); contact.tintColor = Palette.secondary
        contact.snp.makeConstraints { $0.width.equalTo(a.w(76)); $0.height.greaterThanOrEqualTo(44) }
        buttons.addArrangedSubview(contact)
        #if REVIA_COMMERCE
        let addToCart = primary("加入进货单", a) { [weak self] in self?.choose() }
        addToCart.titleLabel?.font = a.font(15, .semibold)
        addToCart.snp.remakeConstraints { $0.height.greaterThanOrEqualTo(max(50, a.h(52))) }
        buttons.addArrangedSubview(addToCart)
        #else
        let favorite = primary("收藏商品", a) { [weak self] in
            guard let self = self else { return }; self.store.toggleFavorite(self.product)
        }
        favorite.titleLabel?.font = a.font(15, .semibold)
        favorite.snp.remakeConstraints { $0.height.greaterThanOrEqualTo(max(50, a.h(52))) }
        favoriteButton = favorite; buttons.addArrangedSubview(favorite)
        updateFavoriteButton()
        #endif
        bar.addSubview(buttons); buttons.snp.makeConstraints { $0.leading.trailing.equalToSuperview().inset(a.w(19)); $0.top.equalToSuperview().offset(a.h(10)); $0.bottom.equalTo(view.safeAreaLayoutGuide).offset(-a.h(8)) }
        bar.snp.makeConstraints { $0.leading.trailing.bottom.equalToSuperview() }
    }
    override func render() {
        super.render()
        if let offer = product.offer { renderOffer(offer); return }
        let a = adapter
        #if REVIA_COMMERCE
        navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(systemName: store.state.favorites.contains(product.id) ? "heart.fill" : "heart"), primaryAction: UIAction { [weak self] _ in guard let self = self else { return }; self.store.toggleFavorite(self.product) }); navigationItem.rightBarButtonItem?.accessibilityLabel = "收藏商品"
        #else
        updateFavoriteButton()
        #endif
        let image = photo(product, radius: a.s(23)); image.snp.makeConstraints { $0.height.equalTo(a.h(295)) }; image.isUserInteractionEnabled = true; image.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(enlarge)))
        add(image)
        content.spacing = a.h(14)
        let overview = column(spacing: a.h(15))
        overview.addArrangedSubview(label(product.title, 18, a, weight: .semibold, lines: 2))
        let tiers = row(spacing: a.w(8), distribution: .fillEqually)
        for tier in product.tiers {
            #if REVIA_COMMERCE
            let button = ActionButton(action: { [weak self] in self?.choose(quantity: tier.min) })
            #else
            let button = ActionButton(); button.isUserInteractionEnabled = false
            #endif
            button.accessibilityLabel = "\(tier.min)\(product.unit)以上，每\(product.unit)\(money(tier.price))元"
            let stack = column([label("¥" + money(tier.price), 16, a, weight: .semibold), label("≥\(tier.min)\(product.unit)", 10, a, color: Palette.secondary)], spacing: a.h(7)); stack.alignment = .center; stack.isUserInteractionEnabled = false
            button.addSubview(stack); stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(a.s(11)) }; button.backgroundColor = Palette.soft; button.layer.cornerRadius = a.s(12); tiers.addArrangedSubview(button)
        }
        overview.addArrangedSubview(tiers)
        add(pad(overview, a, x: 17, y: 18))

        let purchasing = column(spacing: 0)
        purchasing.addArrangedSubview(detailRow("规格", value: "\(product.variants[0]) · \(product.moq)\(product.unit)") { [weak self] in self?.choose() })
        purchasing.addArrangedSubview(detailDivider())
        purchasing.addArrangedSubview(detailRow("配送", value: "同店满199包邮") { [weak self] in self?.showFreight() })
        purchasing.addArrangedSubview(detailDivider())
        purchasing.addArrangedSubview(detailRow("混批", value: "同款可混色") { [weak self] in self?.showMixRules() })
        add(pad(purchasing, a, x: 17, y: 17))

        let shopButton = ActionButton(action: { [weak self] in guard let self = self else { return }; self.push(SupplierController(shop: self.product.shop)) }); shopButton.accessibilityLabel = product.shop
        let mark = pad(icon("storefront", adapter: a, size: 23, color: Palette.pressed), a, x: 10, y: 10, color: Palette.soft, radius: 14)
        let stack = row([mark, column([label(product.shop, 14, a, weight: .semibold), label(product.location, 11, a, color: Palette.secondary)], spacing: a.h(6)), UIView(), icon("chevron.right", adapter: a, size: 12, color: Palette.tertiary)], spacing: a.w(10)); stack.isUserInteractionEnabled = false
        shopButton.addSubview(stack); stack.snp.makeConstraints { $0.edges.equalToSuperview() }
        add(pad(shopButton, a, x: 17, y: 16))

        let details = detailRow("介绍", value: "材质与包装") { [weak self] in
            guard let self = self else { return }
            self.info("商品介绍", paragraphs: [self.conciseDescription,
                "库存 \(self.store.available(self.product.id))\(self.product.unit)",
                "参考零售价 ¥\(money(self.product.retail)) /\(self.product.unit)"])
        }
        add(pad(details, a, x: 17, y: 2))
    }
    private func configureOfferBar(_ offer: CouponOffer) {
        let a = adapter
        let bar = UIView(); bar.backgroundColor = .white; view.addSubview(bar)
        let favorite = ActionButton { [weak self] in
            guard let self = self else { return }; self.store.toggleFavorite(self.product)
        }
        favoriteButton = favorite
        favorite.backgroundColor = Palette.soft; favorite.layer.cornerRadius = a.s(14)
        favorite.titleLabel?.font = a.font(12, .medium)
        favorite.setTitleColor(Palette.pressed, for: .normal)
        favorite.snp.makeConstraints { $0.width.equalTo(a.w(90)); $0.height.greaterThanOrEqualTo(48) }
        let link = primary(offer.discount > 0 ? "查看优惠" : "查看商品", a) { [weak self] in
            guard let self = self, let url = offer.destination else { return }
            self.push(OfferWebController(url: url))
        }
        link.isEnabled = offer.destination != nil; link.alpha = link.isEnabled ? 1 : 0.45
        if !link.isEnabled { link.setTitle("暂无商品链接", for: .normal) }
        let buttons = row([favorite, link], spacing: a.w(12)); bar.addSubview(buttons)
        buttons.snp.makeConstraints { $0.top.equalToSuperview().offset(a.h(12)); $0.leading.trailing.equalToSuperview().inset(a.w(20)); $0.bottom.equalTo(view.safeAreaLayoutGuide).offset(-a.h(10)) }
        bar.snp.makeConstraints { $0.leading.trailing.bottom.equalToSuperview() }
        updateFavoriteButton()
    }
    private func renderOffer(_ offer: CouponOffer) {
        let a = adapter
        updateFavoriteButton()
        let gallery = UIScrollView(); gallery.isPagingEnabled = true; gallery.showsHorizontalScrollIndicator = false
        gallery.backgroundColor = .white; gallery.layer.cornerRadius = a.s(22); gallery.clipsToBounds = true
        let images = row(spacing: 0); gallery.addSubview(images)
        images.snp.makeConstraints { $0.edges.equalTo(gallery.contentLayoutGuide); $0.height.equalTo(gallery.frameLayoutGuide) }
        for value in offer.imageURLs.prefix(6) {
            guard let url = CouponOffer.webURL(value) else { continue }
            let image = RemoteProductImage(); image.contentMode = .scaleAspectFit; image.load(url)
            images.addArrangedSubview(image); image.snp.makeConstraints { $0.width.equalTo(gallery.frameLayoutGuide); $0.height.equalTo(gallery.frameLayoutGuide) }
        }
        if offer.imageURLs.isEmpty { let placeholder = photo(product); images.addArrangedSubview(placeholder); placeholder.snp.makeConstraints { $0.width.equalTo(gallery.frameLayoutGuide) } }
        gallery.snp.makeConstraints { $0.height.equalTo(a.h(295)) }; add(gallery)
        if offer.imageURLs.count > 1 { let hint = label("左右滑动查看图片", 10, a, color: Palette.tertiary); hint.textAlignment = .center; add(hint) }
        let prices = row([label("¥" + money(product.tiers[0].price), 25, a, weight: .bold, color: Palette.pressed), label("到手价", 11, a, color: Palette.secondary), UIView()], spacing: a.w(7))
        if offer.originalPrice > product.tiers[0].price {
            let original = label("", 12, a, color: Palette.tertiary)
            original.attributedText = NSAttributedString(string: "¥" + money(offer.originalPrice), attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue, .foregroundColor: Palette.tertiary])
            prices.addArrangedSubview(original)
        }
        let overview = column([prices, label(product.subtitle.isEmpty ? product.title : product.subtitle, 16, a, weight: .semibold, lines: 0)], spacing: a.h(13))
        if offer.discount > 0 {
            overview.addArrangedSubview(label("优惠 ¥" + money(offer.discount), 12, a, weight: .medium, color: Palette.pressed))
        }
        add(pad(overview, a, x: 17, y: 18))
        var details: [UIView] = []
        for (key, value) in [("来源", offer.source), ("品牌", offer.brand), ("分类", offer.category), ("运费", offer.shipping), ("发货地", offer.location), ("销量", offer.salesVolume == "0" ? "" : offer.salesVolume)] where !value.isEmpty {
            details.append(row([label(key, 12, a, color: Palette.secondary), UIView(), label(value, 12, a, lines: 2)], spacing: a.w(16)))
        }
        if !details.isEmpty { add(pad(column(details, spacing: a.h(16)), a, x: 17, y: 18)) }
        if !offer.command.isEmpty {
            add(textAction("复制淘口令", a, color: Palette.pressed) { [weak self] in
                UIPasteboard.general.string = offer.command; self?.toast("淘口令已复制")
            })
        }
    }
    private var conciseDescription: String {
        let copy: [String: String] = [
            "cup": "450ml 玻璃杯，配吸管和防尘杯盖，独立纸盒包装。适合生活杂货店、礼品店选品。",
            "clip": "低饱和奶油配色，磨砂质感，适合日常盘发与小店饰品选品。",
            "bag": "轻便帆布手提袋，水果刺绣点缀，适合日常出行和礼品选品。",
            "clip-mini": "轻巧小号发夹，适合日常搭配与低预算试卖。颜色按所选混色组合装配。",
            "bag-gift": "轻便伴手礼包装袋，适合活动礼品和日常送礼。材质、尺寸可联系商家确认。",
            "cup-mini": "多色彩盖随行杯，独立盒装，适合生活小店小批量补货。"
        ]
        return copy[product.id] ?? product.description.components(separatedBy: "\n\n")[0]
    }
    private func detailDivider() -> UIView {
        let line = UIView(); line.backgroundColor = Palette.border.withAlphaComponent(0.6); line.snp.makeConstraints { $0.height.equalTo(0.5) }; return line
    }
    func detailRow(_ title: String, value: String, action: @escaping () -> Void) -> UIView {
        let a = adapter; let button = ActionButton(action: action); button.accessibilityLabel = title + value
        let heading = label(title, 12, a, color: Palette.secondary); heading.snp.makeConstraints { $0.width.equalTo(a.w(34)) }
        let body = label(value, 12, a, weight: .medium, lines: 0); body.setContentHuggingPriority(.defaultLow, for: .horizontal)
        let stack = row([heading, body, icon("chevron.right", adapter: a, size: 12, color: Palette.tertiary)], spacing: a.w(10)); stack.isUserInteractionEnabled = false
        button.addSubview(stack); stack.snp.makeConstraints { $0.leading.trailing.equalToSuperview(); $0.top.bottom.equalToSuperview().inset(a.h(14)) }; button.snp.makeConstraints { $0.height.greaterThanOrEqualTo(44) }; return button
    }
    private func updateFavoriteButton() {
        let saved = store.state.favorites.contains(product.id)
        favoriteButton?.setTitle(saved ? "已收藏" : "收藏商品", for: .normal)
        favoriteButton?.setImage(UIImage(systemName: saved ? "heart.fill" : "heart"), for: .normal)
        favoriteButton?.tintColor = product.offer == nil ? .white : Palette.pressed
        favoriteButton?.accessibilityLabel = saved ? "取消收藏商品" : "收藏商品"
    }
    func choose(quantity: Int? = nil) {
        #if REVIA_COMMERCE
        showSheet(SKUController(product: product, quantity: quantity))
        #else
        info("商品规格", paragraphs: [product.variants.joined(separator: " · ")])
        #endif
    }
    @objc func enlarge() { showSheet(PhotoController(product: product)) }
}

#if REVIA_COMMERCE
final class QuantityControl: UIView {
    private let valueLabel: UILabel
    private var value: Int
    private let minimum: Int
    private let maximum: Int
    private let onChange: (Int) -> Void
    init(value: Int, min: Int = 1, max: Int, adapter a: UIAdapter, change: @escaping (Int) -> Void) {
        self.value = value; minimum = min; maximum = max; onChange = change; valueLabel = label("\(value)", 13, a, weight: .medium)
        super.init(frame: .zero)
        valueLabel.textAlignment = .center; valueLabel.snp.makeConstraints { $0.width.greaterThanOrEqualTo(a.w(34)) }
        let minus = ActionButton(symbol: "minus", action: { [weak self] in self?.step(-1) }); minus.accessibilityLabel = "减少数量"
        let plus = ActionButton(symbol: "plus", action: { [weak self] in self?.step(1) }); plus.accessibilityLabel = "增加数量"
        for button in [minus, plus] { button.tintColor = Palette.secondary; button.snp.makeConstraints { $0.width.equalTo(a.s(32)); $0.height.greaterThanOrEqualTo(36) } }
        let stack = row([minus, valueLabel, plus], spacing: 0); addSubview(stack); stack.snp.makeConstraints { $0.edges.equalToSuperview() }; backgroundColor = Palette.background; layer.cornerRadius = a.s(10)
        accessibilityLabel = "采购数量"; accessibilityValue = "\(value)"
    }
    required init?(coder: NSCoder) { fatalError() }
    func step(_ delta: Int) { let result = Swift.min(maximum, Swift.max(minimum, value + delta)); guard result != value else { return }; value = result; valueLabel.text = "\(result)"; accessibilityValue = "\(result)"; onChange(result) }
}

final class SKUController: WholesalePage {
    let product: WholesaleProduct
    var quantity: Int
    var variant: String
    init(product: WholesaleProduct, quantity: Int? = nil) { self.product = product; self.quantity = quantity ?? product.moq; variant = product.variants[0]; super.init(nibName: nil, bundle: nil); title = "选择规格" }
    required init?(coder: NSCoder) { fatalError() }
    override var bottomInset: CGFloat { 30 }
    override func render() {
        super.render(); let a = adapter; let price = product.price(for: quantity)
        let image = photo(product, radius: a.s(14)); image.snp.makeConstraints { $0.size.equalTo(a.s(88)) }
        add(row([image, column([label(product.title, 13, a, weight: .semibold, lines: 2), label("¥\(money(price)) /\(product.unit)", 20, a, weight: .semibold), label("\(product.moq)\(product.unit)起批 · 库存\(store.available(product.id))\(product.unit)", 10, a, color: Palette.secondary)], spacing: a.h(8))], spacing: a.w(13)), label("规格", 12, a, weight: .semibold))
        add(chipRail(product.variants, selected: variant) { [weak self] value in self?.variant = value; self?.render() })
        let quantity = QuantityControl(value: self.quantity, max: store.available(product.id), adapter: a) { [weak self] value in self?.quantity = value; self?.render() }
        add(row([label("数量", 12, a, weight: .medium), UIView(), quantity]))
        let tiers = row(spacing: a.w(8), distribution: .fillEqually)
        for tier in product.tiers {
            let selected = price == tier.price
            let button = ActionButton(action: { [weak self] in self?.quantity = tier.min; self?.render() }); button.accessibilityLabel = "选择\(tier.min)\(product.unit)档位"
            let text = column([label("\(tier.min)\(product.unit)+", 12, a, weight: .semibold), label("¥\(money(tier.price))/\(product.unit)", 10, a, color: Palette.secondary)], spacing: a.h(6)); text.alignment = .center; text.isUserInteractionEnabled = false; button.addSubview(text); text.snp.makeConstraints { $0.edges.equalToSuperview().inset(a.s(10)) }; button.backgroundColor = selected ? Palette.soft : Palette.background; button.layer.cornerRadius = a.s(12); button.layer.borderColor = selected ? Palette.brand.cgColor : Palette.border.cgColor; button.layer.borderWidth = 1; tiers.addArrangedSubview(button)
        }
        add(tiers, row([label("小计", 12, a), UIView(), label("¥" + money(price * self.quantity), 20, a, weight: .bold)]))
        add(primary("加入进货单", a) { [weak self] in
            guard let self = self else { return }
            if let error = self.store.add(self.product, variant: self.variant, quantity: self.quantity) { self.toast(error) }
            else { self.dismiss(animated: true) }
        })
    }
}

#endif

final class PhotoController: WholesalePage {
    let product: WholesaleProduct
    init(product: WholesaleProduct) { self.product = product; super.init(nibName: nil, bundle: nil); title = "货品大图" }
    required init?(coder: NSCoder) { fatalError() }
    override var bottomInset: CGFloat { 20 }
    override func render() { super.render(); let image = photo(product); image.contentMode = .scaleAspectFit; image.snp.makeConstraints { $0.height.equalTo(image.snp.width) }; add(image) }
}
final class FavoritesController: WholesalePage {
    private var selecting = false
    private var selectedIDs = Set<String>()
    private let selectionBar = UIView()
    private let selectionActions = UIStackView()
    override var pageBackground: UIColor { Palette.background }
    override func viewDidLoad() {
        title = "我的收藏"; super.viewDidLoad()
        selectionBar.backgroundColor = .white
        selectionBar.layer.cornerRadius = adapter.s(18)
        view.addSubview(selectionBar)
        selectionActions.axis = .horizontal; selectionActions.spacing = adapter.w(14)
        selectionBar.addSubview(selectionActions)
        selectionActions.snp.makeConstraints { $0.edges.equalToSuperview().inset(adapter.s(12)) }
        selectionBar.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(adapter.w(20))
            $0.bottom.equalTo(view.safeAreaLayoutGuide).offset(-adapter.h(navigationController?.viewControllers.first === self ? 82 : 10))
        }
        updateSelectionBar()
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isMovingFromParent || tabBarController?.selectedViewController !== navigationController {
            selecting = false; selectedIDs = []
        }
    }
    override func render() {
        super.render(); let a = adapter
        let products = store.state.favorites.compactMap { store.product($0) }
        selectedIDs.formIntersection(Set(products.map(\.id)))
        if products.isEmpty { selecting = false }
        if navigationController?.viewControllers.first === self { add(label("我的收藏", 26, a, weight: .bold)) }
        if selecting {
            add(row([label("已选 \(selectedIDs.count) 件", 14, a, weight: .medium), UIView(), textAction("取消", a, color: Palette.pressed) { [weak self] in
                self?.selecting = false; self?.selectedIDs = []; self?.render()
            }]))
        }
        if products.isEmpty { add(empty("还没有收藏货源", subtitle: "", symbol: "heart") { [weak self] in self?.findGoods() }) }
        for product in products {
            let item = productRow(product, subtitle: "", price: "¥" + money(product.tiers[0].price) + (product.unit.isEmpty ? "" : " /" + product.unit)) { [weak self] in
                guard let self = self else { return }
                if self.selecting { self.toggleSelection(product.id) }
                else { self.push(ProductDetailController(product: product)) }
            }
            item.accessibilityIdentifier = product.id
            item.accessibilityHint = selecting ? "轻点切换选择" : "长按进入多选"
            item.accessibilityTraits = selectedIDs.contains(product.id) ? [.button, .selected] : .button
            let longPress = UILongPressGestureRecognizer(target: self, action: #selector(longPressed(_:)))
            longPress.minimumPressDuration = 0.45; item.addGestureRecognizer(longPress)
            item.accessibilityCustomActions = [UIAccessibilityCustomAction(name: "多选收藏") { [weak self] _ in self?.beginSelection(product.id); return true }]
            if selecting {
                let mark = icon(selectedIDs.contains(product.id) ? "checkmark.circle.fill" : "circle", adapter: a, size: 23, color: selectedIDs.contains(product.id) ? Palette.brand : Palette.tertiary)
                mark.isUserInteractionEnabled = true
                mark.accessibilityIdentifier = product.id
                mark.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(selectionMarkTapped(_:))))
                add(pad(row([mark, item], spacing: a.w(12)), a, x: 12, y: 12, color: selectedIDs.contains(product.id) ? Palette.soft : .white, radius: 16))
            } else { add(pad(item, a, x: 12, y: 12, radius: 16)) }
        }
        if selectionBar.superview != nil { updateSelectionBar() }
    }
    @objc private func longPressed(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began, let id = gesture.view?.accessibilityIdentifier else { return }
        beginSelection(id)
    }
    @objc private func selectionMarkTapped(_ gesture: UITapGestureRecognizer) {
        if let id = gesture.view?.accessibilityIdentifier { toggleSelection(id) }
    }
    private func beginSelection(_ id: String) {
        selecting = true; selectedIDs.insert(id)
        UISelectionFeedbackGenerator().selectionChanged(); render()
        UIAccessibility.post(notification: .announcement, argument: "已进入多选，已选\(selectedIDs.count)件")
    }
    private func toggleSelection(_ id: String) {
        if selectedIDs.contains(id) { selectedIDs.remove(id) } else { selectedIDs.insert(id) }
        render()
    }
    private func updateSelectionBar() {
        selectionBar.isHidden = !selecting
        selectionActions.arrangedSubviews.forEach { $0.removeFromSuperview() }
        if selecting {
            let ids = Set(store.state.favorites.filter { store.product($0) != nil })
            let allSelected = !ids.isEmpty && selectedIDs == ids
            let all = textAction(allSelected ? "取消全选" : "全选", adapter, color: Palette.pressed) { [weak self] in
                guard let self = self else { return }; self.selectedIDs = allSelected ? [] : ids; self.render()
            }
            all.snp.makeConstraints { $0.width.greaterThanOrEqualTo(60) }
            let remove = primary("取消收藏（\(selectedIDs.count)）", adapter) { [weak self] in self?.removeSelected() }
            remove.isEnabled = !selectedIDs.isEmpty; remove.alpha = remove.isEnabled ? 1 : 0.45
            selectionActions.addArrangedSubview(all); selectionActions.addArrangedSubview(remove)
            scroll.snp.remakeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide); $0.leading.trailing.equalToSuperview(); $0.bottom.equalTo(selectionBar.snp.top).offset(-adapter.h(8)) }
        } else {
            scroll.snp.remakeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide); $0.leading.trailing.bottom.equalToSuperview() }
        }
    }
    private func removeSelected() {
        guard !selectedIDs.isEmpty else { return }
        if let error = store.removeFavorites(selectedIDs) { toast(error); return }
        selectedIDs = []; selecting = false; render()
    }
}

final class SupplierController: WholesalePage {
    let shop: String
    init(shop: String) { self.shop = shop; super.init(nibName: nil, bundle: nil); title = "供货商店铺" }
    required init?(coder: NSCoder) { fatalError() }
    override func render() {
        super.render(); let a = adapter
        add(label(shop, 24, a, weight: .bold), label("义乌 · 同店满199元包邮", 11, a, color: Palette.secondary), primary("联系商家", a) { [weak self] in guard let self = self else { return }; self.push(ChatController(shop: self.shop)) })
        for product in store.products.filter({ $0.shop == shop }) { add(productRow(product, subtitle: "", price: "¥\(money(product.tiers[0].price))起") { [weak self] in self?.push(ProductDetailController(product: product)) }) }
    }
}
