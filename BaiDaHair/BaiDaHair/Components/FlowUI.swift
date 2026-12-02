import SnapKit
import UIKit

/// Let horizontal carousels/paging win instead of the vertical feed swallowing their pan.
final class HairDirectionalScrollView: UIScrollView {
  enum Axis { case horizontal, vertical }
  private let axis: Axis
  init(axis: Axis) {
    self.axis = axis
    super.init(frame: .zero)
    isDirectionalLockEnabled = true
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
    if gestureRecognizer === panGestureRecognizer {
      let velocity = panGestureRecognizer.velocity(in: self)
      if velocity != .zero {
        return axis == .horizontal
          ? abs(velocity.x) > abs(velocity.y) : abs(velocity.y) >= abs(velocity.x)
      }
    }
    return super.gestureRecognizerShouldBegin(gestureRecognizer)
  }
}

func hairLabel(
  _ text: String, size: CGFloat = 16, weight: UIFont.Weight = .regular, color: UIColor = .hairInk
) -> UILabel {
  let label = UILabel()
  label.text = text
  label.font = UIFontMetrics.default.scaledFont(for: .systemFont(ofSize: size, weight: weight))
  label.textColor = color
  label.numberOfLines = 0
  label.adjustsFontForContentSizeCategory = true
  return label
}
func hairButton(
  _ title: String, primary: Bool = false, symbol: String? = nil, action: @escaping () -> Void
) -> UIButton {
  var c = UIButton.Configuration.plain()
  c.title = title
  c.baseForegroundColor = primary ? .hairMint : .hairInk
  c.background.backgroundColor = primary ? .hairInk : .white
  c.background.cornerRadius = 28
  c.contentInsets = NSDirectionalEdgeInsets(top: 15, leading: 18, bottom: 15, trailing: 18)
  c.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
    var out = incoming
    out.font = UIFontMetrics.default.scaledFont(for: .systemFont(ofSize: 16, weight: .semibold))
    return out
  }
  if let symbol {
    c.image = UIImage(systemName: symbol)
    c.imagePadding = 6
    c.preferredSymbolConfigurationForImage = .init(pointSize: 18)
  }
  let b = UIButton(configuration: c)
  b.addAction(UIAction { _ in action() }, for: .touchUpInside)
  b.configurationUpdateHandler = { button in
    guard var configuration = button.configuration else { return }
    configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer {
      incoming in
      var out = incoming
      out.font = UIFontMetrics.default.scaledFont(for: .systemFont(ofSize: 16, weight: .semibold))
      out.foregroundColor =
        button.isEnabled
        ? (primary ? UIColor.hairMint : UIColor.hairInk)
        : (primary ? UIColor.white : UIColor(hex: 0x646368))
      return out
    }
    button.configuration = configuration
  }
  b.titleLabel?.adjustsFontForContentSizeCategory = true
  b.accessibilityLabel = title
  return b
}
func hairIcon(_ symbol: String, label: String, action: @escaping () -> Void) -> UIButton {
  let b = hairButton("", symbol: symbol, action: action)
  b.configuration?.contentInsets = NSDirectionalEdgeInsets(
    top: 8, leading: 8, bottom: 8, trailing: 8)
  b.accessibilityLabel = label
  b.snp.makeConstraints { $0.size.equalTo(44) }
  return b
}
func hairSheetCloseButton(action: @escaping () -> Void) -> UIButton {
  let button = UIButton(type: .custom)
  let circle = UIView()
  circle.backgroundColor = UIColor(hex: 0xE8E8E8)
  circle.layer.cornerRadius = 12
  circle.isUserInteractionEnabled = false
  let icon = UIImageView(image: UIImage(systemName: "xmark"))
  icon.tintColor = UIColor(hex: 0x646368)
  icon.contentMode = .scaleAspectFit
  icon.preferredSymbolConfiguration = .init(pointSize: 10, weight: .semibold)
  button.addSubview(circle)
  circle.addSubview(icon)
  circle.snp.makeConstraints { $0.center.equalToSuperview(); $0.size.equalTo(24) }
  icon.snp.makeConstraints { $0.center.equalToSuperview(); $0.size.equalTo(11) }
  button.snp.makeConstraints { $0.size.equalTo(44) }
  button.accessibilityLabel = "关闭"
  button.addAction(UIAction { _ in action() }, for: .touchUpInside)
  return button
}
func hairImage(_ name: String, mode: UIView.ContentMode = .scaleAspectFill) -> UIImageView {
  let image = UIImageView(image: hairImageResource(name))
  image.contentMode = mode
  image.clipsToBounds = true
  return image
}
func hairRow(_ title: String, value: String = "", action: @escaping () -> Void) -> UIButton {
  let b = hairButton(
    title + (value.isEmpty ? "" : "    " + value), symbol: "chevron.right", action: action)
  b.configuration?.imagePlacement = .trailing
  b.contentHorizontalAlignment = .leading
  b.configuration?.background.cornerRadius = 16
  b.snp.makeConstraints { $0.height.greaterThanOrEqualTo(58) }
  return b
}
func hairHorizontal(_ views: [UIView], equal: Bool = true, spacing: CGFloat = 10) -> UIStackView {
  let stack = UIStackView(arrangedSubviews: views)
  stack.axis = .horizontal
  stack.spacing = spacing
  stack.distribution = equal ? .fillEqually : .fill
  return stack
}
func hairVertical(_ views: [UIView], spacing: CGFloat = 12) -> UIStackView {
  let stack = UIStackView(arrangedSubviews: views)
  stack.axis = .vertical
  stack.spacing = spacing
  return stack
}
func hairScrollRow(_ views: [UIView], spacing: CGFloat = 8) -> UIScrollView {
  let scroll = HairDirectionalScrollView(axis: .horizontal)
  scroll.showsHorizontalScrollIndicator = false
  let stack = hairHorizontal(views, equal: false, spacing: spacing)
  scroll.addSubview(stack)
  stack.snp.makeConstraints {
    $0.edges.equalTo(scroll.contentLayoutGuide)
    $0.height.equalTo(scroll.frameLayoutGuide)
  }
  return scroll
}

