//
//  BaseViewModel.swift
//  MoodKit
//

import Foundation
import Combine

enum ViewState: Equatable {
    case idle
    case loading
    case loaded
    case empty
    case failed(String)
}

class BaseViewModel {
    @Published var viewState: ViewState = .idle
    var cancellables = Set<AnyCancellable>()

    deinit {
        cancellables.removeAll()
    }
}
