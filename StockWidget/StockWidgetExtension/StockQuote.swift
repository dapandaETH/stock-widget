import Foundation

struct StockQuote: Identifiable {
    let id: String          // ticker symbol: "SNDK", "BTC-USD", "ETH-USD"
    let displayName: String // display name: "SNDK", "BTC", "ETH"
    let price: Double
    let changePercent: Double

    static let watchlist: [(id: String, displayName: String)] = [
        ("SNDK", "SNDK"),
        ("BTC-USD", "BTC"),
        ("ETH-USD", "ETH")
    ]

    static let placeholder = StockQuote(
        id: "---",
        displayName: "---",
        price: 0,
        changePercent: 0
    )

    var priceString: String {
        if price >= 1000 {
            return String(format: "$%.0f", price)
        } else if price >= 1 {
            return String(format: "$%.2f", price)
        } else {
            return String(format: "$%.4f", price)
        }
    }

    var changeString: String {
        let sign = changePercent >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", changePercent))%"
    }

    var isPositive: Bool { changePercent >= 0 }
}