import SnapKit
import UIKit

final class HairConfirmationController: UIViewController {
  enum Style { case photo, workDeletion, annotationDeletion, membership, saveFailure }
  private let onDelete: () -> Void
  private let heading: String
  private let detail: String
  private let cancelTitle: String
  private let confirmTitle: String
  private let style: Style
  private let card = UIView()

  init(
    title: String = "确定删除这张照片吗？",
    message: String = "仅删除当前选择的原图，您已生成的新发型作品不会受到影响",
    cancelTitle: String = "取消", confirmTitle: String = "删除", style: Style = .photo,
    onDelete: @escaping () -> Void
  ) {
    self.onDelete = onDelete
    heading = title
    detail = message
    self.cancelTitle = cancelTitle
    self.confirmTitle = confirmTitle
    self.style = style
    super.init(nibName: nil, bundle: nil)
    modalPresentationStyle = .overFullScreen
    modalTransitionStyle = .crossDissolve
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor =
      style == .membership ? UIColor(hex: 0x4D4D4D)
      : UIColor.black.withAlphaComponent(style == .photo ? 0.55 : 0.7)
    view.accessibilityViewIsModal = true

    card.backgroundColor = .white
    card.layer.cornerRadius = 24
    view.addSubview(card)
    card.snp.makeConstraints {
      $0.centerX.equalToSuperview()
      $0.centerY.equalToSuperview().offset(style == .photo || style == .saveFailure ? 0 : -49.5)
      $0.width.equalTo(312).priority(.high)
      $0.leading.greaterThanOrEqualTo(view.safeAreaLayoutGuide).offset(24)
      $0.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).inset(24)
    }

    let title = hairLabel(heading, size: style == .photo ? 18 : 20, weight: .semibold)
    title.textAlignment = .center
    title.accessibilityTraits.insert(.header)
    let message = hairLabel(
      detail, size: 14,
      color: UIColor(hex: 0x888888))
    message.textAlignment = style == .membership || style == .saveFailure ? .center : .left
    if style != .photo {
      let paragraph = NSMutableParagraphStyle()
      paragraph.minimumLineHeight = 21
      paragraph.alignment = message.textAlignment
      message.attributedText = NSAttributedString(
        string: detail, attributes: [.paragraphStyle: paragraph])
    }
    let cancel = button(
      cancelTitle, background: UIColor(hex: 0xECECEC), foreground: UIColor(hex: 0xB8B8B8))
    cancel.addAction(
      UIAction { [weak self] _ in self?.dismiss(animated: true) }, for: .touchUpInside)
    let delete = button(
      confirmTitle,
      background: style == .annotationDeletion ? UIColor(hex: 0xFFF0F2) : .hairInk,
      foreground: style == .annotationDeletion ? UIColor(hex: 0xFF7D85) : .hairMint)
    delete.addAction(
      UIAction { [weak self] _ in
        guard let self else { return }
        self.view.isUserInteractionEnabled = false
        self.dismiss(animated: true, completion: self.onDelete)
      }, for: .touchUpInside)
    let buttons = hairHorizontal([cancel, delete], spacing: 10)
    if style == .photo {
      let messageContainer = UIView()
      messageContainer.addSubview(message)
      message.snp.makeConstraints {
        $0.top.bottom.equalToSuperview()
        $0.leading.trailing.equalToSuperview().inset(20)
      }
      let content = hairVertical([title, messageContainer, buttons], spacing: 12)
      card.addSubview(content)
      content.snp.makeConstraints {
        $0.top.equalToSuperview().offset(24)
        $0.leading.trailing.bottom.equalToSuperview().inset(16)
      }
    } else {
      [title, message, buttons].forEach(card.addSubview)
      title.snp.makeConstraints {
        $0.top.equalToSuperview().offset(24)
        $0.leading.trailing.equalToSuperview().inset(16)
        $0.height.greaterThanOrEqualTo(28)
      }
      message.snp.makeConstraints {
        $0.top.equalTo(title.snp.bottom).offset(8)
        $0.centerX.equalToSuperview()
        $0.width.equalToSuperview().multipliedBy(240.0 / 312)
        $0.height.greaterThanOrEqualTo(style == .membership || style == .saveFailure ? 21 : 42)
      }
      buttons.snp.makeConstraints {
        $0.top.equalTo(message.snp.bottom).offset(18)
        $0.leading.trailing.equalToSuperview().inset(16)
        $0.bottom.equalToSuperview().inset(16)
      }
    }
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    guard style != .photo else { return }
    let a = UIAdapter(size: view.bounds.size, safeArea: view.safeAreaInsets)
    card.snp.updateConstraints {
      $0.width.equalTo(a.w(312)).priority(.high)
      $0.centerY.equalToSuperview().offset(style == .saveFailure ? 0 : -a.h(49.5))
    }
  }

  private func button(_ title: String, background: UIColor, foreground: UIColor) -> UIButton {
    let button = UIButton(type: .system)
    button.setTitle(title, for: .normal)
    button.setTitleColor(foreground, for: .normal)
    button.titleLabel?.font = UIFontMetrics.default.scaledFont(
      for: .systemFont(ofSize: 16, weight: .semibold))
    button.titleLabel?.adjustsFontForContentSizeCategory = true
    button.backgroundColor = background
    button.layer.cornerRadius = 28
    button.snp.makeConstraints { $0.height.greaterThanOrEqualTo(56) }
    return button
  }

  override func accessibilityPerformEscape() -> Bool {
    dismiss(animated: true)
    return true
  }
}

extension UIViewController {
  func presentCreationMembershipRequired() {
    let alert = HairConfirmationController(title: "暂时无法制作",
      message: "请先查看当前可用权益", cancelTitle: "返回", confirmTitle: "查看权益",
      style: .saveFailure) { [weak self] in
        self?.present(HairPaywallController(mode: .plans), animated: true)
      }
    present(alert, animated: true)
  }

  func presentMembershipUnavailable() {
    let paywall = HairPaywallController(mode: .plans)
    present(paywall, animated: true)
  }
}
