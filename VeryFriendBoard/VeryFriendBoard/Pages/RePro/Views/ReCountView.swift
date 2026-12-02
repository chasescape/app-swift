//
//  ReCountView.swift
//  Demo
//
//  Created by xmiles on 14/7/2026.
//

import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

class ReCountView: UIView {

    private lazy var digitLabels: [UILabel] = (0..<6).map { _ in
        let label = UILabel()
        label.font = UIFont(name: /* DIN Alternate */ "lmO+fe4xeH/IEy1nGhJpFw==".qr_decrypt(), size: 23) ?? UIFont.systemFont(ofSize: 23, weight: .bold)
        label.textColor = UIColor(hex: /* #FF0D38 */ "xP9y4mYFJVr4k471KV56rw==".qr_decrypt())
        label.textAlignment = .center
        label.text = /* 0 */ "pyXyA560Z+sxeNb0qPwbOw==".qr_decrypt()
        label.backgroundColor = UIColor(hex: /* #FEF8F1 */ "5IXJivfzAOCjqhn042chJA==".qr_decrypt())
        label.layer.cornerRadius = 6
        label.layer.masksToBounds = true
        return label
    }

    private lazy var leftPairStack = createPairStack(labels: [digitLabels[0], digitLabels[1]])
    private lazy var middlePairStack = createPairStack(labels: [digitLabels[2], digitLabels[3]])
    private lazy var rightPairStack = createPairStack(labels: [digitLabels[4], digitLabels[5]])

    private lazy var leftColonLabel = createColonLabel()
    private lazy var rightColonLabel = createColonLabel()

    private lazy var contentStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [
            leftPairStack,
            leftColonLabel,
            middlePairStack,
            rightColonLabel,
            rightPairStack
        ])
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 9
        return stack
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
        startObservingTimer()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
        startObservingTimer()
    }

    private func setupView() {
        addSubview(contentStack)

        contentStack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        digitLabels.forEach { label in
            label.snp.makeConstraints { make in
                make.width.height.equalTo(28)
            }
        }

        [leftColonLabel, rightColonLabel].forEach { label in
            label.snp.makeConstraints { make in
                make.width.equalTo(10)
            }
        }
    }

    private func createPairStack(labels: [UILabel]) -> UIStackView {
        let stack = UIStackView(arrangedSubviews: labels)
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 7
        return stack
    }

    private func createColonLabel() -> UILabel {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 23, weight: .medium)
        label.textColor = UIColor(hex: /* #FEF8F1 */ "5IXJivfzAOCjqhn042chJA==".qr_decrypt())
        label.textAlignment = .center
        label.text = /* : */ "qPPw6GCHr1lg0d4oJRkc2g==".qr_decrypt()
        return label
    }

    private func startObservingTimer() {
        let (m, s, c) = ReTimerManager.shared.getRemainingTime()
        updateLabels(m: m, s: s, c: c)

        NotificationCenter.default.addObserver(
            forName: ReTimerManager.timeUpdateNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self,
                  let userInfo = notification.userInfo,
                  let m = userInfo[/* minutes */ "f8aw1TKKq591WkEHGanazA==".qr_decrypt()] as? Int,
                  let s = userInfo[/* seconds */ "MlFr0YB1xkQHlBDV1gNmlQ==".qr_decrypt()] as? Int,
                  let c = userInfo[/* centiseconds */ "391kndo1muN0FLUCnx4RZQ==".qr_decrypt()] as? Int else { return }
            self.updateLabels(m: m, s: s, c: c)
        }
    }

    private func updateLabels(m: Int, s: Int, c: Int) {
        let formatted = String(format: /* %02d%02d%02d */ "21aAYTVPCdr1uePcXV0dyw==".qr_decrypt(), m, s, c)
        for (index, character) in formatted.enumerated() where index < digitLabels.count {
            digitLabels[index].text = String(character)
        }
    }
}
