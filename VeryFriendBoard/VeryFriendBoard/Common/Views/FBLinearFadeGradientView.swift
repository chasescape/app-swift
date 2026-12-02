//
//  FBLinearFadeGradientView.swift
//  Demo
//
//  Created by xmiles on 13/7/2026.
//

import UIKit
import VeryFriendlyBoardBaseSDK

final class FBLinearFadeGradientView: UIView {

    private let horizontalGradientLayer = CAGradientLayer()
    private let bottomFadeLayer = CAGradientLayer()

    init(colors: [UIColor], bottomFadeColor: UIColor) {
        super.init(frame: .zero)

        horizontalGradientLayer.colors = colors.map(\.cgColor)
        horizontalGradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        horizontalGradientLayer.endPoint = CGPoint(x: 1, y: 0.5)

        bottomFadeLayer.colors = [
            UIColor.white.withAlphaComponent(0).cgColor,
            bottomFadeColor.withAlphaComponent(0.7).cgColor,
            bottomFadeColor.cgColor
        ]
        bottomFadeLayer.locations = [0, 0.75, 1]
        bottomFadeLayer.startPoint = CGPoint(x: 0.5, y: 0)
        bottomFadeLayer.endPoint = CGPoint(x: 0.5, y: 1)

        layer.addSublayer(horizontalGradientLayer)
        layer.addSublayer(bottomFadeLayer)
        clipsToBounds = true
    }

    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        horizontalGradientLayer.frame = bounds
        bottomFadeLayer.frame = bounds
    }
}
