//
//  HistoryDetailViewController.swift
//  MoodKit
//

import UIKit

final class HistoryDetailViewController: BaseViewController {

    private let record: HistoryRecord
    private let titleLabel = UILabel()
    private let kindLabel = UILabel()
    private let summaryLabel = UILabel()
    private let scoreLabel = UILabel()
    private let dateLabel = UILabel()
    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    init(record: HistoryRecord) {
        self.record = record
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func setupUI() {
        title = "记录详情"

        titleLabel.font = AppTheme.Font.title(22)
        titleLabel.numberOfLines = 0
        titleLabel.text = record.title

        kindLabel.font = AppTheme.Font.caption(13)
        kindLabel.textColor = AppTheme.Color.secondaryText
        kindLabel.text = record.kind

        if let score = record.score {
            scoreLabel.font = .systemFont(ofSize: 36, weight: .bold)
            scoreLabel.text = "\(score)"
            scoreLabel.isHidden = false
        } else {
            scoreLabel.isHidden = true
        }

        summaryLabel.font = AppTheme.Font.body(16)
        summaryLabel.textColor = .secondaryLabel
        summaryLabel.numberOfLines = 0
        summaryLabel.text = record.resultSummary

        dateLabel.font = AppTheme.Font.caption(13)
        dateLabel.textColor = AppTheme.Color.secondaryText
        dateLabel.text = dateFormatter.string(from: record.finishedAt)

        let stack = UIStackView(arrangedSubviews: [titleLabel, kindLabel, scoreLabel, summaryLabel, dateLabel])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        stack.pinToSafeArea(of: view, insets: UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20))
    }
}
