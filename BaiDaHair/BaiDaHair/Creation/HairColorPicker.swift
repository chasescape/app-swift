import SnapKit
import UIKit

final class HairColorPicker: UIView {
  private let draft: CreationDraft
  var onChange: (() -> Void)?
  private let large: Bool
  private let compact: Bool
  private var circles: [Int: UIImageView] = [:]
  private var checks: [Int: UIImageView] = [:]
  private var buttons: [Int: UIButton] = [:]
  init(draft: CreationDraft, large: Bool = false, compact: Bool = false) {
    self.draft = draft
    self.large = large
    self.compact = compact
    super.init(frame: .zero)
    reload()
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  func reload() {
    subviews.forEach { $0.removeFromSuperview() }
    circles.removeAll()
    checks.removeAll()
    buttons.removeAll()
    let circleSize: CGFloat = 46
    let order = large ? [0, 2, 1, 3, 4, 5] : Array(HairStore.colors.indices)
    let items = order.map { index -> UIView in
      let button = UIButton(type: .custom)
      let circle = hairImage(HairStore.colorAssets[index], mode: .scaleAspectFit)
      circle.isUserInteractionEnabled = false
      circle.layer.cornerRadius = circleSize / 2
      button.addSubview(circle)
      circle.snp.makeConstraints {
        $0.top.equalToSuperview().offset(large || compact ? 0 : 4)
        $0.centerX.equalToSuperview()
        $0.size.equalTo(circleSize)
      }
      if index == 0 {
        let preserve = hairImage("design_a34c0", mode: .scaleAspectFit)
        button.addSubview(preserve)
        preserve.snp.makeConstraints {
          $0.center.equalTo(circle)
          $0.size.equalTo(circleSize * 0.55)
        }
      }
      let check = UIImageView(image: UIImage(systemName: "checkmark"))
      check.tintColor = .hairInk
      check.backgroundColor = .hairMint
      check.layer.cornerRadius = 9
      check.preferredSymbolConfiguration = .init(pointSize: 9, weight: .semibold)
      check.contentMode = .center
      button.addSubview(check)
      check.snp.makeConstraints {
        $0.top.trailing.equalTo(circle)
        $0.size.equalTo(18)
      }
      let label = hairLabel(HairStore.colors[index], size: large ? 16 : 13)
      label.textAlignment = .center
      label.numberOfLines = 1
      button.addSubview(label)
      label.snp.makeConstraints {
        $0.top.equalTo(circle.snp.bottom).offset(8)
        $0.centerX.equalToSuperview()
      }
      button.snp.makeConstraints { $0.width.equalTo(large ? (index == 0 ? 64 : 48) : 64) }
      button.accessibilityLabel = HairStore.colors[index]
      button.addAction(
        UIAction { [weak self] _ in
          guard let self else { return }
          self.draft.color = index
          self.updateSelection()
          self.onChange?()
        }, for: .touchUpInside)
      circles[index] = circle
      checks[index] = check
      buttons[index] = button
      return button
    }
    let row = hairScrollRow(items, spacing: large ? 10 : 8)
    addSubview(row)
    row.snp.makeConstraints { $0.edges.equalToSuperview() }
    snp.remakeConstraints { $0.height.equalTo(large || compact ? 76 : 85) }
    updateSelection()
  }
  private func updateSelection() {
    for (index, button) in buttons {
      let selected = index == draft.color
      button.accessibilityValue = selected ? "已选中" : "未选中"
      checks[index]?.isHidden = !selected
      circles[index]?.layer.borderWidth = selected && !large ? 2 : 0
      circles[index]?.layer.borderColor = UIColor.hairMint.cgColor
    }
  }
}

