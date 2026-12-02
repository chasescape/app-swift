import UIKit
import SnapKit

final class AddressBookController: WholesalePage {
    private let onSelect: ((ShippingAddress) -> Void)?
    private let selectedID: String?
    init(selectedID: String? = nil, onSelect: ((ShippingAddress) -> Void)? = nil) {
        self.selectedID = selectedID; self.onSelect = onSelect
        super.init(nibName: nil, bundle: nil)
        title = onSelect == nil ? "地址管理" : "选择收货地址"
    }
    required init?(coder: NSCoder) { fatalError() }
    override var pageBackground: UIColor { Palette.background }
    override var bottomInset: CGFloat { 110 }
    override func viewDidLoad() {
        super.viewDidLoad(); let a = adapter
        let footer = UIView(); footer.backgroundColor = Palette.background; view.addSubview(footer)
        let add = primary("新增地址", a) { [weak self] in self?.push(AddressEditorController()) }
        footer.addSubview(add)
        add.snp.makeConstraints { $0.leading.trailing.equalToSuperview().inset(a.w(20)); $0.top.equalToSuperview().offset(a.h(12)); $0.bottom.equalTo(view.safeAreaLayoutGuide).offset(-a.h(12)) }
        footer.snp.makeConstraints { $0.leading.trailing.bottom.equalToSuperview() }
    }
    override func render() {
        super.render(); let a = adapter
        if store.state.addresses.isEmpty {
            let blank = column([icon("mappin.and.ellipse", adapter: a, size: 34, color: Palette.brand), label("还没有收货地址", 17, a, weight: .semibold)], spacing: a.h(14)); blank.alignment = .center
            add(spacer(a.h(65)), blank)
            return
        }
        let values = store.state.addresses.sorted { lhs, rhs in
            if lhs.id == store.state.defaultAddressID { return rhs.id != lhs.id }
            if rhs.id == store.state.defaultAddressID { return false }
            return (store.state.addresses.firstIndex(of: lhs) ?? 0) < (store.state.addresses.firstIndex(of: rhs) ?? 0)
        }
        for address in values { add(addressCard(address)) }
    }
    private func addressCard(_ address: ShippingAddress) -> UIView {
        let a = adapter; let isDefault = store.state.defaultAddressID == address.id
        let body = ActionButton(action: { [weak self] in
            guard let self = self else { return }
            if let onSelect = self.onSelect { onSelect(address); self.navigationController?.popViewController(animated: true) }
            else { self.push(AddressEditorController(address: address)) }
        }); body.accessibilityLabel = "\(address.recipient) \(address.phone) \(address.location)" + (selectedID == address.id ? "，已选择" : "")
        let heading = row([label(address.recipient, 16, a, weight: .semibold), label(address.phone, 12, a, color: Palette.secondary), UIView()], spacing: a.w(10))
        if !address.tag.isEmpty {
            let tag = label(" " + address.tag + " ", 10, a, color: Palette.pressed); tag.backgroundColor = Palette.soft; tag.layer.cornerRadius = a.s(4); tag.clipsToBounds = true; heading.addArrangedSubview(tag)
        }
        if onSelect != nil { heading.addArrangedSubview(icon(selectedID == address.id ? "checkmark.circle.fill" : "circle", adapter: a, size: 21, color: selectedID == address.id ? Palette.brand : Palette.tertiary)) }
        let summary = column([heading, label(address.location, 13, a, color: Palette.secondary, lines: 0)], spacing: a.h(10)); summary.isUserInteractionEnabled = false
        body.addSubview(summary); summary.snp.makeConstraints { $0.edges.equalToSuperview() }
        let setDefault = textAction(isDefault ? "默认地址" : "设为默认", a, color: isDefault ? Palette.pressed : Palette.secondary) { [weak self] in self?.store.setDefaultAddress(address.id) }
        setDefault.setImage(UIImage(systemName: isDefault ? "checkmark.circle.fill" : "circle"), for: .normal); setDefault.tintColor = isDefault ? Palette.brand : Palette.tertiary
        setDefault.setPreferredSymbolConfiguration(UIImage.SymbolConfiguration(pointSize: a.s(14)), forImageIn: .normal)
        let actions = row([setDefault, UIView(), textAction("编辑", a) { [weak self] in self?.push(AddressEditorController(address: address)) }, textAction("删除", a) { [weak self] in self?.confirmDelete(address) }], spacing: a.w(17))
        let divider = UIView(); divider.backgroundColor = Palette.border.withAlphaComponent(0.6); divider.snp.makeConstraints { $0.height.equalTo(0.5) }
        let card = pad(column([body, divider, actions], spacing: a.h(13)), a, x: 17, y: 16, radius: 20)
        if selectedID == address.id { card.layer.borderColor = Palette.brand.cgColor; card.layer.borderWidth = 1 }
        return card
    }
    private func confirmDelete(_ address: ShippingAddress) {
        let alert = UIAlertController(title: "删除这个地址？", message: "删除后不会影响已生成的订单。", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in self?.store.deleteAddress(address.id) })
        present(alert, animated: true)
    }
}