class HairFlowController: UIViewController {
  let scroll = HairDirectionalScrollView(axis: .vertical)
  let body = UIStackView()
  let header = UIView()
  let footer = UIStackView()
  var pageTitle = ""
  var rightButton: UIButton?
  var onBack: (() -> Void)?
  var a: UIAdapter {
    let host = presentingViewController?.view ?? view!
    return UIAdapter(
      size: CGSize(width: view.bounds.width, height: host.bounds.height),
      safeArea: host.safeAreaInsets)
  }
  private var measuredSize = CGSize.zero
  private var measuredInsets = UIEdgeInsets.zero
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .hairBackground
    body.axis = .vertical
    body.spacing = 16
    footer.axis = .horizontal
    footer.spacing = 10
    footer.distribution = .fillEqually
    [header, scroll, footer].forEach(view.addSubview)
    scroll.addSubview(body)
    scroll.keyboardDismissMode = .interactive
    scroll.contentInsetAdjustmentBehavior = .never
    rebuild()
  }
  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    if measuredSize != view.bounds.size || measuredInsets != view.safeAreaInsets {
      measuredSize = view.bounds.size
      measuredInsets = view.safeAreaInsets
      // Initial rendering can precede the final safe area. Recompute both typography and geometry.
      rebuild()
    }
  }
  func render() {}
  func rebuild() {
    guard isViewLoaded else { return }
    let offset = scroll.contentOffset
    body.arrangedSubviews.forEach { $0.removeFromSuperview() }
    footer.arrangedSubviews.forEach { $0.removeFromSuperview() }
    header.subviews.forEach { $0.removeFromSuperview() }
    rightButton = nil
    render()
    let label = hairLabel(pageTitle, size: a.s(18), weight: .semibold)
    label.textAlignment = .center
    let isSheet = presentingViewController != nil && navigationController == nil
    let backAction: () -> Void = { [weak self] in
      guard let self else { return }
      if let onBack = self.onBack {
        onBack()
      } else if self.navigationController?.viewControllers.first === self {
        self.dismiss(animated: true)
      } else {
        self.navigationController?.popViewController(animated: true)
      }
    }
    let back = isSheet
      ? hairSheetCloseButton(action: backAction)
      : hairIcon("chevron.left", label: "返回", action: backAction)
    header.addSubview(label)
    header.addSubview(back)
    back.snp.makeConstraints { make in
      if isSheet {
        make.trailing.equalToSuperview().inset(a.w(10))
      } else {
        make.leading.equalToSuperview().offset(a.w(10))
      }
      make.centerY.equalToSuperview()
    }
    label.snp.makeConstraints { make in
      make.center.equalToSuperview()
      make.leading.greaterThanOrEqualToSuperview().offset(60)
      make.trailing.lessThanOrEqualToSuperview().inset(60)
    }
    if let rightButton {
      header.addSubview(rightButton)
      rightButton.snp.makeConstraints {
        $0.trailing.equalToSuperview().inset(a.w(10))
        $0.centerY.equalToSuperview()
        $0.height.greaterThanOrEqualTo(44)
      }
    }
    customizeHeader()
    layoutPage()
    scroll.setContentOffset(offset, animated: false)
  }
  func customizeHeader() {}
  func layoutPage() {
    let hasFooter = !footer.arrangedSubviews.isEmpty
    header.snp.remakeConstraints {
      $0.top.equalTo(view.safeAreaLayoutGuide)
      $0.leading.trailing.equalToSuperview()
      $0.height.equalTo(max(54, a.h(54)))
    }
    footer.isHidden = !hasFooter
    footer.snp.remakeConstraints { make in
      make.leading.trailing.equalToSuperview().inset(a.w(16))
      make.bottom.equalTo(view.safeAreaLayoutGuide).inset(a.h(6))
      make.height.equalTo(hasFooter ? max(56, a.h(56)) : 0)
    }
    scroll.snp.remakeConstraints { make in
      make.top.equalTo(header.snp.bottom).offset(a.h(12))
      make.leading.trailing.equalToSuperview()
      if hasFooter {
        make.bottom.equalTo(footer.snp.top).offset(-a.h(14))
      } else {
        make.bottom.equalTo(view.safeAreaLayoutGuide)
      }
    }
    body.snp.remakeConstraints { make in
      make.edges.equalTo(scroll.contentLayoutGuide).inset(
        UIEdgeInsets(top: 0, left: a.w(16), bottom: a.h(20), right: a.w(16)))
      make.width.equalTo(scroll.frameLayoutGuide).offset(-a.w(32))
    }
    body.spacing = a.h(16)
  }
  func add(_ view: UIView) { body.addArrangedSubview(view) }
  func title(_ text: String, size: CGFloat = 20) {
    add(hairLabel(text, size: a.s(size), weight: .semibold))
  }
  func hint(_ text: String) { add(hairLabel(text, size: a.s(14), color: UIColor(hex: 0x7B8174))) }
  func action(
    _ title: String, primary: Bool = true, symbol: String? = nil, handler: @escaping () -> Void
  ) {
    footer.addArrangedSubview(hairButton(title, primary: primary, symbol: symbol, action: handler))
  }
  func push(_ controller: UIViewController) {
    navigationController?.pushViewController(controller, animated: true)
  }
  func message(_ title: String, _ text: String = "", retry: (() -> Void)? = nil) {
    let alert = UIAlertController(title: title, message: text, preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: retry == nil ? "知道了" : "取消", style: .cancel))
    if let retry { alert.addAction(UIAlertAction(title: "重试", style: .default) { _ in retry() }) }
    present(alert, animated: true)
  }
  func confirm(_ title: String, text: String, button: String = "删除", handler: @escaping () -> Void)
  {
    let alert = UIAlertController(title: title, message: text, preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: "取消", style: .cancel))
    alert.addAction(UIAlertAction(title: button, style: .destructive) { _ in handler() })
    present(alert, animated: true)
  }
  func empty(_ title: String, detail: String, button: String, handler: @escaping () -> Void) {
    let icon = UIImageView(image: UIImage(systemName: "photo.on.rectangle.angled"))
    icon.tintColor = UIColor(hex: 0xBBBBBB)
    icon.contentMode = .scaleAspectFit
    icon.snp.makeConstraints { $0.height.equalTo(a.s(70)) }
    let spacer = UIView()
    spacer.snp.makeConstraints { $0.height.equalTo(a.h(70)) }
    add(spacer)
    add(icon)
    let titleLabel = hairLabel(title, size: a.s(20), weight: .semibold)
    titleLabel.textAlignment = .center
    add(titleLabel)
    let detailLabel = hairLabel(detail, size: a.s(14), color: UIColor(hex: 0x7B8174))
    detailLabel.textAlignment = .center
    add(detailLabel)
    add(hairButton(button, primary: true, action: handler))
  }
}

