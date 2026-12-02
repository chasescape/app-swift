import SnapKit
import UIKit

final class HairComparisonController: HairFlowController {
  let ids: [UUID]
  private var analysis: HairComparisonAnalysis?
  private var failed = false
  private var failureMessage: String?
  private var loading = false
  private var analysisTask: Task<Void, Never>?
  private var rows: [HairWork] { ids.compactMap { HairStore.shared.work($0) } }
  private var eligible: Bool {
    let roots = rows.compactMap(\.rootPhotoID)
    return rows.count >= 2 && rows.count <= 3 && roots.count == rows.count && Set(roots).count == 1
  }
  private var cacheKey: String { ids.map(\.uuidString).joined(separator: ":") }
  init(ids: [UUID]) {
    self.ids = ids
    super.init(nibName: nil, bundle: nil)
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  isolated deinit { analysisTask?.cancel() }
  override func viewDidLoad() {
    analysis = HairStore.shared.analysisCache[cacheKey]
    super.viewDidLoad()
    if eligible && analysis == nil { analyze() }
  }
  // This Figma frame is 390 × 901, with 44 / 34 pt design safe areas.
  private var verticalScale: CGFloat { max(1, view.bounds.height - view.safeAreaInsets.top - view.safeAreaInsets.bottom) / 823 }
  private var typeScale: CGFloat { min(a.widthScale, verticalScale) }
  private func vh(_ value: CGFloat) -> CGFloat { value * verticalScale }
  private let background = hairImage("imgBg", mode: .scaleToFill)
  override func layoutPage() {
    super.layoutPage()
    if background.superview == nil {
      view.insertSubview(background, at: 0)
      background.isUserInteractionEnabled = false
    }
    background.snp.remakeConstraints {
      $0.top.leading.trailing.equalToSuperview()
      $0.height.equalTo(a.w(339))
    }
    header.snp.remakeConstraints {
      $0.top.equalTo(view.safeAreaLayoutGuide)
      $0.leading.trailing.equalToSuperview()
      $0.height.equalTo(vh(56))
    }
    body.spacing = vh(16)
    body.snp.remakeConstraints {
      $0.edges.equalTo(scroll.contentLayoutGuide).inset(UIEdgeInsets(top: 0, left: a.w(16), bottom: 0, right: a.w(16)))
      $0.width.equalTo(scroll.frameLayoutGuide).offset(-a.w(32))
    }
    footer.distribution = .fill
    footer.spacing = a.w(10)
    footer.snp.remakeConstraints {
      $0.leading.trailing.equalToSuperview().inset(a.w(16))
      $0.height.equalTo(vh(56))
      $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(vh(6))
    }
    scroll.snp.remakeConstraints {
      $0.top.equalTo(header.snp.bottom).offset(vh(4))
      $0.leading.trailing.bottom.equalToSuperview()
    }
    // Keep the last paragraph reachable above the floating buttons.
    let bottomInset = view.safeAreaInsets.bottom + vh(78)
    scroll.contentInset.bottom = bottomInset
    scroll.verticalScrollIndicatorInsets.bottom = bottomInset
  }
  override func render() {
    pageTitle = "发型对比"
    rightButton = hairButton("重选", symbol: "arrow.clockwise") { [weak self] in
      self?.push(HairWorksController(selection: true))
    }
    rightButton?.configuration?.background.backgroundColor = .clear
    rightButton?.configuration?.baseForegroundColor = UIColor(hex: 0x777777)
    if rows.count < 2 {
      empty("至少选择两款效果", detail: "作品可能已移除，请重新选择。", button: "重新选择") { [weak self] in
        self?.push(HairWorksController(selection: true))
      }
      return
    }
    let previews = HairComparisonPhotos(works: rows) { [weak self] work in
      self?.push(HairResultController(work: work))
    }
    previews.snp.makeConstraints { $0.height.equalTo(vh(214)) }
    add(previews)
    if rows.count == 2 {
      let addMore = comparisonButton("再添加一款", kind: .add) { [weak self] in
        guard let self else { return }
        self.push(HairWorksController(selection: true, initialSelection: Set(self.ids)))
      }
      addMore.snp.makeConstraints { $0.height.equalTo(vh(44)) }
      add(addMore)
      body.setCustomSpacing(vh(14), after: addMore)
    }
    let panel = HairDecoratedPanel(titleAsset: "comparisonTitle", accessibilityTitle: "AI对比分析", adapter: a, verticalScale: verticalScale, artworkScale: typeScale)
    let content = panel.content
    content.spacing = vh(20)
    let card = panel
    if !eligible {
      content.addArrangedSubview(hairLabel("选同一张原图的效果，分析更有依据", size: a.s(18), weight: .semibold))
      content.addArrangedSubview(hairLabel("当前照片来源不同或不完整，仍可并排查看、保存对比图。", size: a.s(14), color: UIColor(hex: 0x888888)))
    } else if let analysis {
      for section in analysis.sections {
        let description = comparisonText(section.content, size: 14, color: UIColor(hex: 0x888888))
        guard !section.title.isEmpty else {
          content.addArrangedSubview(description)
          continue
        }
        let badge = UIImageView(image: UIImage(systemName: section.symbol))
        badge.contentMode = .center
        badge.tintColor = .hairInk
        badge.backgroundColor = .hairMint
        badge.layer.cornerRadius = 20 * typeScale
        badge.preferredSymbolConfiguration = .init(pointSize: 22 * typeScale, weight: .medium)
        badge.snp.makeConstraints { $0.size.equalTo(40 * typeScale) }
        let heading = hairHorizontal([badge, comparisonText(section.title, size: 18, weight: .semibold)], equal: false, spacing: a.w(12))
        content.addArrangedSubview(hairVertical([heading, description], spacing: vh(8)))
      }
      panel.accessibilityValue = "AI分析仅供参考，实际效果与打理难度因发质而异"
    } else {
      let symbol = hairLabel(failed ? "✧" : "✦ 1", size: a.s(62), weight: .light, color: .hairMint)
      symbol.textAlignment = .center
      let label = hairLabel(failed ? "暂时未能整理差异" : "正在整理这几款发型的差异...", size: a.s(16), weight: .medium)
      label.textAlignment = .center
      let state = hairVertical([symbol, label], spacing: a.h(16))
      let spacerTop = UIView(), spacerBottom = UIView()
      content.addArrangedSubview(spacerTop)
      content.addArrangedSubview(state)
      if failed, let failureMessage {
        let detail = comparisonText(failureMessage, size: 14, color: UIColor(hex: 0x888888))
        detail.textAlignment = .center
        content.addArrangedSubview(detail)
      }
      if failed { content.addArrangedSubview(hairButton("重试分析", primary: true) { [weak self] in self?.analyze() }) }
      content.addArrangedSubview(spacerBottom)
      spacerTop.snp.makeConstraints { $0.height.equalTo(spacerBottom) }
      card.snp.makeConstraints { $0.height.greaterThanOrEqualTo(a.h(350)) }
      if !failed {
        let pulse = CABasicAnimation(keyPath: "opacity")
        pulse.fromValue = 0.35; pulse.toValue = 1; pulse.duration = 0.85
        pulse.autoreverses = true; pulse.repeatCount = .infinity
        symbol.layer.add(pulse, forKey: "analysisPulse")
      }
    }
    add(panel)
    let share = comparisonButton("分享", kind: .share) { [weak self] in self?.export(share: true) }
    share.snp.makeConstraints { $0.width.equalTo(a.w(106)) }
    footer.addArrangedSubview(share)
    let save = comparisonButton(eligible ? "保存报告" : "保存对比图", kind: .save) { [weak self] in self?.export(share: false) }
    share.isEnabled = !eligible || analysis != nil
    save.isEnabled = !eligible || analysis != nil
    footer.addArrangedSubview(save)
  }
  private enum ComparisonAction { case add, share, save }
  private func comparisonText(_ text: String, size: CGFloat, weight: UIFont.Weight = .regular,
    color: UIColor = .hairInk) -> UILabel {
    let label = UILabel()
    label.numberOfLines = 0
    label.adjustsFontForContentSizeCategory = true
    let face = weight == .semibold ? "PingFangSC-Semibold" : "PingFangSC-Regular"
    let font = UIFont(name: face, size: size * typeScale) ?? .systemFont(ofSize: size * typeScale, weight: weight)
    label.font = UIFontMetrics(forTextStyle: .body).scaledFont(for: font)
    label.textColor = color
    let paragraph = NSMutableParagraphStyle()
    if size == 14 {
      paragraph.minimumLineHeight = UIFontMetrics(forTextStyle: .body).scaledValue(for: 20 * typeScale)
      paragraph.maximumLineHeight = paragraph.minimumLineHeight
    }
    label.attributedText = NSAttributedString(string: text,
      attributes: [.font: label.font!, .foregroundColor: color, .kern: size * typeScale * 0.01, .paragraphStyle: paragraph])
    return label
  }
  private func comparisonButton(_ text: String, kind: ComparisonAction,
    action: @escaping () -> Void) -> UIButton {
    let button = UIButton(type: .custom)
    button.backgroundColor = kind == .save ? .hairInk : UIColor(hex: kind == .add ? 0xEEEEEE : 0xEBEBEB)
    button.layer.cornerRadius = vh(kind == .add ? 16 : 28)
    let color = kind == .save ? UIColor.hairMint : UIColor(hex: 0x888888)
    let symbol: UIImage?
    if kind == .save { symbol = UIImage(named: "comparisonSaveIcon") }
    else { symbol = UIImage(systemName: kind == .share ? "safari" : "plus.circle.fill") }
    let icon = UIImageView(image: symbol?.withRenderingMode(.alwaysTemplate))
    icon.tintColor = color; icon.contentMode = .scaleAspectFit
    icon.snp.makeConstraints { $0.size.equalTo(20 * typeScale) }
    let title = comparisonText(text, size: 16, weight: .semibold, color: color)
    title.numberOfLines = 1
    let row = hairHorizontal([icon, title], equal: false, spacing: a.w(kind == .add ? 4 : 6))
    row.alignment = .center; row.isUserInteractionEnabled = false
    button.addSubview(row)
    row.snp.makeConstraints { $0.center.equalToSuperview(); $0.leading.greaterThanOrEqualToSuperview().offset(a.w(12)) }
    button.accessibilityLabel = text
    button.addAction(UIAction { _ in action() }, for: .touchUpInside)
    return button
  }
  private func analyze() {
    guard eligible, !loading else { return }
    loading = true
    failed = false
    failureMessage = nil
    rebuild()
    let works = rows
    analysisTask = Task { @MainActor [weak self] in
      do {
        let result = try await HairCraftAPI.shared.compareHairstyles(works)
        guard !Task.isCancelled, let self else { return }
        self.analysis = result
        HairStore.shared.analysisCache[self.cacheKey] = result
      } catch {
        guard !Task.isCancelled, let self else { return }
        self.failed = true
        self.failureMessage = error.localizedDescription
      }
      guard let self else { return }
      self.loading = false
      self.rebuild()
    }
  }
  private func export(share: Bool) {
    let content = UIStackView()
    content.axis = .vertical
    content.spacing = 16
    content.addArrangedSubview(
      hairLabel(analysis == nil ? "发型对比图" : "发型对比报告", size: 24, weight: .semibold))
    let previews = HairComparisonPhotos(works: rows)
    previews.snp.makeConstraints { $0.height.equalTo(214) }
    content.addArrangedSubview(previews)
    content.addArrangedSubview(hairLabel(rows.map(\.title).joined(separator: " / "), size: 13))
    if let analysis {
      for section in analysis.sections {
        if !section.title.isEmpty {
          content.addArrangedSubview(hairLabel(section.title, size: 17, weight: .semibold))
        }
        content.addArrangedSubview(hairLabel(section.content, size: 15))
      }
    } else if !eligible {
      content.addArrangedSubview(hairLabel("照片来源不同或不完整，当前仅保存并排对比图。", size: 14))
    }
    content.addArrangedSubview(
      hairLabel("AI分析仅供参考，实际打理难度因发质和习惯而异。", size: 12, color: UIColor(hex: 0x646368)))
    let image = HairExport.document(content)
    if share {
      HairExport.share(image, from: self)
    } else {
      if !HairStore.shared.works.contains(where: {
        $0.format == .comparison && $0.comparisonIDs == ids
      }), let first = rows.first {
        var work = first
        work.id = UUID()
        work.format = .comparison
        work.function = .compare
        work.title = rows.map(\.title).joined(separator: " / ")
        work.comparisonIDs = ids
        HairStore.shared.addWork(work)
      }
      HairExport.save(image, from: self)
    }
  }
}
