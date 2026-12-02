//
//  SessionEngine.swift
//  MindLab
//
//  Unifies Test quiz & Game play session lifecycle for reusable progress / exit / result flow.
//

import Foundation

enum SessionPhase: Equatable {
    case idle
    case inProgress(current: Int, total: Int)
    case finished
}

protocol SessionEngine: AnyObject {
    var phase: SessionPhase { get }
    var canGoPrevious: Bool { get }
    var canGoNext: Bool { get }

    func start()
    func selectOption(at index: Int)
    func goNext()
    func goPrevious()
    func reset()
}
