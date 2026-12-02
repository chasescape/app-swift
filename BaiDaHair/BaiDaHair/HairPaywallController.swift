import AVFoundation
import UIKit

private final class HairPaywallVideoView: UIView {
  override class var layerClass: AnyClass { AVPlayerLayer.self }
  var player: AVPlayer? {
    get { (layer as? AVPlayerLayer)?.player }
    set { (layer as? AVPlayerLayer)?.player = newValue }
  }
  override init(frame: CGRect) {
    super.init(frame: frame)
    (layer as? AVPlayerLayer)?.videoGravity = .resizeAspectFill
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

private final class HairPaywallFadeView: UIView {
  override class var layerClass: AnyClass { CAGradientLayer.self }
  override init(frame: CGRect) {
    super.init(frame: frame)
    let gradient = layer as! CAGradientLayer
    gradient.colors = [UIColor(white: 0.98, alpha: 0).cgColor,
      UIColor(white: 0.98, alpha: 1).cgColor]
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

final class HairPaywallController: UIViewController {
  enum Mode { case benefits, plans }
  var onClose: (() -> Void)?

  private let mode: Mode
  private let videoView = HairPaywallVideoView()
  private let videoFade = HairPaywallFadeView()
  private let videoPlaceholder = UILabel()
  private let content = UIStackView()
  private let scroll = UIScrollView()
  private let action = UIButton(type: .system)
  private let footnote = UIStackView()
  private var scrollTopConstraint: NSLayoutConstraint!
  private var actionFooterGapConstraint: NSLayoutConstraint!
  private var player: AVPlayer?
  private var endObserver: NSObjectProtocol?
  private var readyObserver: NSObjectProtocol?
  private var loadToken = UUID()
  private var plans: [HairPaywallPlan] = []
  private var selected = 0
  private var expandedBenefit: Int?
  private var acceptedTerms = false

  init(mode: Mode = .benefits) {
    self.mode = mode
    super.init(nibName: nil, bundle: nil)
    modalPresentationStyle = .fullScreen
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = UIColor(white: 0.98, alpha: 1)
    videoView.backgroundColor = UIColor(red: 0.79, green: 0.95, blue: 0.95, alpha: 1)
    videoView.clipsToBounds = true
    view.addSubview(videoView)
    videoView.translatesAutoresizingMaskIntoConstraints = false
    videoFade.isUserInteractionEnabled = false
    view.addSubview(videoFade)
    videoFade.translatesAutoresizingMaskIntoConstraints = false

    videoPlaceholder.text = "订阅视频加载中"
    videoPlaceholder.textColor = UIColor(white: 0.42, alpha: 1)
    videoPlaceholder.font = .systemFont(ofSize: 14)
    videoPlaceholder.textAlignment = .center
    videoView.addSubview(videoPlaceholder)
    videoPlaceholder.translatesAutoresizingMaskIntoConstraints = false

    let close = topButton("×", action: #selector(closeTapped))
    let restore = topButton("恢复购买", action: #selector(restoreTapped))
    view.addSubview(close)
    view.addSubview(restore)
    [close, restore].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }

    scroll.showsVerticalScrollIndicator = false
    view.addSubview(scroll)
    scroll.translatesAutoresizingMaskIntoConstraints = false
    content.axis = .vertical
    content.spacing = 0
    content.alignment = .fill
    scroll.addSubview(content)
    content.translatesAutoresizingMaskIntoConstraints = false

    action.setTitle("继续", for: .normal)
    action.setTitleColor(UIColor(red: 0.55, green: 0.96, blue: 0.95, alpha: 1), for: .normal)
    action.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
    action.backgroundColor = UIColor(white: 0.14, alpha: 1)
    action.layer.cornerRadius = 28
    action.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
    view.addSubview(action)
    action.translatesAutoresizingMaskIntoConstraints = false

    footnote.axis = .horizontal
    footnote.alignment = .center
    footnote.spacing = 7
    view.addSubview(footnote)
    footnote.translatesAutoresizingMaskIntoConstraints = false

    scrollTopConstraint = scroll.topAnchor.constraint(equalTo: videoView.bottomAnchor, constant: 10)
    actionFooterGapConstraint = action.bottomAnchor.constraint(equalTo: footnote.topAnchor, constant: -10)

    NSLayoutConstraint.activate([
      videoView.topAnchor.constraint(equalTo: view.topAnchor),
      videoView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      videoView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      videoView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.55),
      videoFade.leadingAnchor.constraint(equalTo: videoView.leadingAnchor),
      videoFade.trailingAnchor.constraint(equalTo: videoView.trailingAnchor),
      videoFade.bottomAnchor.constraint(equalTo: videoView.bottomAnchor),
      videoFade.heightAnchor.constraint(equalToConstant: 105),
      videoPlaceholder.centerXAnchor.constraint(equalTo: videoView.centerXAnchor),
      videoPlaceholder.centerYAnchor.constraint(equalTo: videoView.centerYAnchor),
      close.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
      close.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 11),
      restore.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
      restore.centerYAnchor.constraint(equalTo: close.centerYAnchor),
      scrollTopConstraint,
      scroll.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 22),
      scroll.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -22),
      scroll.bottomAnchor.constraint(equalTo: action.topAnchor, constant: -10),
      content.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
      content.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
      content.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
      content.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
      content.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
      action.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
      action.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
      action.heightAnchor.constraint(equalToConstant: 56),
      actionFooterGapConstraint,
      footnote.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
      footnote.leadingAnchor.constraint(greaterThanOrEqualTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
      footnote.trailingAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
      footnote.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: 2),
      footnote.heightAnchor.constraint(equalToConstant: 28)
    ])
    readyObserver = NotificationCenter.default.addObserver(forName: .hairSDKReady, object: nil, queue: .main) { [weak self] _ in
      self?.reloadData()
    }
    renderContent()
    reloadData()
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    player?.play()
  }
  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    player?.pause()
  }
  deinit {
    if let endObserver { NotificationCenter.default.removeObserver(endObserver) }
    if let readyObserver { NotificationCenter.default.removeObserver(readyObserver) }
  }

