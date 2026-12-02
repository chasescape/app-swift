import SnapKit
import UIKit

final class HairOptionsController: HairFlowController {
  let mode: HairFunction
  let draft: CreationDraft
  private let viewModel: HairCreationViewModel
  private var lengthCards: [UIButton] = []
  private var lengthChecks: [UIImageView] = []
  init(mode: HairFunction, resuming saved: CreationDraft? = nil) {
    self.mode = mode
    draft = HairStore.shared.draft(
      key: "option-" + mode.rawValue, style: HairStyle.samples[0], function: mode)
    if let saved { draft.restore(from: saved) }
    viewModel = HairCreationViewModel(draft: draft)
    super.init(nibName: nil, bundle: nil)
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func viewDidLoad() {
    super.viewDidLoad()
    if mode == .volume {
      let background = HairGenerationBackground()
      background.isUserInteractionEnabled = false
      view.insertSubview(background, at: 0)
      background.snp.makeConstraints { $0.edges.equalToSuperview() }
    }
  }
  override func customizeHeader() {
    guard mode == .volume || mode == .color,
      let back = header.subviews.compactMap({ $0 as? UIButton }).first
    else {
      return
    }
    back.configuration?.background.backgroundColor = .white
    back.configuration?.background.cornerRadius = a.s(16)
    back.configuration?.preferredSymbolConfigurationForImage = .init(
      pointSize: a.s(12), weight: .medium)
    back.configuration?.contentInsets = .zero
    back.snp.remakeConstraints {
      $0.leading.equalToSuperview().offset(a.w(16))
      $0.centerY.equalToSuperview()
      $0.size.equalTo(a.s(32))
    }
  }
  override func render() {
    if mode == .volume {
      renderLengthOptions()
      return
    }
    pageTitle = mode == .bangs ? "试刘海" : mode == .volume ? "长头发" : "换发色"
    if mode == .color {
      let photos = HairPhotoStrip(draft: draft, owner: self, cardStyle: true)
      photos.onChange = { [weak self] in
        guard let self else { return }
        self.footer.arrangedSubviews.compactMap { $0 as? UIButton }.forEach {
          $0.isEnabled = self.draft.photo != nil
        }
      }
      add(colorPanel("选择照片", child: photos, bottom: 26))
      add(colorPanel("选择发色", child: HairColorPicker(draft: draft, large: true), bottom: 20))
      let submit = hairButton("开始制作", primary: true) { [weak self] in
        guard let self else { return }
        Task { @MainActor in
          self.footer.arrangedSubviews.compactMap { $0 as? UIButton }.forEach { $0.isEnabled = false }
          let result = await self.viewModel.submit()
          self.footer.arrangedSubviews.compactMap { $0 as? UIButton }.forEach {
            $0.isEnabled = self.draft.photo != nil
          }
          guard self.viewIfLoaded?.window != nil, self.presentedViewController == nil else { return }
          switch result {
          case .failure(.membershipUnavailable):
            self.presentCreationMembershipRequired()
          case .failure(.serviceUnavailable):
            self.message("暂时无法制作", "暂时无法确认当前权益，请稍后重试。")
          case .failure(.alreadySubmitting): break
          case .failure(.missingPhoto):
            self.message("请重新选择照片")
          case .failure(.templateUnavailable):
            self.message("暂时无法生成", "当前模板暂不可用，请重新选择。")
          case .success(let id):
            self.push(HairProgressController(taskID: id))
          }
        }
      }
      submit.isEnabled = draft.photo != nil
      submit.configuration?.image = UIImage(named: "detailimgMagicWandTo2")?.preparingThumbnail(
        of: CGSize(width: 20, height: 20))
      submit.configuration?.imagePadding = 6

      footer.addArrangedSubview(submit)
    } else {
      if mode == .volume {
        title("想让头发长多少？", size: 22)
        hint("在原有发型上延长，保留喜欢的感觉")
      }
      let names = mode == .bangs ? ["八字刘海", "空气刘海", "侧分刘海", "无刘海"] : ["自然加长", "明显加长"]
      for row in stride(from: 0, to: names.count, by: 2) {
        add(
          hairHorizontal(
            (row..<min(row + 2, names.count)).map { i in
              let image = hairImage(
                mode == .volume
                  ? "hairLength_\(i)"
                  : [
                    "imgRectangle279335673", "imgRectangle279335671", "imgRectangle279335675",
                    "imgRectangle279335674",
                  ][i], mode: mode == .volume ? .scaleAspectFit : .scaleAspectFill)
              image.snp.makeConstraints { $0.height.equalTo(self.a.w(mode == .volume ? 230 : 210)) }
              let label = hairLabel(
                names[i] + (draft.option == i ? "  ✓" : ""), size: 16, weight: .semibold)
              label.textAlignment = .center
              let stack = hairVertical([image, label], spacing: 10)
              let button = UIButton(type: .custom)
              button.addSubview(stack)
              stack.isUserInteractionEnabled = false
              stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(8) }
              button.backgroundColor = .white
              button.layer.cornerRadius = 24
              button.clipsToBounds = true
              button.layer.borderWidth = draft.option == i ? 2 : 0
              button.layer.borderColor = UIColor.hairMint.cgColor
              button.accessibilityLabel = names[i]
              button.accessibilityValue = draft.option == i ? "已选中" : "未选中"
              button.addAction(
                UIAction { [weak self] _ in
                  self?.draft.option = i
                  self?.rebuild()
                }, for: .touchUpInside)
              return button
            }))
      }
      action(mode == .volume ? "下一步" : "试试这个刘海") { [weak self] in
        guard let self else { return }
        self.presentHairCreation(self.draft) { [weak self] in
          self?.push(HairProgressController(taskID: $0))
        }
      }
    }
  }

