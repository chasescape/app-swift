import UIKit
import SnapKit

enum Palette {
    static let brand = UIColor(hex: 0x8B72E8)
    static let pressed = UIColor(hex: 0x7056CD)
    static let soft = UIColor(hex: 0xF2EEFF)
    static let background = UIColor(hex: 0xF7F7FA)
    static let ink = UIColor(hex: 0x272338)
    static let secondary = UIColor(hex: 0x777487)
    static let tertiary = UIColor(hex: 0xA6A3B0)
    static let border = UIColor(hex: 0xEAE8F0)
    static let success = UIColor(hex: 0x35B98F)
    static let danger = UIColor(hex: 0xF15B68)
}
extension UIColor {
    convenience init(hex: UInt32) { self.init(red: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: 1) }
}
final class ActionButton: UIButton {
    var action: (() -> Void)?
    init(_ title: String = "", symbol: String? = nil, action: (() -> Void)? = nil) {
        super.init(frame: .zero)
        self.action = action
        setTitle(title, for: .normal)
        setTitleColor(Palette.ink, for: .normal)
        if let symbol = symbol { setImage(UIImage(systemName: symbol), for: .normal) }
        tintColor = Palette.ink
        addTarget(self, action: #selector(tapped), for: .touchUpInside)
        accessibilityLabel = title.isEmpty ? symbol : title
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    @objc private func tapped() { action?() }
}
func label(_ text: String, _ size: CGFloat, _ adapter: UIAdapter, weight: UIFont.Weight = .regular, color: UIColor = Palette.ink, lines: Int = 1) -> UILabel {
    let label = UILabel()
    label.text = text; label.font = adapter.font(size, weight); label.textColor = color
    label.numberOfLines = lines; label.adjustsFontForContentSizeCategory = true
    return label
}
func column(_ views: [UIView] = [], spacing: CGFloat = 6) -> UIStackView {
    let stack = UIStackView(arrangedSubviews: views); stack.axis = .vertical; stack.spacing = spacing; return stack
}
func row(_ views: [UIView] = [], spacing: CGFloat = 8, distribution: UIStackView.Distribution = .fill) -> UIStackView {
    let stack = UIStackView(arrangedSubviews: views); stack.axis = .horizontal; stack.alignment = .center; stack.spacing = spacing; stack.distribution = distribution; return stack
}
func icon(_ name: String, adapter: UIAdapter, size: CGFloat = 22, color: UIColor = Palette.secondary) -> UIImageView {
    let fallback = ["truck.box": "paperplane", "storefront": "building.2", "sparkles.rectangle.stack.fill": "sparkles"][name] ?? name
    let symbol = UIImage(systemName: name) ?? UIImage(systemName: fallback)
    let image = UIImageView(image: symbol?.withConfiguration(UIImage.SymbolConfiguration(pointSize: adapter.s(size), weight: .regular)))
    image.tintColor = color; image.contentMode = .scaleAspectFit
    image.snp.makeConstraints { $0.size.equalTo(adapter.s(size)) }
    image.isAccessibilityElement = false
    return image
}
func photo(_ product: WholesaleProduct, radius: CGFloat = 16, fitsOriginalAspect: Bool = false) -> UIImageView {
    let image: UIImageView
    if let url = CouponOffer.webURL(product.image), product.offer != nil {
        let remote = RemoteProductImage()
        if fitsOriginalAspect {
            remote.snp.makeConstraints { $0.height.equalTo(remote.snp.width) }
            remote.onImageLoaded = { [weak remote] loaded in
                guard let remote = remote, loaded.size.width > 0, loaded.size.height > 0 else { return }
                remote.snp.remakeConstraints { $0.height.equalTo(remote.snp.width).multipliedBy(loaded.size.height / loaded.size.width) }
            }
        }
        remote.load(url); image = remote
    } else { image = UIImageView(image: UIImage(named: product.asset)) }
    if fitsOriginalAspect, !(image is RemoteProductImage) {
        let size = image.image?.size ?? CGSize(width: 1, height: 1)
        image.snp.makeConstraints { $0.height.equalTo(image.snp.width).multipliedBy(size.height / max(size.width, 1)) }
    }
    image.contentMode = fitsOriginalAspect ? .scaleAspectFit : .scaleAspectFill; image.clipsToBounds = true; image.layer.cornerRadius = radius; image.backgroundColor = fitsOriginalAspect ? .white : Palette.soft
    image.accessibilityLabel = product.title
    return image
}
func surface(_ adapter: UIAdapter, color: UIColor = .white, radius: CGFloat = 22) -> UIView {
    let view = UIView(); view.backgroundColor = color; view.layer.cornerRadius = adapter.s(radius); return view
}
func pad(_ content: UIView, _ adapter: UIAdapter, x: CGFloat = 16, y: CGFloat = 16, color: UIColor = .white, radius: CGFloat = 22) -> UIView {
    let view = surface(adapter, color: color, radius: radius); view.addSubview(content)
    content.snp.makeConstraints { $0.leading.trailing.equalToSuperview().inset(adapter.w(x)); $0.top.bottom.equalToSuperview().inset(adapter.h(y)) }
    return view
}
func primary(_ title: String, _ adapter: UIAdapter, action: @escaping () -> Void) -> ActionButton {
    let button = ActionButton(title, action: action); button.backgroundColor = Palette.brand; button.setTitleColor(.white, for: .normal); button.titleLabel?.font = adapter.font(13, .semibold); button.layer.cornerRadius = adapter.s(14)
    button.contentEdgeInsets = UIEdgeInsets(top: adapter.h(12), left: adapter.w(16), bottom: adapter.h(12), right: adapter.w(16))
    button.snp.makeConstraints { $0.height.greaterThanOrEqualTo(max(44, adapter.h(46))) }
    return button
}
func textAction(_ text: String, _ adapter: UIAdapter, color: UIColor = Palette.secondary, action: @escaping () -> Void) -> ActionButton {
    let button = ActionButton(text, action: action); button.setTitleColor(color, for: .normal); button.titleLabel?.font = adapter.font(11); button.snp.makeConstraints { $0.height.greaterThanOrEqualTo(32) }; return button
}
func spacer(_ height: CGFloat) -> UIView { let view = UIView(); view.snp.makeConstraints { $0.height.equalTo(height) }; return view }

class WholesalePage: UIViewController, UIGestureRecognizerDelegate {
    let store = WholesaleStore.shared
    let scroll = UIScrollView()
    let content = UIStackView()
    var adapter: UIAdapter {
        // A page sheet has a shorter local view, but shares the full-screen design scale.
        // Resolve its scene window before viewDidLoad builds fonts and constraints.
        let keyWindow = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows).first { $0.isKeyWindow }
        return UIAdapter(size: view.window?.bounds.size ?? keyWindow?.bounds.size ?? view.bounds.size)
    }
    var observer: NSObjectProtocol?
    private var appliedSize = CGSize.zero
    var bottomInset: CGFloat { 120 }
    var pageBackground: UIColor { .white }
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = pageBackground
        appliedSize = adapter.size
        let dismissKeyboard = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboardOnBackgroundTap))
        dismissKeyboard.cancelsTouchesInView = false
        dismissKeyboard.delegate = self
        view.addGestureRecognizer(dismissKeyboard)
        scroll.alwaysBounceVertical = true; scroll.keyboardDismissMode = .interactive; scroll.showsVerticalScrollIndicator = false
        view.addSubview(scroll)
        scroll.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide); $0.leading.trailing.bottom.equalToSuperview() }
        content.axis = .vertical; content.spacing = adapter.h(18)
        scroll.addSubview(content)
        content.snp.makeConstraints {
            $0.edges.equalTo(scroll.contentLayoutGuide).inset(UIEdgeInsets(top: adapter.h(16), left: adapter.w(20), bottom: adapter.h(bottomInset), right: adapter.w(20)))
            $0.width.equalTo(scroll.frameLayoutGuide).offset(-adapter.w(40))
        }
        observer = NotificationCenter.default.addObserver(forName: WholesaleStore.changed, object: nil, queue: .main) { [weak self] _ in
            // Avoid destroying a focused input while the model changes in another view.
            self?.storeDidChange()
        }
        render()
    }
    deinit { if let observer = observer { NotificationCenter.default.removeObserver(observer) } }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); navigationController?.setNavigationBarHidden(navigationController?.parent is WholesaleTabController && navigationController?.viewControllers.first === self, animated: animated); render() }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let size = adapter.size
        guard size.width > 0, size.height > 0, size != appliedSize else { return }
        appliedSize = size
        // Initial controller loading may precede attachment to its scene's window.
        DispatchQueue.main.async { [weak self] in self?.refreshLayout() }
    }
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        coordinator.animate(alongsideTransition: nil) { [weak self] _ in self?.refreshLayout() }
    }
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if previousTraitCollection?.preferredContentSizeCategory != traitCollection.preferredContentSizeCategory { refreshLayout() }
    }
    func refreshLayout() {
        content.spacing = adapter.h(18)
        content.snp.updateConstraints {
            $0.edges.equalTo(scroll.contentLayoutGuide).inset(UIEdgeInsets(top: adapter.h(16), left: adapter.w(20), bottom: adapter.h(bottomInset), right: adapter.w(20)))
            $0.width.equalTo(scroll.frameLayoutGuide).offset(-adapter.w(40))
        }
        render()
    }
    // Ignore input views and controls so caret placement, selection, and actions remain native.
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var target = touch.view
        while let current = target {
            if current is UIControl || current is UITextView { return false }
            target = current.superview
        }
        return true
    }
    @objc private func dismissKeyboardOnBackgroundTap() { view.endEditing(true) }
    func storeDidChange() { render() }
    func render() { content.arrangedSubviews.forEach { $0.removeFromSuperview() } }
    func add(_ views: UIView...) { views.forEach { content.addArrangedSubview($0) } }
    func push(_ controller: UIViewController) { view.endEditing(true); navigationController?.pushViewController(controller, animated: true) }
    func showSheet(_ controller: UIViewController) {
        view.endEditing(true)
        let nav = UINavigationController(rootViewController: controller)
        nav.modalPresentationStyle = .pageSheet
        if let sheet = nav.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            if controller is LedgerEditorController { sheet.selectedDetentIdentifier = .large }
            #if REVIA_COMMERCE
            if controller is SKUController { sheet.selectedDetentIdentifier = .large }
            #endif
            sheet.prefersGrabberVisible = true; sheet.preferredCornerRadius = 28
        }
        present(nav, animated: true)
    }
    func toast(_ text: String) {
        let note = label(text, 12, adapter, weight: .medium, color: .white, lines: 0); note.textAlignment = .center
        let bubble = pad(note, adapter, color: Palette.ink, radius: 14); view.addSubview(bubble)
        bubble.snp.makeConstraints { $0.leading.trailing.equalToSuperview().inset(adapter.w(30)); $0.bottom.equalTo(view.safeAreaLayoutGuide).offset(-adapter.h(100)) }
        UIAccessibility.post(notification: .announcement, argument: text)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) { bubble.removeFromSuperview() }
    }
    func empty(_ title: String, subtitle: String, symbol: String = "shippingbox", actionTitle: String = "去找货", action: @escaping () -> Void) -> UIView {
        let stack = column(spacing: adapter.h(12))
        let image = icon(symbol, adapter: adapter, size: 34, color: Palette.brand)
        let mark = pad(image, adapter, x: 20, y: 20, color: Palette.soft)
        stack.alignment = .center
        stack.addArrangedSubview(mark); stack.addArrangedSubview(label(title, 17, adapter, weight: .semibold))
        if !subtitle.isEmpty {
            let description = label(subtitle, 12, adapter, color: Palette.secondary, lines: 0)
            description.textAlignment = .center; stack.addArrangedSubview(description)
        }
        stack.addArrangedSubview(primary(actionTitle, adapter, action: action))
        return pad(stack, adapter, x: 8, y: 40)
    }
    func findGoods() { (tabBarController as? WholesaleTabController)?.select(1) }
    func note(_ text: String) -> UILabel { let value = label(text, 10, adapter, color: Palette.tertiary, lines: 0); value.textAlignment = .center; return value }
    func info(_ title: String, paragraphs: [String]) { showSheet(InformationController(title: title, paragraphs: paragraphs)) }
}
