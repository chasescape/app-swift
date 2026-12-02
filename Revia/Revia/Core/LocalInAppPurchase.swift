// 当前版本仅浏览和收藏；启用 REVIA_COMMERCE 后可恢复交易功能。
#if REVIA_COMMERCE
import Foundation
import StoreKit

/// A local test product, never a payment method for the physical catalog.
enum InAppPurchaseConfiguration {
    static let localProductID = "com.revia.demo.purchase"
    static let configurationFile = "ReviaDemo"
}

enum LocalPurchaseOutcome { case completed, cancelled, pending }

@MainActor
final class LocalInAppPurchase {
    static let shared = LocalInAppPurchase()
    private var purchasing = false
    private var updates: Task<Void, Never>?
    private var recovery: Task<Void, Never>?

    private init() {
        #if DEBUG
        updates = Task { [weak self] in
            for await verification in Transaction.updates {
                guard let self = self else { return }
                _ = try? await self.complete(verification)
            }
        }
        recovery = Task { [weak self] in
            for await verification in Transaction.unfinished {
                guard let self = self else { return }
                _ = try? await self.complete(verification)
            }
        }
        #endif
    }
    deinit { updates?.cancel(); recovery?.cancel() }

    func purchase(orderID: String) async throws -> LocalPurchaseOutcome {
        guard !purchasing else { throw PurchaseError.busy }
        guard let token = UUID(uuidString: orderID),
              let order = WholesaleStore.shared.state.orders.first(where: { $0.id == orderID }),
              order.status == .payment, order.paymentPending != true else { throw PurchaseError.invalidOrder }
        purchasing = true
        defer { purchasing = false }
        #if DEBUG
        guard ProcessInfo.processInfo.environment["REVIA_LOCAL_STOREKIT_TESTING"] == "1" else { throw PurchaseError.notLocal }
        // The shared Debug scheme selects ReviaDemo.storekit before launching the app.
        guard let product = try await Product.products(for: [InAppPurchaseConfiguration.localProductID]).first else { throw PurchaseError.productUnavailable }
        switch try await product.purchase(options: [.appAccountToken(token)]) {
        case .success(let verification):
            _ = try await complete(verification, expectedOrderID: orderID)
            return .completed
        case .userCancelled: return .cancelled
        case .pending:
            WholesaleStore.shared.markPaymentPending(orderID)
            return .pending
        @unknown default: throw PurchaseError.unverified
        }
        #else
        throw PurchaseError.notLocal
        #endif
    }

    /// Persist the matched order before finishing, so interrupted payments can recover.
    private func complete(_ verification: VerificationResult<Transaction>, expectedOrderID: String? = nil) async throws -> String {
        guard ProcessInfo.processInfo.environment["REVIA_LOCAL_STOREKIT_TESTING"] == "1" else { throw PurchaseError.notLocal }
        guard case .verified(let transaction) = verification,
              transaction.productID == InAppPurchaseConfiguration.localProductID,
              transaction.revocationDate == nil,
              let token = transaction.appAccountToken else { throw PurchaseError.unverified }
        if #available(iOS 16.0, *), transaction.environment != .xcode { throw PurchaseError.notLocal }
        let orderID = token.uuidString
        guard expectedOrderID == nil || expectedOrderID == orderID else { throw PurchaseError.invalidOrder }
        guard WholesaleStore.shared.recordPayment(orderID, transactionID: String(transaction.id), at: transaction.purchaseDate) else {
            throw PurchaseError.orderSaveFailed
        }
        WholesaleStore.shared.refreshShipmentStatuses()
        await transaction.finish()
        return orderID
    }

    private enum PurchaseError: LocalizedError {
        case busy, productUnavailable, unverified, notLocal, invalidOrder, orderSaveFailed
        var errorDescription: String? {
            switch self {
            case .invalidOrder: return "当前订单不可付款，请刷新后重试"
            case .orderSaveFailed: return "付款结果保存失败，请稍后重新打开应用同步"
            case .busy: return "付款处理中，请稍候"
            case .productUnavailable: return "暂时无法获取支付信息，请稍后重试"
            case .unverified: return "付款验证失败，请稍后重试"
            case .notLocal: return "支付暂不可用，请稍后重试"
            }
        }
    }
}

#endif
