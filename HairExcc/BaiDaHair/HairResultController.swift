import AVKit
import Photos
import SnapKit
import UIKit

final class HairProgressController: UIViewController {
  let taskID: UUID
  private let background = HairGenerationBackground()
  private let back = UIButton(type: .system)
  private let scroll = UIScrollView()
  private let content = UIView()
  private let illustration = UIImageView()
  private let heading = hairLabel("", size: 22, weight: .semibold)
  private let subtitle = hairLabel("", size: 16, color: UIColor(hex: 0xBEBEBE))
  private let retryButton = UIButton(type: .system)

  init(taskID: UUID) {
    self.taskID = taskID
    super.init(nibName: nil, bundle: nil)
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .hairBackground
    background.isUserInteractionEnabled = false
    [background, scroll, back].forEach(view.addSubview)
    background.snp.makeConstraints { $0.edges.equalToSuperview() }
    scroll.contentInsetAdjustmentBehavior = .never
    scroll.showsVerticalScrollIndicator = false
    scroll.addSubview(content)
    [illustration, heading, subtitle, retryButton].forEach(content.addSubview)
    illustration.contentMode = .scaleAspectFit
    illustration.isAccessibilityElement = false
    heading.textAlignment = .center
    subtitle.textAlignment = .center
    heading.accessibilityTraits.insert(.header)
    back.setImage(UIImage(systemName: "chevron.left"), for: .normal)
    back.tintColor = UIColor(hex: 0x777777)
    back.backgroundColor = .white
    back.accessibilityLabel = "返回"
    back.addAction(
      UIAction { [weak self] _ in
        self?.navigationController?.popViewController(animated: true)
      }, for: .touchUpInside)
    retryButton.backgroundColor = .hairInk
    retryButton.tintColor = .hairMint
    retryButton.addAction(UIAction { [weak self] _ in self?.retry() }, for: .touchUpInside)
    NotificationCenter.default.addObserver(
      self, selector: #selector(refresh), name: .hairDataChanged, object: nil)
    render()
  }
  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    refresh()
  }
  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    let a = UIAdapter(size: view.bounds.size, safeArea: view.safeAreaInsets)
    let video = HairStore.shared.tasks.first(where: { $0.id == taskID })?.draft.video == true
    // Figma: art at (56,192), 278×245; heading at y=471. Use the real safe top.
    back.layer.cornerRadius = a.s(16)
    back.setPreferredSymbolConfiguration(
      .init(pointSize: a.s(12), weight: .medium), forImageIn: .normal)
    back.snp.remakeConstraints {
      $0.leading.equalToSuperview().offset(a.w(16))
      $0.top.equalTo(view.safeAreaLayoutGuide).offset(a.h(11))
      $0.size.equalTo(a.s(32))
    }
    scroll.snp.remakeConstraints {
      $0.top.equalTo(view.safeAreaLayoutGuide).offset(a.h(54))
      $0.leading.trailing.equalToSuperview()
      $0.bottom.equalTo(view.safeAreaLayoutGuide)
    }
    content.snp.remakeConstraints {
      $0.edges.equalTo(scroll.contentLayoutGuide)
      $0.width.equalTo(scroll.frameLayoutGuide)
      $0.height.greaterThanOrEqualTo(scroll.frameLayoutGuide)
    }
    illustration.snp.remakeConstraints {
      $0.top.equalToSuperview().offset(a.h(94))
      $0.centerX.equalToSuperview()
      $0.size.equalTo(CGSize(width: a.s(278), height: a.s(245)))
    }
    heading.font = a.font(video ? 18 : 22, weight: .semibold)
    heading.snp.remakeConstraints {
      $0.top.equalTo(illustration.snp.bottom).offset(a.h(video ? 22 : 34))
      $0.leading.trailing.equalToSuperview().inset(a.w(16))
    }
    subtitle.font = a.font(video ? 14 : 16)
    subtitle.snp.remakeConstraints {
      $0.top.equalTo(heading.snp.bottom).offset(a.h(10))
      $0.leading.trailing.equalToSuperview().inset(a.w(16))
    }
    retryButton.layer.cornerRadius = a.s(28)
    retryButton.snp.remakeConstraints {
      $0.top.equalTo(subtitle.snp.bottom).offset(a.h(16))
      $0.centerX.equalToSuperview()
      $0.width.equalTo(a.w(150))
      $0.height.equalTo(max(44, a.s(56)))
      $0.bottom.lessThanOrEqualToSuperview().inset(24)
    }
  }
  @objc private func refresh() {
    guard navigationController?.topViewController === self,
      let task = HairStore.shared.tasks.first(where: { $0.id == taskID })
    else { return }
    if let id = task.workID, let work = HairStore.shared.work(id) {
      var stack = navigationController?.viewControllers ?? []
      if stack.last === self {
        stack.removeLast()
        stack.append(HairResultController(work: work))
        navigationController?.setViewControllers(stack, animated: true)
      }
    } else {
      render()
    }
  }
  private func render() {
    guard let task = HairStore.shared.tasks.first(where: { $0.id == taskID }) else { return }
    let failed = task.status == .failure
    let unknown = task.status == .unknown
    illustration.image = UIImage(named: failed ? "generationFailed" : task.draft.video ? "generationVideoRunning" : "generationRunning")
    heading.text =
      failed
      ? "制作暂未完成..."
      : unknown
        ? "正在确认制作状态..."
        : task.draft.video ? "正在为您制作新造型视频..." : "正在为您生成新发型..."
    subtitle.text =
      failed
      ? "已自动保留您刚才上传的照片和选择"
      : unknown ? "请勿重复提交，查询后继续" : "魔法生效中，请稍候..."
    // Keep the demonstration disclosure available without adding extra controls to the design.
    heading.accessibilityHint = "当前为本地演示流程，真实生成需要接入服务。"
    retryButton.isHidden = !failed && !unknown
    var configuration = UIButton.Configuration.plain()
    configuration.title = unknown ? "查询状态" : "重新尝试"
    configuration.baseForegroundColor = .hairMint
    configuration.image = UIImage(named: "detailimgMagicWandTo2")?.preparingThumbnail(
      of: CGSize(width: 20, height: 20))
    configuration.imagePadding = 6
    configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer {
      attributes in
      var result = attributes
      result.font = UIFontMetrics.default.scaledFont(for: .systemFont(ofSize: 16, weight: .medium))
      return result
    }
    retryButton.configuration = configuration
    view.setNeedsLayout()
  }
  private func retry() {
    guard let task = HairStore.shared.tasks.first(where: { $0.id == taskID }) else { return }
    if task.status == .unknown {
      // A real status lookup has not been wired up. Never turn an unknown
      // submission into a successful result or submit a second task here.
      refresh()
      UIAccessibility.post(notification: .announcement,
        argument: "任务状态尚未确认，请稍后从作品中查看")
      return
    }
    guard task.status == .failure, let navigation = navigationController,
      navigation.viewControllers.count > 1 else { return }
    var draft = task.draft.snapshot()
    let origin: UIViewController
    let ancestors = navigation.viewControllers.dropLast()
    if draft.inherited, let source = draft.sourceResult {
      let result = ancestors.compactMap { $0 as? HairResultController }
        .last { $0.work.id == source.id } ?? HairResultController(work: source)
      let restored = HairStore.shared.resultDraft(for: source, video: draft.video)
      restored.restore(from: draft)
      draft = restored
      origin = result
    } else if draft.function == .color || draft.function == .volume {
      if let options = ancestors.compactMap({ $0 as? HairOptionsController })
        .last(where: { $0.draft.function == draft.function }) {
        options.draft.restore(from: draft)
        draft = options.draft
        options.rebuild()
        origin = options
      } else {
        let options = HairOptionsController(mode: draft.function, resuming: draft)
        draft = options.draft
        origin = options
      }
    } else {
      // Reconstruct the correct editor even when the task was opened from Works.
      let preview = ancestors.last as? HairPreviewController
        ?? HairPreviewController(style: draft.style, function: draft.function, original: draft.photo)
      preview.restoreCreationDraft(draft)
      origin = preview
    }
    if ancestors.contains(where: { $0 === origin }) {
      navigation.popToViewController(origin, animated: false)
    } else {
      navigation.setViewControllers(Array(ancestors) + [origin], animated: false)
    }
    // Standalone color editing already contains its photo, color and submit controls.
    if draft.function == .color && !draft.inherited { return }
    origin.presentHairCreation(draft) { [weak navigation] id in
      navigation?.pushViewController(HairProgressController(taskID: id), animated: true)
    }
  }
}

