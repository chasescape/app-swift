import UIKit

final class HairOnboardingController: UIViewController, UIScrollViewDelegate {
  static let completedKey = "hair.onboarding.completed"

  private let pager = UIScrollView()
  private let artworkPages = UIStackView()
  private let pageTitles = ["剪前先试，一张照片看效果", "多款对比，风格差别一眼清", "标好细节，带图到店更好剪"]
  private var pageMarks: [UIView] = []
  private var markWidths: [NSLayoutConstraint] = []
  private var pagingSize = CGSize.zero
  private let pages = UIStackView()
  private let nextButton = UIButton(type: .system)
  private var page = 0
  var onFinish: (() -> Void)?

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = UIColor(red: 0.97, green: 0.97, blue: 0.97, alpha: 1)
    pager.isPagingEnabled = true
    pager.isDirectionalLockEnabled = true
    pager.bounces = false
    pager.showsHorizontalScrollIndicator = false
    pager.showsVerticalScrollIndicator = false
    pager.contentInsetAdjustmentBehavior = .never
    pager.delegate = self
    view.addSubview(pager)
    pager.translatesAutoresizingMaskIntoConstraints = false
    artworkPages.axis = .horizontal
    pager.addSubview(artworkPages)
    artworkPages.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      pager.topAnchor.constraint(equalTo: view.topAnchor),
      pager.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      pager.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      pager.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      artworkPages.topAnchor.constraint(equalTo: pager.contentLayoutGuide.topAnchor),
      artworkPages.bottomAnchor.constraint(equalTo: pager.contentLayoutGuide.bottomAnchor),
      artworkPages.leadingAnchor.constraint(equalTo: pager.contentLayoutGuide.leadingAnchor),
      artworkPages.trailingAnchor.constraint(equalTo: pager.contentLayoutGuide.trailingAnchor),
      artworkPages.heightAnchor.constraint(equalTo: pager.frameLayoutGuide.heightAnchor)
    ])
    for (index, title) in pageTitles.enumerated() {
      let artwork = UIImageView(image: UIImage(named: "guide\(index + 1)"))
      artwork.contentMode = .scaleAspectFill
      artwork.clipsToBounds = true
      artwork.isAccessibilityElement = true
      artwork.accessibilityLabel = title
      artworkPages.addArrangedSubview(artwork)
      artwork.widthAnchor.constraint(equalTo: pager.frameLayoutGuide.widthAnchor).isActive = true
    }

    pages.axis = .horizontal
    pages.alignment = .center
    pages.spacing = 3
    pages.isAccessibilityElement = true
    pages.accessibilityTraits = .updatesFrequently
    for _ in pageTitles {
      let mark = UIView()
      mark.layer.cornerRadius = 2.5
      mark.translatesAutoresizingMaskIntoConstraints = false
      let width = mark.widthAnchor.constraint(equalToConstant: 5)
      NSLayoutConstraint.activate([width, mark.heightAnchor.constraint(equalToConstant: 5)])
      pages.addArrangedSubview(mark)
      pageMarks.append(mark)
      markWidths.append(width)
    }
    view.addSubview(pages)
    pages.translatesAutoresizingMaskIntoConstraints = false

    nextButton.setTitle("继续", for: .normal)
    nextButton.setTitleColor(UIColor(red: 0.56, green: 0.96, blue: 0.96, alpha: 1), for: .normal)
    nextButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
    nextButton.backgroundColor = UIColor(white: 0.14, alpha: 1)
    nextButton.layer.cornerRadius = 28
    nextButton.addTarget(self, action: #selector(nextPage), for: .touchUpInside)
    view.addSubview(nextButton)
    nextButton.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      nextButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
      nextButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
      nextButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
      nextButton.heightAnchor.constraint(equalToConstant: 56),
      pages.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      pages.bottomAnchor.constraint(equalTo: nextButton.topAnchor, constant: -19)
    ])
    updateIndicators(progress: 0)
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    guard pager.bounds.width > 0, pagingSize != pager.bounds.size else { return }
    pagingSize = pager.bounds.size
    pager.setContentOffset(CGPoint(x: CGFloat(page) * pager.bounds.width, y: 0), animated: false)
    finishPaging()
  }

  private func updateIndicators(progress: CGFloat) {
    page = min(pageTitles.count - 1, max(0, Int(progress.rounded())))
    for (index, mark) in pageMarks.enumerated() {
      let weight = max(0, 1 - abs(progress - CGFloat(index)))
      markWidths[index].constant = 5 + 12 * weight
      mark.backgroundColor = UIColor(white: 0.88 - 0.48 * weight, alpha: 1)
      artworkPages.arrangedSubviews[index].accessibilityElementsHidden = index != page
    }
    pages.accessibilityLabel = "第 \(page + 1) 页，共 \(pageTitles.count) 页"
    pages.layoutIfNeeded()
  }

  func scrollViewDidScroll(_ scrollView: UIScrollView) {
    guard scrollView.bounds.width > 0 else { return }
    updateIndicators(progress: scrollView.contentOffset.x / scrollView.bounds.width)
  }
  func scrollViewWillBeginDragging(_ scrollView: UIScrollView) { nextButton.isEnabled = false }
  func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
    if !decelerate { finishPaging() }
  }
  func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) { finishPaging() }
  func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) { finishPaging() }

  private func finishPaging() {
    guard pager.bounds.width > 0 else { return }
    updateIndicators(progress: pager.contentOffset.x / pager.bounds.width)
    nextButton.isEnabled = true
  }

  private func goToPage(_ index: Int) {
    guard pager.bounds.width > 0 else { return }
    nextButton.isEnabled = false
    pager.setContentOffset(CGPoint(x: CGFloat(index) * pager.bounds.width, y: 0),
      animated: !UIAccessibility.isReduceMotionEnabled)
    if UIAccessibility.isReduceMotionEnabled { finishPaging() }
  }

  override func accessibilityScroll(_ direction: UIAccessibilityScrollDirection) -> Bool {
    let target = page + (direction == .left ? 1 : -1)
    guard direction == .left || direction == .right, pageTitles.indices.contains(target) else { return false }
    goToPage(target)
    UIAccessibility.post(notification: .pageScrolled, argument: "第 \(target + 1) 页，共 \(pageTitles.count) 页")
    return true
  }

  @objc private func nextPage() {
    guard !pager.isDragging, !pager.isDecelerating else { return }
    guard page == pageTitles.count - 1 else { goToPage(page + 1); return }
    guard presentedViewController == nil else { return }
    let paywall = HairPaywallController(mode: .benefits)
    paywall.onClose = { [weak self] in self?.onFinish?() }
    paywall.modalPresentationStyle = .fullScreen
    present(paywall, animated: true)
  }
}
