import SnapKit
import UIKit

final class HairSettingsController: HairFlowController {
  override func render() {
    pageTitle = "设置"
    add(group(("使用权益", "settingsBenefits"), ("恢复购买", "settingsRestore")))
    add(group(("使用帮助", "settingsHelp"), ("联系我们", "settingsContact")))
    add(group(("隐私政策", "settingsPrivacy"), ("用户协议", "settingsAgreement")))
  }

  override func customizeHeader() {
    guard let back = header.subviews.compactMap({ $0 as? UIButton }).first else { return }
    back.configuration?.background.backgroundColor = .white
    back.configuration?.background.cornerRadius = a.s(16)
    back.configuration?.preferredSymbolConfigurationForImage = .init(
      pointSize: a.s(14), weight: .medium)
    back.configuration?.contentInsets = .zero
    back.snp.remakeConstraints {
      $0.leading.equalToSuperview().offset(a.w(16))
      $0.centerY.equalToSuperview()
      $0.size.equalTo(a.s(32))
    }
  }

  override func layoutPage() {
    super.layoutPage()
    body.spacing = a.h(20)
  }

  private func group(_ first: (String, String), _ second: (String, String)) -> UIView {
    let card = UIView()
    card.backgroundColor = .white
    card.layer.cornerRadius = a.s(20)
    card.clipsToBounds = true
    let top = row(title: first.0, imageName: first.1)
    let bottom = row(title: second.0, imageName: second.1)
    let separator = UIView()
    separator.backgroundColor = UIColor(hex: 0xF4F4F4)
    [top, bottom, separator].forEach(card.addSubview)
    card.snp.makeConstraints { $0.height.equalTo(a.h(128)) }
    top.snp.makeConstraints {
      $0.top.leading.trailing.equalToSuperview()
      $0.height.equalTo(a.h(64))
    }
    bottom.snp.makeConstraints {
      $0.leading.trailing.bottom.equalToSuperview()
      $0.height.equalTo(a.h(64))
    }
    separator.snp.makeConstraints {
      $0.leading.trailing.equalToSuperview().inset(a.w(16))
      $0.centerY.equalToSuperview()
      $0.height.equalTo(a.s(1))
    }
    return card
  }

  private func row(title: String, imageName: String) -> UIButton {
    let button = UIButton(type: .custom)
    button.accessibilityLabel = title
    let icon = UIImageView(image: UIImage(named: imageName)?.withRenderingMode(.alwaysOriginal))
    icon.contentMode = .scaleAspectFit
    let label = hairLabel(title, size: a.s(16), weight: .medium)
    label.numberOfLines = 1
    let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))
    chevron.tintColor = UIColor(hex: 0xB5B5B5)
    chevron.contentMode = .scaleAspectFit
    chevron.preferredSymbolConfiguration = .init(pointSize: a.s(12), weight: .regular)
    [icon, label, chevron].forEach {
      $0.isUserInteractionEnabled = false
      button.addSubview($0)
    }
    icon.snp.makeConstraints {
      $0.leading.equalToSuperview().offset(a.w(16))
      $0.centerY.equalToSuperview()
      $0.size.equalTo(a.s(26))
    }
    label.snp.makeConstraints {
      $0.leading.equalTo(icon.snp.trailing).offset(a.w(8))
      $0.centerY.equalToSuperview()
      $0.trailing.lessThanOrEqualTo(chevron.snp.leading).offset(-a.w(8))
    }
    chevron.snp.makeConstraints {
      $0.trailing.equalToSuperview().inset(a.w(18))
      $0.centerY.equalToSuperview()
      $0.width.equalTo(a.s(8))
      $0.height.equalTo(a.s(12))
    }
    button.addAction(UIAction { [weak self] _ in self?.open(title) }, for: .touchUpInside)
    return button
  }

  private func open(_ title: String) {
    switch title {
    case "恢复购买": HairSDKService.shared.restorePurchases(from: self)
    case "使用权益": presentMembershipUnavailable()
    case "使用帮助":
      message("使用帮助", "选择发型后选择照片和发色，确认开始制作。制作成功的作品会保存在作品中。按住结果可查看原图。")
    default: HairSDKService.shared.openInformation(title, from: self)
    }
  }
}
