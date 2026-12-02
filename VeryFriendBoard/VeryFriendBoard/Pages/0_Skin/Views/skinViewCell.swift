//
//  skinViewCell.swift
//  Demo
//
//  Created by xmiles on 13/7/2026.
//

import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

final class SkinViewCell: UICollectionViewCell {

    static let reuseIdentifier = /* SkinViewCell */ "Kb9XMPwWMWTm1bSfQRThsg==".qr_decrypt()

    private let cardView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = adaptView(adapt: 16)
        view.layer.borderWidth = 2
        view.layer.borderColor = UIColor.white.cgColor
        view.layer.masksToBounds = true
        return view
    }()

    private let cardBackgroundImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: /* card_bg */ "MMZDLEkYAvu5lYqm43AW7Q==".qr_decrypt()))
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.isUserInteractionEnabled = false
        return imageView
    }()

    private let previewImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        return imageView
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 18), weight: .medium)
        label.textColor = UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt())
        return label
    }()

    private lazy var actionButton: UIButton = {
        let button = UIButton(type: .custom)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .semibold)
        button.layer.cornerRadius = adaptView(adapt: 17)
        button.layer.masksToBounds = true
        button.addTarget(self, action: #selector(actionTapped), for: .touchUpInside)
        return button
    }()

    private var actionHandler: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    func configure(with item: SkinItem, isUsing: Bool, actionHandler: @escaping () -> Void) {
        previewImageView.image = UIImage(named: item.previewImageName)
        nameLabel.text = item.title
        self.actionHandler = actionHandler

        if isUsing {
            actionButton.backgroundColor = .clear
            actionButton.layer.borderWidth = 1
            actionButton.layer.borderColor = UIColor(white: 0.11, alpha: 0.13).cgColor
            actionButton.setTitleColor(UIColor(hex: /* 333333 */ "BC4FTCRyO6qbppuN0YvJhA==".qr_decrypt()), for: .normal)
            actionButton.setTitle(/* 使用中 */ "4uXAhV8pTNnE016rk7CumQ==".qr_decrypt(), for: .normal)
        } else {
            actionButton.backgroundColor = UIColor(hex: /* 5A7BFF */ "IulhQ9OaQc8Ab1bkSXk5VA==".qr_decrypt())
            actionButton.layer.borderWidth = 0
            actionButton.layer.borderColor = UIColor.clear.cgColor
            actionButton.setTitleColor(.white, for: .normal)
            actionButton.setTitle(/* 启用皮肤 */ "4hJ5xlyeWe1CUVdXhuTkxg==".qr_decrypt(), for: .normal)
        }
    }

    private func setupViews() {
        contentView.backgroundColor = .clear
        contentView.addSubview(cardView)
        cardView.addSubview(cardBackgroundImageView)
        [previewImageView, nameLabel, actionButton].forEach {
            cardView.addSubview($0)
        }
    }

    private func setupConstraints() {
        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        cardBackgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        previewImageView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 20))
            make.leading.equalToSuperview().offset(adaptView(adapt: 14))
            make.trailing.equalToSuperview().inset(adaptView(adapt: 18))
            make.height.equalTo(adaptView(adapt: 217))
        }

        nameLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 18))
            make.bottom.equalToSuperview().inset(adaptView(adapt: 22))
        }

        actionButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 18))
            make.bottom.equalToSuperview().inset(adaptView(adapt: 16))
            make.size.equalTo(CGSize(width: adaptView(adapt: 102), height: adaptView(adapt: 34)))
        }
    }

    @objc
    private func actionTapped() {
        actionHandler?()
    }
}