extension UIViewController {
  func presentHairDrawer(_ panel: UIViewController, height: CGFloat, cornerRadius: CGFloat = 28) {
    panel.modalPresentationStyle = .custom
    panel.transitioningDelegate = HairDrawerTransition.shared
    panel.preferredContentSize.height = height
    panel.view.layer.cornerRadius = cornerRadius
    panel.view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
    panel.view.clipsToBounds = true
    present(panel, animated: true)
  }

  func presentHairCreation(_ draft: CreationDraft, onSubmit: @escaping (UUID) -> Void) {
    let panel = HairCreationController(draft: draft, onSubmit: onSubmit)
    let widthScale = view.bounds.width / 390
    let height: CGFloat
    if draft.video {
      height = (draft.inherited ? 282 : 450) * widthScale
    } else if draft.inherited {
      // Header, swatches, action and their gaps; the presenter adds the bottom safe area.
      height = (48 + 4 + 12 + 56 + 8) * widthScale + 76
    } else {
      height = 445
    }
    presentHairDrawer(panel, height: height, cornerRadius: draft.video ? 28 * widthScale : 32)
  }
}

private final class HairDrawerTransition: NSObject, UIViewControllerTransitioningDelegate {
  static let shared = HairDrawerTransition()
  func presentationController(
    forPresented presented: UIViewController, presenting: UIViewController?, source: UIViewController
  ) -> UIPresentationController? {
    HairDrawerPresentationController(presentedViewController: presented, presenting: presenting)
  }
  func animationController(forPresented presented: UIViewController, presenting: UIViewController,
    source: UIViewController) -> UIViewControllerAnimatedTransitioning? {
    HairDrawerAnimator(presenting: true)
  }
  func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
    HairDrawerAnimator(presenting: false)
  }
}

