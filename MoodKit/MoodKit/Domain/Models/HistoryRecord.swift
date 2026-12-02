//
//  HistoryRecord.swift
//  MoodKit
//
//  Generic local history entry — not tied to a specific product feature.
//

import Foundation

struct HistoryRecord: Codable, Equatable, Identifiable {
    let id: String
    /// Free-form type tag for your feature (e.g. "session", "order").
    let kind: String
    let contentId: String
    let title: String
    let resultSummary: String
    let score: Int?
    let finishedAt: Date
}
