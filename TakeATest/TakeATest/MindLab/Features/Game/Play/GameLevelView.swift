//
//  GameLevelView.swift
//  MindLab
//

import UIKit

protocol GameLevelView where Self: UIView {
    var onFinish: ((GameLevelResult) -> Void)? { get set }
    func configure(level: GameLevelDTO)
    func start()
    func stop()
}

extension GameLevelView {
    func stop() {}
}
