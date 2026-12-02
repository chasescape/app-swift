//
//  ReProtocolView.swift
//  Demo
//
//  Created by xmiles on 14/7/2026.
//

import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

final class ReProtocolView: UIView {

    var isChecked: Bool = true {
        didSet {
            updateCheckboxAppearance()
        }
    }

    private let checkboxButton: UIButton = {
        let button = UIButton(type: .custom)
        button.adjustsImageWhenHighlighted = false
        return button
    }()

    private let agreementProtocolView = FBProtocolView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupContent()
        updateCheckboxAppearance()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
        setupContent()
        updateCheckboxAppearance()
    }

    private func setupViews() {
        addSubview(checkboxButton)
        addSubview(agreementProtocolView)

        checkboxButton.addTarget(self, action: #selector(toggleChecked), for: .touchUpInside)

        checkboxButton.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.centerY.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 11), height: adaptView(adapt: 11)))
        }

        agreementProtocolView.snp.makeConstraints { make in
            make.leading.equalTo(checkboxButton.snp.trailing).offset(adaptView(adapt: 4))
            make.trailing.equalToSuperview()
            make.centerY.equalToSuperview()
            make.height.equalTo(adaptView(adapt: 16))
        }
    }

    private func setupContent() {
        agreementProtocolView.configure(
            contentText: /* 同意《会员服务协议》和《自动续费协议》 */ "JL4Ut78IgChhIB0h01lVEthuFxPLinXXdNme+iMciTzIAFQ3CzjOhFfMDE9izLe94uDo1lMamzBNFS10cDSHoA==".qr_decrypt(),
            linkItems: [
                .init(
                    text: /* 《会员服务协议》 */ "bA94PpU7OSIa1IErlWtlDqsVWuys5W2JNYDtuR1n9fw=".qr_decrypt(),
                    urlString: "https://docs.qq.com/doc/DY1VoZmt0YW5iT3d1"
                ),
                .init(
                    text: /* 《自动续费协议》 */ "h/euT8Qf01Ld4wwjibkQ4B/Bgyxr7pyE3G5a5HX2ltk=".qr_decrypt(),
                    urlString: "https://docs.qq.com/doc/DY29ienZnQURrS1Z0"
                )
            ],
            bodyTextColor: UIColor(hex: /* #999999 */ "UyHAVJxi40VVA1fvjrEtuQ==".qr_decrypt()),
            linkTextColor: UIColor(hex: /* #666666 */ "+0mlEejlbLy4uWY1tB6PSg==".qr_decrypt()),
            bodyFont: UIFont.systemFont(ofSize: adaptView(adapt: 11), weight: .regular),
            textAlignment: .left
        )
    }

    private func updateCheckboxAppearance() {
        let imageName = isChecked ? /* a_check */ "G5Uy12N+3wILdOq4IZ1nOg==".qr_decrypt() : /* a_uncheck */ "TMSEzu8sGz4sREnamdO35A==".qr_decrypt()
        checkboxButton.setImage(UIImage(named: imageName), for: .normal)
    }

    @objc
    private func toggleChecked() {
        isChecked.toggle()
    }
}
