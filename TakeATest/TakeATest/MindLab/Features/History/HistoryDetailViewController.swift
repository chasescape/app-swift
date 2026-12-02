//
//  HistoryDetailViewController.swift
//  MindLab
//

import UIKit

final class HistoryDetailViewController: BaseViewController {
    var onRetake: (() -> Void)?

    private let record: HistoryRecord
    private let titleLabel = UILabel()
    private let summaryLabel = UILabel()
    private let scoreLabel = UILabel()
    private let retakeButton = PrimaryButton()

    init(record: HistoryRecord) {
        self.record = record
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func setupUI() {
        title = "记录详情"
        titleLabel.font = .preferredFont(forTextStyle: .title2)
        titleLabel.numberOfLines = 0
        titleLabel.text = record.title
        scoreLabel.font = .systemFont(ofSize: 36, weight: .bold)
        scoreLabel.text = "\(record.score)"
        summaryLabel.font = .preferredFont(forTextStyle: .body)
        summaryLabel.textColor = .secondaryLabel
        summaryLabel.numberOfLines = 0
        summaryLabel.text = record.resultSummary
        retakeButton.setTitle("再测一次", for: .normal)
        retakeButton.addTarget(self, action: #selector(didTapRetake), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [titleLabel, scoreLabel, summaryLabel, UIView(), retakeButton])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        stack.pinToSafeArea(of: view, insets: UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20))
    }

    @objc private func didTapRetake() { onRetake?() }
}
