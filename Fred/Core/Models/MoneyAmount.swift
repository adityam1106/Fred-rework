import Foundation

struct MoneyAmount: Hashable, Codable {
    var cents: Int
    var currencyCode: String = "USD"

    var decimalValue: Decimal {
        Decimal(cents) / Decimal(100)
    }

    var display: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currencyCode
        formatter.maximumFractionDigits = cents.isMultiple(of: 100) ? 0 : 2

        return formatter.string(from: decimalValue as NSDecimalNumber) ?? "$0"
    }
}