  private func reloadData() {
    #if DEBUG
      if mode == .plans && ProcessInfo.processInfo.arguments.contains("-hair-preview-plans") {
        plans = [
          HairPaywallPlan(title: "周会员", price: "¥8", commodityID: "preview-week",
            subtitle: "平均每天只需¥1.1元", billingUnit: "周"),
          HairPaywallPlan(title: "年会员", price: "¥198", commodityID: "preview-year",
            subtitle: "平均每天只需¥0.5元", billingUnit: "年")
        ]
        renderContent()
        videoPlaceholder.text = "视频预览未加载"
        return
      }
    #endif
    let requestedMode = mode
    let token = UUID()
    loadToken = token
    videoPlaceholder.text = "订阅视频加载中"
    videoPlaceholder.isHidden = false
    player?.pause()
    player = nil
    videoView.player = nil
    Task { [weak self] in
      let placement: HairPaywallPlacement = requestedMode == .benefits ? .introduction : .purchase
      let data = await HairSDKService.shared.loadPaywallData(for: placement)
      guard let self, self.loadToken == token, self.mode == requestedMode else { return }
      self.plans = data.plans
      self.renderContent()
      if let url = data.videoURL { self.playVideo(url) }
      else { self.videoPlaceholder.text = "视频暂不可用" }
    }
  }

