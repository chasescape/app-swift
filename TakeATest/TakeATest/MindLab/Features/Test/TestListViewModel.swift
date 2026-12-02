//
//  TestListViewModel.swift
//  MindLab
//

import Foundation
import Combine

final class TestListViewModel: BaseViewModel {
    private let repository: TestRepositoryProtocol

    @Published private(set) var categories: [TestCategory] = []
    @Published private(set) var items: [TestItem] = []
    @Published private(set) var selectedCategoryId: String?

    init(repository: TestRepositoryProtocol, initialCategoryId: String? = nil) {
        self.repository = repository
        selectedCategoryId = initialCategoryId
    }

    @MainActor
    func load() async {
        viewState = .loading
        do {
            let loadedCategories = try await repository.fetchCategories()
            categories = loadedCategories
            if let selectedCategoryId,
               !loadedCategories.contains(where: { $0.id == selectedCategoryId }) {
                let fallbackName = DemoContent.psychCategories.first { $0.id == selectedCategoryId }?.name
                self.selectedCategoryId = loadedCategories.first { $0.name == fallbackName }?.id
            }
            if selectedCategoryId == nil {
                selectedCategoryId = loadedCategories.first {
                    $0.name.trimmingCharacters(in: .whitespacesAndNewlines) == "自我探索"
                }?.id ?? loadedCategories.first?.id
            }
            items = try await repository.fetchTests(categoryId: selectedCategoryId)
            viewState = items.isEmpty ? .empty : .loaded
        } catch {
            viewState = .failed(error.localizedDescription)
        }
    }

    @MainActor
    func selectCategory(_ id: String?) async {
        selectedCategoryId = id
        await load()
    }
}
