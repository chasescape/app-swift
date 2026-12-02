//
//  AICopyToastPresenter.swift
//  VeryFriendBoard
//
//  Created by xmiles on 16/7/2026.
//

import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

enum AICopyToastPresenter {

    static func copy(_ text: String?, in sourceView: UIView) {
        let trimmedText = text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmedText.isEmpty else { return }

        UIPasteboard.general.string = trimmedText
        showToast(in: sourceView)
    }

    private static func showToast(in sourceView: UIView) {
        let containerView = sourceView.window ?? sourceView.superview ?? sourceView

        let toastView = CopySuccessToastView()
        containerView.subviews
            .compactMap { $0 as? CopySuccessToastView }
            .forEach { $0.removeFromSuperview() }

        containerView.addSubview(toastView)
        toastView.alpha = 0

        toastView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(adaptView(adapt: -36))
            make.height.equalTo(adaptView(adapt: 48))
        }

        containerView.layoutIfNeeded()

        UIView.animate(withDuration: 0.18, delay: 0, options: [.curveEaseOut]) {
            toastView.alpha = 1
        } completion: { _ in
            UIView.animate(withDuration: 0.18, delay: 0.9, options: [.curveEaseIn]) {
                toastView.alpha = 0
            } completion: { _ in
                toastView.removeFromSuperview()
            }
        }
    }
}

private final class CopySuccessToastView: UIView {

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: adaptView(adapt: 16), weight: .regular)
        label.textColor = .white
        label.textAlignment = .center
        label.text = /* 复制成功 */ "HtlzO0mOTztQgDfTs5zPHQ==".qr_decrypt()
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    private func setupViews() {
        backgroundColor = UIColor.black.withAlphaComponent(0.6)
        layer.cornerRadius = adaptView(adapt: 16)
        layer.masksToBounds = true

        addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 18))
            make.centerY.equalToSuperview()
        }
    }
}
