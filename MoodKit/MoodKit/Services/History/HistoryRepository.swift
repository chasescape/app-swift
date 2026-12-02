//
//  HistoryRepository.swift
//  MoodKit
//

import Foundation

protocol HistoryRepositoryProtocol {
    func fetchAll() throws -> [HistoryRecord]
    func save(_ record: HistoryRecord) throws
    func delete(id: String) throws
    func clearAll() throws
    func record(id: String) throws -> HistoryRecord?
}

final class HistoryRepository: HistoryRepositoryProtocol {
    private let storage: StorageServiceProtocol
    private let key = AppConstants.StorageKey.historyRecords

    init(storage: StorageServiceProtocol) {
        self.storage = storage
    }

    func fetchAll() throws -> [HistoryRecord] {
        let records: [HistoryRecord] = try storage.get([HistoryRecord].self, forKey: key) ?? []
        return records.sorted { $0.finishedAt > $1.finishedAt }
    }

    func save(_ record: HistoryRecord) throws {
        var records = try fetchAll()
        records.removeAll { $0.id == record.id }
        records.insert(record, at: 0)
        try storage.set(records, forKey: key)
    }

    func delete(id: String) throws {
        var records = try fetchAll()
        records.removeAll { $0.id == id }
        try storage.set(records, forKey: key)
    }

    func clearAll() throws {
        storage.remove(forKey: key)
    }

    func record(id: String) throws -> HistoryRecord? {
        try fetchAll().first { $0.id == id }
    }
}