private final class HairDrawerPresentationController: UIPresentationController {
  private let dim = UIControl()
  private let homeIndicator = UIView()
  private var keyboardVisible = false

  override var frameOfPresentedViewInContainerView: CGRect {
    guard let containerView else { return .zero }
    let bounds = containerView.bounds
    let height = keyboardVisible
      ? bounds.height
      : min(bounds.height, presentedViewController.preferredContentSize.height + containerView.safeAreaInsets.bottom)
    return CGRect(x: 0, y: bounds.maxY - height, width: bounds.width, height: height)
  }

  override func presentationTransitionWillBegin() {
    guard let containerView else { return }
    dim.backgroundColor = UIColor.black.withAlphaComponent(0.62)
    dim.alpha = 0
    dim.addTarget(self, action: #selector(dismissDrawer), for: .touchUpInside)
    containerView.insertSubview(dim, at: 0)
    dim.frame = containerView.bounds
    homeIndicator.backgroundColor = .black
    homeIndicator.layer.cornerRadius = 2.5
    presentedViewController.view.addSubview(homeIndicator)
    homeIndicator.snp.makeConstraints {
      $0.centerX.equalToSuperview()
      $0.bottom.equalToSuperview().inset(8)
      $0.width.equalTo(134)
      $0.height.equalTo(5)
    }
    presentedViewController.transitionCoordinator?.animate(alongsideTransition: { _ in
      self.dim.alpha = 1
    })
    NotificationCenter.default.addObserver(self, selector: #selector(keyboardChanged(_:)),
      name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
  }

  override func dismissalTransitionWillBegin() {
    presentedViewController.transitionCoordinator?.animate(alongsideTransition: { _ in
      self.dim.alpha = 0
    })
  }

  override func containerViewWillLayoutSubviews() {
    super.containerViewWillLayoutSubviews()
    dim.frame = containerView?.bounds ?? .zero
    presentedView?.frame = frameOfPresentedViewInContainerView
  }

  @objc private func dismissDrawer() {
    if let flow = presentedViewController as? HairFlowController, let onBack = flow.onBack {
      onBack()
    } else {
      presentedViewController.dismiss(animated: true)
    }
  }

  @objc private func keyboardChanged(_ note: Notification) {
    guard let containerView,
      let frame = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
    let endFrame = containerView.convert(frame, from: nil)
    keyboardVisible = endFrame.intersects(containerView.bounds)
      && endFrame.minY < containerView.bounds.maxY - containerView.safeAreaInsets.bottom
    let duration = note.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval ?? 0.25
    UIView.animate(withDuration: duration) {
      self.presentedView?.frame = self.frameOfPresentedViewInContainerView
      self.presentedView?.layoutIfNeeded()
    }
  }

  deinit { NotificationCenter.default.removeObserver(self) }
}

private final class HairDrawerAnimator: NSObject, UIViewControllerAnimatedTransitioning {
  let presenting: Bool
  init(presenting: Bool) { self.presenting = presenting }
  func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval { 0.28 }
  func animateTransition(using context: UIViewControllerContextTransitioning) {
    let key: UITransitionContextViewKey = presenting ? .to : .from
    guard let view = context.view(forKey: key) else {
      context.completeTransition(false)
      return
    }
    let container = context.containerView
    if presenting {
      container.addSubview(view)
      let target = context.finalFrame(for: context.viewController(forKey: .to)!)
      view.frame = target.offsetBy(dx: 0, dy: target.height)
      UIView.animate(withDuration: transitionDuration(using: context), delay: 0,
        options: [.curveEaseOut]) {
        view.frame = target
      } completion: { _ in context.completeTransition(!context.transitionWasCancelled) }
    } else {
      UIView.animate(withDuration: transitionDuration(using: context), delay: 0,
        options: [.curveEaseIn]) {
        view.frame = view.frame.offsetBy(dx: 0, dy: view.frame.height)
      } completion: { _ in context.completeTransition(!context.transitionWasCancelled) }
    }
  }
}