/// Shared original transparent Figma background, composited over the page color.
final class HairGenerationBackground: UIView {
  private let image = UIImageView(image: UIImage(named: "hairPageBackground"))
  override init(frame: CGRect) {
    super.init(frame: frame)
    backgroundColor = .hairBackground
    clipsToBounds = true
    image.contentMode = .scaleAspectFill
    addSubview(image)
    image.snp.makeConstraints { $0.edges.equalToSuperview() }
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

final class HairResultController: HairFlowController {
  let work: HairWork
  private weak var resultImage: UIImageView?
  private var playing = false
  init(work: HairWork) {
    self.work = work
    super.init(nibName: nil, bundle: nil)
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func render() {
    if work.format != .video {
      renderImageResult()
      return
    }
    renderVideoResult()
  }
  override func layoutPage() {
    super.layoutPage()
    header.snp.remakeConstraints {
      $0.top.equalTo(view.safeAreaLayoutGuide)
      $0.leading.trailing.equalToSuperview()
      $0.height.equalTo(work.format == .video ? a.w(56) : a.h(74))
    }
    footer.distribution = .fill
    footer.spacing = a.w(10)
    footer.snp.remakeConstraints {
      $0.leading.trailing.equalToSuperview().inset(a.w(16))
      $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(a.h(6))
      $0.height.equalTo(a.h(56))
    }
    scroll.snp.remakeConstraints {
      $0.top.equalTo(header.snp.bottom)
      $0.leading.trailing.equalToSuperview()
      $0.bottom.equalTo(footer.snp.top).offset(work.format == .video ? 0 : -a.h(16))
    }
    scroll.delaysContentTouches = false
    body.spacing = a.h(16)
    body.snp.remakeConstraints {
      $0.edges.equalTo(scroll.contentLayoutGuide)
      $0.width.equalTo(scroll.frameLayoutGuide)
    }
  }

  override func customizeHeader() {
    for button in header.subviews.compactMap({ $0 as? UIButton }) {
      button.snp.remakeConstraints {
        if button === rightButton {
          $0.trailing.equalToSuperview().inset(a.w(16))
        } else {
          $0.leading.equalToSuperview().offset(a.w(16))
        }
        $0.centerY.equalToSuperview()
        $0.size.equalTo(a.w(32))
      }
      button.layer.cornerRadius = a.w(16)
      button.setPreferredSymbolConfiguration(.init(pointSize: a.s(16)), forImageIn: .normal)
    }
  }

  private func renderVideoResult() {
    pageTitle = work.title.components(separatedBy: " · ").first ?? work.title
    rightButton = shareButton()
    let slot = UIView()
    slot.clipsToBounds = true
    let image = hairImage(work.imageName)
    image.isAccessibilityElement = true
    image.accessibilityLabel = "视频封面"
    image.accessibilityHint = "当前是示例视频预览"
    resultImage = image
    slot.addSubview(image)
    image.snp.makeConstraints { $0.edges.equalToSuperview() }
    slot.snp.makeConstraints { $0.height.equalTo(a.w(592)) }

    let play = UIButton(type: .custom)
    play.backgroundColor = UIColor.black.withAlphaComponent(0.55)
    play.layer.cornerRadius = a.w(44)
    play.setImage(UIImage(systemName: "play.fill"), for: .normal)
    play.tintColor = .white
    play.setPreferredSymbolConfiguration(.init(pointSize: a.s(30), weight: .regular), forImageIn: .normal)
    play.accessibilityLabel = "播放视频"
    play.addAction(UIAction { [weak self] _ in self?.playVideo() }, for: .touchUpInside)
    slot.addSubview(play)
    play.snp.makeConstraints { $0.center.equalToSuperview(); $0.size.equalTo(a.w(88)) }

    let change = UIButton(type: .custom)
    change.backgroundColor = UIColor.white.withAlphaComponent(0.92)
    change.layer.cornerRadius = a.w(18)
    change.setTitle(" 换个动作", for: .normal)
    change.setTitleColor(.hairInk, for: .normal)
    change.titleLabel?.font = a.font(14, weight: .medium)
    change.setImage(
      UIImage(named: "resultChangeIcon")?.preparingThumbnail(of: CGSize(width: a.s(16), height: a.s(16))),
      for: .normal)
    change.accessibilityLabel = "换个动作"
    change.addAction(UIAction { [weak self] _ in self?.createVideo() }, for: .touchUpInside)
    slot.addSubview(change)
    change.snp.makeConstraints {
      $0.trailing.bottom.equalToSuperview().inset(a.w(12))
      $0.width.equalTo(a.w(112))
      $0.height.equalTo(a.w(36))
    }
    add(slot)
    footer.addArrangedSubview(resultAction("保存视频", asset: "comparisonSaveIcon", primary: true) { [weak self] in self?.save() })
  }

  private func renderImageResult() {
    pageTitle = work.title
    rightButton = shareButton()
    let slot = UIView()
    slot.clipsToBounds = true
    let image = hairImage(work.imageName, mode: .scaleAspectFill)
    resultImage = image
    image.isUserInteractionEnabled = true
    image.accessibilityLabel = "发型效果图"
    image.accessibilityHint = "长按查看原图，松开恢复效果图。当前效果为示例素材。"
    image.isAccessibilityElement = true
    slot.addSubview(image)
    image.snp.makeConstraints { $0.edges.equalToSuperview() }
    slot.snp.makeConstraints { $0.height.equalTo(a.h(510)) }
    add(slot)

    let original = UIButton(type: .custom)
    original.backgroundColor = UIColor.white.withAlphaComponent(0.9)
    original.layer.cornerRadius = a.h(16)
    original.accessibilityLabel = "按住查看原图"
    original.accessibilityHint = "松开后恢复发型效果图"
    let originalIcon = UIImageView(image: UIImage(systemName: "rectangle.lefthalf.inset.filled"))
    originalIcon.tintColor = .hairInk
    originalIcon.contentMode = .scaleAspectFit
    let originalText = hairLabel("原图", size: a.s(14))
    let originalContent = hairHorizontal([originalIcon, originalText], equal: false, spacing: a.w(4))
    originalContent.isUserInteractionEnabled = false
    original.addSubview(originalContent)
    originalContent.snp.makeConstraints { $0.center.equalToSuperview() }
    originalIcon.snp.makeConstraints { $0.size.equalTo(a.s(18)) }
    original.addTarget(self, action: #selector(showOriginal), for: [.touchDown, .touchDragEnter])
    original.addTarget(self, action: #selector(hideOriginal), for: [.touchUpInside, .touchUpOutside, .touchCancel, .touchDragExit])
    original.isEnabled = work.original?.image != nil
    slot.addSubview(original)
    original.snp.makeConstraints {
      $0.trailing.bottom.equalToSuperview().inset(a.w(16))
      $0.width.equalTo(a.w(74))
      $0.height.equalTo(a.h(32))
    }
    let hold = UILongPressGestureRecognizer(target: self, action: #selector(holdOriginal(_:)))
    hold.minimumPressDuration = 0.18
    image.addGestureRecognizer(hold)

    let tools = [
      resultTool("换一款", symbol: "resultChangeIcon") { [weak self] in
        self?.push(HairLibraryController(original: self?.work.original))
      },
      resultTool("换色", symbol: "resultColorIcon") { [weak self] in self?.recolor() },
      resultTool("对比", symbol: "resultCompareIcon") { [weak self] in
        guard let self else { return }
        self.push(HairWorksController(selection: true, initialSelection: [self.work.id]))
      },
      resultTool("发型卡", symbol: "resultCardIcon") { [weak self] in
        guard let self else { return }
        self.push(HairCardController(work: self.work))
      }
    ]
    let toolContainer = UIView()
    let toolRow = hairHorizontal(tools, spacing: 0)
    toolRow.backgroundColor = .white
    toolRow.layer.cornerRadius = a.w(16)
    toolContainer.addSubview(toolRow)
    toolRow.snp.makeConstraints {
      $0.top.bottom.equalToSuperview()
      $0.leading.trailing.equalToSuperview().inset(a.w(16))
    }
    toolContainer.snp.makeConstraints { $0.height.equalTo(a.h(90)) }
    add(toolContainer)

    let video = resultAction("做成视频", asset: "detailimgFilming", primary: false) { [weak self] in self?.createVideo() }
    video.snp.makeConstraints { $0.width.equalTo(a.w(144)) }
    footer.addArrangedSubview(video)
    footer.addArrangedSubview(resultAction("保存图片", asset: "comparisonSaveIcon", primary: true) { [weak self] in self?.save() })
  }

  private func shareButton() -> UIButton {
    let button = UIButton(type: .custom)
    button.backgroundColor = .white
    button.setImage(UIImage(named: "resultShareIcon")?.withRenderingMode(.alwaysOriginal), for: .normal)
    button.accessibilityLabel = "分享"
    button.addAction(UIAction { [weak self] _ in self?.share() }, for: .touchUpInside)
    return button
  }

  private func resultTool(_ title: String, symbol: String, action: @escaping () -> Void) -> UIButton {
    let button = UIButton(type: .custom)
    let icon = UIImageView(image: UIImage(named: symbol))
    icon.contentMode = .scaleAspectFit
    let label = hairLabel(title, size: a.s(14), weight: .medium)
    label.textAlignment = .center
    label.numberOfLines = 1
    let content = hairVertical([icon, label], spacing: a.h(8))
    content.alignment = .center
    content.isUserInteractionEnabled = false
    button.addSubview(content)
    content.snp.makeConstraints { $0.center.equalToSuperview() }
    icon.snp.makeConstraints { $0.size.equalTo(a.s(28)) }
    button.accessibilityLabel = title
    button.addAction(UIAction { _ in action() }, for: .touchUpInside)
    return button
  }

  private func resultAction(_ title: String, asset: String, primary: Bool, action: @escaping () -> Void) -> UIButton {
    let button = UIButton(type: .custom)
    button.backgroundColor = primary ? .hairInk : UIColor(hex: 0xECECEC)
    button.layer.cornerRadius = a.h(28)
    let icon = UIImageView(image: UIImage(named: asset)?.withRenderingMode(.alwaysOriginal))
    icon.contentMode = .scaleAspectFit
    let label = hairLabel(title, size: a.s(16), weight: .medium, color: primary ? .hairMint : UIColor(hex: 0x888888))
    let content = hairHorizontal([icon, label], equal: false, spacing: a.w(6))
    content.isUserInteractionEnabled = false
    button.addSubview(content)
    content.snp.makeConstraints { $0.center.equalToSuperview() }
    icon.snp.makeConstraints { $0.size.equalTo(a.s(20)) }
    button.accessibilityLabel = title
    button.addAction(UIAction { _ in action() }, for: .touchUpInside)
    return button
  }

  @objc private func holdOriginal(_ gesture: UILongPressGestureRecognizer) {
    switch gesture.state {
    case .began: showOriginal()
    case .ended, .cancelled, .failed: hideOriginal()
    default: break
    }
  }
  @objc private func showOriginal() {
    guard let original = work.original?.image else { return }
    resultImage?.image = original
    resultImage?.accessibilityValue = "正在查看原图"
  }
  @objc private func hideOriginal() {
    resultImage?.image = UIImage(named: work.imageName)
    resultImage?.accessibilityValue = "发型效果图"
  }
  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    hideOriginal()
  }
  private func draft(video: Bool) -> CreationDraft {
    HairStore.shared.resultDraft(for: work, video: video)
  }
  private func recolor() {
    let d = draft(video: false)
    d.function = .color
    presentHairCreation(d) { [weak self] in self?.push(HairProgressController(taskID: $0)) }
  }
  private func createVideo() {
    presentHairCreation(draft(video: true)) { [weak self] in
      self?.push(HairProgressController(taskID: $0))
    }
  }
  private func playVideo() {
    Task { [weak self] in
      guard let self else { return }
      do {
        let url = try await HairDemoVideo.url(for: self.work)
        let player = AVPlayerViewController()
        player.player = AVPlayer(url: url)
        self.present(player, animated: true) { player.player?.play() }
      } catch { self.message("视频暂时无法读取", "请重试当前预览。", retry: { [weak self] in self?.playVideo() }) }
    }
  }
  private func save() {
    if work.format == .video {
      Task { [weak self] in
        guard let self else { return }
        do {
          let url = try await HairDemoVideo.url(for: self.work)
          HairExport.saveVideo(url, from: self)
        } catch { self.message("视频暂时无法读取", "预览数据已保留。", retry: { [weak self] in self?.save() }) }
      }
    } else if let image = UIImage(named: work.imageName) {
      HairExport.save(image, from: self)
    }
  }
  private func share() {
    if work.format == .video {
      Task { [weak self] in
        guard let self else { return }
        do {
          let url = try await HairDemoVideo.url(for: self.work)
          HairExport.shareVideo(url, from: self)
        } catch { self.message("视频暂时无法读取") }
      }
      return
    }
    guard let image = UIImage(named: work.imageName) else {
      message("结果暂时无法读取", "请稍后重试。", retry: { [weak self] in self?.share() })
      return
    }
    HairExport.share(image, from: self)
  }
}

enum HairExport {
  static func saveVideo(_ url: URL, from owner: UIViewController) {
    if HairStore.shared.saveShouldFail {
      HairStore.shared.saveShouldFail = false
      showFailure(from: owner) { saveVideo(url, from: owner) }
      return
    }
    PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
      guard status == .authorized || status == .limited else {
        DispatchQueue.main.async {
          showFailure(from: owner, message: "请在系统设置中允许写入相册后重试。") { saveVideo(url, from: owner) }
        }
        return
      }
      PHPhotoLibrary.shared().performChanges({
        PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: url)
      }) { ok, _ in
        DispatchQueue.main.async {
          if ok {
            let alert = UIAlertController(title: "已保存到相册", message: nil, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "完成", style: .default))
            owner.present(alert, animated: true)
          } else {
            showFailure(from: owner) { saveVideo(url, from: owner) }
          }
        }
      }
    }
  }
  static func shareVideo(_ url: URL, from owner: UIViewController) {
    let share = UIActivityViewController(activityItems: [url], applicationActivities: nil)
    share.popoverPresentationController?.sourceView = owner.view
    share.popoverPresentationController?.sourceRect = CGRect(
      x: owner.view.bounds.midX, y: owner.view.bounds.maxY - 60, width: 1, height: 1)
    owner.present(share, animated: true)
  }
  static func save(_ image: UIImage, from owner: UIViewController) {
    if HairStore.shared.saveShouldFail {
      HairStore.shared.saveShouldFail = false
      showFailure(from: owner) { save(image, from: owner) }
      return
    }
    PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
      guard status == .authorized || status == .limited else {
        DispatchQueue.main.async {
          showFailure(from: owner, message: "尚未获得相册写入权限，请在系统设置中允许后重试。") { save(image, from: owner) }
        }
        return
      }
      PHPhotoLibrary.shared().performChanges({
        PHAssetChangeRequest.creationRequestForAsset(from: image)
      }) { ok, _ in
        DispatchQueue.main.async {
          if ok {
            let alert = UIAlertController(title: "已保存到相册", message: nil, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "完成", style: .default))
            owner.present(alert, animated: true)
          } else {
            showFailure(from: owner) { save(image, from: owner) }
          }
        }
      }
    }
  }
  static func share(_ image: UIImage, from owner: UIViewController) {
    let share = UIActivityViewController(activityItems: [image], applicationActivities: nil)
    share.popoverPresentationController?.sourceView = owner.view
    share.popoverPresentationController?.sourceRect = CGRect(
      x: owner.view.bounds.midX, y: owner.view.bounds.maxY - 60, width: 1, height: 1)
    owner.present(share, animated: true)
  }
  private static func showFailure(
    from owner: UIViewController, message: String = "内容已保留，重试只导出当前结果。", retry: @escaping () -> Void
  ) {
    let alert = HairConfirmationController(
      title: "保存失败", message: message, cancelTitle: "取消", confirmTitle: "重试保存",
      style: .saveFailure, onDelete: retry)
    owner.present(alert, animated: true)
  }
  static func document(_ stack: UIStackView) -> UIImage {
    let page = UIView()
    page.backgroundColor = .hairBackground
    page.addSubview(stack)
    stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(20) }
    return render(page, width: 390)
  }
  static func render(_ content: UIView, width: CGFloat = 390) -> UIImage {
    content.layoutIfNeeded()
    let size = content.systemLayoutSizeFitting(
      CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
      withHorizontalFittingPriority: .required, verticalFittingPriority: .fittingSizeLevel)
    content.bounds = CGRect(origin: .zero, size: CGSize(width: width, height: max(1, size.height)))
    content.layoutIfNeeded()
    let rendered = UIGraphicsImageRenderer(size: content.bounds.size).image { context in
      UIColor.hairBackground.setFill()
      context.fill(content.bounds)
      content.layer.render(in: context.cgContext)
    }
    #if DEBUG
      if ProcessInfo.processInfo.arguments.contains("-hair-export-check") {
        try? rendered.pngData()?.write(
          to: HairStore.directory.appendingPathComponent("qa-full-export.png"))
      }
    #endif
    return rendered
  }
}
