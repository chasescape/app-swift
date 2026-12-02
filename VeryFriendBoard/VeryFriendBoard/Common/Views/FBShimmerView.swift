//
//  FBShimmerView.swift
//  VeryFriendBoard
//
//  Created by xmiles on 9/7/20266.
//

import UIKit
import Lottie
import SnapKit

final class FBShimmerView: UIView {

    private let animADQView = LottieAnimationView()

    init(jsonName: String) {
        super.init(frame: .zero)

        animADQView.animation = LottieAnimation.named(jsonName)
        animADQView.loopMode = .loop
        animADQView.contentMode = .scaleAspectFill

        addSubview(animADQView)
        animADQView.snp.makeConstraints { $0.edges.equalToSuperview() }

        animADQView.play()
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) { fatalError() }
}