  private func playVideo(_ url: URL) {
    if let endObserver { NotificationCenter.default.removeObserver(endObserver) }
    let player = AVPlayer(url: url)
    player.isMuted = true
    self.player = player
    videoView.player = player
    videoPlaceholder.isHidden = true
    endObserver = NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime,
      object: player.currentItem, queue: .main) { [weak player] _ in
        player?.seek(to: .zero)
        player?.play()
      }
    player.play()
  }

  private func renderContent() {
    scrollTopConstraint.constant = mode == .plans ? -38 : 10
    actionFooterGapConstraint.constant = mode == .plans ? -22 : -10
    content.arrangedSubviews.forEach { $0.removeFromSuperview() }
    let heading = UIImageView(image: UIImage(named: "paywallHeading"))
    heading.contentMode = .scaleAspectFit
    heading.heightAnchor.constraint(equalToConstant: 57).isActive = true
    heading.isAccessibilityElement = true
    heading.accessibilityLabel = "百变发型，先试再剪。上传照片，无限畅试百搭发型"
    content.addArrangedSubview(heading)
    let spacer = UIView()
    spacer.heightAnchor.constraint(equalToConstant: mode == .plans ? 72 : 24).isActive = true
    content.addArrangedSubview(spacer)

    if mode == .benefits {
      let offer = plans.first
      let offerTitle = offer.map {
        $0.price + ($0.billingUnit.isEmpty ? "" : "/\($0.billingUnit)，自动续订")
      } ?? "套餐暂不可用"
      let benefits: [(String, String, String)] = [
        ("paywallBenefitPhoto", "用自己的照片试发型", "上传清晰的正面照片，预览不同发型效果。"),
        ("paywallBenefitAngle", "转个角度看新造型", "从不同角度查看造型细节。"),
        ("paywallBenefitCompare", "并排看出风格差别", "把喜欢的发型放在一起比较。"),
        ("paywallBenefitPrice", offerTitle, "点击继续将直接通过 Apple 购买当前订阅套餐，不再跳转其他付费页。实际价格、优惠及续订周期以 Apple 购买确认页为准。"),
        ("paywallBenefitHair", "带上发型卡去剪发", "保存心仪造型，带给理发师参考。")
      ]
      for (index, benefit) in benefits.enumerated() {
        let row = benefitRow(icon: benefit.0, title: benefit.1, index: index)
        content.addArrangedSubview(row)
        if expandedBenefit == index {
          let detail = UILabel()
          detail.text = benefit.2
          detail.font = .systemFont(ofSize: 11)
          detail.textColor = .gray
          detail.numberOfLines = 0
          let wrapper = UIView()
          wrapper.addSubview(detail)
          detail.translatesAutoresizingMaskIntoConstraints = false
          NSLayoutConstraint.activate([
            detail.topAnchor.constraint(equalTo: wrapper.topAnchor, constant: 2),
            detail.bottomAnchor.constraint(equalTo: wrapper.bottomAnchor, constant: -6),
            detail.leadingAnchor.constraint(equalTo: wrapper.leadingAnchor, constant: 38),
            detail.trailingAnchor.constraint(equalTo: wrapper.trailingAnchor, constant: -25)
          ])
          content.addArrangedSubview(wrapper)
        }
      }
      action.isEnabled = offer != nil
      action.alpha = offer == nil ? 0.5 : 1
    } else if plans.isEmpty {
      let unavailable = UILabel()
      unavailable.text = "套餐暂未下发，请稍后再试"
      unavailable.font = .systemFont(ofSize: 14)
      unavailable.textColor = .gray
      unavailable.textAlignment = .center
      content.addArrangedSubview(unavailable)
      action.isEnabled = false
      action.alpha = 0.5
    } else {
      if selected >= plans.count { selected = 0 }
      for (index, plan) in plans.enumerated() {
        let row = planRow(plan, index: index)
        content.addArrangedSubview(row)
        if index < plans.count - 1 { content.setCustomSpacing(9, after: row) }
      }
      action.isEnabled = true
      action.alpha = 1
    }
    renderFooter()
  }

  private func planRow(_ plan: HairPaywallPlan, index: Int) -> UIView {
    let wrapper = UIView()
    wrapper.heightAnchor.constraint(equalToConstant: 72).isActive = true

    let button = UIButton(type: .custom)
    button.tag = index
    button.backgroundColor = .white
    button.layer.cornerRadius = 24
    button.layer.borderWidth = index == selected ? 2 : 0.7
    button.layer.borderColor = index == selected ? UIColor(white: 0.15, alpha: 1).cgColor
      : UIColor(white: 0.88, alpha: 1).cgColor
    button.addTarget(self, action: #selector(selectPlan(_:)), for: .touchUpInside)
    button.accessibilityLabel = "\(plan.title)，\(plan.price)\(plan.billingUnit.isEmpty ? "" : "每\(plan.billingUnit)")，\(plan.subtitle)"
    button.accessibilityValue = index == selected ? "已选择" : "未选择"
    wrapper.addSubview(button)
    button.translatesAutoresizingMaskIntoConstraints = false

    let title = UILabel()
    title.text = plan.title
    title.font = .systemFont(ofSize: 17, weight: .semibold)
    title.textColor = UIColor(white: 0.13, alpha: 1)
    let subtitle = UILabel()
    subtitle.text = plan.subtitle
    subtitle.font = .systemFont(ofSize: 11)
    subtitle.textColor = UIColor(white: 0.62, alpha: 1)
    let labels = UIStackView(arrangedSubviews: [title, subtitle])
    labels.axis = .vertical
    labels.spacing = 2
    labels.isUserInteractionEnabled = false
    button.addSubview(labels)
    labels.translatesAutoresizingMaskIntoConstraints = false

    let price = UILabel()
    price.text = plan.price + (plan.billingUnit.isEmpty ? "" : "/\(plan.billingUnit)")
    price.font = .systemFont(ofSize: 17, weight: .semibold)
    price.textColor = UIColor(white: 0.13, alpha: 1)
    price.textAlignment = .right
    price.setContentCompressionResistancePriority(.required, for: .horizontal)
    price.isUserInteractionEnabled = false
    button.addSubview(price)
    price.translatesAutoresizingMaskIntoConstraints = false

    NSLayoutConstraint.activate([
      button.topAnchor.constraint(equalTo: wrapper.topAnchor),
      button.bottomAnchor.constraint(equalTo: wrapper.bottomAnchor),
      button.leadingAnchor.constraint(equalTo: wrapper.leadingAnchor),
      button.trailingAnchor.constraint(equalTo: wrapper.trailingAnchor),
      labels.leadingAnchor.constraint(equalTo: button.leadingAnchor, constant: 16),
      labels.centerYAnchor.constraint(equalTo: button.centerYAnchor),
      labels.trailingAnchor.constraint(lessThanOrEqualTo: price.leadingAnchor, constant: -8),
      price.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -16),
      price.centerYAnchor.constraint(equalTo: button.centerYAnchor)
    ])

    if plan.billingUnit == "周" {
      let badge = UILabel()
      badge.text = "最多人选择"
      badge.font = .systemFont(ofSize: 11, weight: .medium)
      badge.textColor = .white
      badge.textAlignment = .center
      badge.backgroundColor = UIColor(red: 0.98, green: 0.31, blue: 0.24, alpha: 1)
      badge.layer.cornerRadius = 12
      badge.clipsToBounds = true
      wrapper.addSubview(badge)
      badge.translatesAutoresizingMaskIntoConstraints = false
      NSLayoutConstraint.activate([
        badge.widthAnchor.constraint(equalToConstant: 78),
        badge.heightAnchor.constraint(equalToConstant: 24),
        badge.topAnchor.constraint(equalTo: wrapper.topAnchor, constant: -13),
        badge.trailingAnchor.constraint(equalTo: wrapper.trailingAnchor)
      ])
    }
    return wrapper
  }

  private func benefitRow(icon: String, title: String, index: Int) -> UIView {
    let row = UIStackView()
    row.axis = .horizontal
    row.alignment = .center
    row.spacing = 10
    row.heightAnchor.constraint(equalToConstant: 33).isActive = true
    let image = UIImageView(image: UIImage(named: icon))
    image.contentMode = .scaleAspectFit
    image.widthAnchor.constraint(equalToConstant: 28).isActive = true
    image.heightAnchor.constraint(equalToConstant: 28).isActive = true
    row.addArrangedSubview(image)
    let label = UILabel()
    label.text = title
    label.font = .systemFont(ofSize: 14)
    label.textColor = UIColor(white: 0.14, alpha: 1)
    row.addArrangedSubview(label)
    let separator = UIView()
    separator.backgroundColor = UIColor(white: 0.90, alpha: 1)
    separator.heightAnchor.constraint(equalToConstant: 0.5).isActive = true
    row.addArrangedSubview(separator)
    let arrow = UIImageView(image: UIImage(named: "paywallOutlineChevron"))
    arrow.transform = expandedBenefit == index ? CGAffineTransform(rotationAngle: .pi) : .identity
    arrow.contentMode = .scaleAspectFit
    arrow.widthAnchor.constraint(equalToConstant: 20).isActive = true
    arrow.heightAnchor.constraint(equalToConstant: 20).isActive = true
    row.addArrangedSubview(arrow)
    let tap = UITapGestureRecognizer(target: self, action: #selector(benefitTapped(_:)))
    row.tag = index
    row.addGestureRecognizer(tap)
    row.isAccessibilityElement = true
    row.accessibilityLabel = title
    row.accessibilityTraits = .button
    return row
  }

  private func renderFooter() {
    footnote.arrangedSubviews.forEach { $0.removeFromSuperview() }
    let radio = UIButton(type: .system)
    radio.setImage(acceptedTerms ? UIImage(systemName: "checkmark",
      withConfiguration: UIImage.SymbolConfiguration(pointSize: 10, weight: .bold)) : nil, for: .normal)
    radio.tintColor = .white
    radio.backgroundColor = acceptedTerms ? UIColor(white: 0.14, alpha: 1) : .clear
    radio.layer.borderColor = acceptedTerms ? UIColor(white: 0.14, alpha: 1).cgColor
      : UIColor(white: 0.70, alpha: 1).cgColor
    radio.layer.borderWidth = 1
    radio.layer.cornerRadius = 9
    radio.widthAnchor.constraint(equalToConstant: 18).isActive = true
    radio.heightAnchor.constraint(equalToConstant: 18).isActive = true
    radio.setContentHuggingPriority(.required, for: .horizontal)
    radio.setContentCompressionResistancePriority(.required, for: .horizontal)
    radio.addTarget(self, action: #selector(toggleAgreement), for: .touchUpInside)
    radio.accessibilityLabel = "同意会员服务协议和自动续费协议"
    radio.accessibilityValue = acceptedTerms ? "已勾选" : "未勾选"
    footnote.addArrangedSubview(radio)
    let terms = UIStackView()
    terms.axis = .horizontal
    terms.alignment = .center
    terms.spacing = 0
    terms.addArrangedSubview(agreementText("开通会员代表接受"))
    terms.addArrangedSubview(agreementLink("《会员服务协议》", action: #selector(openMemberAgreement)))
    terms.addArrangedSubview(agreementText("与"))
    terms.addArrangedSubview(agreementLink("《自动续费协议》", action: #selector(openRenewalAgreement)))
    footnote.addArrangedSubview(terms)
  }

  private func agreementText(_ value: String) -> UILabel {
    let label = UILabel()
    label.text = value
    label.font = .systemFont(ofSize: 10)
    label.textColor = UIColor(white: 0.57, alpha: 1)
    return label
  }

  private func agreementLink(_ title: String, action: Selector) -> UIButton {
    let button = UIButton(type: .system)
    var configuration = UIButton.Configuration.plain()
    configuration.attributedTitle = AttributedString(title, attributes: AttributeContainer([
      .font: UIFont.systemFont(ofSize: 10)
    ]))
    configuration.baseForegroundColor = UIColor(white: 0.24, alpha: 1)
    configuration.contentInsets = .zero
    button.configuration = configuration
    button.addTarget(self, action: action, for: .touchUpInside)
    return button
  }

  @objc private func openMemberAgreement() {
    HairSDKService.shared.openInformation("用户协议", from: self)
  }

  @objc private func openRenewalAgreement() {
    HairSDKService.shared.openInformation("自动续费协议", from: self)
  }

  private func topButton(_ title: String, action: Selector) -> UIButton {
    let button = UIButton(type: .system)
    let isClose = title == "×"
    let foreground = UIColor.black.withAlphaComponent(0.8)
    var configuration = UIButton.Configuration.plain()
    configuration.image = isClose ? closeUnionImage() : UIImage(systemName: "arrow.counterclockwise",
      withConfiguration: UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold))
    configuration.baseForegroundColor = foreground
    configuration.contentInsets = .zero
    if !isClose {
      configuration.attributedTitle = AttributedString("恢复购买", attributes: AttributeContainer([
        .font: UIFont.systemFont(ofSize: 13, weight: .medium)
      ]))
      configuration.imagePadding = 5
    }
    button.configuration = configuration
    button.backgroundColor = UIColor.white
    button.layer.cornerRadius = isClose ? 16 : 17
    button.widthAnchor.constraint(equalToConstant: isClose ? 32 : 104).isActive = true
    button.heightAnchor.constraint(equalToConstant: isClose ? 32 : 34).isActive = true
    button.accessibilityLabel = isClose ? "关闭" : "恢复购买"
    button.addTarget(self, action: action, for: .touchUpInside)
    return button
  }

  private func closeUnionImage() -> UIImage {
    let size = CGSize(width: 9.07, height: 9.07)
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3
    return UIGraphicsImageRenderer(size: size, format: format).image { _ in
      let path = UIBezierPath()
      path.lineWidth = 2.2
      path.lineCapStyle = .round
      path.move(to: CGPoint(x: 1.2, y: 1.2))
      path.addLine(to: CGPoint(x: 7.87, y: 7.87))
      path.move(to: CGPoint(x: 7.87, y: 1.2))
      path.addLine(to: CGPoint(x: 1.2, y: 7.87))
      UIColor.black.withAlphaComponent(0.8).setStroke()
      path.stroke()
    }.withRenderingMode(.alwaysOriginal)
  }

  @objc private func benefitTapped(_ gesture: UITapGestureRecognizer) {
    guard let index = gesture.view?.tag else { return }
    expandedBenefit = expandedBenefit == index ? nil : index
    renderContent()
  }
  @objc private func toggleAgreement() {
    acceptedTerms.toggle()
    renderFooter()
  }
  @objc private func selectPlan(_ sender: UIButton) { selected = sender.tag; renderContent() }
  @objc private func continueTapped() {
    #if DEBUG
      if ProcessInfo.processInfo.arguments.contains("-hair-preview-plans") { return }
    #endif
    guard plans.indices.contains(selected) else { return }
    guard acceptedTerms else {
      let alert = UIAlertController(title: "请先同意协议", message: "购买前请阅读并勾选会员服务协议与自动续费协议。", preferredStyle: .alert)
      alert.addAction(UIAlertAction(title: "知道了", style: .default))
      present(alert, animated: true)
      return
    }
    HairSDKService.shared.purchase(plan: plans[selected], from: self)
  }
  @objc private func closeTapped() {
    if let onClose { onClose() } else { dismiss(animated: true) }
  }
  @objc private func restoreTapped() { HairSDKService.shared.restorePurchases(from: self) }
}
