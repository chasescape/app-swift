//
//  HistoryViewModel.swift
//  MindLab
//

import Foundation
import Combine

final class HistoryViewModel: BaseViewModel {
    private let repository: HistoryRepositoryProtocol
    @Published private(set) var records: [HistoryRecord] = []

    init(repository: HistoryRepositoryProtocol) {
        self.repository = repository
    }

    @MainActor
    func load() {
        do {
            records = try repository.fetchAll().filter { $0.kind == .test }
            viewState = records.isEmpty ? .empty : .loaded
        } catch {
            viewState = .failed(error.localizedDescription)
        }
    }

    @MainActor
    func delete(id: String) {
        do {
            try repository.delete(id: id)
            load()
        } catch {
            viewState = .failed(error.localizedDescription)
        }
    }

    @MainActor
    func clearAll() {
        do {
            try repository.clearAll()
            load()
        } catch {
            viewState = .failed(error.localizedDescription)
        }
    }
}