final class AddressEditorController: WholesalePage, UITextFieldDelegate, UITextViewDelegate {
    private let original: ShippingAddress?
    private let recipient = UITextField()
    private let phone = UITextField()
    private let region = UITextField()
    private let detail = UITextView()
    private let defaultSwitch = UISwitch()
    private var tag = ""
    private var tagButtons: [ActionButton] = []
    private let footer = UIView()
    private var keyboardObserver: NSObjectProtocol?
    init(address: ShippingAddress? = nil) { original = address; super.init(nibName: nil, bundle: nil); title = address == nil ? "新增地址" : "编辑地址" }
    required init?(coder: NSCoder) { fatalError() }
    override var pageBackground: UIColor { Palette.background }
    override var bottomInset: CGFloat { 25 }
    override func viewDidLoad() {
        super.viewDidLoad(); let a = adapter
        footer.backgroundColor = Palette.background; view.addSubview(footer)
        footer.snp.makeConstraints { $0.leading.trailing.equalToSuperview(); $0.bottom.equalTo(view.keyboardLayoutGuide.snp.top) }
        let save = primary("保存地址", a) { [weak self] in self?.save() }; footer.addSubview(save)
        save.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: a.h(10), left: a.w(20), bottom: a.h(10), right: a.w(20))) }
        scroll.snp.remakeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide); $0.leading.trailing.equalToSuperview(); $0.bottom.equalTo(footer.snp.top) }
        keyboardObserver = NotificationCenter.default.addObserver(forName: UIResponder.keyboardDidShowNotification, object: nil, queue: .main) { [weak self] _ in self?.revealInput() }
    }
    override func render() {
        // This screen owns a draft; store updates must never rebuild a focused form.
        guard content.arrangedSubviews.isEmpty else { return }
        super.render(); let a = adapter
        recipient.text = original?.recipient; phone.text = original?.phone; region.text = original?.region; detail.text = original?.detail
        tag = original?.tag ?? ""
        let inputs = [(recipient, "收货人", "姓名"), (phone, "手机号", "11位手机号码"), (region, "所在地区", "省 / 市 / 区")]
        for (field, name, placeholder) in inputs {
            field.font = a.font(14); field.textColor = Palette.ink; field.placeholder = placeholder; field.accessibilityLabel = name; field.delegate = self; field.clearButtonMode = .whileEditing; field.returnKeyType = .next
            field.snp.makeConstraints { $0.height.greaterThanOrEqualTo(44) }
        }
        recipient.textContentType = .name; phone.textContentType = .telephoneNumber; phone.keyboardType = .numberPad; region.textContentType = .addressCityAndState
        add(pad(column([fieldRow("收货人", field: recipient), divider(), fieldRow("手机号", field: phone)], spacing: a.h(3)), a, x: 16, y: 5, radius: 20))
        detail.font = a.font(14); detail.textColor = Palette.ink; detail.backgroundColor = .clear; detail.delegate = self; detail.isScrollEnabled = false; detail.textContentType = .fullStreetAddress; detail.accessibilityLabel = "详细地址"; detail.textContainerInset = UIEdgeInsets(top: 8, left: 0, bottom: 8, right: 0); detail.textContainer.lineFragmentPadding = 0; detail.snp.makeConstraints { $0.height.greaterThanOrEqualTo(a.h(90)) }
        let chooseLocation = textAction("地图选址", a, color: Palette.pressed) { [weak self] in
            guard let self = self else { return }
            self.push(MapAddressPickerController { [weak self] selectedRegion, selectedDetail in
                self?.region.text = selectedRegion
                self?.detail.text = selectedDetail
            })
        }
        chooseLocation.setImage(UIImage(systemName: "mappin.and.ellipse"), for: .normal)
        chooseLocation.tintColor = Palette.brand
        chooseLocation.snp.makeConstraints { $0.width.equalTo(a.w(84)); $0.height.greaterThanOrEqualTo(44) }
        let regionRow = row([fieldRow("所在地区", field: region), chooseLocation], spacing: a.w(4))
        let addressFields = column([regionRow, divider(), label("详细地址", 13, a, weight: .medium), detail], spacing: a.h(10))
        add(pad(addressFields, a, x: 16, y: 12, radius: 20))
        let tags = row([label("标签", 13, a, weight: .medium), UIView()], spacing: a.w(8))
        for value in ["家", "公司", "店铺"] {
            let button = textAction(value, a) { [weak self] in self?.tag = self?.tag == value ? "" : value; self?.updateTags() }
            button.contentEdgeInsets = UIEdgeInsets(top: 6, left: a.w(13), bottom: 6, right: a.w(13)); button.layer.cornerRadius = a.s(10); tagButtons.append(button); tags.addArrangedSubview(button)
        }
        updateTags()
        defaultSwitch.onTintColor = Palette.brand
        defaultSwitch.isOn = original?.id == store.state.defaultAddressID || store.state.addresses.isEmpty
        defaultSwitch.isEnabled = !(store.state.addresses.isEmpty || (store.state.addresses.count == 1 && original != nil))
        defaultSwitch.accessibilityLabel = "设为默认地址"
        add(pad(column([tags, divider(), row([label("设为默认地址", 13, a, weight: .medium), UIView(), defaultSwitch])], spacing: a.h(15)), a, x: 16, y: 16, radius: 20))
    }
    deinit { if let keyboardObserver = keyboardObserver { NotificationCenter.default.removeObserver(keyboardObserver) } }
    override func storeDidChange() {}
    private func revealInput() {
        guard let input = ([recipient, phone, region] as [UIView] + [detail]).first(where: { $0.isFirstResponder }) else { return }
        view.layoutIfNeeded()
        scroll.scrollRectToVisible(input.convert(input.bounds, to: scroll).insetBy(dx: 0, dy: -16), animated: true)
    }
    func textFieldDidBeginEditing(_ textField: UITextField) { revealInput() }
    func textViewDidBeginEditing(_ textView: UITextView) { revealInput() }
    private func fieldRow(_ name: String, field: UITextField) -> UIView {
        let title = label(name, 13, adapter, weight: .medium); title.snp.makeConstraints { $0.width.equalTo(adapter.w(70)) }; return row([title, field], spacing: adapter.w(10))
    }
    private func divider() -> UIView { let view = UIView(); view.backgroundColor = Palette.border.withAlphaComponent(0.6); view.snp.makeConstraints { $0.height.equalTo(0.5) }; return view }
    private func updateTags() {
        for button in tagButtons { let selected = button.title(for: .normal) == tag; button.backgroundColor = selected ? Palette.soft : Palette.background; button.setTitleColor(selected ? Palette.pressed : Palette.secondary, for: .normal) }
    }
    private func save() {
        view.endEditing(true)
        let value = ShippingAddress(id: original?.id ?? UUID().uuidString, recipient: recipient.text ?? "", phone: phone.text ?? "", region: region.text ?? "", detail: detail.text ?? "", tag: tag)
        if let error = store.saveAddress(value, makeDefault: defaultSwitch.isOn) { toast(error); return }
        view.endEditing(true); navigationController?.popViewController(animated: true)
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool { if textField === recipient { phone.becomeFirstResponder() } else if textField === phone { region.becomeFirstResponder() } else { detail.becomeFirstResponder() }; return true }
}
