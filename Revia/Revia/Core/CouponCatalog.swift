import Foundation

/// One paginated feed is shared by Home and Discover, avoiding duplicate page requests.
@MainActor
final class CouponCatalog {
    static let shared = CouponCatalog()
    static let changed = Notification.Name("CouponCatalog.changed")
    private let api = CouponAPI()
    private(set) var loading = false
    private(set) var haveMore = true
    private(set) var lastError: String?
    private(set) var page = 0
    private var task: Task<Void, Never>?

    func loadIfNeeded() { if page == 0 && !loading { load(refresh: true) } }
    func load(refresh: Bool = false) {
        guard !loading, refresh || haveMore else { return }
        loading = true; lastError = nil
        NotificationCenter.default.post(name: Self.changed, object: self)
        let nextPage = refresh ? 1 : page + 1
        task = Task { [weak self] in
            guard let self = self else { return }
            do {
                let result = try await api.fetch(page: nextPage, deviceID: DeviceIdentity.value)
                let combined = (refresh ? [] : WholesaleStore.shared.products) + result.products
                // Update request state before the store sends a UI change notification.
                page = nextPage; haveMore = result.haveMore
                WholesaleStore.shared.replaceCatalog(combined)
            } catch {
                lastError = (error as? CouponAPIError)?.message ?? "网络连接失败，请重试"
            }
            loading = false
            NotificationCenter.default.post(name: Self.changed, object: self)
        }
    }
}
