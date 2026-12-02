//
//  MemberSubscriptionFeaturePanelView.swift
//  ThirdLandscapeMap
//
//  Created by Cursor on 2026/6/10.
//

import UIKit
import SnapKit

/// 订阅页右侧卖点列表（标题固定，列表区域可手动纵向滚动）
class MemberSubscriptionFeaturePanelView: UIView {
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 1
        label.textAlignment = .left
        return label
    }()
    
    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.alwaysBounceVertical = false
        return scrollView
    }()
    
    private lazy var contentView = UIView()
    
    private lazy var stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.alignment = .fill
        stack.distribution = .fill
        return stack
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setDefaultTitle()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        addSubview(titleLabel)
        addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(stackView)
        
        titleLabel.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        contentView.snp.makeConstraints { make in
            make.edges.equalTo(scrollView.contentLayoutGuide)
            make.width.equalTo(scrollView.frameLayoutGuide)
        }
        
        stackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    func setBenefitString(_ benefitString: String) {
        let items = benefitString
            .split(separator: "\n")
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        setFeatures(items)
    }
    
    private func setFeatures(_ features: [String]) {
        stackView.arrangedSubviews.forEach { view in
            stackView.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
        
        features.forEach { text in
            let label = UILabel()
            label.text = text
            label.font = UIFont.systemFont(ofSize: 12, weight: .regular)
            label.textColor = UIColor(hexString: "#090D17", alpha: 0.6)
            label.numberOfLines = 0
            label.textAlignment = .left
            label.setContentHuggingPriority(.defaultLow, for: .horizontal)
            stackView.addArrangedSubview(label)
        }
    }
    
    private func setDefaultTitle() {
        let text = "3D山水高清地图"
        let attributed = NSMutableAttributedString(
            string: text,
            attributes: [
                .font: UIFont.systemFont(ofSize: 21, weight: .bold),
                .foregroundColor: UIColor(hexString: "#101215")
            ]
        )
        let highlightColor = UIColor(hexString: "#00D0FF")
        if let range3D = text.range(of: "3D") {
            attributed.addAttribute(.foregroundColor, value: highlightColor, range: NSRange(range3D, in: text))
        }
        if let rangeHD = text.range(of: "高清") {
            attributed.addAttribute(.foregroundColor, value: highlightColor, range: NSRange(rangeHD, in: text))
        }
        titleLabel.attributedText = attributed
    }
}
