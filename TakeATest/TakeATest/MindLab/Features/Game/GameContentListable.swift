//
//  ContentListable.swift
//  MindLab
//
//  Shared abstraction for Test / Game list cards — UI binds to this, not concrete models.
//

import Foundation

protocol ContentListable {
    var id: String { get }
    var title: String { get }
    var subtitle: String? { get }
    var coverURL: URL? { get }
    var categoryIds: [String] { get }
    var estimatedMinutes: Int? { get }
}

protocol ContentDetailable: ContentListable {
    var descriptionText: String { get }
    var difficulty: String? { get }
    var itemCount: Int? { get }
}

protocol CategoryItem {
    var id: String { get }
    var name: String { get }
}
