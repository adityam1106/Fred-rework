import Foundation
import StoreKit

protocol SubscriptionServicing {
    func currentEntitlements() async -> [Transaction]
}

struct SubscriptionService: SubscriptionServicing {
    func currentEntitlements() async -> [Transaction] {
        var transactions: [Transaction] = []

        for await entitlement in Transaction.currentEntitlements {
            if case let .verified(transaction) = entitlement {
                transactions.append(transaction)
            }
        }

        return transactions
    }
}
