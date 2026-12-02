//
//  GameLevelViewFactory.swift
//  MindLab
//

import UIKit

enum GameLevelViewFactory {
    static func make(level: GameLevelDTO) -> UIView & GameLevelView {
        switch level.type {
        case .schulteGrid:
            return SchulteGridGameView()
        case .ballTracking:
            return ChoiceVideoGameView()
        case .colorBlockMemory:
            return ColorBlockMemoryGameView()
        case .stroop:
            return StroopGameView()
        case .pathMemory:
            return PathMemoryGameView()
        case .spotDifference:
            return SpotDifferenceGameView()
        }
    }
}
