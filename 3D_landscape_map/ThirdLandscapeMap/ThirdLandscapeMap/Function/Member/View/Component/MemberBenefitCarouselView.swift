//
//  MemberBenefitCarouselView.swift
//  ThirdLandscapeMap
//
//  显示福利列表，最多 3 行可见；超过 3 条时自动垂直滚动轮播。
//

import UIKit
import SnapKit

final class MemberBenefitCarouselView: UIView {

    // MARK: - Configuration

    let rowSpacing: CGFloat
    let rowHeight: CGFloat = 20
    /// 可见行数（超过此数才轮播）
    let visibleRows: Int
    var iconImage: UIImage?
    var labelColor: UIColor = .white
    var labelFont: UIFont = .systemFont(ofSize: 13)

    /// 恰好展示 visibleRows 行的视口高度
    var visibleHeight: CGFloat {
        CGFloat(visibleRows) * rowHeight + CGFloat(max(visibleRows - 1, 0)) * rowSpacing
    }

    // MARK: - Private

    private var sourceItems: [String] = []
    private var currentIndex = 0
    private var timer: Foundation.Timer?

    private lazy var scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.isScrollEnabled = false
        sv.showsVerticalScrollIndicator = false
        sv.clipsToBounds = true
        sv.bounces = false
        return sv
    }()

    private lazy var contentStack: UIStackView = {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.alignment = .fill   // 让每行撑满宽度，文字靠 label 自身对齐
        return sv
    }()

    // MARK: - Init

    init(rowSpacing: CGFloat = 8, visibleRows: Int = 3) {
        self.rowSpacing = rowSpacing
        self.visibleRows = visibleRows
        super.init(frame: .zero)
        contentStack.spacing = rowSpacing
        setupLayout()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setupLayout() {
        clipsToBounds = true
        addSubview(scrollView)
        scrollView.addSubview(contentStack)

        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }
        contentStack.snp.makeConstraints { make in
            make.top.leading.equalToSuperview()
            // 必须锁 frame 宽度，不能用 equalToSuperview()（会锚到 contentLayoutGuide）
            make.width.equalTo(scrollView.snp.width)
        }
    }

    // MARK: - Public

    func configure(items: [String]) {
        contentStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        sourceItems = items
        currentIndex = 0

        // 超过可见行数时追加一份复本，以实现无缝循环
        let needsLoop = items.count > visibleRows
        let displayItems = needsLoop ? items + items : items
        displayItems.forEach { contentStack.addArrangedSubview(buildRow(text: $0)) }

        scrollView.setContentOffset(.zero, animated: false)

        stopTimer()
        if needsLoop { startTimer() }
    }

    func startTimer() {
        timer?.invalidate()
        timer = Foundation.Timer.scheduledTimer(withTimeInterval: 2.5, repeats: true) { [weak self] (_: Foundation.Timer) in
            self?.advanceOne()
        }
    }

    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    // MARK: - Layout

    override func layoutSubviews() {
        super.layoutSubviews()
        let count = contentStack.arrangedSubviews.count
        guard count > 0, scrollView.bounds.width > 0 else { return }
        let h = CGFloat(count) * rowHeight + CGFloat(count - 1) * rowSpacing
        scrollView.contentSize = CGSize(width: scrollView.bounds.width, height: h)
    }

    // MARK: - Scroll

    private func advanceOne() {
        guard sourceItems.count > visibleRows else { return }
        currentIndex += 1

        let step = rowHeight + rowSpacing
        let targetY = CGFloat(currentIndex) * step

        UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut) {
            self.scrollView.contentOffset = CGPoint(x: 0, y: targetY)
        } completion: { [weak self] done in
            guard let self = self, done else { return }
            // 滚到复本起点时静默归零，实现无缝循环
            if self.currentIndex >= self.sourceItems.count {
                self.currentIndex = 0
                self.scrollView.setContentOffset(.zero, animated: false)
            }
        }
    }

    // MARK: - Row builder

    private func buildRow(text: String) -> UIView {
        let container = UIView()

        let icon = UIImageView(image: iconImage)
        icon.contentMode = .scaleAspectFit

        let label = UILabel()
        label.text = text
        label.font = labelFont
        label.textColor = labelColor
        label.numberOfLines = 1

        container.addSubview(icon)
        container.addSubview(label)

        icon.snp.makeConstraints { make in
            make.leading.centerY.equalToSuperview()
            make.size.equalTo(14)
        }
        label.snp.makeConstraints { make in
            make.leading.equalTo(icon.snp.trailing).offset(6)
            make.trailing.top.bottom.equalToSuperview()
            make.height.equalTo(rowHeight)
        }

        return container
    }

    deinit {
        timer?.invalidate()
        timer = nil
    }
}
