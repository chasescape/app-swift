import SnapKit
import UIKit

final class HairCreationController: HairFlowController {
  let draft: CreationDraft
  private let viewModel: HairCreationViewModel
  let onSubmit: (UUID) -> Void
  private var videoCategories: [HairVideoTemplateCategory] = []
  private var videoTemplates: [HairVideoTemplate] = []
  private var videoCategoryID: Int?
  private var videoPage = 0
  private var videoHasMore = false
  private var loadingVideoTemplates = false
  private var videoCatalogLoaded = false
  private var videoLoadError: String?
  private var videoLoadToken = UUID()
  private var motionRow: UIScrollView?
  init(draft: CreationDraft, onSubmit: @escaping (UUID) -> Void) {
    self.draft = draft
    viewModel = HairCreationViewModel(draft: draft)
    self.onSubmit = onSubmit
    super.init(nibName: nil, bundle: nil)
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func viewDidLoad() {
    super.viewDidLoad()
    if draft.video {
      NotificationCenter.default.addObserver(self, selector: #selector(loadVideoCatalog),
        name: .hairSDKReady, object: nil)
      loadVideoCatalog()
    }
  }

  override func rebuild() {
    let offset = motionRow?.contentOffset ?? .zero
    super.rebuild()
    view.layoutIfNeeded()
    if let row = motionRow {
      row.setContentOffset(CGPoint(x: min(max(0, offset.x),
        max(0, row.contentSize.width - row.bounds.width)), y: 0), animated: false)
    }
  }

  @objc private func loadVideoCatalog() {
    guard draft.video, !loadingVideoTemplates, !videoCatalogLoaded,
      HairSDKService.shared.canRequestBusinessAPI else { return }
    loadingVideoTemplates = true
    videoLoadError = nil
    rebuild()
    Task { @MainActor [weak self] in
      guard let self else { return }
      do {
        self.videoCategories = try await HairCraftAPI.shared.videoTemplateCategories()
        self.videoCatalogLoaded = true
        self.loadingVideoTemplates = false
        let selected = self.videoCategories.first { category in
          category.templates.contains { $0.id == self.draft.videoTemplate?.id }
        } ?? self.videoCategories.first
        if let selected { self.selectVideoCategory(selected) }
        else {
          self.draft.videoTemplate = nil
          self.videoLoadError = nil
          self.rebuild()
        }
      } catch {
        self.loadingVideoTemplates = false
        self.videoLoadError = "视频模板加载失败，请重试"
        self.rebuild()
      }
    }
  }

  private func selectVideoCategory(_ category: HairVideoTemplateCategory) {
    videoLoadToken = UUID()
    loadingVideoTemplates = false
    videoCategoryID = category.id
    videoTemplates = category.templates
    videoPage = 0
    videoHasMore = true
    if !videoTemplates.contains(where: { $0.id == draft.videoTemplate?.id }) {
      draft.videoTemplate = videoTemplates.first
    }
    motionRow = nil
    loadVideoTemplatePage()
  }

  private func loadVideoTemplatePage() {
    guard !loadingVideoTemplates, let categoryID = videoCategoryID, videoHasMore else { return }
    loadingVideoTemplates = true
    videoLoadError = nil
    let page = videoPage + 1
    let token = videoLoadToken
    rebuild()
    Task { @MainActor [weak self] in
      guard let self else { return }
      do {
        let result = try await HairCraftAPI.shared.videoTemplates(categoryID: categoryID, pageNo: page)
        guard self.videoLoadToken == token else { return }
        // Category responses already carry usable templates. An empty list
        // response must not erase those while the two endpoints are syncing.
        if page == 1 && !result.templates.isEmpty { self.videoTemplates = [] }
        for template in result.templates where !self.videoTemplates.contains(where: { $0.id == template.id }) {
          self.videoTemplates.append(template)
        }
        self.videoPage = page
        self.videoHasMore = result.hasMore
        self.draft.videoTemplate = self.videoTemplates.first { $0.id == self.draft.videoTemplate?.id }
          ?? self.videoTemplates.first
      } catch {
        guard self.videoLoadToken == token else { return }
        self.videoLoadError = "视频模板加载失败，请重试"
      }
      self.loadingVideoTemplates = false
      self.rebuild()
    }
  }
  override func render() {
    if draft.video {
      renderMotionSheet()
      return
    }
    pageTitle = draft.inherited ? "" : "制作" + draft.title
    onBack = { [weak self] in
      self?.dismiss(animated: true)
    }
    if !draft.inherited {
      title("选择照片", size: 18)
      let photos = HairPhotoStrip(draft: draft, owner: self)
      photos.onChange = { [weak self] in
        guard let self else { return }
        self.footer.arrangedSubviews.compactMap { $0 as? UIButton }.forEach {
          $0.isEnabled = self.viewModel.canSubmit
        }
      }
      add(photos)
    }
    if !draft.inherited { title("选择发色", size: 18) }
    add(HairColorPicker(draft: draft, compact: draft.inherited))
    let submit = hairButton("开始制作", primary: true)
    { [weak self] in self?.submit() }
    submit.configuration?.image = UIImage(named: "detailimgMagicWandTo2")?.withRenderingMode(.alwaysOriginal)
    submit.configuration?.imagePadding = 6
    submit.isEnabled = viewModel.hasSelection

    footer.addArrangedSubview(submit)
  }
  override func customizeHeader() {
    guard draft.video || draft.inherited else { return }
    header.subviews.compactMap { $0 as? UILabel }.forEach { $0.removeFromSuperview() }
    let heading = hairLabel(draft.video ? (draft.inherited ? "选择动作" : "选择照片") : "选择发色", size: a.w(18), weight: .semibold)
    header.addSubview(heading)
    heading.snp.makeConstraints {
      $0.leading.equalToSuperview().offset(a.w(20))
      $0.centerY.equalToSuperview()
    }
    if let close = header.subviews.compactMap({ $0 as? UIButton }).first {
      close.snp.remakeConstraints {
        $0.trailing.equalToSuperview().inset(a.w(16))
        $0.centerY.equalToSuperview()
      }
    }
  }
  override func layoutPage() {
    super.layoutPage()
    guard draft.video || draft.inherited else { return }
    header.snp.remakeConstraints {
      $0.top.leading.trailing.equalToSuperview()
      $0.height.equalTo(a.w(48))
    }
    footer.snp.remakeConstraints {
      $0.leading.trailing.equalToSuperview().inset(a.w(16))
      $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(a.w(8))
      $0.height.equalTo(a.w(56))
    }
    scroll.snp.remakeConstraints {
      $0.top.equalTo(header.snp.bottom).offset(a.w(draft.video ? 8 : 4))
      $0.leading.trailing.equalToSuperview()
      $0.bottom.equalTo(footer.snp.top).offset(-a.w(draft.video ? 16 : 12))
    }
    body.spacing = a.w(16)
    body.snp.remakeConstraints {
      $0.edges.equalTo(scroll.contentLayoutGuide).inset(UIEdgeInsets(top: 0, left: a.w(20), bottom: 0, right: 0))
      $0.width.equalTo(scroll.frameLayoutGuide).offset(-a.w(20))
    }
  }

  private func renderMotionSheet() {
    pageTitle = ""
    onBack = { [weak self] in self?.dismiss(animated: true) }
    if !draft.inherited {
      let photos = HairPhotoStrip(
        draft: draft, owner: self, cardStyle: true, selectionStyle: .outlined)
      photos.onChange = { [weak self] in
        guard let self else { return }
        self.footer.arrangedSubviews.compactMap { $0 as? UIButton }.forEach {
          $0.isEnabled = self.viewModel.canSubmit && !self.loadingVideoTemplates
        }
      }
      add(photos)
      let motionHeading = hairLabel("选择动作", size: a.w(18), weight: .semibold)
      add(motionHeading)
      body.setCustomSpacing(a.w(10), after: motionHeading)
    }
    if videoCategories.count > 1 {
      let tabs = videoCategories.map { category in
        let button = hairButton(category.name) { [weak self] in self?.selectVideoCategory(category) }
        button.configuration?.background.backgroundColor = category.id == videoCategoryID ? .hairMint : .white
        return button
      }
      let row = hairScrollRow(tabs)
      row.snp.makeConstraints { $0.height.equalTo(a.w(44)) }
      add(row)
    }
    let choices = videoTemplates.map { template -> UIView in
      let button = UIButton(type: .custom)
      let image = UIImageView()
      image.contentMode = .scaleAspectFill
      image.clipsToBounds = true
      image.backgroundColor = UIColor(hex: 0xE9EEEE)
      if let url = template.coverURL {
        image.image = HairRemoteImageLoader.cachedImage(for: url)
        HairRemoteImageLoader.load(url) { [weak image] loaded in image?.image = loaded }
      }
      image.layer.cornerRadius = a.w(16)
      image.isUserInteractionEnabled = false
      button.addSubview(image)
      image.snp.makeConstraints {
        $0.top.leading.trailing.equalToSuperview()
        $0.height.equalTo(a.w(108))
      }
      let check = UIImageView(image: UIImage(systemName: "checkmark"))
      check.tintColor = .hairInk
      check.backgroundColor = .hairMint
      check.layer.cornerRadius = a.w(10)
      check.contentMode = .center
      check.preferredSymbolConfiguration = .init(pointSize: a.w(10), weight: .semibold)
      check.isHidden = draft.videoTemplate?.id != template.id
      button.addSubview(check)
      check.snp.makeConstraints {
        $0.top.trailing.equalTo(image).inset(a.w(4))
        $0.size.equalTo(a.w(20))
      }
      let label = hairLabel(template.name, size: a.w(16))
      label.numberOfLines = 1
      label.lineBreakMode = .byTruncatingTail
      label.textAlignment = .center
      button.addSubview(label)
      label.snp.makeConstraints {
        $0.top.equalTo(image.snp.bottom).offset(a.w(8))
        $0.leading.trailing.bottom.equalToSuperview()
        $0.height.equalTo(a.w(22))
      }
      button.snp.makeConstraints { $0.width.equalTo(a.w(96)) }
      button.accessibilityLabel = template.name
      button.accessibilityValue = draft.videoTemplate?.id == template.id ? "已选中" : "未选中"
      button.addAction(UIAction { [weak self] _ in
        self?.draft.videoTemplate = template
        self?.rebuild()
      }, for: .touchUpInside)
      return button
    }
    if !choices.isEmpty {
      let row = hairScrollRow(choices, spacing: a.w(8))
      motionRow = row
      row.snp.makeConstraints { $0.height.equalTo(a.w(138)) }
      add(row)
    } else if loadingVideoTemplates || (!videoCatalogLoaded && videoLoadError == nil) {
      let placeholders = (0..<3).map { _ in HairSkeletonView() }
      let row = hairHorizontal(placeholders)
      row.snp.makeConstraints { $0.height.equalTo(a.w(138)) }
      add(row)
    } else {
      draft.videoTemplate = nil
      hint(videoLoadError ?? "还没配置模板")
    }
    if !loadingVideoTemplates && (videoLoadError != nil || videoHasMore) {
      add(hairButton(videoLoadError == nil ? "加载更多" : "重新加载") { [weak self] in
        guard let self else { return }
        if self.videoCatalogLoaded && self.videoCategoryID != nil { self.loadVideoTemplatePage() }
        else { self.videoCatalogLoaded = false; self.loadVideoCatalog() }
      })
    }
    let submit = hairButton("开始制作", primary: true) { [weak self] in self?.submit() }
    submit.configuration?.image = UIImage(named: "detailimgMagicWandTo2")?.withRenderingMode(.alwaysOriginal)
    submit.configuration?.imagePadding = 6
    submit.isEnabled = viewModel.canSubmit && !loadingVideoTemplates
    footer.addArrangedSubview(submit)
  }
  private func submit() {
    Task { @MainActor [weak self] in
      guard let self else { return }
      await self.submitAfterCheckingMembership()
    }
  }

  private func submitAfterCheckingMembership() async {
    footer.arrangedSubviews.compactMap { $0 as? UIButton }.forEach { $0.isEnabled = false }
    let result = await viewModel.submit()
    footer.arrangedSubviews.compactMap { $0 as? UIButton }.forEach {
      $0.isEnabled = viewModel.canSubmit && !loadingVideoTemplates
    }
    guard viewIfLoaded?.window != nil, presentedViewController == nil else { return }
    let taskID: UUID
    switch result {
    case .failure(.membershipUnavailable):
      presentCreationMembershipRequired()
      return
    case .failure(.serviceUnavailable):
      message("暂时无法制作", "暂时无法确认当前权益，请稍后重试。")
      return
    case .failure(.alreadySubmitting): return
    case .failure(.missingPhoto):
      message("照片暂时无法使用", "请重新选择照片。")
      return
    case .failure(.templateUnavailable):
      message("暂时无法生成", "当前模板暂不可用，请重新选择。")
      return
    case .success(let id): taskID = id
    }
    footer.arrangedSubviews.compactMap { $0 as? UIButton }.forEach { $0.isEnabled = false }
    dismiss(animated: true) { [onSubmit] in onSubmit(taskID) }
  }
}
