import SnapKit
import UIKit

/// The two main tabs share one horizontal paging surface and one stationary tab bar.
final class HairRootController: UIViewController, UIScrollViewDelegate {
  private let pager = HairDirectionalScrollView(axis: .horizontal)
  private let home = ViewController()
  private let works = HairWorksController()
  private lazy var tabs = HairFloatingTabs(selectedIndex: 0) { [weak self] index in
    self?.showPage(index, animated: true)
  }
  private var selectedIndex = 0
  private var lastWidth: CGFloat = 0
  private var managingWorks = false

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .hairBackground
    pager.isPagingEnabled = true
    pager.isDirectionalLockEnabled = true
    pager.bounces = false
    pager.showsHorizontalScrollIndicator = false
    pager.contentInsetAdjustmentBehavior = .never
    pager.delegate = self
    view.addSubview(pager)
    pager.snp.makeConstraints { $0.edges.equalToSuperview() }
    home.showsFloatingTabs = false
    works.showsFloatingTabs = false
    works.onManagementChanged = { [weak self] managing in
      self?.managingWorks = managing
      self?.updateTabs()
    }
    let content = UIView()
    pager.addSubview(content)
    content.snp.makeConstraints {
      $0.edges.equalTo(pager.contentLayoutGuide)
      $0.height.equalTo(pager.frameLayoutGuide)
      $0.width.equalTo(pager.frameLayoutGuide).multipliedBy(2)
    }
    for (index, child) in [home as UIViewController, works].enumerated() {
      addChild(child)
      content.addSubview(child.view)
      child.view.snp.makeConstraints {
        $0.top.bottom.equalToSuperview()
        $0.width.equalTo(pager.frameLayoutGuide)
      }
      if index == 0 {
        child.view.snp.makeConstraints { $0.leading.equalToSuperview() }
      } else {
        child.view.snp.makeConstraints { $0.leading.equalTo(home.view.snp.trailing) }
      }
      child.didMove(toParent: self)
    }
    view.addSubview(tabs)
    works.view.accessibilityElementsHidden = true
    tabs.onDragProgress = { [weak self] progress, ended in
      guard let self, !self.managingWorks else { return }
      if ended {
        self.showPage(Int(progress.rounded()), animated: true)
      } else {
        self.pager.setContentOffset(
          CGPoint(x: progress * self.pager.bounds.width, y: 0), animated: false)
      }
    }
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    let a = UIAdapter(size: view.bounds.size, safeArea: view.safeAreaInsets)
    tabs.snp.remakeConstraints {
      $0.centerX.equalToSuperview()
      $0.width.equalTo(a.w(350))
      $0.height.equalTo(a.s(62))
      $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(a.h(4))
    }
    if pager.bounds.width != lastWidth {
      lastWidth = pager.bounds.width
      pager.setContentOffset(CGPoint(x: CGFloat(selectedIndex) * lastWidth, y: 0), animated: false)
    }
  }

  func showPage(_ index: Int, animated: Bool) {
    loadViewIfNeeded()
    selectedIndex = min(1, max(0, index))
    view.layoutIfNeeded()
    pager.setContentOffset(
      CGPoint(x: CGFloat(selectedIndex) * pager.bounds.width, y: 0), animated: animated)
    updateTabs()
  }

  func scrollViewDidScroll(_ scrollView: UIScrollView) {
    guard scrollView.bounds.width > 0 else { return }
    let progress = min(1, max(0, scrollView.contentOffset.x / scrollView.bounds.width))
    selectedIndex = Int(progress.rounded())
    home.view.accessibilityElementsHidden = selectedIndex != 0
    works.view.accessibilityElementsHidden = selectedIndex != 1
    tabs.update(progress: progress)
    updateTabs()
  }

  private func updateTabs() {
    tabs.isHidden = selectedIndex == 1 && managingWorks
    pager.isScrollEnabled = !managingWorks
  }
}
