import UIKit
import SnapKit

final class TestCommentMarqueeView: UIView {
    private let firstTrack = CommentTrackView()
    private let secondTrack = CommentTrackView()
    private var comments: [String] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = true
        addSubview(firstTrack)
        addSubview(secondTrack)
        firstTrack.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(42)
        }
        secondTrack.snp.makeConstraints {
            $0.top.equalTo(firstTrack.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(42)
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(comments: [String]) { self.comments = comments }

    func start() {
        guard !comments.isEmpty else { return }
        stop()
        layoutIfNeeded()
        if UIAccessibility.isReduceMotionEnabled {
            firstTrack.showStatic(text: comments[0])
            secondTrack.showStatic(text: comments[min(1, comments.count - 1)])
        } else {
            firstTrack.start(comments: comments.shuffled(), direction: .left)
            secondTrack.start(comments: comments.shuffled(), direction: .right)
        }
    }

    func stop() {
        firstTrack.stop()
        secondTrack.stop()
    }
}

private final class CommentTrackView: UIView {
    enum Direction { case left, right }

    private var comments: [String] = []
    private var index = 0
    private var isRunning = false
    private var direction: Direction = .left
    private var workItem: DispatchWorkItem?

    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = true
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func start(comments: [String], direction: Direction) {
        stop()
        self.comments = comments
        self.direction = direction
        isRunning = true
        layoutIfNeeded()
        animateNext(initiallyVisible: true)
    }

    func showStatic(text: String, alignment: NSLayoutConstraint.Attribute = .centerX) {
        stop()
        let pill = makePill(text: text)
        addSubview(pill)
        let width = pill.intrinsicContentSize.width
        let x: CGFloat
        if alignment == .left { x = 8 }
        else if alignment == .right { x = bounds.width - width - 8 }
        else { x = (bounds.width - width) / 2 }
        pill.frame = CGRect(x: x, y: 0, width: width, height: 42)
    }

    func stop() {
        isRunning = false
        workItem?.cancel()
        workItem = nil
        subviews.forEach {
            $0.layer.removeAllAnimations()
            $0.removeFromSuperview()
        }
    }

    private func scheduleNext(after delay: TimeInterval) {
        let item = DispatchWorkItem { [weak self] in self?.animateNext() }
        workItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: item)
    }

    private func animateNext(initiallyVisible: Bool = false) {
        guard isRunning, !comments.isEmpty, bounds.width > 0 else {
            if isRunning { scheduleNext(after: 0.2) }
            return
        }
        let text = comments[index % comments.count]
        index += 1
        if index % comments.count == 0 { comments.shuffle() }

        let pill = makePill(text: text)
        addSubview(pill)
        let width = pill.intrinsicContentSize.width
        let offscreenStartX = direction == .left ? bounds.width + 12 : -width - 12
        let visibleStartX = direction == .left ? bounds.width * 0.52 : bounds.width * 0.08
        let startX = initiallyVisible ? visibleStartX : offscreenStartX
        let endX = direction == .left ? -width - 12 : bounds.width + 12
        pill.frame = CGRect(x: startX, y: 0, width: width, height: 42)
        let duration = TimeInterval(abs(endX - startX) / 48)
        scheduleNext(after: TimeInterval((width + 16) / 48))
        UIView.animate(withDuration: duration, delay: 0, options: [.curveLinear, .allowUserInteraction, .beginFromCurrentState]) {
            pill.frame.origin.x = endX
        } completion: { [weak pill] _ in
            pill?.removeFromSuperview()
        }
    }

    private func makePill(text: String) -> UILabel {
        let label = MarqueePillLabel()
        label.text = text
        return label
    }
}

private final class MarqueePillLabel: UILabel {
    private let horizontalInset: CGFloat = 16

    override init(frame: CGRect) {
        super.init(frame: frame)
        font = .systemFont(ofSize: 13)
        textColor = UIColor.black.withAlphaComponent(0.6)
        backgroundColor = .white
        layer.cornerRadius = 21
        layer.cornerCurve = .continuous
        clipsToBounds = true
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + horizontalInset * 2, height: 42)
    }

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.insetBy(dx: horizontalInset, dy: 0))
    }
}
