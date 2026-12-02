//
//  MemberMemBadgeView.swift
//  ThirdLandscapeMap
//
//  mem_badge 纯图 + 后台文案，宽度随内容，高度 22
//

import UIKit
import SnapKit

final class MemberMemBadgeView: UIView {

    static let badgeHeight: CGFloat = 22

    var text: String? {
        didSet { applyText() }
    }

    private lazy var bgImageView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage.memBadge.resizableImage(
            withCapInsets: UIEdgeInsets(top: 0, left: 18, bottom: 0, right: 18),
            resizingMode: .stretch
        )
        iv.contentMode = .scaleToFill
        return iv
    }()

    private lazy var textLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 10, weight: .medium)
        l.textColor = .white
        l.textAlignment = .center
        l.setContentCompressionResistancePriority(.required, for: .horizontal)
        l.setContentHuggingPriority(.required, for: .horizontal)
        return l
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setupUI() {
        addSubview(bgImageView)
        addSubview(textLabel)

        snp.makeConstraints { make in
            make.height.equalTo(Self.badgeHeight)
        }

        bgImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        textLabel.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(3)
            make.leading.trailing.equalToSuperview().inset(8)
        }
    }

    private func applyText() {
        let value = text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        textLabel.text = value
        isHidden = value.isEmpty
    }
}
