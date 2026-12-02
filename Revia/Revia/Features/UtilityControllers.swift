import UIKit
import SnapKit

final class InformationController: WholesalePage {
    let paragraphs: [String]
    var extraAction: (String, () -> Void)?
    init(title: String, paragraphs: [String]) { self.paragraphs = paragraphs; super.init(nibName: nil, bundle: nil); self.title = title }
    required init?(coder: NSCoder) { fatalError() }
    override var bottomInset: CGFloat { 24 }
    override func render() {
        super.render()
        paragraphs.forEach { add(label($0, 14, adapter, color: Palette.secondary, lines: 0)) }
        if let extraAction = extraAction { add(primary(extraAction.0, adapter, action: extraAction.1)) }
    }
}
final class TextEditController: WholesalePage {
    let fieldTitle: String
    let initialValue: String
    let multiline: Bool
    let save: (String) -> String?
    private let field = UITextField()
    private let textView = UITextView()
    init(title: String, fieldTitle: String, value: String, multiline: Bool, save: @escaping (String) -> String?) {
        self.fieldTitle = fieldTitle; initialValue = value; self.multiline = multiline; self.save = save; super.init(nibName: nil, bundle: nil); self.title = title
    }
    required init?(coder: NSCoder) { fatalError() }
    override var bottomInset: CGFloat { 30 }
    override func render() {
        super.render(); let a = adapter
        add(label(fieldTitle, 13, a, weight: .semibold))
        if multiline {
            textView.font = a.font(15); textView.text = initialValue; textView.backgroundColor = Palette.background; textView.layer.cornerRadius = a.s(12); textView.textContainerInset = UIEdgeInsets(top: 14, left: 12, bottom: 14, right: 12); textView.accessibilityLabel = fieldTitle; textView.snp.makeConstraints { $0.height.equalTo(a.h(150)) }; add(textView)
        } else {
            field.text = initialValue; field.font = a.font(15); field.borderStyle = .roundedRect; field.accessibilityLabel = fieldTitle; field.clearButtonMode = .whileEditing; field.snp.makeConstraints { $0.height.greaterThanOrEqualTo(46) }; add(field)
        }
        add(primary("保存", a) { [weak self] in guard let self = self else { return }; let value = (self.multiline ? self.textView.text ?? "" : self.field.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines); if let error = self.save(value) { self.toast(error) } else { self.view.endEditing(true); self.dismiss(animated: true) } })
    }
    override func storeDidChange() { /* Keep the editor stable during save notifications. */ }
}
final class CouponController: WholesalePage {
    override var bottomInset: CGFloat { 30 }
    override func viewDidLoad() { title = "进货券"; super.viewDidLoad() }
    override func render() {
        super.render(); let a = adapter
        let stack = row([label("¥10", 30, a, weight: .bold, color: Palette.pressed), column([label("进货满100减10", 16, a, weight: .semibold), label("商品满100元可用", 11, a, color: Palette.secondary)], spacing: 8)], spacing: a.w(18))
        add(pad(stack, a, y: 24, color: Palette.soft), primary(store.state.coupon ? "已领取" : "领取进货券", a) { [weak self] in guard let self = self else { return }; self.store.update { $0.coupon = true }; self.dismiss(animated: true) })
    }
}
final class CatalogFilterController: WholesalePage {
    let model: CatalogViewModel
    let applied: () -> Void
    private let price = UITextField()
    private var source: String
    private var priceDraft: String?
    private var displayedSources: [String] = []
    init(model: CatalogViewModel, applied: @escaping () -> Void) {
        self.model = model; self.applied = applied; source = model.source
        super.init(nibName: nil, bundle: nil); title = "筛选商品"
    }
    required init?(coder: NSCoder) { fatalError() }
    override var bottomInset: CGFloat { 30 }
    override func render() {
        super.render(); let a = adapter
        price.placeholder = "不限"; price.text = priceDraft ?? model.maxPrice.map { money($0) }; price.keyboardType = .decimalPad
        price.font = a.font(15); price.borderStyle = .roundedRect; price.accessibilityLabel = "到手价上限"
        price.snp.remakeConstraints { $0.height.greaterThanOrEqualTo(46) }
        add(label("到手价上限（元）", 13, a, weight: .semibold), price, label("商品来源", 13, a, weight: .semibold))
        displayedSources = model.availableSources
        if !displayedSources.contains(source) { source = "全部" }
        add(chipRail(displayedSources, selected: source) { [weak self] value in
            guard let self = self else { return }; self.priceDraft = self.price.text ?? ""; self.source = value; self.render()
        })
        add(row([textAction("重置", a) { [weak self] in
            self?.priceDraft = ""; self?.source = "全部"; self?.render()
        }, primary("查看商品", a) { [weak self] in self?.apply() }], distribution: .fillEqually))
    }
    override func storeDidChange() {
        guard displayedSources != model.availableSources else { return }
        priceDraft = price.text ?? ""
        render()
    }
    private func apply() {
        let value = (price.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if !value.isEmpty && CouponItemDTO.cents(value) == nil { toast("请输入有效价格"); return }
        model.maxPrice = value.isEmpty ? nil : CouponItemDTO.cents(value); model.source = source
        view.endEditing(true); applied(); dismiss(animated: true)
    }
}
