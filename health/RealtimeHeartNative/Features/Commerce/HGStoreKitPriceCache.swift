import Foundation
import StoreKit

/// 缓存 App Store 本地化价格，与唤起支付弹窗展示一致。
enum HGStoreKitPriceCache {
    static let pricesDidUpdate = Notification.Name("healthguardian.commerce.storeKitPricesDidUpdate")

    private static var displayPrices: [String: String] = [:]

    static func displayPrice(forAppleProductId appleId: String) -> String? {
        displayPrices[appleId]
    }

    static func prefetch(productIds: [String]) {
        let ids = Array(Set(productIds.filter { !$0.isEmpty }))
        guard !ids.isEmpty else { return }
        Task {
            await loadProducts(productIds: ids)
        }
    }

    /// 购买前兜底预热（对齐 TVControl `TVSubscriptionService.prepareForPurchase`）。
    @discardableResult
    static func loadProducts(productIds: [String]) async -> Bool {
        let ids = Array(Set(productIds.filter { !$0.isEmpty }))
        guard !ids.isEmpty else { return false }
        let products = (try? await Product.products(for: ids)) ?? []
        await MainActor.run {
            var changed = false
            for product in products {
                let price = product.displayPrice
                if displayPrices[product.id] != price {
                    displayPrices[product.id] = price
                    changed = true
                }
            }
            if changed {
                NotificationCenter.default.post(name: pricesDidUpdate, object: nil)
            }
        }
        return products.count == ids.count
    }

    static func hasStoreProduct(appleProductId: String) async -> Bool {
        guard !appleProductId.isEmpty else { return false }
        if displayPrices[appleProductId] != nil { return true }
        let products = (try? await Product.products(for: [appleProductId])) ?? []
        guard let product = products.first else { return false }
        await MainActor.run {
            displayPrices[product.id] = product.displayPrice
            NotificationCenter.default.post(name: pricesDidUpdate, object: nil)
        }
        return true
    }
}