  private func colorPanel(_ title: String, child: UIView, bottom: CGFloat) -> UIView {
    let panel = UIView()
    panel.backgroundColor = .white
    panel.layer.cornerRadius = a.s(16)
    panel.clipsToBounds = true
    let label = hairLabel(title, size: a.s(18), weight: .semibold)
    panel.addSubview(label)
    panel.addSubview(child)
    label.snp.makeConstraints {
      $0.top.leading.equalToSuperview().offset(16)
      $0.trailing.lessThanOrEqualToSuperview().inset(16)
      $0.height.greaterThanOrEqualTo(25)
    }
    child.snp.makeConstraints {
      $0.top.equalTo(label.snp.bottom).offset(12)
      $0.leading.equalToSuperview().offset(16)
      $0.trailing.equalToSuperview()
      $0.bottom.equalToSuperview().inset(bottom)
    }
    return panel
  }

  private func renderLengthOptions() {
    lengthCards.removeAll()
    lengthChecks.removeAll()
    pageTitle = ""
    let heading = hairLabel("先选长度，再上传照片", size: a.s(26), weight: .semibold)
    heading.textAlignment = .center
    heading.snp.makeConstraints { $0.height.greaterThanOrEqualTo(a.h(36)) }
    let detail = hairLabel("一张清晰正脸照，轻松预览不同长发效果", size: a.s(16), color: UIColor(hex: 0xBEBEBE))
    detail.textAlignment = .center
    detail.snp.makeConstraints { $0.height.greaterThanOrEqualTo(a.h(22)) }
    let intro = hairVertical([heading, detail], spacing: a.h(7))
    let introSlot = UIView()
    introSlot.addSubview(intro)
    intro.snp.makeConstraints {
      $0.top.equalToSuperview().offset(a.h(4))
      $0.leading.trailing.bottom.equalToSuperview()
    }
    add(introSlot)
    body.setCustomSpacing(a.h(33), after: introSlot)

    let titles = ["轻度延长", "深度延长"]
    let details = ["小幅拉长，更贴近真实原发丝", "明显变长，快速看出长发变化"]
    for index in 0..<2 {
      let card = UIButton(type: .custom)
      card.backgroundColor = .white
      card.layer.cornerRadius = a.s(16)
      let image = hairImage("hairLength_\(index)", mode: .scaleAspectFit)
      image.backgroundColor = UIColor(hex: 0xEEEEEE)
      image.layer.cornerRadius = a.s(12)
      let title = hairLabel(titles[index], size: a.s(18), weight: .semibold)
      let detail = hairLabel(details[index], size: a.s(12), color: UIColor(hex: 0xBEBEBE))
      let text = hairVertical([title, detail], spacing: a.h(8))
      let check = UIImageView()
      check.backgroundColor = draft.option == index ? .hairMint : UIColor(hex: 0xE5E5E5)
      check.layer.cornerRadius = a.s(13)
      if draft.option == index {
        check.image = UIImage(systemName: "checkmark")
        check.tintColor = .hairInk
        check.preferredSymbolConfiguration = .init(pointSize: a.s(11), weight: .medium)
        check.contentMode = .center
      }
      for child in [image, text, check] {
        child.isUserInteractionEnabled = false
        card.addSubview(child)
      }
      card.snp.makeConstraints { $0.height.greaterThanOrEqualTo(a.s(145)) }
      image.snp.makeConstraints {
        $0.leading.top.bottom.equalToSuperview().inset(a.s(12))
        $0.width.equalTo(a.s(100))
        $0.height.equalTo(a.s(121))
      }
      text.snp.makeConstraints {
        $0.leading.equalTo(image.snp.trailing).offset(a.w(12))
        $0.trailing.equalToSuperview().inset(a.w(16))
        $0.centerY.equalToSuperview()
        $0.top.greaterThanOrEqualToSuperview().offset(a.s(30))
        $0.bottom.lessThanOrEqualToSuperview().inset(a.s(12))
      }
      check.snp.makeConstraints {
        $0.top.trailing.equalToSuperview().inset(a.s(12))
        $0.size.equalTo(a.s(26))
      }
      card.accessibilityLabel = titles[index]
      card.accessibilityValue = draft.option == index ? "已选中" : "未选中"
      card.accessibilityHint = details[index]
      card.addAction(
        UIAction { [weak self] _ in
          guard let self else { return }
          self.draft.option = index
          self.updateLengthSelection()
        }, for: .touchUpInside)
      lengthCards.append(card)
      lengthChecks.append(check)
      add(card)
      body.setCustomSpacing(a.h(12), after: card)
    }
    let next = hairButton("下一步", primary: true) { [weak self] in
      guard let self else { return }
      self.presentHairCreation(self.draft) { [weak self] in
        self?.push(HairProgressController(taskID: $0))
      }
    }
    next.configuration?.image = UIImage(named: "detailimgMagicWandTo2")?.preparingThumbnail(
      of: CGSize(width: 20, height: 20))
    next.configuration?.imagePadding = 6
    footer.addArrangedSubview(next)
  }

  private func updateLengthSelection() {
    for (index, card) in lengthCards.enumerated() {
      let selected = draft.option == index
      card.accessibilityValue = selected ? "已选中" : "未选中"
      let check = lengthChecks[index]
      check.backgroundColor = selected ? .hairMint : UIColor(hex: 0xE5E5E5)
      check.image = selected ? UIImage(systemName: "checkmark") : nil
      check.tintColor = .hairInk
      check.preferredSymbolConfiguration = .init(pointSize: a.s(11), weight: .medium)
      check.contentMode = .center
    }
  }
}
