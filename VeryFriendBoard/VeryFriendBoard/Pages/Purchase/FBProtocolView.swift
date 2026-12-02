//
//  FBProtocolView.swift
//  VeryFriendBoard
//
//  Created by xmiles on 27/7/2026.
//

import UIKit
import SnapKit

final class FBProtocolView: UIView {

    struct LinkItem {
        let text: String
        let urlString: String
        let title: String?

        init(text: String, urlString: String, title: String? = nil) {
            self.text = text
            self.urlString = urlString
            self.title = title
        }
    }

    private let textView: UITextView = {
        let view = UITextView()
        view.backgroundColor = .clear
        view.isEditable = false
        view.isScrollEnabled = false
        view.isSelectable = true
        view.textContainerInset = .zero
        view.textContainer.lineFragmentPadding = 0
        return view
    }()

    var bodyTextColor: UIColor = UIColor(hex: "#666666") {
        didSet { rebuildAttributedText() }
    }

    var bodyFont: UIFont = .systemFont(ofSize: 12, weight: .regular) {
        didSet { rebuildAttributedText() }
    }

    var linkTextColor: UIColor = UIColor(hex: "#5A7BFF") {
        didSet { rebuildAttributedText() }
    }

    var textAlignment: NSTextAlignment = .left {
        didSet { rebuildAttributedText() }
    }

    var contentText: String = "" {
        didSet { rebuildAttributedText() }
    }

    var linkItems: [LinkItem] = [] {
        didSet { rebuildAttributedText() }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        addSubview(textView)
        textView.delegate = self

        textView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        rebuildAttributedText()
    }

    func configure(
        contentText: String,
        linkItems: [LinkItem],
        bodyTextColor: UIColor? = nil,
        linkTextColor: UIColor? = nil,
        bodyFont: UIFont? = nil,
        textAlignment: NSTextAlignment? = nil
    ) {
        self.contentText = contentText
        self.linkItems = linkItems

        if let bodyTextColor {
            self.bodyTextColor = bodyTextColor
        }
        if let linkTextColor {
            self.linkTextColor = linkTextColor
        }
        if let bodyFont {
            self.bodyFont = bodyFont
        }
        if let textAlignment {
            self.textAlignment = textAlignment
        }

        rebuildAttributedText()
    }

    private func rebuildAttributedText() {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = textAlignment

        let attributedText = NSMutableAttributedString(
            string: contentText,
            attributes: [
                .foregroundColor: bodyTextColor,
                .font: bodyFont,
                .paragraphStyle: paragraphStyle
            ]
        )

        for item in linkItems {
            guard
                let range = attributedText.string.range(of: item.text),
                let url = URL(string: item.urlString)
            else {
                continue
            }

            attributedText.addAttributes(
                [
                    .foregroundColor: linkTextColor,
                    .link: url
                ],
                range: NSRange(range, in: attributedText.string)
            )
        }

        textView.attributedText = attributedText
        textView.linkTextAttributes = [
            .foregroundColor: linkTextColor,
            .underlineStyle: 0
        ]
        invalidateIntrinsicContentSize()
        setNeedsLayout()
    }

    override var intrinsicContentSize: CGSize {
        let size = textView.sizeThatFits(
            CGSize(width: UIView.layoutFittingCompressedSize.width, height: CGFloat.greatestFiniteMagnitude)
        )
        return CGSize(width: ceil(size.width), height: ceil(size.height))
    }
}

extension FBProtocolView: UITextViewDelegate {
    func textView(
        _ textView: UITextView,
        shouldInteractWith url: URL,
        in characterRange: NSRange,
        interaction: UITextItemInteraction
    ) -> Bool {
        let matchedItem = linkItems.first { $0.urlString == url.absoluteString }
        let pageTitle = matchedItem?.title ?? matchedItem?.text ?? url.host ?? ""
        FWWebHelper.open(title: pageTitle, urlString: url.absoluteString)
        return false
    }
}
