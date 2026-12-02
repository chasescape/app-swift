import Foundation

/// Filtering and selection state for the works page.
final class HairWorksViewModel {
  let selecting: Bool
  var filter: HairFunction?
  var managing = false
  var selected: Set<UUID>
  var visibleWorkIDs: Set<UUID> = []

  init(selection: Bool, initialSelection: Set<UUID>) {
    selecting = selection
    selected = initialSelection
  }

  var works: [HairWork] {
    HairStore.shared.works.filter {
      selecting ? $0.format == .image : filter == nil || $0.function == filter
    }
  }

  var pendingTasks: [HairTask] {
    HairStore.shared.tasks.filter {
      $0.workID == nil && (filter == nil || filter == $0.draft.function)
    }
  }

  var availableImageCount: Int {
    HairStore.shared.works.filter { $0.format == .image }.count
  }

  var allVisibleSelected: Bool {
    !visibleWorkIDs.isEmpty && visibleWorkIDs.isSubset(of: selected)
  }

  var canCompare: Bool {
    availableImageCount < 2 || selected.count >= 2 && selected.count <= 3
      && selected.allSatisfy { HairStore.shared.work($0)?.format == .image }
  }

  func reconcileSelection() {
    selected.formIntersection(Set(HairStore.shared.works.map(\.id)))
    visibleWorkIDs = Set(works.map(\.id))
  }

  func toggleVisibleSelection() {
    if allVisibleSelected {
      selected.subtract(visibleWorkIDs)
    } else {
      selected.formUnion(visibleWorkIDs)
    }
  }

  func deleteSelected() {
    HairStore.shared.deleteWorks(selected)
    selected = []
  }
}
