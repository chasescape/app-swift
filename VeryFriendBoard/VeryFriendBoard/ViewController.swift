//
//  ViewController.swift
//  keyboarddemo
//
//  Created by xmiles on 8/7/2026.
//

import UIKit

public func adaptView(adapt: Double) -> CGFloat {
    CGFloat(adapt * UIScreen.main.bounds.width / 375.0)
}

public func tapfeedback(
    style: UIImpactFeedbackGenerator.FeedbackStyle = .medium
) {
    let generator = UIImpactFeedbackGenerator(style: style)
    generator.prepare()
    generator.impactOccurred()
}

final class ViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .red
    }
}
