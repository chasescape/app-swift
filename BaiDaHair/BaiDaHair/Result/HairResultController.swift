import AVKit
import SnapKit
import UIKit

final class HairResultController: HairFlowController {
  let work: HairWork
  private let viewModel: HairResultViewModel
  private weak var resultImage: UIImageView?
  private var playing = false
  init(work: HairWork) {
    self.work = work
    viewModel = HairResultViewModel(work: work)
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
      if work.format == .video {
        $0.bottom.equalTo(footer.snp.top)
      } else {
        $0.bottom.equalToSuperview()
      }
    }
    // The image and tools scroll beneath the floating actions. Keep enough
    // trailing scroll space so the tools can still be brought above them.
    let bottomInset = work.format == .video ? 0 : view.safeAreaInsets.bottom + a.h(78)
    scroll.contentInset.bottom = bottomInset
    scroll.verticalScrollIndicatorInsets.bottom = bottomInset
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
    image.accessibilityHint = "点击播放生成的视频"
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
    let image = hairImage(work.imageName, mode: .scaleAspectFit)
    resultImage = image
    image.isUserInteractionEnabled = true
    image.accessibilityLabel = "发型效果图"
    image.accessibilityHint = work.isDemo
      ? "长按查看原图，松开恢复效果图。当前效果为示例素材。"
      : "长按查看原图，松开恢复效果图。"
    image.isAccessibilityElement = true
    slot.addSubview(image)
    image.snp.makeConstraints { $0.edges.equalToSuperview() }
    let imageSize = image.image?.size ?? CGSize(width: 390, height: 510)
    let aspectRatio = imageSize.width > 0 ? imageSize.height / imageSize.width : 510.0 / 390.0
    slot.snp.makeConstraints {
      $0.height.equalTo(slot.snp.width).multipliedBy(aspectRatio)
    }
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
    resultImage?.image = viewModel.resultImage
    resultImage?.accessibilityValue = "发型效果图"
  }
  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    hideOriginal()
  }
  private func draft(video: Bool) -> CreationDraft {
    viewModel.draft(video: video)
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
        let url = try await self.viewModel.videoURL()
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
          let url = try await self.viewModel.videoURL()
          HairExport.saveVideo(url, from: self)
        } catch { self.message("视频暂时无法读取", "预览数据已保留。", retry: { [weak self] in self?.save() }) }
      }
    } else if let image = viewModel.resultImage {
      HairExport.save(image, from: self)
    }
  }
  private func share() {
    if work.format == .video {
      Task { [weak self] in
        guard let self else { return }
        do {
          let url = try await self.viewModel.videoURL()
          HairExport.shareVideo(url, from: self)
        } catch { self.message("视频暂时无法读取") }
      }
      return
    }
    guard let image = viewModel.resultImage else {
      message("结果暂时无法读取", "请稍后重试。", retry: { [weak self] in self?.share() })
      return
    }
    HairExport.share(image, from: self)
  }
}
