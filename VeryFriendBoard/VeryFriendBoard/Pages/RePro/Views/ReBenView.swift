//
//  ReBenView.swift
//  Demo
// 11
//  Created by xmiles on 14/7/2026.
//

import Foundation
import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK
class ReBenView: UIView {

    var showsCheckIcon: Bool = false
    var usesBulletDot: Bool = false

    lazy var verStackView: UIStackView = {
        let view = UIStackView()
        view.axis = .vertical
        view.distribution = .fill
        view.alignment = .fill
        view.spacing = 16
        return view
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        addSubview(verStackView)
        verStackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    func setSpacing(_ float: CGFloat) {
        verStackView.spacing = float
    }

    func setDatas(datas: [String]) {
        verStackView.arrangedSubviews.forEach {
            verStackView.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        datas.filter { !$0.isEmpty }.forEach { text in
  
                let rowContainer = UIView()
                let dotView = UIView()
                dotView.backgroundColor = UIColor(hex: /* #FF9BAD */ "LfjxyDE5QpK+c+Ii6i5qOQ==".qr_decrypt())
                dotView.layer.cornerRadius = 2

                let label = UILabel()
                label.text = text
                label.textColor = UIColor(hex: /* #FF0D38 */ "xP9y4mYFJVr4k471KV56rw==".qr_decrypt())
                label.font = UIFont.systemFont(ofSize: 16, weight: .regular)
                label.textAlignment = .left
                label.numberOfLines = 0
                label.lineBreakMode = .byWordWrapping
                label.setContentCompressionResistancePriority(.required, for: .vertical)
                label.setContentCompressionResistancePriority(.defaultHigh, for: .horizontal)

                rowContainer.addSubview(dotView)
                rowContainer.addSubview(label)

                dotView.snp.makeConstraints { make in
                    make.left.equalToSuperview()
                    make.top.equalToSuperview().offset(8)
                    make.width.height.equalTo(4)
                }

                label.snp.makeConstraints { make in
                    make.top.right.bottom.equalToSuperview()
                    make.left.equalTo(dotView.snp.right).offset(10)
                }

                verStackView.addArrangedSubview(rowContainer)
            }
        }
}
