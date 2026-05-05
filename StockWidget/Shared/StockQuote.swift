import Foundation

struct StockQuote: Identifiable, Codable, Hashable {
    let id: String
    let displayName: String
    let price: Double
    let changePercent: Double

    static let placeholder = StockQuote(
        id: "---",
        displayName: "---",
        price: 0,
        changePercent: 0
    )

    var priceString: String {
        return String(format: "$%.2f", price)
    }

    var changeString: String {
        let sign = changePercent >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", changePercent))%"
    }

    var isPositive: Bool { changePercent >= 0 }
}
