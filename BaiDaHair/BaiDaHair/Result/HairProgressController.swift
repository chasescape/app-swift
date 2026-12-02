import SnapKit
import UIKit

final class HairProgressController: UIViewController {
  let taskID: UUID
  private let viewModel: HairProgressViewModel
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
    viewModel = HairProgressViewModel(taskID: taskID)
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
    let video = viewModel.isVideo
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
    guard navigationController?.topViewController === self, viewModel.task != nil else { return }
    if let work = viewModel.completedWork {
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
    guard viewModel.task != nil else { return }
    illustration.image = UIImage(named: viewModel.illustrationName)
    heading.text = viewModel.heading
    subtitle.text = viewModel.subtitle
    heading.accessibilityHint = viewModel.task?.status == .failure
      ? "照片和选择已保留，可重新尝试。" : "正在通过创作服务生成。"
    retryButton.isHidden = !viewModel.canRetry
    var configuration = UIButton.Configuration.plain()
    configuration.title = viewModel.retryTitle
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
    guard let task = viewModel.task else { return }
    if task.status == .unknown {
      HairStore.shared.resumeRemoteTask(taskID)
      refresh()
      UIAccessibility.post(notification: .announcement,
        argument: "正在查询原任务状态，请勿重复提交")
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
